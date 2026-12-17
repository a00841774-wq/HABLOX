--!strict
-- Saves and loads each player's own room with Roblox DataStores.
--
-- DataStores only work once the game is published and "Enable Studio Access
-- to API Services" is on (Game Settings > Security). Until then saving is
-- skipped and rooms last only while the server runs.

local DataStoreService = game:GetService("DataStoreService")

local RoomStore = {}

export type SavedItem = { type: string, x: number, y: number, rot: number, state: number }
export type SavedRoom = { version: number, items: { SavedItem } }

local STORE_NAME = "HabloxRooms_v1"

local store: DataStore? = nil
local available = true
local lastError: string? = nil

local function getStore(): DataStore?
	if store or not available then
		return store
	end
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		available = false
		lastError = tostring(result)
		warn("[HABLOX] Room saving is off: " .. lastError)
	end
	return store
end

local function keyFor(userId: number): string
	return "room_" .. tostring(userId)
end

-- Is saving working? (false in Studio until API access is turned on)
function RoomStore.isAvailable(): boolean
	getStore()
	return available
end

function RoomStore.lastError(): string?
	return lastError
end

-- Returns the saved room, or nil if there is none (or saving is off).
function RoomStore.load(userId: number): SavedRoom?
	local ds = getStore()
	if not ds then
		return nil
	end
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return ds:GetAsync(keyFor(userId))
		end)
		if ok then
			if type(result) == "table" and type(result.items) == "table" then
				return result :: SavedRoom
			end
			return nil
		end
		local message = tostring(result)
		lastError = message
		if string.find(message, "403") or string.find(message, "API Services") then
			available = false
			warn("[HABLOX] Room saving is off: " .. message)
			return nil
		end
		task.wait(attempt)
	end
	return nil
end

-- Saves a room. Returns true if it worked.
function RoomStore.save(userId: number, room: SavedRoom): boolean
	local ds = getStore()
	if not ds then
		return false
	end
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			ds:SetAsync(keyFor(userId), room, { userId })
		end)
		if ok then
			return true
		end
		local message = tostring(err)
		lastError = message
		if string.find(message, "403") or string.find(message, "API Services") then
			available = false
			warn("[HABLOX] Room saving is off: " .. message)
			return false
		end
		task.wait(attempt)
	end
	warn("[HABLOX] Could not save room for " .. userId .. ": " .. tostring(lastError))
	return false
end

return RoomStore
