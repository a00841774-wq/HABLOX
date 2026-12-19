--!strict
-- The arcade's games: what they pay and how fast anyone can possibly score.
-- The screen plays the game (client/Arcade), the server checks and pays.

local Games = {}

Games.PAID_A_DAY = 10 -- games that pay; after that it is for the score
Games.PAY_TOP = 15 -- most Monies one game pays

export type Game = {
	id: string,
	top: number, -- no score can be higher
	perSecond: number, -- nor grow faster than this
	least: number, -- seconds a game takes at least to count in full (0 = any)
	each: number, -- score for one Money
}

Games.LIST = {
	{ id = "tower", top = 999, perSecond = 2.2, least = 0, each = 1 },
	{ id = "beat", top = 100, perSecond = 100, least = 30, each = 6 },
	{ id = "bags", top = 160, perSecond = 6, least = 28, each = 3 },
} :: { Game }

function Games.get(id: any): Game?
	for _, game in ipairs(Games.LIST) do
		if game.id == id then
			return game
		end
	end
	return nil
end

function Games.pay(game: Game, score: number): number
	return math.min(Games.PAY_TOP, score // game.each)
end

return Games
