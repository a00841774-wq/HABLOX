--!strict
-- The founder: the person who owns HABLOX. A founder has special powers
-- (see actions.founder in Main). The check always happens here on the
-- server, from the account's own id: nothing a screen sends can turn it on.

local RunService = game:GetService("RunService")

local Founder = {}

-- Roblox user ids with founder powers. The owner of the game always has them.
Founder.IDS = { 10445889036 }

-- The most that can be handed out in one go.
Founder.MAX_MONEY = 1000000000
Founder.MAX_ITEMS = 50

function Founder.is(player: Player): boolean
	if table.find(Founder.IDS, player.UserId) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User and game.CreatorId > 0 and game.CreatorId == player.UserId then
		return true
	end
	-- Testing in Studio: whoever presses Play is trusted.
	return RunService:IsStudio()
end

return Founder
