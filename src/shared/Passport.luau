--!strict
-- The Hotel Passport: one small thing to do on each public floor. Doing it
-- stamps that floor's page, once, and all seven stamps bring a piece nobody
-- can buy. Everything can be done alone. (The server keeps it: server/Passport.)

local Passport = {}

Passport.MONIES = 150 -- for each stamp
Passport.XP = 20
Passport.PRIZE = "littlehotel"
Passport.DANCE = 15 -- seconds on the dance floor

-- In elevator order. `color` is the ink of the stamp, and the colour of that
-- floor's windows on the little hotel.
export type Page = { key: string, color: number }
Passport.PAGES = {
	{ key = "dance", color = 0xff5fb0 },
	{ key = "juice", color = 0x6fe08a },
	{ key = "arcade", color = 0xa070ff },
	{ key = "garden", color = 0xffd24a },
	{ key = "gallery", color = 0xfff0d0 },
	{ key = "cinema", color = 0xff6a5a },
	{ key = "roof", color = 0x5ac8ff },
} :: { Page }

function Passport.page(key: any): Page?
	for _, page in ipairs(Passport.PAGES) do
		if page.key == key then
			return page
		end
	end
	return nil
end

function Passport.count(done: { [string]: any }): number
	local n = 0
	for _, page in ipairs(Passport.PAGES) do
		if done[page.key] then
			n += 1
		end
	end
	return n
end

return Passport
