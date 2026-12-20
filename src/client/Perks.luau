--!strict
-- What this player bought, as far as their own screen needs to know, and the
-- way to buy more. The server decides everything (server/Robux); this only
-- remembers its last word and opens Roblox's own window when it says so.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Robux)
local Text = require(Shared.Text)

local Perks = {}

export type State = {
	has: { [string]: boolean },
	trying: { [string]: boolean },
	boots: boolean,
	tickets: number,
	premium: boolean,
	welcome: boolean,
	own: { [string]: boolean },
	color: string?,
	title: string?,
	spotlight: boolean,
	founder: boolean,
	dry: number,
	points: number,
	limits: { [string]: number },
}
Perks.state = {
	has = {}, trying = {}, boots = true, tickets = 0, premium = false, welcome = false, own = {}, spotlight = false, founder = false,
	dry = 0, points = 0, limits = { layouts = 3, rooms = 6, furniture = 120 },
} :: State

Perks.send = (function() end) :: (action: string, data: any?) -> ()
Perks.offer = (function() end) :: (id: string) -> () -- opens the shop at this pass (client/Vip)

local watchers: { () -> () } = {}
-- Runs `fn` now, and each time something changes.
function Perks.watch(fn: () -> ())
	table.insert(watchers, fn)
	fn()
end

function Perks.set(data: any)
	local state = Perks.state
	for key, value in pairs(data) do
		(state :: any)[key] = value
	end
	state.color, state.title = data.color, data.title
	local own = {}
	for _, id in ipairs(data.own) do
		own[id] = true
	end
	state.own = own
	for _, fn in ipairs(watchers) do
		task.spawn(fn)
	end
end

function Perks.has(id: string): boolean
	return Perks.state.has[id] == true
end

----------------------------------------------------------------------------
-- Pictures: one sheet, drawn by tools/art/pass_art.py
----------------------------------------------------------------------------

local SHEET = "rbxassetid://108643570472576"
local ORDER = { "vip", "monies2", "boots", "fx", "emotes", "rooms", "dj", "habloxs1", "habloxs2", "habloxs3", "habloxs4", "style", "season", "welcome" }
function Perks.picture(id: string, px: number): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Name = "Picture"
	image.BackgroundTransparency = 1
	image.Image = SHEET
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	local at = (table.find(ORDER, id) or 1) - 1
	image.ImageRectSize = Vector2.new(256, 256)
	image.ImageRectOffset = Vector2.new(at % 4 * 256, at // 4 * 256)
	image.Size = UDim2.fromOffset(px, px)
	return image
end

----------------------------------------------------------------------------
-- Prices: always the ones Roblox would really charge this player
----------------------------------------------------------------------------

local prices: { [number]: number } = {}
local asking: { [number]: boolean } = {}

-- What it costs in Robux, or nil when it isn't on sale (yet).
function Perks.price(id: string): number?
	local pass, product = Rules.PASS[id], Rules.PRODUCT[id]
	local asset = if pass then pass.asset elseif product then product.asset else 0
	if asset == 0 then
		return nil
	end
	if not prices[asset] and not asking[asset] then
		asking[asset] = true
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(asset, if pass then Enum.InfoType.GamePass else Enum.InfoType.Product)
			end)
			asking[asset] = nil
			if ok and info.IsForSale ~= false and type(info.PriceInRobux) == "number" then
				prices[asset] = info.PriceInRobux
				for _, fn in ipairs(watchers) do
					task.spawn(fn)
				end
			end
		end)
	end
	return prices[asset]
end

-- The words for a buy button: the price, or that it isn't for sale yet.
function Perks.priceText(id: string): string
	local price = Perks.price(id)
	return if price then Text.get("robux.price", { n = price }) else Text.get("robux.soonShort")
end

function Perks.buy(id: string, extra: any?)
	local data = if extra then table.clone(extra) else {}
	data.id = id
	Perks.send("robuxBuy", data)
end

-- The server said yes: Roblox's own window opens.
function Perks.prompt(data: any)
	local player = Players.LocalPlayer
	if data.pass then
		MarketplaceService:PromptGamePassPurchase(player, data.pass)
	elseif data.product then
		MarketplaceService:PromptProductPurchase(player, data.product)
	end
end

return Perks
