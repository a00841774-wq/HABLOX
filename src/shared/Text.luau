--!strict
-- Every sentence the game shows, in one place. English for now; another
-- language can be added later as a second table with the same keys.
-- {name} and {n} are filled in by the game.

local Text = {}

local EN: { [string]: string } = {
	["room.lobby"] = "Lobby",
	["room.lounge"] = "Sunset Lounge",
	["room.hall"] = "Floor {n}",
	["room.mine"] = "My suite",
	["room.theirs"] = "{name}'s suite",
	["room.number"] = "room {n}",
	["room.notSaved"] = "(not saved)",
	["room.visiting"] = "(visiting)",
	["floor.0"] = "ground floor",
	["floor.1"] = "floor 1",
	["floor.2"] = "floor 2",

	["door.out"] = "Way out",
	["door.room"] = "Room {n}",
	["door.up"] = "Upstairs",
	["door.down"] = "Downstairs",
	["door.lift"] = "Elevator",
	["door.lobby"] = "Lobby",
	["door.lounge"] = "Sunset Lounge",
	["door.street"] = "Front doors",

	["lift.title"] = "Which floor?",
	["lift.lobby"] = "Lobby",
	["lift.mine"] = "Floor {n} (my floor)",
	["lift.theirs"] = "Floor {n} ({name})",
	["lift.type"] = "Floor 1 to {n}",

	["suite.title"] = "My suite",
	["suite.info"] = "Room {w} x {d}, {floor}. Rooms: {rooms} of {max}",
	["suite.grow"] = "Make this room bigger: {n} Coins",
	["suite.growFull"] = "This room is as big as it gets",
	["suite.add"] = "Add a room with its own door: {n} Coins",
	["suite.addFull"] = "Your suite has every room it can hold",
	["suite.beside"] = "Next door",
	["suite.upstairs"] = "Upstairs",
	["suite.sure"] = "Pay {n}?",
	["suite.who"] = "Who can come in?",
	["suite.people"] = "Passes and bans",
	["suite.pass"] = "{name}: has a pass",
	["suite.ban"] = "{name}: banned",
	["side.backLeft"] = "Back left",
	["side.backRight"] = "Back right",
	["side.frontLeft"] = "Front left",
	["side.frontRight"] = "Front right",

	["mode.ask"] = "Ask me",
	["mode.friends"] = "Friends",
	["mode.everyone"] = "Everyone",
	["mode.passes"] = "Pass holders",
	["mode.ask.help"] = "Visitors ring the bell and you decide",
	["mode.friends.help"] = "Your Roblox friends walk in, others ring",
	["mode.everyone.help"] = "Anyone can walk in",
	["mode.passes.help"] = "Only people with a pass, nobody can ring",

	["bell.title"] = "{name} is at your door",
	["bell.in"] = "Let in",
	["bell.always"] = "Always let in",
	["bell.no"] = "No",

	["go.in"] = "Go",
	["go.ring"] = "Ring",
	["go.closed"] = "Closed",
	["go.here"] = "Here",

	["notice.empty"] = "Nobody lives here yet",
	["notice.away"] = "Nobody is home right now",
	["notice.noFloor"] = "The hotel has {n} floors so far",
	["notice.street"] = "The gardens open later. For now, stay in with us!",
	["notice.welcome"] = "Welcome to HABLOX! You're in suite {n}. Take the elevator to floor {floor}.",
	["notice.board"] = "Nothing planned tonight. Parties and contests will be posted here.",
	["notice.noWay"] = "Can't get there",
	["notice.drink"] = "Enjoy your drink!",
	["notice.secondBooth"] = "Place a second booth to link them!",
	["notice.boothBusy"] = "Someone is in the other booth",
	["notice.onlyOwner"] = "Only the owner can change this room",
	["notice.roomFull"] = "The room is full of furniture!",
	["notice.cantPlace"] = "Can't place that there",
	["notice.cantDo"] = "That isn't possible",
	["notice.maxRooms"] = "Your suite has every room it can hold",
	["notice.topFloor"] = "This is the top floor",
	["notice.maxSize"] = "This room can't grow that way any more",
	["notice.noDoorSpot"] = "No space for a door: move some furniture away from a back wall",
	["notice.needCoins"] = "You need {n} more Coins",
	["notice.earned"] = "+{n} Coins for hanging out",
	["notice.grown"] = "Your room is bigger!",
	["notice.newRoom"] = "New room! Walk through the new door",
	["notice.rang"] = "You rang {name}'s bell. Waiting...",
	["notice.ringSlow"] = "Wait a moment before ringing again",
	["notice.noAnswer"] = "Nobody answered",
	["notice.saidNo"] = "Not right now, sorry",
	["notice.closed"] = "You don't have permission to enter",
	["notice.notOpen"] = "That suite isn't open right now",
	["notice.gotPass"] = "{name} gave you a pass: you can always come in",
	["notice.passesFull"] = "Your pass list is full",
	["notice.sentOut"] = "The owner sent you out",
	["notice.ownerLeft"] = "The owner left, so their suite closed",
	["notice.notSaving"] = "Your suite can't be saved right now",
	["notice.editHint"] = "Edit mode: pick a piece below, or click one in the room",
}

function Text.get(key: string, args: { [string]: any }?): string
	local text = EN[key] or key
	return (string.gsub(text, "{(%w+)}", function(name)
		local value = args and args[name]
		return if value == nil then "" else tostring(value)
	end))
end

return Text
