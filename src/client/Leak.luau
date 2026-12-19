-- What leaks out of a party into the hallway. The hallway itself stays calm,
-- but a suite with music on glows under its door and thumps through the
-- wall, muffled; the closer you walk, the louder. When someone opens that
-- door, the full sound and light burst out for a moment.
-- The server only marks the door (World3D.setDoorLeak); all of this is drawn
-- and played on this screen.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Looks = require(Shared.Looks)
local World3D = require(Shared.World3D)
local Music = require(script.Parent.Music)

local Leak = {}

local HEAR = 44 -- studs: further than this from a door you hear nothing
local BURST_TIME = 1.8 -- seconds a door's burst lasts
local PARTY = {
	Color3.fromRGB(255, 70, 160),
	Color3.fromRGB(60, 220, 255),
	Color3.fromRGB(255, 210, 60),
	Color3.fromRGB(150, 100, 255),
}

type Door = {
	spot: number,
	folder: Instance,
	at: Vector3, -- on the floor, just in front of the door
	out: Vector3, -- pointing away from the door, into the hallway
	song: string,
	since: number?,
	color: Color3,
	party: boolean,
	strip: Part,
	pool: Part,
	light: PointLight,
	spill: SpotLight,
	sparks: ParticleEmitter,
	burst: number, -- os.clock() until which the door is "open"
	open: number, -- 0 = shut, 1 = wide open (glides)
}

local roomId: string? = nil
local doors: { [number]: Door } = {}
local pending: { [number]: number } = {}

local folder = Instance.new("Folder")
folder.Name = "HabloxLeak"
folder.Parent = Workspace

-- Its own volume knob, with a filter that leaves only the thump of the bass.
local group = Instance.new("SoundGroup")
group.Name = "HabloxLeak"
group.Volume = 0
group.Parent = SoundService
local muffle = Instance.new("EqualizerSoundEffect")
muffle.HighGain = -60
muffle.MidGain = -24
muffle.LowGain = 3
muffle.Parent = group
local sound = Instance.new("Sound")
sound.Name = "LeakSong"
sound.Looped = true
sound.SoundGroup = group
sound.Parent = group
local playing: Door? = nil
local playingSong = ""
local loadToken = 0

local function remove(door: Door)
	door.strip:Destroy()
	doors[door.spot] = nil
	if playing == door then
		playing = nil
	end
end

