--[[
 ██╗  ██╗ █████╗ ███╗   ██╗████████╗ ██╗  ██╗██╗   ██╗██████╗
 ██║ ██╔╝██╔══██╗████╗  ██║╚══██╔══╝ ██║  ██║██║   ██║██╔══██╗
 █████╔╝ ███████║██╔██╗ ██║   ██║    ███████║██║   ██║██████╔╝
 ██╔═██╗ ██╔══██║██║╚██╗██║   ██║    ██╔══██║██║   ██║██╔══██╗
 ██║  ██╗██║  ██║██║ ╚████║   ██║    ██║  ██║╚██████╔╝██████╔╝
 ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═╝  ╚═╝ ╚═════╝ ╚═════╝
                    @TavssDev @Crack-RBX
--]]
--!strict
-- Numeric key = PlaceId; Universal = fallback
type ScriptMap = { [number]: string, Universal: string }

export type ListScripts = {
	getscript: (placeId: number?) -> (string?, string?),
}

local Scripts: ScriptMap = {
	Universal = "https://raw.githubusercontent.com/Crack-rbx/AnonymX/cc52e4109543391588b1deff46062782ddce301c/Scripts/Universal.lua",
	[73283852203739] = "https://raw.githubusercontent.com/Crack-rbx/AnonymX/061d8460016be1ce5a6851449d54912eb428889c/Scripts/Brazilian-Army.lua",
}

-- HttpGet is an executor-provided method and is not in Roblox's DataModel type,
-- so the cast is isolated here instead of being spread across the module.
local function httpGet(url: string): string
	return (game :: any):HttpGet(url)
end

-- Accepts finite, non-negative integers. 0 is allowed on purpose:
-- game.PlaceId is 0 in unpublished places, and those should fall back to Universal.
local function isValidPlaceId(value: any): boolean
	return type(value) == "number" and value == value and value >= 0 and value % 1 == 0
end

-- Returns the code (string) or nil + an error message.
local function getscript(placeId: number?): (string?, string?)
	local id: any = if placeId == nil then game.PlaceId else placeId

	if not isValidPlaceId(id) then
		return nil, "The value received is not a valid PlaceId."
	end

	local specific: string? = Scripts[id :: number]
	local target: string = if specific ~= nil and specific ~= "" then specific else Scripts.Universal

	if target == "" then
		return nil, "No valid URL was found for this game."
	end

	local ok, response = pcall(httpGet, target)

	if not ok then
		return nil, "Failed to retrieve the script: " .. tostring(response)
	end

	if response == "" then
		return nil, "The received content is empty."
	end

	return response, nil
end

local function execute(code: string, chunkName: string?): (boolean, string?)
	local loadOk, chunk, compileError = pcall(function(): (any, any)
		return loadstring(code, chunkName)
	end)

	if not loadOk then
		return false, "loadstring is unavailable: " .. tostring(chunk)
	end

	if not chunk then
		return false, "Failed to compile the script: " .. tostring(compileError)
	end

	local runOk, runError = pcall(chunk)
	if not runOk then
		return false, "The script errored: " .. tostring(runError)
	end

	return true, nil
end
		
local ListScripts: ListScripts = {
	getscript = getscript,
}

return ListScripts
