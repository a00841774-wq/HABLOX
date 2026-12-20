-- What happens on the hotel's public floors (shared/Venues): the staff, the
-- song vote and the hype meter of the dance hall, and the juice lounge's
-- drinks. Main builds the rooms and moves the people.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Looks = require(Shared.Looks)
local Furniture = require(Shared.Furniture)
local Meshes = require(Shared.Meshes)
local Venues = require(Shared.Venues)
local World3D = require(Shared.World3D)

local PlayerStore = require(script.Parent.PlayerStore)
local Crew = require(script.Parent.Crew)
local Passport = require(script.Parent.Passport)
local RoomRules = require(Shared.RoomRules)

local Floors = {}

local VOTE_EVERY = 90 -- seconds a song plays before the winner comes on
local CHOICES = 4
local FILL_ALONE = 60 -- seconds one dancer needs to fill the hype meter
local PARTY_TIME = 14 -- seconds the confetti and lasers stay after that
local HYPE_XP = 5 -- Hotel Level points for everyone dancing when it fills
local HYPE_A_DAY = 6 -- times a day that counts
local DRINK_WAIT = 3 -- seconds between two orders
local DRINK_LASTS = 240

local remote: RemoteEvent
local hooks: any = nil
local notice: (Player, string, { [string]: any }?) -> ()

