--!strict
-- One save per player: wallet, suite (every room and its furniture) and door
-- rules, all written together, so a purchase can never take the Coins
-- without giving the room.
--
-- Only one server may hold a save at a time. The save carries a lock with
-- the server's id; another server waits until it is released (or too old,
-- if that server crashed). If loading fails we never save, so a hiccup at
-- Roblox can't wipe anyone's suite.
--
-- Safety nets on top of that:
--   * A copy of every save is kept for each of the last 7 days a player came
--     in ("HabloxBackups"), and one more is made before any restore.
--   * Every save is checked when it is read: broken numbers are repaired, and
--     a numbered piece that shows up twice is kept only once. A save that
--     can't be read at all is put aside ("HabloxBroken") and the newest
--     backup is used instead.
--   * A save that has grown too big for Roblox is not written (it would
--     fail and be lost); the last good one stays.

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
local BACKUP_STORE_NAME = "HabloxBackups" -- User_<id>/<day % 7>, and User_<id>/undo
local BROKEN_STORE_NAME = "HabloxBroken" -- saves that could not be read, kept for a look
local BACKUP_DAYS = 7
local MAX_BYTES = 3_600_000 -- Roblox takes 4 MB a key; stay well under
local MAX_MONEY = 1e12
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
	likes: number?, -- likes my suite has had
	liked: any, -- { day, ids }: whose suites I liked today
	tasks: any, -- { day, n, got, all }: today's three tasks
	dryL: number?, -- points gathered towards the promised Legendary
	kit: boolean?, -- got the starter kit
	xp: number?, -- Hotel Level points (shared/Levels)
	muted: { number }?, -- people they don't want to hear from (server/Staff)
	tour: number?, -- the first-visit guide: the step they are on (7 = finished)
	day: number?, -- the last day they came in (days since 1970)
	streak: number?, -- days in a row (before the stay card)
	stay: number?, -- days visited, ever (the stay card)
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
	backupDay: number?, -- the last day a backup was made
	restored: boolean?, -- the data was just replaced by a backup: don't copy the live rooms over it
	repairs: { string }?, -- what the check fixed when the save was read
}
export type Backup = { slot: number | string, day: number, at: number, coins: number, credits: number, pieces: number, xp: number }

local serverId = if RunService:IsStudio() then "studio" else HttpService:GenerateGUID(false)
local profiles: { [number]: Profile } = {}

PlayerStore.onLost = nil :: ((userId: number) -> ())? -- another server took the save over
PlayerStore.beforeSave = nil :: ((profile: Profile) -> ())? -- copy live rooms into the data
PlayerStore.onTooBig = nil :: ((userId: number) -> ())? -- their save can't grow any more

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

local function today(): number
	return os.time() // 86400
end

local function wholeNumber(value: any, fallback: number, max: number): (number, boolean)
	if type(value) ~= "number" or value ~= value or value < 0 then
		return fallback, true
	end
	local fixed = math.min(math.floor(value), max)
	return fixed, fixed ~= value
end

-- Can this be used as a save at all?
-- Pieces that were taken out of the game, and the Monies an owner gets back
-- for each one they had.
local RETIRED: { [string]: number } = { bed = 400 }

local function readable(data: any): boolean
	return type(data) == "table"
		and type(data.suite) == "table"
		and type(data.suite.rooms) == "table"
		and type(data.suite.rooms[1]) == "table"
		and type(data.suite.rooms[1].items) == "table"
end