local function build(spot: number, doorFolder: Instance, sign: BasePart): Door
	local alongZ = doorFolder:GetAttribute("DoorY") == 0 and (doorFolder:GetAttribute("DoorX") or 0) > 0
	local out = if alongZ then Vector3.zAxis else Vector3.xAxis
	local at = sign.Position - Vector3.new(0, 9, 0) + out * 0.2
	-- The line of light under the door.
	local strip = Instance.new("Part")
	strip.Name = "DoorGlow"
	strip.Anchored = true
	strip.CanCollide, strip.CanQuery, strip.CanTouch, strip.CastShadow = false, false, false, false
	strip.Material = Enum.Material.Neon
	strip.Size = if alongZ then Vector3.new(World3D.TILE - 1.4, 0.12, 0.22) else Vector3.new(0.22, 0.12, World3D.TILE - 1.4)
	strip.Position = at + Vector3.new(0, 0.1, 0)
	strip.Parent = folder
	-- A soft pool of colour on the carpet (lamps fade out when the camera is
	-- far away, this doesn't).
	local pool = Instance.new("Part")
	pool.Name = "Pool"
	pool.Anchored = true
	pool.CanCollide, pool.CanQuery, pool.CanTouch, pool.CastShadow = false, false, false, false
	pool.Material = Enum.Material.Neon
	pool.Transparency = 0.7
	pool.Size = Vector3.new(World3D.TILE - 1.4, 0.06, 1.6)
	pool.CFrame = CFrame.lookAt(at + Vector3.new(0, 0.2, 0) + out * 1.7, at + Vector3.new(0, 0.2, 0) + out * 9)
	pool.Parent = strip
	local light = Instance.new("PointLight")
	light.Range = 8
	light.Brightness = 0
	light.Shadows = false
	light.Parent = strip
	-- The beam that falls into the hallway when the door opens.
	local lamp = Instance.new("Attachment")
	lamp.Parent = strip
	lamp.WorldCFrame = CFrame.lookAt(at + Vector3.new(0, 5, 0), at + out * 9)
	local spill = Instance.new("SpotLight")
	spill.Face = Enum.NormalId.Front
	spill.Angle = 70
	spill.Range = 30
	spill.Brightness = 0
	spill.Shadows = false
	spill.Parent = lamp
	local sparks = Instance.new("ParticleEmitter")
	sparks.Enabled = false
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Lifetime = NumberRange.new(0.8, 1.6)
	sparks.Speed = NumberRange.new(8, 16)
	sparks.SpreadAngle = Vector2.new(40, 40)
	sparks.Acceleration = Vector3.new(0, -14, 0)
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparks.LightEmission = 1
	sparks.Parent = lamp
	return {
		spot = spot,
		folder = doorFolder,
		at = at,
		out = out,
		song = "",
		color = Color3.new(1, 1, 1),
		party = false,
		strip = strip,
		pool = pool,
		light = light,
		spill = spill,
		sparks = sparks,
		burst = 0,
		open = 0,
	}
end

-- Reads the doors of the hallway we're in.
local function scan()
	local world = Workspace:FindFirstChild("Hablox")
	local rooms = world and world:FindFirstChild("Rooms")
	local room = rooms and roomId and string.match(roomId, "^hall:") and rooms:FindFirstChild(roomId)
	local seen: { [number]: boolean } = {}
	if room then
		for _, d in ipairs(room:GetDescendants()) do
			local mood = d.Name == "Door" and d:GetAttribute("LeakMood")
			local sign = mood and d:FindFirstChild("DoorSign")
			local spot = sign and sign:GetAttribute("To")
			if sign and sign:IsA("BasePart") and type(spot) == "number" then
				local door = doors[spot]
				if door and door.folder ~= d then
					remove(door) -- the hallway was rebuilt
					door = nil
				end
				door = door or build(spot, d, sign)
				doors[spot] = door
				if pending[spot] then
					door.burst = math.max(door.burst, pending[spot])
					pending[spot] = nil
				end
				door.song = d:GetAttribute("LeakSong") or ""
				door.since = d:GetAttribute("LeakSince")
				door.party = d:GetAttribute("LeakParty") == true
				door.color = Looks.mood(mood).swatch
				seen[spot] = true
			end
		end
	end
	for spot, door in pairs(doors) do
		if not seen[spot] then
			remove(door)
		end
	end
end

-- Which room we are in now (only hallways have leaking doors).
function Leak.setRoom(id: string?)
	if id ~= roomId then
		roomId = id
		for _, door in pairs(doors) do
			remove(door)
		end
	end
	scan()
end

-- Someone walked in or out of the suite at this door.
function Leak.burst(spot: any)
	pending[spot] = os.clock() + BURST_TIME -- the hallway may still be loading
	scan()
	local door = doors[spot]
	if door then
		if door.party then
			-- No flash of light: only the music opens up for a moment.
		end
	end
end

-- Plays the song of the door we're closest to, from where it is by now.
local function tune(door: Door?)
	local wanted = if door then door.song else ""
	if door == playing and wanted == playingSong then
		return
	end
	playing, playingSong = door, wanted
	loadToken += 1
	local token = loadToken
	sound:Stop()
	local song, began = nil :: Looks.Song?, nil :: number?
	if door then
		song, began = Looks.track(door.song, door.since, Workspace:GetServerTimeNow())
	end
	if not door or not song then
		sound.SoundId = ""
		return
	end
	sound.SoundId = song.asset
	sound.Volume = song.volume
	task.spawn(function()
		local deadline = os.clock() + 8
		while not sound.IsLoaded and os.clock() < deadline and loadToken == token do
			task.wait(0.1)
		end
		if loadToken == token and sound.IsLoaded and sound.TimeLength > 0 then
			if began then
				sound.TimePosition = math.max(0, Workspace:GetServerTimeNow() - began) % sound.TimeLength
			end
			sound:Play()
		end
	end)
end

local scanIn = 0
RunService.RenderStepped:Connect(function(dt)
	scanIn -= dt
	if scanIn <= 0 then
		scanIn = 0.4
		scan()
	end
	local now = os.clock()
	local k = 1 - math.exp(-dt * 7)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local me = if root and root:IsA("BasePart") then root.Position else nil

	local nearest: Door? = nil
	local nearestGap = HEAR
	for _, door in pairs(doors) do
		door.open += ((if now < door.burst then 1 else 0) - door.open) * k
		-- A party flickers through its colours; a calm room just glows.
		local color = door.color
		local pulse = 0.75 + 0.25 * math.sin(now * 2 + door.spot)
		if door.party then
			local step = now * 2.2 + door.spot
			local i = math.floor(step) % #PARTY
			color = PARTY[i + 1]:Lerp(PARTY[(i + 1) % #PARTY + 1], step % 1)
			pulse = 0.6 + 0.4 * math.abs(math.sin(now * 6.5 + door.spot))
		end
		door.strip.Color = color
		door.pool.Color = color
		door.pool.Transparency = 0.8 - 0.15 * pulse
		local reach = 1.6
		door.pool.Size = Vector3.new(World3D.TILE - 1.4, 0.06, reach)
		door.pool.CFrame = CFrame.lookAt(door.at + Vector3.new(0, 0.2, 0) + door.out * (0.1 + reach / 2), door.at + Vector3.new(0, 0.2, 0) + door.out * 20)
		door.light.Color = color
		door.light.Brightness = (if door.party then 1.1 else 0.55) * pulse
		door.light.Range = 8
		door.spill.Color = color
		door.spill.Brightness = 0
		if me and door.song ~= "" then
			local gap = (Vector3.new(me.X, door.at.Y, me.Z) - door.at).Magnitude
			if gap < nearestGap then
				nearest, nearestGap = door, gap
			end
		end
	end

	tune(nearest)
	local volume = 0
	if nearest and not Music.isMuted() then
		local near = 1 - nearestGap / HEAR
		-- Through the wall: quiet, bass only. Door open: the real thing.
		volume = near * near * (1.1 + nearest.open * 0.6)
		muffle.HighGain += (-60 * (1 - nearest.open) - muffle.HighGain) * k
		muffle.MidGain += (-24 * (1 - nearest.open) - muffle.MidGain) * k
	end
	group.Volume += (volume - group.Volume) * k
end)

return Leak
