--!strict
-- Keeps everybody's season points and hands out the rewards (shared/Season).

local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Season)
local PlayerStore = require(script.Parent.PlayerStore)

local Season = {}

local ctx: any = nil

local function whole(v: any): number
	return if type(v) == "number" and v == v and v >= 0 and v < 1e9 then math.floor(v) else 0
end

-- The player's page of this run of the season (a fresh one when it is new).
local function pageOf(data: any, season: Rules.Entry): any
	local key = Rules.key(season)
	local page = data.season
	if type(page) ~= "table" or page.key ~= key then
		page = { key = key, points = 0, got = 0 }
		data.season = page
	end
	page.points, page.got = whole(page.points), math.min(whole(page.got), #season.rewards)
	page.gold = math.min(whole(page.gold), #season.gold)
	return page
end

local function give(player: Player, data: any, reward: Rules.Reward)
	if reward.monies then
		ctx.giveCoins(player, reward.monies)
	elseif reward.crate then
		ctx.freeCrate(player, reward.crate)
	elseif reward.piece then
		table.insert(data.stored, reward.piece)
		ctx.sendBag(player)
	elseif reward.habloxs then
		data.credits += reward.habloxs
		ctx.sendWallet(player)
	elseif reward.look then
		local Robux = require(script.Parent.Robux)
		Robux.giveLook(data, reward.look)
		Robux.send(player)
	end
end

function Season.send(player: Player)
	local season, profile = Rules.now(os.time()), PlayerStore.get(player.UserId)
	if not profile or not ctx then
		return
	elseif not season then
		ctx.remote:FireClient(player, "season", nil)
		return
	end
	local page = pageOf(profile.data, season)
	ctx.remote:FireClient(player, "season", { id = season.id, points = page.points, got = page.got, gold = page.gold, premium = require(script.Parent.Robux).golden(profile.data), left = Rules.ends(season) - os.time() })
end

-- How far the next reward is, for the "Next up" card: its number, the points
-- into it and the points it takes. Nil when there is none left.
function Season.next(data: any): (number?, number, number)
	local season = Rules.now(os.time())
	if not season then
		return nil, 0, 0
	end
	local page = pageOf(data, season)
	if page.got >= #season.rewards then
		return nil, 0, 0
	elseif Rules.reached(season, page.points) > page.got then
		return page.got + 1, Rules.STEP, Rules.STEP
	end
	return page.got + 1, page.points % Rules.STEP, Rules.STEP
end

-- Hotel Level points were earned: they count here too.
function Season.add(player: Player, amount: number)
	local season, profile = Rules.now(os.time()), PlayerStore.get(player.UserId)
	if not season or not profile then
		return
	end
	local page = pageOf(profile.data, season)
	local before = Rules.reached(season, page.points)
	page.points = math.min(page.points + amount, Rules.STEP * #season.rewards)
	profile.dirty = true
	Season.send(player)
	if Rules.reached(season, page.points) > before then
		ctx.notice(player, "season.ready")
	end
end

-- Somebody came in. A page from a season that is over pays what was reached
-- and not collected, then goes to the list of finished ones.
function Season.joined(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return
	end
	local data = profile.data :: any
	local page, now = data.season, Rules.now(os.time())
	if type(page) == "table" and not (now and Rules.key(now) == page.key) then
		local old = Rules.byKey(page.key)
		data.season = nil
		data.seasons = if type(data.seasons) == "table" then data.seasons else {}
		profile.dirty = true
		if old then
			local reached = Rules.reached(old, whole(page.points))
			data.seasons[page.key] = reached
			local from = whole(page.got) + 1
			for i = from, reached do
				give(player, data, old.rewards[i])
			end
			if type(data.premium) == "table" and data.premium[page.key] then
				for i = whole(page.gold) + 1, math.min(reached, #old.gold) do
					give(player, data, old.gold[i])
				end
			end
			if reached >= from then
				ctx.notice(player, "season.late", { n = reached - from + 1 })
			end
		end
	end
	Season.send(player)
end

function Season.install(actions: { [string]: (Player, any) -> () }, theCtx: any)
	ctx = theCtx

	actions.seasonTake = function(player: Player, data: any)
		local season, profile = Rules.now(os.time()), PlayerStore.get(player.UserId)
		if not season or not profile then
			return
		end
		local page = pageOf(profile.data, season)
		if type(data) == "table" and data.gold == true then
			-- The golden track, at the same points.
			if page.gold >= Rules.reached(season, page.points) or not require(script.Parent.Robux).golden(profile.data) then
				return
			end
			page.gold += 1
			profile.dirty = true
			give(player, profile.data, season.gold[page.gold])
			ctx.remote:FireClient(player, "seasonGot", season.gold[page.gold])
			Season.send(player)
			return
		end
		if page.got >= Rules.reached(season, page.points) then
			return
		end
		page.got += 1 -- (first, so a reward can never come twice)
		profile.dirty = true
		local reward = season.rewards[page.got]
		give(player, profile.data, reward)
		ctx.remote:FireClient(player, "seasonGot", reward)
		Season.send(player)
		ctx.sendGoals(player)
	end
end

return Season