-- Repairs what can be repaired, in place, and says what it did.
local function check(data: any): { string }
	local fixed: { string } = {}
	local changed
	data.coins, changed = wholeNumber(data.coins, 0, MAX_MONEY)
	if changed then
		table.insert(fixed, "coins")
	end
	data.credits, changed = wholeNumber(data.credits, 0, MAX_MONEY)
	if changed then
		table.insert(fixed, "credits")
	end
	for _, field in ipairs({ "xp", "dry", "dryL", "day", "streak", "stay", "tour", "likes" }) do
		if data[field] ~= nil then
			data[field], changed = wholeNumber(data[field], 0, MAX_MONEY)
			if changed then
				table.insert(fixed, field)
			end
		end
	end
	if type(data.stored) ~= "table" then
		data.stored = {}
		table.insert(fixed, "bag")
	end
	if type(data.receipts) ~= "table" then
		data.receipts = {}
	end
	-- A numbered piece ("djdeck~holo#12") exists once in the whole game: a
	-- second one in the same save is a copy.
	local seen: { [string]: boolean } = {}
	local function copyOf(code: any): boolean
		if type(code) ~= "string" or not string.find(code, "#%d+$") then
			return false
		end
		if seen[code] then
			return true
		end
		seen[code] = true
		return false
	end
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and room.balcony then
			-- Balconies were taken out: it is a normal room now, with
			-- everything that stood on it still in place.
			room.balcony = nil
			table.insert(fixed, "balcony made a room")
		end
		if type(room) == "table" and type(room.items) == "table" then
			for i = #room.items, 1, -1 do
				local item = room.items[i]
				if type(item) ~= "table" or type(item.type) ~= "string" then
					table.remove(room.items, i)
					table.insert(fixed, "unreadable piece")
				elseif RETIRED[item.type] then
					table.remove(room.items, i)
					data.coins = math.min(MAX_MONEY, data.coins + RETIRED[item.type])
					table.insert(fixed, "retired " .. item.type)
				elseif item.serial and copyOf(item.type .. "~" .. tostring(item.finish) .. "#" .. tostring(item.serial)) then
					table.remove(room.items, i)
					table.insert(fixed, "copy of " .. item.type .. " #" .. tostring(item.serial))
				end
			end
		end
	end
	for i = #data.stored, 1, -1 do
		local code = data.stored[i]
		if type(code) ~= "string" then
			table.remove(data.stored, i)
			table.insert(fixed, "unreadable bag piece")
		elseif RETIRED[string.match(code, "^%w+") or ""] then
			table.remove(data.stored, i)
			data.coins = math.min(MAX_MONEY, data.coins + RETIRED[string.match(code, "^%w+") :: string])
			table.insert(fixed, "retired " .. code)
		elseif string.find(code, "#%d+$") then
			-- (the same key as a placed piece: type~finish#serial)
			local typeId, finish, serial = string.match(code, "^(%w+)~?(%a*)#(%d+)$")
			local same = if typeId then typeId .. "~" .. (if finish ~= "" then finish else "nil") .. "#" .. tostring(tonumber(serial)) else code
			if copyOf(same) then
				table.remove(data.stored, i)
				table.insert(fixed, "copy of " .. code)
			end
		end
	end
	return fixed
end

local function countPieces(data: any): number
	local n = if type(data.stored) == "table" then #data.stored else 0
	if readable(data) then
		for _, room in ipairs(data.suite.rooms) do
			if type(room) == "table" and type(room.items) == "table" then
				n += #room.items
			end
		end
	end
	return n
end

local function backupKey(userId: number, slot: number | string): string
	return "User_" .. tostring(userId) .. "/" .. tostring(slot)
end

local function writeBackup(userId: number, slot: number | string, data: any): boolean
	local ok, err = pcall(function()
		DataStoreService:GetDataStore(BACKUP_STORE_NAME):SetAsync(backupKey(userId, slot), { day = today(), at = os.time(), data = data }, { userId })
	end)
	if not ok then
		warn("[HABLOX] No backup for " .. userId .. ": " .. tostring(err))
	end
	return ok
end

local function readBackup(userId: number, slot: number | string): any
	local ok, saved = pcall(function()
		return DataStoreService:GetDataStore(BACKUP_STORE_NAME):GetAsync(backupKey(userId, slot))
	end)
	if ok and type(saved) == "table" and readable(saved.data) then
		return saved
	end
	return nil
end

-- The newest backup that can be read, or nil.
local function newestBackup(userId: number): any
	local best = nil
	for slot = 0, BACKUP_DAYS - 1 do
		local saved = readBackup(userId, slot)
		if saved and (not best or (saved.at or 0) > (best.at or 0)) then
			best = saved
		end
	end
	return best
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
local function tryLoad(userId: number): (string, any, number?)
	local busy = false
	local found: any = nil
	local backupDay: number? = nil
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
			backupDay = new.backup
			new.lock = { server = serverId, at = now }
			return new, { userId }
		end)
	end)
	if not ok then
		return tostring(err), nil, nil
	end
	return if busy then "busy" else "ok", found, backupDay
end

