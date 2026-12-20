-- Reasons to come back: three small tasks a day, likes for suites, and the
-- board of the most liked suites in the whole hotel (every server).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Levels = require(Shared.Levels)
local Tasks = require(Shared.Tasks)
local Theme = require(Shared.Theme)

local PlayerStore = require(script.Parent.PlayerStore)
local Staff = require(script.Parent.Staff)

local Daily = {}

local TOP_STORE = "HabloxTopLikes"
local TOP_COUNT = 10
local TOP_EVERY = 300 -- seconds between reads of the board
local LIKES_A_DAY = 20
local LIKE_XP = 5 -- for the owner

local remote: RemoteEvent
local hooks: any = nil
local notice: (Player, string, { [string]: any }?) -> ()

local function today(): number
	return os.time() // 86400
end

----------------------------------------------------------------------------
-- Tasks
----------------------------------------------------------------------------

-- Today's counts for a profile (yesterday's are thrown away).
local function state(profile: any): any
	local tasks = profile.data.tasks
	if type(tasks) ~= "table" or tasks.day ~= today() or type(tasks.n) ~= "table" or type(tasks.got) ~= "table" then
		tasks = { day = today(), n = { 0, 0, 0 }, got = { false, false, false }, all = false }
		profile.data.tasks = tasks
		profile.dirty = true
	end
	return tasks
end

-- Today's three tasks of a player. The third needs somebody else; if they
-- are alone in the hotel and have not done it, it turns into one they can do
-- alone, and stays that way for the day (so it never flips back and forth).
local function todays(player: Player, tasks: any): { Tasks.Task }
	if not tasks.solo and not tasks.got[3] and #Players:GetPlayers() <= 1 then
		tasks.solo = true
		tasks.n[3] = 0
	end
	local list = Tasks.today(player.UserId, tasks.day, tasks.solo == true)
	-- An update can change the list in the middle of a day: a new task starts
	-- from nothing, and one already paid stays done.
	local ids = if type(tasks.ids) == "table" then tasks.ids else {}
	for i, task in ipairs(list) do
		if ids[i] ~= task.id then
			ids[i] = task.id
			if not tasks.got[i] then
				tasks.n[i] = 0
			end
		end
	end
	tasks.ids = ids
	return list
end

