--!strict
-- Who may come into a suite. Nobody enters without the owner's permission:
-- the server asks this module every single time.

local Access = {}

Access.MODES = { "ask", "friends", "everyone", "passes" }
Access.MAX_PASSES = 50
Access.FOREVER = -1

export type Rules = {
	mode: string,
	passes: { [string]: boolean }, -- user ids the owner always lets in
	bans: { [string]: number }, -- user id -> when the ban ends (os.time), or FOREVER
}

function Access.new(): Rules
	return { mode = "ask", passes = {}, bans = {} }
end

function Access.isBanned(rules: Rules, userId: number, now: number): boolean
	local ends = rules.bans[tostring(userId)]
	return ends ~= nil and (ends == Access.FOREVER or ends > now)
end

-- "in" (walk straight in), "ring" (ask the owner) or "closed".
function Access.check(rules: Rules, visitorId: number, isFriend: boolean, now: number): string
	if Access.isBanned(rules, visitorId, now) then
		return "closed"
	elseif rules.passes[tostring(visitorId)] then
		return "in"
	elseif rules.mode == "everyone" then
		return "in"
	elseif rules.mode == "friends" and isFriend then
		return "in"
	elseif rules.mode == "passes" then
		return "closed"
	end
	return "ring"
end

function Access.givePass(rules: Rules, userId: number): boolean
	local count = 0
	for _ in pairs(rules.passes) do
		count += 1
	end
	if not rules.passes[tostring(userId)] and count >= Access.MAX_PASSES then
		return false
	end
	rules.passes[tostring(userId)] = true
	return true
end

function Access.takePass(rules: Rules, userId: number)
	rules.passes[tostring(userId)] = nil
end

-- seconds = nil bans forever. A banned player loses their pass too.
function Access.ban(rules: Rules, userId: number, seconds: number?, now: number)
	Access.takePass(rules, userId)
	rules.bans[tostring(userId)] = if seconds then now + seconds else Access.FOREVER
end

function Access.unban(rules: Rules, userId: number)
	rules.bans[tostring(userId)] = nil
end

return Access