-- Loads a player's save (yields). `stillHere` lets us give up if they leave.
-- `onBusy` is told each time another server still holds the save.
function PlayerStore.load(userId: number, stillHere: () -> boolean, onBusy: ((tries: number) -> ())?): Profile?
	local profile: Profile = {
		userId = userId,
		data = newData(),
		canSave = false,
		dirty = false,
		saving = false,
		savedAt = os.clock(),
		released = false,
	}
	local errors, waits = 0, 0
	while stillHere() do
		local result, data, backupDay = tryLoad(userId)
		profile.backupDay = backupDay
		if result == "ok" and data ~= nil and not readable(data) then
			-- It can't be used. Put it aside and go back to the newest backup
			-- (or start again, if there never was one).
			warn("[HABLOX] The save of " .. userId .. " can't be read; using a backup")
			pcall(function()
				DataStoreService:GetDataStore(BROKEN_STORE_NAME):SetAsync(key(userId) .. "/" .. os.time(), { data = data }, { userId })
			end)
			local saved = newestBackup(userId)
			profile.data = if saved then upgrade(saved.data) else newData()
			profile.repairs = { if saved then "save replaced by a backup" else "save started again" }
			profile.canSave = true
			profile.dirty = true
			break
		end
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
			waits += 1
			if onBusy then
				onBusy(waits)
			end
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
	if profile.canSave then
		local fixed = check(profile.data)
		if #fixed > 0 then
			warn("[HABLOX] Repaired the save of " .. userId .. ": " .. table.concat(fixed, ", "))
			profile.repairs = fixed
			profile.dirty = true
		end
		-- One copy a day, of the save as it was when they came in.
		if profile.backupDay ~= today() and countPieces(profile.data) > 0 then
			local copy = HttpService:JSONDecode(HttpService:JSONEncode(profile.data))
			task.spawn(function()
				if writeBackup(userId, today() % BACKUP_DAYS, copy) then
					profile.backupDay = today()
					profile.dirty = true
				end
			end)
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
	if PlayerStore.beforeSave and not profile.restored then
		PlayerStore.beforeSave(profile)
	end
	-- Too big for Roblox? Writing it would fail every time: keep the last
	-- good save and say so, loudly.
	local sizeOk, encoded = pcall(function()
		return HttpService:JSONEncode(profile.data)
	end)
	if not sizeOk or #encoded > MAX_BYTES then
		warn("[HABLOX] The save of " .. profile.userId .. " is too big or can't be written (" .. tostring(sizeOk and #encoded or encoded) .. ")")
		profile.savedAt = os.clock()
		if PlayerStore.onTooBig then
			PlayerStore.onTooBig(profile.userId)
		end
		if not release then
			return false
		end
		-- Leaving: hand the lock back without touching the data.
		pcall(function()
			DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key(profile.userId), function(old: any)
				if old and old.lock and old.lock.server == serverId then
					old.lock = nil
					return old, { profile.userId }
				end
				return nil
			end)
		end)
		profile.released = true
		return false
	end
	profile.saving = true
	profile.dirty = false
	local lost = false
	local saved = false
	for attempt = 1, if release then 5 else 3 do
		local ok, err = pcall(function()
			DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key(profile.userId), function(old: any)
				lost = false
				if old and old.lock and old.lock.server ~= serverId then
					lost = true
					return nil
				end
				return {
					data = profile.data,
					backup = profile.backupDay,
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

-- The backups there are for somebody, newest first (yields).
function PlayerStore.backups(userId: number): { Backup }
	local list: { Backup } = {}
	for _, slot in ipairs({ 0, 1, 2, 3, 4, 5, 6, "undo" } :: { any }) do
		local saved = readBackup(userId, slot)
		if saved then
			table.insert(list, {
				slot = slot,
				day = saved.day or 0,
				at = saved.at or 0,
				coins = tonumber(saved.data.coins) or 0,
				credits = tonumber(saved.data.credits) or 0,
				pieces = countPieces(saved.data),
				xp = tonumber(saved.data.xp) or 0,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.at > b.at
	end)
	return list
end

-- Puts a backup back (yields). What they have now is kept as the "undo"
-- backup first. For somebody in this server the data is swapped and they
-- must be sent out and come back in ("online"); for somebody who isn't
-- playing the save is rewritten ("offline"). Otherwise says why not.
function PlayerStore.restore(userId: number, slot: number | string): string
	local saved = readBackup(userId, slot)
	if not saved then
		return "none"
	end
	local data = upgrade(saved.data)
	check(data)
	local profile = profiles[userId]
	if profile then
		if not profile.canSave or profile.released then
			return "busy"
		end
		if PlayerStore.beforeSave then
			PlayerStore.beforeSave(profile)
		end
		if slot ~= "undo" and not writeBackup(userId, "undo", profile.data) then
			return "error"
		end
		data.home = profile.data.home or data.home -- their door number never changes
		profile.data = data
		profile.restored = true
		profile.dirty = true
		return if PlayerStore.save(profile) then "online" else "error"
	end
	local result = "error"
	local ok, err = pcall(function()
		local raw = DataStoreService:GetDataStore(STORE_NAME):GetAsync(key(userId))
		if raw and raw.lock and raw.lock.server ~= "studio" and os.time() - raw.lock.at < LOCK_TTL then
			result = "busy" -- they are playing somewhere
			return
		end
		local current = raw and raw.data
		if slot ~= "undo" and readable(current) and not writeBackup(userId, "undo", current) then
			result = "error"
			return
		end
		DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key(userId), function(old: any)
			result = "busy"
			if old and old.lock and old.lock.server ~= "studio" and os.time() - old.lock.at < LOCK_TTL then
				return nil
			end
			result = "offline"
			if old and readable(old.data) then
				data.home = old.data.home or data.home
			end
			return { data = data, backup = old and old.backup }, { userId }
		end)
	end)
	if not ok then
		warn("[HABLOX] Could not restore " .. userId .. ": " .. tostring(err))
		return "error"
	end
	return result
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