function Daily.send(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return
	end
	local tasks = state(profile)
	local list = {}
	for i, task in ipairs(todays(player, tasks)) do
		list[i] = { id = task.id, need = task.need, n = math.min(tasks.n[i] or 0, task.need), got = tasks.got[i] == true }
	end
	local stay = (profile.data :: any).stay or profile.data.streak or 0
	remote:FireClient(player, "tasks", { list = list, all = tasks.all == true, stay = stay, likes = profile.data.likes or 0 })
end

-- Something a task may be about just happened.
function Daily.count(player: Player, what: string)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return
	end
	local tasks = state(profile)
	local changed = false
	for i, task in ipairs(todays(player, tasks)) do
		if task.id == what and not tasks.got[i] then
			tasks.n[i] = (tasks.n[i] or 0) + 1
			changed = true
			if tasks.n[i] >= task.need then
				tasks.got[i] = true
				profile.data.coins += Tasks.MONIES
				require(script.Parent.Robux).bonus(player, Tasks.MONIES)
				remote:FireClient(player, "taskDone", { id = task.id, monies = Tasks.MONIES })
				hooks.giveXp(player, Tasks.XP)
			end
		end
	end
	if not changed then
		return
	end
	profile.dirty = true
	if not tasks.all and tasks.got[1] and tasks.got[2] and tasks.got[3] then
		tasks.all = true
		task.defer(function()
			hooks.freeCrate(player, Tasks.CRATE)
		end)
	end
	hooks.sendWallet(player)
	Daily.send(player)
end

----------------------------------------------------------------------------
-- Likes and the board
----------------------------------------------------------------------------

local board: { { userId: number, name: string, likes: number } } = {}
local waiting: { [number]: number } = {} -- likes to write to the board, by owner
local names: { [number]: string } = {}

local function nameOf(userId: number): string
	if not names[userId] then
		local player = Players:GetPlayerByUserId(userId)
		local ok, name = pcall(function()
			return if player then player.Name else Players:GetNameFromUserIdAsync(userId)
		end)
		names[userId] = if ok and type(name) == "string" then name else "?"
	end
	return names[userId]
end

local function readBoard()
	local ok, err = pcall(function()
		local pages = DataStoreService:GetOrderedDataStore(TOP_STORE):GetSortedAsync(false, TOP_COUNT)
		local list = {}
		for _, entry in ipairs(pages:GetCurrentPage()) do
			local userId = tonumber(entry.key)
			if userId and entry.value > 0 then
				table.insert(list, { userId = userId, name = nameOf(userId), likes = entry.value })
			end
		end
		board = list
	end)
	if not ok then
		warn("[HABLOX] Top suites: " .. tostring(err))
	end
end

local function writeBoard()
	local done = 0
	for userId, likes in pairs(waiting) do
		waiting[userId] = nil
		local ok = pcall(function()
			DataStoreService:GetOrderedDataStore(TOP_STORE):SetAsync(tostring(userId), likes)
		end)
		if not ok then
			waiting[userId] = math.max(waiting[userId] or 0, likes)
		end
		done += 1
		if done >= 5 then
			break -- the rest next time
		end
	end
end

----------------------------------------------------------------------------
-- Lounge of the week: the likes a lounge gets in one week, on a board that
-- starts empty every week. Last week's winner gets a prize the next time
-- they are in the hotel. Staff can switch it off ("contest").
----------------------------------------------------------------------------

local WEEK = 7 * 86400
local WEEK_STORE = "HabloxWeekLikes_"
local WEEK_COUNT = 6 -- as many as the gallery has frames
local RACE_LEVEL = 3 -- the Hotel Level from which a like counts in the race
local WEEK_PRIZE = 1500 -- Monies for last week's winner
local WEEK_NEED = 3 -- likes a winner needs at least, so one like on a quiet week is not a crown

local weekBoard: { { userId: number, name: string, likes: number } } = {}
local champion: { userId: number, name: string, likes: number, week: number }? = nil
local weekWaiting: { [number]: number } = {} -- likes to add to this week's board, by owner

local function thisWeek(): number
	return os.time() // WEEK
end

local function readWeek()
	if not Staff.on("contest") then
		weekBoard, champion = {}, nil
		return
	end
	local week = thisWeek()
	local ok, err = pcall(function()
		local pages = DataStoreService:GetOrderedDataStore(WEEK_STORE .. week):GetSortedAsync(false, WEEK_COUNT)
		local list = {}
		for _, entry in ipairs(pages:GetCurrentPage()) do
			local userId = tonumber(entry.key)
			if userId and entry.value > 0 then
				table.insert(list, { userId = userId, name = nameOf(userId), likes = entry.value })
			end
		end
		weekBoard = list
		if not champion or champion.week ~= week - 1 then
			champion = nil
			local last = DataStoreService:GetOrderedDataStore(WEEK_STORE .. (week - 1)):GetSortedAsync(false, 1):GetCurrentPage()[1]
			local userId = last and tonumber(last.key)
			if last and userId and last.value >= WEEK_NEED then
				champion = { userId = userId, name = nameOf(userId), likes = last.value, week = week - 1 }
			end
		end
	end)
	if not ok then
		warn("[HABLOX] Lounge of the week: " .. tostring(err))
	end
end

-- This week's board, for the gallery's walls (nil while it is switched off).
function Daily.week(): any
	if not Staff.on("contest") then
		return nil
	end
	local list = {}
	for i, entry in ipairs(weekBoard) do
		list[i] = { userId = entry.userId, name = entry.name, likes = entry.likes + (weekWaiting[entry.userId] or 0) }
	end
	for userId, likes in pairs(weekWaiting) do -- their very first likes of the week
		local known = false
		for _, entry in ipairs(list) do
			known = known or entry.userId == userId
		end
		if not known then
			table.insert(list, { userId = userId, name = nameOf(userId), likes = likes })
		end
	end
	table.sort(list, function(a, b)
		return a.likes > b.likes
	end)
	return { list = list, left = (thisWeek() + 1) * WEEK - os.time(), prize = WEEK_PRIZE, champion = champion }
end

local function writeWeek()
	local store = DataStoreService:GetOrderedDataStore(WEEK_STORE .. thisWeek())
	local done = 0
	for userId, likes in pairs(weekWaiting) do
		weekWaiting[userId] = nil
		local ok = pcall(function()
			store:IncrementAsync(tostring(userId), likes)
		end)
		if not ok then
			weekWaiting[userId] = (weekWaiting[userId] or 0) + likes
		end
		done += 1
		if done >= 5 then
			break
		end
	end
end

-- Pays last week's winner, once, if they are here.
local function crown(player: Player)
	local won = champion
	local profile = PlayerStore.get(player.UserId)
	if not won or not profile or won.userId ~= player.UserId or profile.data.crownWeek == won.week then
		return
	end
	profile.data.crownWeek = won.week
	profile.dirty = true
	hooks.giveCoins(player, WEEK_PRIZE)
	notice(player, "week.won", { n = won.likes, m = WEEK_PRIZE })
end

-- The most pieces of this week's theme that are in one room of a lounge.
function Daily.themed(userId: number): number
	local profile = PlayerStore.get(userId)
	if not profile then
		return 0
	end
	hooks.flush(userId)
	local theme, best = Theme.now(os.time()), 0
	for _, room in ipairs(profile.data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" then
			best = math.max(best, Theme.count(theme, room.items))
		end
	end
	return best
end

-- Enough of the theme in one room: a free crate, once a week. Returns how
-- many pieces there are, and whether this week's crate was had already.
function Daily.theme(player: Player): (number, boolean)
	local profile = PlayerStore.get(player.UserId)
	if not profile or not Staff.on("contest") then
		return 0, true
	end
	local data = profile.data :: any
	local n = Daily.themed(player.UserId)
	local turn = thisWeek() .. Theme.now(os.time()).id
	if n >= Theme.NEED and data.themeWeek ~= turn then
		data.themeWeek = turn
		profile.dirty = true
		remote:FireClient(player, "themed", { name = Theme.now(os.time()).name })
		task.delay(2.5, function()
			if player.Parent == Players then
				hooks.freeCrate(player, Theme.CRATE)
			end
		end)
	end
	return n, data.themeWeek == turn
end

-- Does this like count in the week's race? Each lounge once a week from
-- everybody, and only from people who have played a little, so a second
-- account made just to vote is no help.
local function raceLike(player: Player, profile: any, ownerId: number): boolean
	if Levels.at(profile.data.xp or 0) < RACE_LEVEL then
		return false
	end
	local raced = profile.data.raced
	if type(raced) ~= "table" or raced.week ~= thisWeek() or type(raced.ids) ~= "table" then
		raced = { week = thisWeek(), ids = {} }
		profile.data.raced = raced
	end
	if table.find(raced.ids, ownerId) then
		return false
	end
	table.insert(raced.ids, ownerId)
	return true
end

local function sendLikes(player: Player)
	local ownerId = hooks.roomOwner(player)
	local profile = PlayerStore.get(player.UserId)
	local owner = ownerId and PlayerStore.get(ownerId)
	if not ownerId or not profile or not owner then
		remote:FireClient(player, "likes", nil)
		return
	end
	local liked = profile.data.liked
	local did = type(liked) == "table" and liked.day == today() and table.find(liked.ids, ownerId) ~= nil
	remote:FireClient(player, "likes", { likes = owner.data.likes or 0, mine = ownerId == player.UserId, liked = did })
end

function Daily.install(actions: { [string]: (Player, any) -> () }, theRemote: RemoteEvent, theNotice: any, theHooks: any)
	remote, notice, hooks = theRemote, theNotice, theHooks

	actions.tasks = function(player: Player)
		Daily.send(player)
	end

	-- How many likes the suite I'm standing in has.
	actions.likes = function(player: Player)
		sendLikes(player)
	end

	-- One like per suite owner per day.
	actions.like = function(player: Player)
		local ownerId = hooks.roomOwner(player)
		local profile = PlayerStore.get(player.UserId)
		local owner = ownerId and PlayerStore.get(ownerId)
		if not ownerId or ownerId == player.UserId or not profile or not owner then
			return
		end
		local liked = profile.data.liked
		if type(liked) ~= "table" or liked.day ~= today() or type(liked.ids) ~= "table" then
			liked = { day = today(), ids = {} }
			profile.data.liked = liked
		end
		if table.find(liked.ids, ownerId) then
			return
		end
		if #liked.ids >= LIKES_A_DAY then
			notice(player, "like.enough")
			return
		end
		table.insert(liked.ids, ownerId)
		profile.dirty = true
		owner.data.likes = (owner.data.likes or 0) + 1
		owner.dirty = true
		waiting[ownerId] = owner.data.likes
		if Staff.on("contest") and raceLike(player, profile, ownerId) then
			weekWaiting[ownerId] = (weekWaiting[ownerId] or 0) + (if Daily.themed(ownerId) >= Theme.NEED then 2 else 1)
		end
		if hooks.liked then
			hooks.liked(ownerId)
		end
		local host = Players:GetPlayerByUserId(ownerId)
		if host then
			notice(host, "like.got", { name = player.DisplayName })
			hooks.giveXp(host, LIKE_XP)
		end
		-- Everybody in the suite sees the new number.
		for _, other in ipairs(Players:GetPlayers()) do
			if hooks.roomOwner(other) == ownerId then
				sendLikes(other)
			end
		end
		Daily.count(player, "like")
	end

	-- The board, and where each of its owners is (to go and see).
	actions.top = function(player: Player)
		local list = {}
		for i, entry in ipairs(board) do
			local likes = entry.likes
			local here = PlayerStore.get(entry.userId)
			if here then
				likes = math.max(likes, here.data.likes or 0)
			end
			list[i] = { userId = entry.userId, name = entry.name, likes = likes, here = Players:GetPlayerByUserId(entry.userId) ~= nil }
		end
		local profile = PlayerStore.get(player.UserId)
		local week = nil
		if Staff.on("contest") then
			local weekList = {}
			for i, entry in ipairs(weekBoard) do
				-- Likes given on this server in the last minute are not on the board yet.
				weekList[i] = { userId = entry.userId, name = entry.name, likes = entry.likes + (weekWaiting[entry.userId] or 0), here = Players:GetPlayerByUserId(entry.userId) ~= nil }
			end
			local pieces, had = Daily.theme(player)
			week = {
				theme = { pieces = pieces, had = had },
				list = weekList,
				left = (thisWeek() + 1) * WEEK - os.time(),
				prize = WEEK_PRIZE,
				champion = if champion then { name = champion.name, likes = champion.likes } else nil,
			}
			crown(player)
		end
		remote:FireClient(player, "top", { list = list, mine = profile and profile.data.likes or 0, week = week })
	end

	task.spawn(function()
		task.wait(8)
		local sinceRead = math.huge
		while true do
			if sinceRead >= TOP_EVERY then
				sinceRead = 0
				readBoard()
				readWeek()
				for _, player in ipairs(Players:GetPlayers()) do
					crown(player)
				end
			end
			task.wait(60)
			sinceRead += 60
			if next(waiting) then
				writeBoard()
			end
			if next(weekWaiting) then
				writeWeek()
			end
		end
	end)
	game:BindToClose(writeBoard)
	game:BindToClose(writeWeek)
end

return Daily
