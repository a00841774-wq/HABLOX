--!strict
-- Biscuit, the hotel cat. Lives in the lobby (client/Animal moves it) and
-- purrs when somebody pets it.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local RoomRules = require(Shared.RoomRules)
local Text = require(Shared.Text)
local Animal = require(script.Parent.Animal)

local Cat = {}

local biscuit: any = nil
local onPet: () -> () = function() end

-- Hearts and a purr; also called when somebody else in the lobby pets it.
function Cat.purr()
	if biscuit then
		biscuit:act("pat", 10)
		biscuit:say(Text.get("cat.purr"), 3.5)
	end
end

-- Was the cat pressed at this point of the screen? Pets it if so.
function Cat.press(point: Vector2): boolean
	if not biscuit or not biscuit:press(point) then
		return false
	end
	Cat.purr()
	onPet()
	return true
end

function Cat.hide()
	if biscuit then
		biscuit:destroy()
		biscuit = nil
	end
end

-- Puts the cat in this room (the lobby). `pet` runs when it is clicked.
function Cat.show(state: RoomRules.State, pet: () -> ())
	Cat.hide()
	onPet = pet
	-- A tuxedo cat: dark fur reads against the lobby's warm floor and carpets.
	biscuit = Animal.new("Biscuit", { kind = "cat", coat = 4, collar = 1, name = 1 }, state, { seed = 13, scale = 1.15, trip = 26, inside = true })
end

return Cat
