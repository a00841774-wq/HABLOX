--!strict
-- The weather over the city. It is worked out from the clock every server
-- shares, so everybody sees the same sky without anyone sending a message.

local Workspace = game:GetService("Workspace")
local Config = require(script.Parent.Config)

local Weather = {}

local SPELL = 240 -- seconds each kind of weather lasts
local BLEND = 40 -- of those, the time it takes to turn into it

export type State = { cloud: number, rain: number, snow: number, fog: number, storm: number, wind: number }

-- How grey the sky is, how hard it falls, how far you can see (0 to 1 each).
Weather.KINDS = {
	clear = { cloud = 0, rain = 0, snow = 0, fog = 0, storm = 0, wind = 0.2 },
	cloudy = { cloud = 0.6, rain = 0, snow = 0, fog = 0.1, storm = 0, wind = 0.4 },
	rain = { cloud = 0.8, rain = 0.6, snow = 0, fog = 0.25, storm = 0, wind = 0.45 },
	storm = { cloud = 1, rain = 1, snow = 0, fog = 0.35, storm = 1, wind = 1 },
	snow = { cloud = 0.7, rain = 0, snow = 1, fog = 0.35, storm = 0, wind = 0.3 },
	fog = { cloud = 0.7, rain = 0, snow = 0, fog = 1, storm = 0, wind = 0.05 },
} :: { [string]: State }

local ALWAYS = { "clear", "cloudy", "rain", "clear", "fog", "rain", "clear", "storm", "cloudy", "clear", "rain", "cloudy" }
local WINTER = { "clear", "snow", "cloudy", "rain", "clear", "snow", "fog", "clear", "storm", "cloudy", "snow", "rain" }

function Weather.winter(): boolean
	if Config.SNOW ~= "auto" then
		return Config.SNOW == "on"
	end
	local month = tonumber(os.date("!%m")) or 6
	return month == 12 or month <= 2
end

local function pick(i: number, list: { string }): number
	return Random.new(i * 7919 + 17):NextInteger(1, #list)
end

-- The kind of weather number `i` since the clocks began.
local function kindAt(i: number): string
	local list = if Weather.winter() then WINTER else ALWAYS
	local n = pick(i, list)
	if list[n] == list[pick(i - 1, list)] then
		n = n % #list + 1 -- it should change
	end
	if list[n] == "storm" and list[pick(i - 1, list)] == "clear" then
		return "cloudy" -- a storm never comes out of a blue sky
	end
	return list[n]
end

-- A kind that is being held for a look around (an attribute, or Config).
local function held(): string?
	local name = Workspace:GetAttribute("Weather") or Config.WEATHER
	return if type(name) == "string" and Weather.KINDS[name] then name else nil
end

function Weather.kind(t: number?): string
	return held() or kindAt(math.floor((t or Workspace:GetServerTimeNow()) / SPELL))
end

function Weather.now(t: number?): State
	local hold = held()
	if hold then
		return table.clone(Weather.KINDS[hold])
	end
	local clock = t or Workspace:GetServerTimeNow()
	local i = math.floor(clock / SPELL)
	local k = math.clamp((clock - i * SPELL) / BLEND, 0, 1)
	k = k * k * (3 - 2 * k)
	local from, to = Weather.KINDS[kindAt(i - 1)] :: any, Weather.KINDS[kindAt(i)] :: any
	local out: any = {}
	for key, value in pairs(to) do
		out[key] = from[key] + (value - from[key]) * k
	end
	return out
end

return Weather
