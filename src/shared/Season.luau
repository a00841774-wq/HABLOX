--!strict
-- The season: a few weeks with a theme and a track of free rewards. Every
-- Hotel Level point also counts here, so playing as usual is enough. It costs
-- nothing, and nothing is ever lost: what was reached
-- but not collected is handed over when the season is gone, and every season
-- comes back the year after.
--
-- The golden track beside it (a Robux product, shared/Robux "season") gives
-- extra rewards at the very same points. Nothing on it is random, and it can
-- be bought on the last day: all that was reached can be collected at once.

local Season = {}

Season.STEP = 120 -- points for each reward

export type Reward = { monies: number?, crate: string?, piece: string?, habloxs: number?, look: string? }
export type Entry = { id: string, name: string, starts: number, weeks: number, rewards: { Reward }, gold: { Reward } }

local function day(year: number, month: number, d: number): number
	return os.time({ year = year, month = month, day = d, hour = 12 })
end

-- Move `starts` to open a season on another day.
Season.LIST = {
	{
		id = "winter",
		name = "Winter season",
		starts = day(2026, 12, 19),
		weeks = 6,
		rewards = {
			{ monies = 200 }, { crate = "wood" }, { monies = 300 }, { piece = "winowl" }, { crate = "wood" },
			{ monies = 400 }, { crate = "silver" }, { piece = "winfish" }, { monies = 500 }, { crate = "wood" },
			{ crate = "silver" }, { piece = "winsleigh" }, { monies = 600 }, { crate = "wood" }, { crate = "silver" },
			{ piece = "winaurora" }, { monies = 800 }, { crate = "silver" }, { crate = "gold" }, { piece = "wintrophy" },
		},
		gold = {
			{ look = "c_frost" }, { monies = 500 }, { habloxs = 5 }, { piece = "winowl~gold" }, { monies = 600 },
			{ habloxs = 10 }, { monies = 700 }, { piece = "winfish~gold" }, { monies = 800 }, { habloxs = 10 },
			{ monies = 900 }, { piece = "winsleigh~gold" }, { habloxs = 15 }, { monies = 1000 }, { monies = 1200 },
			{ piece = "winaurora~gold" }, { habloxs = 20 }, { monies = 1500 }, { habloxs = 30 }, { piece = "wintrophy~gold" },
		},
	},
} :: { Entry }

function Season.ends(season: Entry): number
	return season.starts + season.weeks * 7 * 86400
end

-- The season at `now` (seconds since 1970), or nil between two of them.
function Season.now(now: number): Entry?
	for _, season in ipairs(Season.LIST) do
		if now >= season.starts and now < Season.ends(season) then
			return season
		end
	end
	return nil
end

-- What marks one run of a season in a save (it may come back another year).
function Season.key(season: Entry): string
	return season.id .. os.date("!%Y", season.starts)
end

function Season.byKey(key: any): Entry?
	for _, season in ipairs(Season.LIST) do
		if Season.key(season) == key then
			return season
		end
	end
	return nil
end

-- How many rewards that many points have reached.
function Season.reached(season: Entry, points: number): number
	return math.clamp(points // Season.STEP, 0, #season.rewards)
end

return Season
