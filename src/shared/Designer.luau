--!strict
-- The designer title everybody carries: twelve steps from New Guest to Grand
-- Designer. It grows from what somebody made and collected, never from money
-- spent in one go, and it never goes down.

local Designer = {}

-- Points needed for each title (the words are in shared/Text).
Designer.STEPS = { 0, 20, 50, 90, 140, 200, 280, 380, 500, 640, 800, 1000 }

-- What each thing is worth.
Designer.PIECE, Designer.SET, Designer.STAR, Designer.LIKE, Designer.COSY, Designer.MEDAL = 1, 10, 3, 2, 12, 6

-- The title (1 to 12) for this many points, the points where it starts, and
-- where the next one does (nil at the top).
function Designer.at(points: number): (number, number, number?)
	local rank = 1
	for i, need in ipairs(Designer.STEPS) do
		if points >= need then
			rank = i
		end
	end
	return rank, Designer.STEPS[rank], Designer.STEPS[rank + 1]
end

return Designer
