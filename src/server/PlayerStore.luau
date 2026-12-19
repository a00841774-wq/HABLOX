--!strict
-- One save per player: wallet, suite (every room and its furniture) and door
-- rules, all written together, so a purchase can never take the Coins
-- without giving the room.
--
-- Only one server may hold a save at a time. The save carries a lock with
-- the server's id; another server waits until it is released (or too old,
-- if that server crashed). If loading fails we never save, so a hiccup at
-- Roblox can't wipe anyone's suite.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Suites = require(Shared:WaitForChild("Suites"))
local Access = require(Shared:WaitForChild("Access"))
local Hotel = require(Shared:WaitForChild("Hotel"))

local PlayerStore = {}

local VERSION = 3 -- raise this when the shape of Data changes, and add a step to upgrade()
local STORE_NAME = "HabloxPlayers"
local HOTEL_STORE_NAME = "HabloxHotel" -- how many suites were ever made
local OLD_STORE_NAME = "HabloxRooms_v1" -- one room per player, before suites
local LOCK_TTL = 150 -- seconds before a lock without news counts as abandoned
local START_COINS = 500

export type Data = {
	version: number,
	coins: number,
	credits: number,
	suite: Suites.Suite,
	access: Access.Rules,
	stored: { string }, -- the bag: a code (shared/Rarity) for every piece owned and not in a room
	dry: number?, -- crates opened since the last Epic or better
	kit: boolean?, -- got the starter kit
	xp: number?, -- Hotel Level points (shared/Levels)
	tour: number?, -- the first-visit guide: the step they are on (7 = finished)
	day: number?, -- the last day they came in (days since 1970)
	streak: number?, -- days in a row
	receipts: { [string]: boolean }, -- Robux purchases already handed out
	home: Hotel.Home?, -- their permanent floor and door (nil only if Roblox couldn't give one)
}
export type Profile = {
	userId: number,
	data: Data,
	canSave: boolean,
	dirty: boolean,
	saving: boolean,
	savedAt: number,
	released: boolean,
}

local serverId = if RunService:IsStudio() then "studio" else HttpService:GenerateGUID(false)
local profiles: { [number]: Profile } = {}

PlayerStore.onLost = nil :: ((userId: number) -> ())? -- another server took the save over
PlayerStore.beforeSave = nil :: ((profile: Profile) -> ())? -- copy live rooms into the data

local function key(userId: number): string
	return "User_" .. tostring(userId)
end

local function newData(): Data
	return {
		version = VERSION,
		coins = START_COINS,
		credits = 0,
		suite = Suites.new(),
		access = Access.new(),
		stored = {},
		receipts = {},
	}
end

-- Brings an older save up to date, one version at a time.
local function upgrade(data: any): Data
	-- (Version 2 is the first one in this store. Version 3 added `home`, which
	-- load() fills in.)
	local fresh = newData() :: any
	for field, value in pairs(fresh) do
		if data[field] == nil then
			data[field] = value
		end
	end
	data.version = VERSION
	return data
end

-- The room saved before suites existed, or nil. Errors if Roblox can't say.
local function oldRoomItems(userId: number): { any }?
	local saved = DataStoreService:GetDataStore(OLD_STORE_NAME):GetAsync("room_" .. tostring(userId))
	if type(saved) == "table" and type(saved.items) == "table" then
		return saved.items
	end
	return nil
end

-- Counts one more suite in the whole hotel and returns its address. The
-- counter never goes back, so two players can't get the same room number.
PlayerStore.suites = 0 -- how many there are, as far as this server knows
local function newHome(): Hotel.Home?
	for attempt = 1, 4 do
		local ok, n = pcall(function()
			return DataStoreService:GetDataStore(HOTEL_STORE_NAME):IncrementAsync("suites", 1)
		end)
		if ok and type(n) == "number" then
			PlayerStore.suites = math.max(PlayerStore.suites, n)
			return Hotel.homeAt(n)
		end
		warn("[HABLOX] No room number yet: " .. tostring(n))
		task.wait(attempt)
	end
	return nil
end

-- Other servers add suites too: look now and then.
task.spawn(function()
	while true do
		local ok, n = pcall(function()
			return DataStoreService:GetDataStore(HOTEL_STORE_NAME):GetAsync("suites")
		end)
		if ok and type(n) == "number" then
			PlayerStore.suites = math.max(PlayerStore.suites, n)
		end
		task.wait(120)
	end
end)

local function noAccess(message: string): boolean
	return string.find(message, "403") ~= nil or string.find(message, "API Services") ~= nil or string.find(message, "StudioAccess") ~= nil
end

-- Takes the lock and reads the save. Returns "ok", "busy" or an error.
local function tryLoad(userId: number): (string, any)
	local busy = false
	local found: any = nil
	local ok, err = pcall(function()
		DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key(userId), function(old: any)
			busy = false
			local now = os.time()
			local lock = old and old.lock
			if lock and lock.server ~= serverId and lock.server ~= "studio" and now - lock.at < LOCK_TTL then
				busy = true
				return nil -- leave it alone
			end
			local new = old or {}
			found = new.data
			new.lock = { server = serverId, at = now }
			return new, { userId }
		end)
	end)
	if not ok then
		return tostring(err), nil
	end
	return if busy then "busy" else "ok", found
