-- The gallery's pictures: the week's best lounges, each as a little model of
-- the real room (client/Mini draws it). Owners who are out keep the picture
-- that was saved when somebody liked their lounge. The cinema shows the
-- winner too, with the hotel's news.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Suites = require(Shared.Suites)

local PlayerStore = require(script.Parent.PlayerStore)
local Passport = require(script.Parent.Passport)
local Daily = require(script.Parent.Daily)
local Staff = require(script.Parent.Staff)

local Gallery = {}

local STORE = "HabloxPictures"
local FRAMES = 6
local MOST_ITEMS = 160 -- in one picture
local SAVE_AFTER = 30 -- seconds after a like
local KEEP = 600 -- seconds a picture read from the store is good for

local remote: RemoteEvent
type Picture = { layout: any, items: { any } }
local stored: { [number]: { at: number, picture: Picture? } } = {}
local saving: { [number]: boolean } = {}
local pending: { [number]: boolean } = {} -- liked, and not saved since

-- The first room of somebody who is here, as it stands now.
local function pictureOf(userId: number): Picture?
	local profile = PlayerStore.get(userId)
	if not profile then
		return nil
	end
	if PlayerStore.beforeSave then
		PlayerStore.beforeSave(profile) -- what they moved a moment ago counts too
	end
	local data = Suites.room(profile.data.suite, 1)
	if not data then
		return nil
	end
	local items = {}
	for _, s in ipairs(data.items) do
		if #items < MOST_ITEMS then
			table.insert(items, { type = s.type, x = s.x, y = s.y, rot = s.rot, z = s.z, state = s.state, tint = s.tint })
		end
	end
	return { layout = Suites.layout(profile.data.suite, data), items = items }
end

local function save(userId: number)
	local picture = pending[userId] and pictureOf(userId)
	if not picture then
		return
	end
	pending[userId] = nil
	stored[userId] = { at = os.clock(), picture = picture }
	task.spawn(function()
		local ok, err = pcall(function()
			DataStoreService:GetDataStore(STORE):SetAsync(tostring(userId), picture, { userId })
		end)
		if not ok then
			warn("[HABLOX] Picture: " .. tostring(err))
		end
	end)
end

-- Somebody liked this lounge: it may end up on the wall.
function Gallery.liked(userId: number)
	pending[userId] = true
	if saving[userId] then
		return
	end
	saving[userId] = true
	task.delay(SAVE_AFTER, function()
		saving[userId] = nil
		save(userId)
	end)
end

-- They are leaving (their save is still open).
function Gallery.left(userId: number)
	save(userId)
end

local function find(userId: number): Picture?
	if Players:GetPlayerByUserId(userId) then
		return pictureOf(userId)
	end
	local known = stored[userId]
	if known and os.clock() - known.at < KEEP then
		return known.picture
	end
	local picture: any = nil
	local ok = pcall(function()
		picture = DataStoreService:GetDataStore(STORE):GetAsync(tostring(userId))
	end)
	if ok then
		if type(picture) ~= "table" or type(picture.layout) ~= "table" or type(picture.items) ~= "table" then
			picture = nil
		else
			-- Pieces that are no longer in the game.
			for i = #picture.items, 1, -1 do
				if not Furniture.defs[picture.items[i].type] then
					table.remove(picture.items, i)
				end
			end
		end
		stored[userId] = { at = os.clock(), picture = picture }
	end
	return picture
end

-- Up to `most` pictures: the week's board first, then lounges of people who
-- are here and let everyone in. (Your own hangs there too, for you alone.)
local function hang(most: number, viewer: Player): ({ any }, any)
	local frames, seen = {}, {}
	local week = Daily.week()
	for i, entry in ipairs(if week then week.list else {}) do
		if #frames < most then
			seen[entry.userId] = true
			local picture = find(entry.userId)
			table.insert(frames, {
				userId = entry.userId,
				name = entry.name,
				likes = entry.likes,
				rank = i,
				here = Players:GetPlayerByUserId(entry.userId) ~= nil,
				layout = picture and picture.layout,
				items = picture and picture.items,
			})
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = PlayerStore.get(player.UserId)
		if #frames < most and not seen[player.UserId] and profile and (player == viewer or profile.data.access.mode == "everyone") then
			local picture = pictureOf(player.UserId)
			if picture and #picture.items > 0 then
				table.insert(frames, { userId = player.UserId, name = player.Name, here = true, layout = picture.layout, items = picture.items })
			end
		end
	end
	return frames, week
end

-- Somebody stepped off the elevator.
function Gallery.entered(player: Player, roomId: string)
	if roomId ~= "venue:gallery" and roomId ~= "venue:cinema" then
		return
	end
	task.spawn(function()
		local big = roomId == "venue:cinema"
		local frames, week = hang(if big then 1 else FRAMES, player)
		if player.Parent ~= Players then
			return
		end
		remote:FireClient(player, if big then "cinema" else "gallery", {
			frames = frames,
			left = week and week.left,
			prize = week and week.prize,
			champion = week and week.champion and { name = week.champion.name, likes = week.champion.likes },
			news = Staff.news(),
		})
	end)
end

function Gallery.install(uses: any, remoteEvent: RemoteEvent)
	remote = remoteEvent

	function uses.picture(player: Player, _room: any, _avatar: any, item: any)
		remote:FireClient(player, "picture", item.id)
		Passport.stamp(player, "gallery")
	end

	function uses.watch(player: Player)
		remote:FireClient(player, "watch")
	end

	function uses.stargaze(player: Player, room: any)
		remote:FireClient(player, "stargaze")
		if room.id == "venue:roof" then
			Passport.stamp(player, "roof")
		end
	end
end

return Gallery
