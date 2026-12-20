-- Stamps the Hotel Passport (shared/Passport). The floors call `stamp` when
-- somebody did the thing on that floor; it counts once, ever.

local Pages = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Passport"))
local PlayerStore = require(script.Parent.PlayerStore)
local Daily = require(script.Parent.Daily)

local Passport = {}

local remote: RemoteEvent
local hooks: any = nil
-- The same things are daily tasks too (shared/Tasks), and those count every day.
local TASK = { juice = "drink", cinema = "snack", garden = "swing", gallery = "picture", roof = "stars" }
local danced: { [number]: number } = {} -- seconds on the dance floor

local function doneOf(data: any): { [string]: boolean }
	if type(data.pass) ~= "table" then
		data.pass = {}
	end
	return data.pass
end

-- Tells a player's screen how their passport stands.
function Passport.send(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if profile and remote then
		remote:FireClient(player, "passport", { done = doneOf(profile.data) })
	end
end

function Passport.stamp(player: Player, key: string)
	local profile = PlayerStore.get(player.UserId)
	if not profile or not hooks or not Pages.page(key) then
		return
	end
	if TASK[key] then
		Daily.count(player, TASK[key])
	end
	local data = profile.data :: any
	local done = doneOf(data)
	if done[key] then
		return
	end
	done[key] = true
	profile.dirty = true
	local prize: string? = nil
	if Pages.count(done) == #Pages.PAGES and not data.passPrize then
		data.passPrize = true
		prize = Pages.PRIZE
		table.insert(data.stored, Pages.PRIZE)
		hooks.sendBag(player)
	end
	hooks.giveCoins(player, Pages.MONIES)
	remote:FireClient(player, "passport", { done = done, got = key, monies = Pages.MONIES, prize = prize })
	hooks.giveXp(player, Pages.XP)
end

-- One more second of dancing.
function Passport.danced(player: Player)
	local n = (danced[player.UserId] or 0) + 1
	danced[player.UserId] = n
	Daily.count(player, "dance")
	if n == Pages.DANCE then
		Passport.stamp(player, "dance")
	end
end

function Passport.left(player: Player)
	danced[player.UserId] = nil
end

function Passport.install(remoteEvent: RemoteEvent, given: any)
	remote, hooks = remoteEvent, given
end

return Passport
