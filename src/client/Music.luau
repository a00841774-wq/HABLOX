--!strict
-- Quiet background music in the lobby: the songs play in a shuffled loop,
-- fade out when you leave and pick up again when you come back.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Music = {}

-- From the Roblox Creator Store. volume evens out how loud each one is.
local SONGS = {
	{ name = "Chill Jazz", id = "rbxassetid://1845341094", volume = 0.3 },
	{ name = "Bossa Breeze", id = "rbxassetid://112264709514001", volume = 0.25 },
	{ name = "Relaxing Elevator Jazz", id = "rbxassetid://115115619185822", volume = 0.25 },
	{ name = "City Lights Swing", id = "rbxassetid://105647451905847", volume = 0.25 },
}
local FADE = 1.5 -- seconds
local LOAD_LIMIT = 20 -- a song that isn't ready by then is skipped for good

-- The fader: everything plays through this group.
local group = Instance.new("SoundGroup")
group.Name = "HabloxMusic"
group.Volume = 0
group.Parent = SoundService

local sound: Sound -- the song playing now; every song gets a fresh one
local here = false
local muted = false
local hushed = false -- while an arcade game plays its own song
local started = false
local queue: { any } = {}
local last: any = nil
local fadeToken = 0

local function nextSong(): any
	if #queue == 0 then
		queue = table.clone(SONGS)
		for i = #queue, 2, -1 do
			local j = math.random(i)
			queue[i], queue[j] = queue[j], queue[i]
		end
		-- Never the same song twice in a row.
		if #queue > 1 and queue[#queue] == last then
			queue[1], queue[#queue] = queue[#queue], queue[1]
		end
	end
	last = table.remove(queue)
	return last
end

local function playNext(): ()
	while #SONGS > 0 do
		local song = nextSong()
		if sound then
			sound:Destroy()
		end
		sound = Instance.new("Sound")
		sound.Name = "LobbySong"
		sound.SoundId = song.id
		sound.Volume = song.volume
		sound.SoundGroup = group
		sound:SetAttribute("Song", song.name)
		sound.Ended:Once(playNext)
		sound.Parent = group
		local deadline = os.clock() + LOAD_LIMIT
		while not sound.IsLoaded and os.clock() < deadline do
			task.wait(0.2)
		end
		if sound.IsLoaded and sound.TimeLength > 0 then
			if here and not muted then
				sound:Play()
			end
			return
		end
		warn("Lobby music: could not load " .. song.name .. ", skipping it")
		for _, songs in ipairs({ SONGS, queue }) do
			local at = table.find(songs, song)
			if at then
				table.remove(songs, at)
			end
		end
	end
end

local function update()
	local on = here and not muted
	fadeToken += 1
	local mine = fadeToken
	if on then
		if not started then
			started = true
			task.spawn(playNext)
		elseif sound and sound.IsLoaded and not sound.IsPlaying then
			if sound.TimePosition > 0 then
				sound:Resume()
			else
				sound:Play()
			end
		end
	end
	TweenService:Create(group, TweenInfo.new(FADE), { Volume = if on then 1 else 0 }):Play()
	if not on then
		task.delay(FADE, function()
			if fadeToken == mine and sound then
				sound:Pause()
			end
		end)
	end
end

----------------------------------------------------------------------------
-- A suite's own song, chosen by its owner. Everyone in the room hears the
-- same part of it, and it starts almost at once: stepping through the door
-- is stepping into the party.
----------------------------------------------------------------------------

local roomGroup = Instance.new("SoundGroup")
roomGroup.Name = "HabloxRoomMusic"
roomGroup.Volume = 0
roomGroup.Parent = SoundService

local roomSound: Sound? = nil
local roomAsset: string? = nil
-- The song of the room we just left. It keeps running, silent, so that
-- walking back in is walking back into the same moment of it: no reload,
-- no restart.
local parked: Sound? = nil

local function fadeRoom(seconds: number)
	TweenService:Create(roomGroup, TweenInfo.new(seconds), { Volume = if roomAsset and not muted and not hushed then 1 else 0 }):Play()
end

-- Where the song should be right now, for everyone.
local function seek(sound: Sound, since: number?)
	if since and sound.TimeLength > 0 then
		local at = math.max(0, workspace:GetServerTimeNow() - since) % sound.TimeLength
		if math.abs(sound.TimePosition - at) > 0.35 then
			sound.TimePosition = at
		end
	end
end

-- song = { asset, volume } or nil for silence; since = when it started, in
-- server time.
function Music.setRoom(song: any?, since: number?)
	local asset = song and song.asset
	if asset == roomAsset then
		return
	end
	roomAsset = asset
	local old = roomSound
	roomSound = nil
	if not song then
		-- Left the room (or the music was turned off): keep it going, unheard.
		if old then
			if parked and parked ~= old then
				parked:Destroy()
			end
			parked = old
		end
		fadeRoom(0.5)
		return
	end
	local waiting = parked
	parked = nil
	if waiting and waiting.SoundId == asset and waiting.IsLoaded and old == nil then
		-- Back in the same room: the song never stopped.
		roomSound = waiting
		waiting.Volume = song.volume
		seek(waiting, since)
		if not waiting.IsPlaying then
			waiting:Play()
		end
		fadeRoom(0.35)
		return
	end
	if waiting then
		waiting:Destroy()
	end
	if old then
		-- The old song fades away under the new one.
		local fade = TweenService:Create(old, TweenInfo.new(0.5), { Volume = 0 })
		fade:Play()
		task.delay(0.6, function()
			old:Destroy()
		end)
	end
	local sound = Instance.new("Sound")
	sound.Name = "RoomSong"
	sound.SoundId = asset
	sound.Volume = song.volume
	sound.Looped = true
	sound.SoundGroup = roomGroup
	sound.Parent = roomGroup
	roomSound = sound
	fadeRoom(0.35)
	task.spawn(function()
		local deadline = os.clock() + LOAD_LIMIT
		while not sound.IsLoaded and os.clock() < deadline and (roomSound == sound or parked == sound) do
			task.wait(0.1)
		end
		if roomSound ~= sound and parked ~= sound then
			return
		end
		if sound.IsLoaded and sound.TimeLength > 0 then
			seek(sound, since)
			sound:Play()
		else
			warn("Room music: could not load " .. tostring(asset))
		end
	end)
end

-- How loud the room's song is right now, 0 to 1 (for lights that pulse).
function Music.loudness(): number
	local sound = roomSound
	if sound and sound.IsPlaying then
		return math.clamp(sound.PlaybackLoudness / 350, 0, 1)
	end
	return 0
end

-- How far into the song we are, in seconds (nil while nothing plays).
function Music.position(): number?
	local sound = roomSound
	return if sound and sound.IsPlaying then sound.TimePosition else nil
end

-- From behind the elevator's doors only the bass gets through: 1 = shut,
-- 0 = wide open.
local wall: EqualizerSoundEffect? = nil
function Music.muffle(amount: number, seconds: number)
	local filter = wall
	if not filter then
		filter = Instance.new("EqualizerSoundEffect")
		filter.HighGain, filter.MidGain, filter.LowGain = 0, 0, 0
		filter.Parent = roomGroup
		wall = filter
	end
	TweenService:Create(filter :: EqualizerSoundEffect, TweenInfo.new(seconds), { HighGain = -60 * amount, MidGain = -24 * amount, LowGain = 3 * amount }):Play()
end

-- Are we in the lobby?
function Music.setHere(on: boolean)
	if here ~= on then
		here = on
		update()
	end
end

function Music.hush(on: boolean)
	hushed = on
	fadeRoom(0.4)
end

function Music.isMuted(): boolean
	return muted
end

function Music.setMuted(on: boolean)
	if muted ~= on then
		muted = on
		update()
		fadeRoom(0.3)
	end
end

return Music