-- A floor's music keeps going while nobody is there, so this outlives the room.
type Party = {
	venue: Venues.Venue,
	vibe: any,
	choices: { string }, -- song ids
	votes: { [number]: number }, -- userId -> which choice
	ends: number, -- server time
	dancers: { [number]: boolean },
	hype: number, -- 0 to 1
	partyUntil: number,
	staff: { [string]: (string) -> () },
}
local parties: { [string]: Party } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function newChoices(party: Party)
	local pool = {}
	for _, kind in ipairs(party.venue.votes or {}) do
		for _, song in ipairs(Looks.songsOf(kind)) do
			if song.id ~= party.vibe.song and not table.find(party.choices, song.id) then
				table.insert(pool, song.id)
			end
		end
	end
	party.choices = {}
	party.votes = {}
	for _ = 1, math.min(CHOICES, #pool) do
		table.insert(party.choices, table.remove(pool, math.random(#pool)) :: string)
	end
	party.ends = now() + VOTE_EVERY
end

local function partyOf(venue: Venues.Venue): Party
	local party = parties[venue.id]
	if not party then
		local vibe: any = Looks.cleanVibe(venue.vibe)
		vibe.since = now()
		party = { venue = venue, vibe = vibe, choices = {}, votes = {}, ends = 0, dancers = {}, hype = 0, partyUntil = 0, staff = {} }
		parties[venue.id] = party
		if venue.votes then
			newChoices(party)
		end
	end
	return party
end

-- The music and light of a floor right now.
function Floors.vibe(venue: Venues.Venue): any
	return partyOf(venue).vibe
end

local function count(id: string): number
	local room = hooks.rooms[id]
	local n = 0
	for _ in pairs(if room then room.state.avatars else {}) do
		n += 1
	end
	return n
end

-- For the elevator: every floor, how many people are there, and its song.
function Floors.list(here: string): { any }
	local list = {}
	for _, venue in ipairs(Venues.LIST) do
		local party = partyOf(venue)
		table.insert(list, { id = venue.id, key = venue.key, count = count(venue.id), here = venue.id == here, song = party.vibe.song, since = party.vibe.since })
	end
	return list
end

-- How the vote and the meter stand, for everybody on that floor.
local function tell(party: Party, only: Player?)
	local room = hooks.rooms[party.venue.id]
	if not room or not party.venue.votes then
		return
	end
	local tally = table.create(#party.choices, 0)
	for _, choice in pairs(party.votes) do
		tally[choice] += 1
	end
	local dancing = 0
	for _ in pairs(party.dancers) do
		dancing += 1
	end
	local function send(player: Player)
		remote:FireClient(player, "floor", {
			song = party.vibe.song,
			choices = party.choices,
			tally = tally,
			mine = party.votes[player.UserId],
			ends = party.ends,
			hype = party.hype,
			dancing = dancing,
			party = party.partyUntil > now(),
		})
	end
	if only then
		send(only)
		return
	end
	for userId in pairs(room.state.avatars) do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			send(player)
		end
	end
end

-- A floor was just built: bring in its staff.
function Floors.opened(room: any, venue: Venues.Venue)
	local party = partyOf(venue)
	party.staff = {}
	for _, item in pairs(room.state.items) do
		if Crew.has(item.type) then
			local def = Furniture.defs[item.type]
			local w, d = Furniture.footprint(def, item.rot)
			local a = World3D.standSpot(room.state.grid, item.x, item.y)
			local b = World3D.standSpot(room.state.grid, item.x + w - 1, item.y + d - 1)
			local spot = (a + b) / 2
			if item.type == "vserver" then
				spot = a:Lerp(b, 0.25) -- to one side of the soda taps
			end
			task.spawn(function()
				local does = Crew.add(room.models[item.id], item.id, item.type, spot, World3D.FACING[item.rot], function()
					return next(room.state.avatars) ~= nil
				end)
				if does then
					party.staff[item.type] = does
				end
			end)
		end
	end
end

-- Somebody went from one room to another (old = nil: they just arrived).
function Floors.moved(player: Player, old: any, new: any)
	local left = old and parties[old.id]
	if left then
		left.dancers[player.UserId] = nil
		left.votes[player.UserId] = nil
		tell(left)
	end
	Passport.send(player)
	local venue = Venues.get(new.id)
	if venue then
		local party = partyOf(venue)
		tell(party, player)
		for _, serve in pairs(Venues.SERVE) do
			local does = party.staff[serve.staff]
			if does then
				task.delay(1.2, does, "wave")
			end
		end
	end
end

-- A song is over: the one with the most votes comes on (a draw or no votes
-- at all: any of them).
local function nextSong(party: Party)
	local tally = table.create(#party.choices, 0)
	for _, choice in pairs(party.votes) do
		tally[choice] += 1
	end
	local best, most = {}, 0
	for i, n in ipairs(tally) do
		if n > most then
			best, most = { i }, n
		elseif n == most then
			table.insert(best, i)
		end
	end
	local winner = party.choices[best[math.random(#best)]]
	party.vibe.song = winner
	party.vibe.since = now()
	newChoices(party)
	local room = hooks.rooms[party.venue.id]
	if room then
		hooks.broadcast(room, "vibe", party.vibe)
		hooks.broadcast(room, "floorSong", { song = winner, voted = most > 0 })
	end
	tell(party)
end

-- The meter is full: lasers, confetti, a cheer, and a few points.
local function celebrate(party: Party, room: any)
	party.hype = 0
	party.partyUntil = now() + PARTY_TIME
	party.vibe.fx = { disco = true, fog = true, lasers = true, confetti = true }
	hooks.broadcast(room, "vibe", party.vibe)
	hooks.broadcast(room, "floorParty", nil)
	if party.staff.vdj then
		party.staff.vdj("cheer")
	end
	local day = os.time() // 86400
	for userId in pairs(party.dancers) do
		local player = Players:GetPlayerByUserId(userId)
		local profile = player and PlayerStore.get(userId)
		if player and profile then
			local data = profile.data :: any
			if data.hypeDay ~= day then
				data.hypeDay, data.hypes = day, 0
			end
			if data.hypes < HYPE_A_DAY then
				data.hypes += 1
				profile.dirty = true
				hooks.giveXp(player, HYPE_XP)
				notice(player, "floor.xp", { n = HYPE_XP })
			end
		end
	end
end

----------------------------------------------------------------------------
-- Drinks
----------------------------------------------------------------------------

local lastDrink: { [number]: number } = {}

-- Puts a drink in somebody's hand. Their own screen holds the arm up, and
-- everyone's screen draws the sips (client/Floor).
function Floors.giveDrink(player: Player, id: string)
	local drink = Venues.drink(id)
	local character = player.Character
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if not drink or not character or not hand or not hand:IsA("BasePart") then
		return
	end
	local old = character:FindFirstChild("HabloxDrink")
	if old then
		old:Destroy()
	end
	local glass = Instance.new("Model")
	glass.Name = "HabloxDrink"
	glass:SetAttribute("Drink", id)
	glass:SetAttribute("Sips", Venues.SIPS)
	glass:SetAttribute("Food", drink.food == true)
	-- With the arm held out in front, the hand's -Z side points up.
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2 - 0.05, -0.35) * CFrame.Angles(-math.pi / 2, 0, 0)
	for _, k in ipairs(drink.kit) do
		local p = Meshes.place(glass, k[1], grip)
		if p then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			p.Color, p.Material = Color3.fromRGB((k[2] // 65536) % 256, (k[2] // 256) % 256, k[2] % 256), (Enum.Material :: any)[k[3]]
			if k[4] then
				p.Transparency = 0.55
			end
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = hand, p
			weld.Parent = p
		end
	end
	glass.Parent = character
	task.delay(DRINK_LASTS, function()
		if glass.Parent then
			glass:Destroy()
		end
	end)
end

-- The counter of the room, whether the counter or the person was clicked.
local function counterIn(room: any): any
	for _, item in pairs(room.state.items) do
		if Venues.SERVE[item.type] then
			return item
		end
	end
	return nil
end

local function atCounter(room: any, avatar: any): boolean
	local counter = counterIn(room)
	if not counter then
		return false
	end
	for _, t in ipairs(Furniture.tiles(Furniture.defs[counter.type], counter.x, counter.y, counter.rot)) do
		if math.max(math.abs(t[1] - avatar.x), math.abs(t[2] - avatar.y)) <= 1 then
			return true
		end
	end
	return false
end

function Floors.install(actions: any, uses: any, remoteEvent: RemoteEvent, noticeFn: any, given: any)
	remote, notice, hooks = remoteEvent, noticeFn, given
	Passport.install(remoteEvent, given)

	function actions.vote(player: Player, data: any)
		local room = hooks.roomOf(player)
		local party = room and parties[room.id]
		local n = type(data) == "table" and data.n
		if party and type(n) == "number" and party.choices[n] then
			party.votes[player.UserId] = n
			tell(party)
		end
	end

	-- Our guest started or stopped dancing.
	function actions.dance(player: Player, data: any)
		local room = hooks.roomOf(player)
		local party = room and parties[room.id]
		if party and party.venue.votes and type(data) == "table" then
			local on = data.on == true and not hooks.walking(player)
			if (party.dancers[player.UserId] == true) ~= on then
				party.dancers[player.UserId] = if on then true else nil
				tell(party)
			end
		end
	end

	function uses.serve(player: Player, room: any, avatar: any, _item: any)
		if atCounter(room, avatar) and not hooks.walking(player) then
			remote:FireClient(player, "drinks", counterIn(room).type)
			return
		end
		local counter = counterIn(room)
		if not counter then
			return
		end
		local x, y = hooks.tileNextTo(room, avatar, counter)
		if not x or not y then
			notice(player, "notice.noWay")
			return
		end
		hooks.walkThen(room, avatar, x, y, function()
			hooks.face(room, avatar, counter)
			remote:FireClient(player, "drinks", counter.type)
		end)
	end

	function actions.drink(player: Player, data: any)
		local room = hooks.roomOf(player)
		local avatar = room and room.state.avatars[player.UserId]
		local drink = type(data) == "table" and Venues.drink(data.id)
		if not avatar or not drink or not atCounter(room, avatar) then
			return
		end
		local serve = Venues.SERVE[counterIn(room).type]
		if not table.find(serve.menu, drink.id) or os.clock() - (lastDrink[player.UserId] or 0) < DRINK_WAIT then
			return
		end
		lastDrink[player.UserId] = os.clock()
		local party = parties[room.id]
		if party and party.staff[serve.staff] then
			party.staff[serve.staff]("point")
		end
		task.wait(0.7)
		Floors.giveDrink(player, drink.id)
		if room.id == "venue:juice" or room.id == "venue:cinema" then
			Passport.stamp(player, if room.id == "venue:juice" then "juice" else "cinema")
		end
	end

	function actions.sip(player: Player)
		local character = player.Character
		local glass = character and character:FindFirstChild("HabloxDrink")
		if not character or not glass or now() - (character:GetAttribute("Sip") or 0) < 1.4 then
			return
		end
		character:SetAttribute("Sip", now()) -- every screen lifts the arm
		local left = (glass:GetAttribute("Sips") or 1) - 1
		glass:SetAttribute("Sips", left)
		if left <= 0 then
			task.delay(1.5, function()
				glass:Destroy()
			end)
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		lastDrink[player.UserId] = nil
		Passport.left(player)
		for _, party in pairs(parties) do
			party.dancers[player.UserId] = nil
			party.votes[player.UserId] = nil
		end
	end)

	task.spawn(function()
		local beat = 0
		while true do
			task.wait(1)
			beat += 1
			-- Anybody on a garden swing gets that page stamped.
			local garden = hooks.rooms["venue:garden"]
			for userId, avatar in pairs(if garden then garden.state.avatars else {}) do
				local player = avatar.sit and Players:GetPlayerByUserId(userId)
				local seat = player and RoomRules.seatAt(garden.state, avatar.x, avatar.y)
				if player and seat and seat.type == "gswing" then
					Passport.stamp(player, "garden")
				end
			end
			for id, party in pairs(parties) do
				if not party.venue.votes then
					continue
				end
				if now() >= party.ends then
					nextSong(party)
				end
				local room = hooks.rooms[id]
				if party.partyUntil > 0 and now() > party.partyUntil then
					party.partyUntil = 0
					party.vibe.fx = table.clone(party.venue.vibe.fx)
					if room then
						hooks.broadcast(room, "vibe", party.vibe)
					end
				end
				local dancing = 0
				for userId in pairs(party.dancers) do
					local player = Players:GetPlayerByUserId(userId)
					if player and not hooks.walking(player) then
						dancing += 1
						Passport.danced(player)
					else
						party.dancers[userId] = nil
					end
				end
				local before = party.hype
				if dancing > 0 and party.partyUntil == 0 then
					party.hype += (0.6 + 0.4 * dancing) / FILL_ALONE
				else
					party.hype = math.max(0, party.hype - 0.01)
				end
				if party.hype >= 1 and room then
					celebrate(party, room)
				end
				if room and (party.hype ~= before and beat % 2 == 0 or party.hype < before - 0.5) then
					tell(party)
				end
			end
		end
	end)
end

return Floors