end

-- Loads a player's save (yields). `stillHere` lets us give up if they leave.
function PlayerStore.load(userId: number, stillHere: () -> boolean): Profile?
	local profile: Profile = {
		userId = userId,
		data = newData(),
		canSave = false,
		dirty = false,
		saving = false,
		savedAt = os.clock(),
		released = false,
	}
	local errors = 0
	while stillHere() do
		local result, data = tryLoad(userId)
		if result == "ok" then
			if data == nil then
				local oldOk, items = pcall(oldRoomItems, userId)
				if oldOk then
					if items then
						profile.data.suite.rooms[1].items = items
					end
					profile.canSave = true
					profile.dirty = true
					break
				end
				result = tostring(items)
			elseif type(data) == "table" and (tonumber(data.version) or 0) <= VERSION then
				profile.data = upgrade(data)
				profile.canSave = true
				break
			else
				warn("[HABLOX] This save was made by a newer version of the game")
				break
			end
		end
		if result == "busy" then
			task.wait(6)
		else
			errors += 1
			if noAccess(result) or errors >= 4 then
				warn("[HABLOX] Playing without saving: " .. result)
				break
			end
			task.wait(errors * 2)
		end
	end
	if profile.canSave and not profile.data.home and stillHere() then
		profile.data.home = newHome()
		profile.dirty = true
	end
	if not stillHere() then
		if profile.canSave then
			PlayerStore.save(profile, true)
		end
		return nil
	end
	profiles[userId] = profile
	return profile
end

function PlayerStore.get(userId: number): Profile?
	return profiles[userId]
end

-- Writes the save. release = true also hands the lock back (when they leave).
function PlayerStore.save(profile: Profile, release: boolean?): boolean
	if not profile.canSave or profile.released then
		return false
	end
	while profile.saving do
		task.wait(0.1)
	end
	if not profile.canSave or profile.released then
		return false
	end
	if PlayerStore.beforeSave then
		PlayerStore.beforeSave(profile)
	end
	profile.saving = true
	profile.dirty = false
	local lost = false
	local saved = false
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key(profile.userId), function(old: any)
				lost = false
				if old and old.lock and old.lock.server ~= serverId then
					lost = true
					return nil
				end
				return {
					data = profile.data,
					lock = if release then nil else { server = serverId, at = os.time() },
				}, { profile.userId }
			end)
		end)
		if ok then
			saved = not lost
			break
		end
		warn("[HABLOX] Could not save " .. profile.userId .. ": " .. tostring(err))
		task.wait(attempt)
	end
	profile.saving = false
	profile.savedAt = os.clock()
	if lost then
		profile.canSave = false
		if PlayerStore.onLost then
			PlayerStore.onLost(profile.userId)
		end
	elseif not saved then
		profile.dirty = true
	end
	if release and saved then
		profile.released = true
	end
	return saved
end

-- They left: save for the last time and forget them.
function PlayerStore.close(userId: number)
	local profile = profiles[userId]
	if not profile then
		return
	end
	PlayerStore.save(profile, true)
	if profiles[userId] == profile then
		profiles[userId] = nil
	end
end

-- Saves changes every few seconds, and keeps every lock fresh.
task.spawn(function()
	while true do
		task.wait(5)
		for _, profile in pairs(profiles) do
			local age = os.clock() - profile.savedAt
			if not profile.saving and ((profile.dirty and age > 8) or age > 60) then
				task.spawn(PlayerStore.save, profile)
			end
		end
	end
end)

game:BindToClose(function()
	local left = 0
	for userId in pairs(profiles) do
		left += 1
		task.spawn(function()
			PlayerStore.close(userId)
			left -= 1
		end)
	end
	local giveUp = os.clock() + 25
	while left > 0 and os.clock() < giveUp do
		task.wait(0.1)
	end
end)

return PlayerStore
