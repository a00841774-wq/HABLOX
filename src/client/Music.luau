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

-- Are we in the lobby?
function Music.setHere(on: boolean)
	if here ~= on then
		here = on
		update()
	end
end

function Music.setMuted(on: boolean)
	if muted ~= on then
		muted = on
		update()
	end
end

return Music
