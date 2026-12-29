--[=[
 ██╗  ██╗ █████╗ ███╗   ██╗████████╗ ██╗  ██╗██╗   ██╗██████╗
 ██║ ██╔╝██╔══██╗████╗  ██║╚══██╔══╝ ██║  ██║██║   ██║██╔══██╗
 █████╔╝ ███████║██╔██╗ ██║   ██║    ███████║██║   ██║██████╔╝
 ██╔═██╗ ██╔══██║██║╚██╗██║   ██║    ██╔══██║██║   ██║██╔══██╗
 ██║  ██╗██║  ██║██║ ╚████║   ██║    ██║  ██║╚██████╔╝██████╔╝
 ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═╝  ╚═╝ ╚═════╝ ╚═════╝
                    @TavssDev @Crack-RBX
--]=]
local G2L = {};

-- StarterGui.Brazilian-Army
G2L["1"] = Instance.new("ScreenGui", game:GetService("CoreGui"));
G2L["1"]["Enabled"] = false;
G2L["1"]["IgnoreGuiInset"] = true;
G2L["1"]["Name"] = [[Brazilian-Army]];
G2L["1"]["ScreenInsets"] = Enum.ScreenInsets.DeviceSafeInsets;
G2L["1"]["ZIndexBehavior"] = Enum.ZIndexBehavior.Sibling;


-- StarterGui.Brazilian-Army.Scripts
G2L["2"] = Instance.new("Folder", G2L["1"]);
G2L["2"]["Name"] = [[Scripts]];


-- StarterGui.Brazilian-Army.Scripts.Loader
G2L["3"] = Instance.new("LocalScript", G2L["2"]);
G2L["3"]["Name"] = [[Loader]];


-- StarterGui.Brazilian-Army.Modules
G2L["4"] = Instance.new("Folder", G2L["1"]);
G2L["4"]["Name"] = [[Modules]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules
G2L["5"] = Instance.new("Folder", G2L["4"]);
G2L["5"]["Name"] = [[Functions Modules]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.Others
G2L["6"] = Instance.new("ModuleScript", G2L["5"]);
G2L["6"]["Name"] = [[Others]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.ESP
G2L["7"] = Instance.new("ModuleScript", G2L["5"]);
G2L["7"]["Name"] = [[ESP]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.Aimbot
G2L["8"] = Instance.new("ModuleScript", G2L["5"]);
G2L["8"]["Name"] = [[Aimbot]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.Exercise
G2L["9"] = Instance.new("ModuleScript", G2L["5"]);
G2L["9"]["Name"] = [[Exercise]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.Chars
G2L["a"] = Instance.new("ModuleScript", G2L["5"]);
G2L["a"]["Name"] = [[Chars]];


-- StarterGui.Brazilian-Army.Modules.Functions Modules.Work
G2L["b"] = Instance.new("ModuleScript", G2L["5"]);
G2L["b"]["Name"] = [[Work]];


-- StarterGui.Brazilian-Army.Modules.UI Modules
G2L["c"] = Instance.new("Folder", G2L["4"]);
G2L["c"]["Name"] = [[UI Modules]];


-- StarterGui.Brazilian-Army.Modules.UI Modules.LoadUI
G2L["d"] = Instance.new("ModuleScript", G2L["c"]);
G2L["d"]["Name"] = [[LoadUI]];


-- StarterGui.Brazilian-Army.Modules.UI Modules.UIBuilder
G2L["e"] = Instance.new("ModuleScript", G2L["c"]);
G2L["e"]["Name"] = [[UIBuilder]];


-- Require G2L wrapper
local G2L_REQUIRE = require;
local G2L_MODULES = {};
local function require(Module:ModuleScript)
    local ModuleState = G2L_MODULES[Module];
    if ModuleState then
        if not ModuleState.Required then
            ModuleState.Required = true;
            ModuleState.Value = ModuleState.Closure();
        end
        return ModuleState.Value;
    end;
    return G2L_REQUIRE(Module);
end

G2L_MODULES[G2L["6"]] = {
Closure = function()
    local script = G2L["6"];-- Модуль Fullbright + AntiAFK
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

local Module = {}

-- ШТАТ
local destroyed = false

local antiAFKConnection = nil
local savedLighting = nil

-- ФУЛЛБРАЙТ
function Module:Fullbright(state)
	if destroyed then return end

	if state then
		if not savedLighting then
			savedLighting = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				GlobalShadows = Lighting.GlobalShadows
			}
		end

		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
	else
		if not savedLighting then return end

		for property, value in pairs(savedLighting) do
			Lighting[property] = value
		end

		savedLighting = nil
	end
end

-- ЗАЩИТА ОТ ОТСУТСТВИЯ
function Module:AntiAFK(state)
	if destroyed then return end

	if state then
		if antiAFKConnection then return end

		antiAFKConnection = LocalPlayer.Idled:Connect(function()
			local camera = workspace.CurrentCamera
			local cf = camera and camera.CFrame or CFrame.new()

			VirtualUser:Button2Down(Vector2.zero, cf)

			task.wait(1)

			if not destroyed then
				VirtualUser:Button2Up(Vector2.zero, cf)
			end
		end)
	else
		if antiAFKConnection then
			antiAFKConnection:Disconnect()
			antiAFKConnection = nil
		end
	end
end

function Module:Destroy()
	if destroyed then return end

	self:AntiAFK(false)
	self:Fullbright(false)

	destroyed = true
end

return Module
end;
};
G2L_MODULES[G2L["7"]] = {
Closure = function()
    local script = G2L["7"];local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Environment = (getgenv and getgenv()) or _G
local DrawingLibrary = Drawing

if Environment.KantHubESPDestroy then
	pcall(Environment.KantHubESPDestroy)
end

if not DrawingLibrary or type(DrawingLibrary.new) ~= "function" then
	warn("[KantHub ESP] The Drawing library is not available.")
	return nil
end

local Vector2new = Vector2.new
local Vector3new = Vector3.new
local Color3fromRGB = Color3.fromRGB
local Color3fromHSV = Color3.fromHSV

local mathFloor = math.floor
local mathClamp = math.clamp
local abs = math.abs
local format = string.format

local function isFiniteNumber(value)
	return type(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local BLACK = Color3fromRGB(0, 0, 0)
local WHITE = Color3fromRGB(255, 255, 255)

local ESP = {}

ESP.Config = {
	TracerOrigin = "Bottom", -- «Вверху», «По центру» или «Внизу»
	TracerColor  = WHITE,
	ESPDistance  = false,
	ESPEnabled   = false,
	TeamCheck    = false,
	ESPTracer    = false,
	ESPHealth    = false,
	BoxColor     = WHITE,
	ESPName      = false,
	ESPBots      = true,
	ESPBox       = false,

}

local Config = ESP.Config

local destroyed = false
local connections = {}
local drawingsByPlayer = {}
local stateByPlayer = {}
local warned = {}

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	connections[#connections + 1] = connection
	return connection
end

local function warnOnce(label, message)
	if warned[label] then
		return
	end

	warned[label] = true
	warn(format("[KantHub ESP] %s: %s", label, tostring(message)))
end

local function safeCall(label, callback, ...)
	local ok, result = pcall(callback, ...)
	if not ok then
		warnOnce(label, result)
		return false, nil
	end

	return true, result
end

local function newDrawing(className, properties)
	local ok, drawing = pcall(function()
		local object = DrawingLibrary.new(className)

		for property, value in pairs(properties) do
			object[property] = value
		end

		return object
	end)

	if not ok then
		return nil, drawing
	end

	return drawing
end


local function setVisible(drawing, visible)
	if not drawing then
		return false
	end

	local ok, err = pcall(function()
		local targetVisibility = visible == true
		if drawing.Visible ~= targetVisibility then
			drawing.Visible = targetVisibility
		end
	end)

	if not ok then
		warnOnce("Drawing visibility", err)
		return false
	end

	return true
end

local function removeDrawing(drawing)
	if not drawing then
		return
	end

	local ok, err = pcall(function()
		drawing:Remove()
	end)

	if not ok then
		warnOnce("Drawing removal", err)
	end
end

local function hideDrawings(drawings, state)
	if type(drawings) ~= "table" then
		return
	end

	for _, drawing in pairs(drawings) do
		setVisible(drawing, false)
	end

	if state then
		state.shown = false
	end
end
 
local Defaults = {}

function Defaults.GetCharacter(player)
	return player and player.Character
end

function Defaults.GetHumanoid(character)
	return character and character:FindFirstChildOfClass("Humanoid")
end

function Defaults.IsAlive(character)
	local humanoid = Defaults.GetHumanoid(character)
	return humanoid ~= nil and humanoid.Health > 0
end

function Defaults.IsEnemy(player)
	if not Config.TeamCheck then
		return true
	end

	if not player or player == LocalPlayer then
		return false
	end

	if LocalPlayer.Neutral or player.Neutral then
		return true
	end

	local localTeam = LocalPlayer.Team
	local targetTeam = player.Team

	if not localTeam or not targetTeam then
		return true
	end

	return localTeam ~= targetTeam
end

function Defaults.GetRoot(character)
	return character and character:FindFirstChild("HumanoidRootPart")
end

function Defaults.GetHead(character)
	return character and character:FindFirstChild("Head")
end


function Defaults.GetHealthPercent(character)
	local humanoid = Defaults.GetHumanoid(character)

	if not humanoid then
		return 0
	end

	local maxHealth = humanoid.MaxHealth
	local health = humanoid.Health

	if maxHealth <= 0 then
		return 0
	end

	local percentage = (health / maxHealth) * 100

	return mathClamp(mathFloor(percentage), 0, 100)
end

function Defaults.GetDisplayName(player)
	return player.Name
end

function Defaults.GetBoxColor(_player)
	return Config.BoxColor
end

function Defaults.GetTracerColor(_player)
	return Config.TracerColor
end

local Hooks = table.clone(Defaults)

-- Контракты Hook: значение nil допускается только при необязательном поиске объектов.
local HookValidators = {
	GetCharacter = function(value)
		return value == nil or (typeof(value) == "Instance" and value:IsA("Model"))
	end,
	GetHumanoid = function(value)
		return value == nil or (typeof(value) == "Instance" and value:IsA("Humanoid"))
	end,
	IsAlive = function(value) return type(value) == "boolean" end,
	IsEnemy = function(value) return type(value) == "boolean" end,
	GetRoot = function(value)
		return value == nil or (typeof(value) == "Instance" and value:IsA("BasePart"))
	end,
	GetHead = function(value)
		return value == nil or (typeof(value) == "Instance" and value:IsA("BasePart"))
	end,
	GetHealthPercent = isFiniteNumber,
	GetDisplayName = function(value) return type(value) == "string" end,
	GetBoxColor = function(value) return typeof(value) == "Color3" end,
	GetTracerColor = function(value) return typeof(value) == "Color3" end,
}

local function setHook(name, callback)
	if destroyed or Defaults[name] == nil or type(callback) ~= "function" then
		return false
	end

	Hooks[name] = callback
	return true
end

local function callHook(name, ...)
	local defaultCallback = Defaults[name]
	local callback = Hooks[name]

	if type(callback) ~= "function" then
		callback = defaultCallback
	end

	if type(callback) ~= "function" then
		warnOnce("Invalid hook", name)
		return nil
	end

	local ok, result = pcall(callback, ...)
	local validator = HookValidators[name]
	local valid = ok and (not validator or validator(result))

	if valid then
		return result
	end

	warnOnce("Hook '" .. name .. "' failed validation", ok and
		("unexpected return type/value: " .. typeof(result)) or result)

	if callback ~= defaultCallback then
		Hooks[name] = defaultCallback
		local fallbackOK, fallbackResult = pcall(defaultCallback, ...)
		if fallbackOK and (not validator or validator(fallbackResult)) then
			return fallbackResult
		end
		warnOnce("Default hook '" .. name .. "' failed",
			fallbackOK and "invalid return value" or fallbackResult)
	end

	return nil
end

local function installHooks(hooks)
	if type(hooks) ~= "table" then
		return
	end

	for name, callback in pairs(hooks) do
		if not setHook(name, callback) then
			warnOnce("Unknown hook", name)
		end
	end
end

local function removePlayerDrawings(player)
	local drawings = drawingsByPlayer[player]
	if not drawings then
		return
	end

	drawingsByPlayer[player] = nil
	stateByPlayer[player] = nil

	for _, drawing in pairs(drawings) do
		removeDrawing(drawing)
	end
end

local function createPlayerDrawings(player)
	if destroyed or not player or player == LocalPlayer then
		return false
	end

	if player.Parent ~= Players then
		return false
	end

	if drawingsByPlayer[player] then
		return true
	end

	local definitions = {
		Box = {
			"Square",
			{
				Thickness = 1.2,
				Filled = false,
				Transparency = 1,
				Visible = false,
			},
		},

		Tracer = {
			"Line",
			{
				Thickness = 1.2,
				Transparency = 1,
				Visible = false,
			},
		},

		Name = {
			"Text",
			{
				Size = 13,
				Center = true,
				Outline = true,
				OutlineColor = BLACK,
				Color = WHITE,
				Visible = false,
			},
		},

		Health = {
			"Text",
			{
				Size = 12,
				Center = false,
				Outline = true,
				OutlineColor = BLACK,
				Color = WHITE,
				Visible = false,
			},
		},

		Distance = {
			"Text",
			{
				Size = 12,
				Center = true,
				Outline = true,
				OutlineColor = BLACK,
				Color = WHITE,
				Visible = false,
			},
		},
	}

	local drawings = {}

	for name, definition in pairs(definitions) do
		local drawing, err = newDrawing(
			definition[1],
			definition[2]
		)

		if not drawing then
			for _, created in pairs(drawings) do
				removeDrawing(created)
			end

			warnOnce("Drawing creation", err)

			return false
		end

		drawings[name] = drawing
	end

	drawingsByPlayer[player] = drawings

	stateByPlayer[player] = {
		shown = false,
		health = nil,
		distance = nil,
	}

	return true
end

local function clearAllDrawings()
	for player in pairs(drawingsByPlayer) do
		removePlayerDrawings(player)
	end
end

local function getTracerOrigin(viewport)
	local centerX = viewport.X * 0.5
	local origin = Config.TracerOrigin

	if origin == "Top" then
		return Vector2new(centerX, 0)
	elseif origin == "Center" then
		return Vector2new(centerX, viewport.Y * 0.5)
	end

	return Vector2new(centerX, viewport.Y)
end

local function updatePlayer(player, drawings, state, camera, tracerOrigin, localPosition)
	if destroyed or not Config.ESPEnabled then
		hideDrawings(drawings, state)
		return
	end
	
	if not player or not drawings or not state or not camera then
		if state and drawings then
			hideDrawings(drawings, state)
		end
		return
	end

	local success, result = pcall(function()
		return player.Parent == Players
	end)

	if not success or not result then
		hideDrawings(drawings, state)
		return
	end

	local character = callHook("GetCharacter", player)

	if not character
		or character.Parent == nil
		or callHook("IsEnemy", player) ~= true
		or callHook("IsAlive", character) ~= true then

		hideDrawings(drawings, state)
		return
	end

	local root = callHook("GetRoot", character)
	local head = callHook("GetHead", character)
	local humanoid = callHook("GetHumanoid", character)

	if not root or not head or not humanoid then
		hideDrawings(drawings, state)
		return
	end

	local valid = pcall(function()
		assert(root:IsDescendantOf(character))
		assert(head:IsDescendantOf(character))
		assert(humanoid:IsDescendantOf(character))

		assert(root:IsA("BasePart"))
		assert(head:IsA("BasePart"))
		assert(humanoid:IsA("Humanoid"))
	end)

	if not valid then
		hideDrawings(drawings, state)
		return
	end

	local box = drawings.Box
	local tracer = drawings.Tracer
	local name = drawings.Name
	local health = drawings.Health
	local distanceDrawing = drawings.Distance

	if not box or not tracer or not name
		or not health or not distanceDrawing then
		hideDrawings(drawings, state)
		return
	end

	local drawingsValid = pcall(function()
		local _ = box.Visible
		local _ = tracer.Visible
		local _ = name.Visible
		local _ = health.Visible
		local _ = distanceDrawing.Visible
	end)

	if not drawingsValid then
		hideDrawings(drawings, state)
		return
	end

	-- Projeção protegida
	local rootPosition
	local rootScreen
	local headScreen
	local legScreen

	local projectionValid = pcall(function()
		rootPosition = root.Position

		local rootOnScreen
		rootScreen, rootOnScreen = camera:WorldToViewportPoint(rootPosition)

		if not rootOnScreen or rootScreen.Z <= 0 then
			error("Root fora da tela")
		end

		headScreen = camera:WorldToViewportPoint(
			head.Position + Vector3new(0, 0.5, 0)
		)

		legScreen = camera:WorldToViewportPoint(
			rootPosition - Vector3new(0, 3, 0)
		)

		if headScreen.Z <= 0 or legScreen.Z <= 0 then
			error("Personagem parcialmente atrás da câmera")
		end
	end)

	if not projectionValid then
		hideDrawings(drawings, state)
		return
	end
	
	local height = abs(headScreen.Y - legScreen.Y)

	if height <= 0 or height ~= height then
		hideDrawings(drawings, state)
		return
	end

	local width = height * 0.65

	local boxX = rootScreen.X - width * 0.5
	local boxY = headScreen.Y

	if width <= 0 or width ~= width then
		hideDrawings(drawings, state)
		return
	end

	if Config.ESPBox then
		local success = pcall(function()
			box.Size = Vector2new(width, height)
			box.Position = Vector2new(boxX, boxY)
			box.Color = callHook("GetBoxColor", player) or Config.BoxColor
			setVisible(box, true)
		end)

		if not success then
			hideDrawings(drawings, state)
			return
		end
	else
		setVisible(box, false)
	end

	if Config.ESPTracer then
		local success = pcall(function()
			tracer.From = tracerOrigin
			tracer.To = Vector2new(rootScreen.X, legScreen.Y)
			tracer.Color = callHook("GetTracerColor", player) or Config.TracerColor
			setVisible(tracer, true)
		end)

		if not success then
			hideDrawings(drawings, state)
			return
		end
	else
		setVisible(tracer, false)
	end

	if Config.ESPName then
		local success = pcall(function()
			local displayName = callHook("GetDisplayName", player)
				or player.Name

			if name.Text ~= displayName then
				name.Text = displayName
			end

			name.Position = Vector2new(rootScreen.X, headScreen.Y - 16)
			setVisible(name, true)
		end)

		if not success then
			hideDrawings(drawings, state)
			return
		end
	else
		setVisible(name, false)
	end

	if Config.ESPHealth then
		local success = pcall(function()
			local healthPercent = callHook("GetHealthPercent", character)

			if not isFiniteNumber(healthPercent) then
				healthPercent = 0
			end

			healthPercent = mathClamp(healthPercent, 0, 100)

			if healthPercent ~= state.health then
				state.health = healthPercent
				health.Text = tostring(mathFloor(healthPercent)) .. "%"

				health.Color = Color3fromHSV(
					healthPercent / 100 * 0.33,
					0.9,
					1
				)
			end

			health.Position = Vector2new(boxX + width + 4, headScreen.Y)
			setVisible(health, true)
		end)

		if not success then
			hideDrawings(drawings, state)
			return
		end
	else
		setVisible(health, false)
		state.health = nil
	end

	if Config.ESPDistance then
		local success = pcall(function()
			local distance = 0

			if localPosition then
				distance = mathFloor((localPosition - rootPosition).Magnitude)
			end

			if distance ~= state.distance then
				state.distance = distance
				distanceDrawing.Text = "[" .. tostring(distance) .. " studs]"
			end

			distanceDrawing.Position = Vector2new(
				rootScreen.X,
				legScreen.Y + 2
			)

			setVisible(distanceDrawing, true)
		end)

		if not success then
			hideDrawings(drawings, state)
			return
		end
	else
		setVisible(distanceDrawing, false)
		state.distance = nil
	end

	state.shown = true
end

local hideAllVisible

local function updateESP(camera)
	if destroyed or not Config.ESPEnabled then
		return
	end

	if not camera or typeof(camera) ~= "Instance" or not camera:IsA("Camera") then
		hideAllVisible()
		return
	end

	local viewport = camera.ViewportSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		hideAllVisible()
		return
	end

	local tracerOrigin = getTracerOrigin(viewport)

	local localCharacter = LocalPlayer.Character
	local localRoot = localCharacter
		and Defaults.GetRoot(localCharacter)

	local localPosition = localRoot
		and localRoot.Position

	for player, drawings in pairs(drawingsByPlayer) do
		if destroyed then
			break
		end

		local state = stateByPlayer[player]

		if not state then
			continue
		end

		if player.Parent ~= Players then
			removePlayerDrawings(player)
			continue
		end

		local ok, err = pcall(function()
			updatePlayer(
				player,
				drawings,
				state,
				camera,
				tracerOrigin,
				localPosition
			)
		end)

		if not ok then
			warnOnce(
				"Player update: " .. player.Name,
				err
			)

			hideDrawings(drawings, state)
		end
	end
end

hideAllVisible = function()
	for player, drawings in pairs(drawingsByPlayer) do
		hideDrawings(drawings, stateByPlayer[player])
	end
end

-- Возвращает (success, status): applied, partial или rejected.
-- Первый возвращаемый параметр для существующих вызывающих функций по-прежнему имеет тип boolean.
function ESP.SetConfig(newConfig)
	if destroyed or type(newConfig) ~= "table" then
		return false, "rejected"
	end

	local validOrigins = { Top = true, Center = true, Bottom = true }
	local applied, rejected = 0, 0

	for key, value in pairs(newConfig) do
		local currentValue = Config[key]
		local valid = false

		if currentValue ~= nil then
			if key == "TracerOrigin" then
				valid = type(value) == "string" and validOrigins[value] == true
			elseif key == "BoxColor" or key == "TracerColor" then
				valid = typeof(value) == "Color3"
			elseif type(currentValue) == "boolean" then
				valid = type(value) == "boolean"
			end
		end

		if valid then
			Config[key] = value
			applied += 1
		else
			rejected += 1
		end
	end

	if not Config.ESPEnabled then
		hideAllVisible()
	end

	if applied == 0 then
		return false, "rejected"
	elseif rejected > 0 then
		return true, "partial"
	end

	return true, "applied"
end

function ESP.SetEnabled(enabled)
	if destroyed or type(enabled) ~= "boolean" then
		return false
	end

	Config.ESPEnabled = enabled

	if not Config.ESPEnabled then
		hideAllVisible()
	end

	return true
end

function ESP.SetHook(name, callback)
	if destroyed then
		return false
	end

	return setHook(name, callback)
end

function ESP.ResetHook(name)
	if destroyed or not Defaults[name] then
		return false
	end

	Hooks[name] = Defaults[name]
	return true
end

function ESP.ResetHooks()
	if destroyed then
		return false
	end

	for name, callback in pairs(Defaults) do
		Hooks[name] = callback
	end

	return true
end

function ESP.RefreshPlayers()
	if destroyed then
		return false
	end

	local currentPlayers = Players:GetPlayers()
	local activePlayers = {}

	for _, player in ipairs(currentPlayers) do
		if player ~= LocalPlayer then
			activePlayers[player] = true
			createPlayerDrawings(player)
		end
	end

	for player in pairs(drawingsByPlayer) do
		if not activePlayers[player] then
			removePlayerDrawings(player)
		end
	end

	return true
end

function ESP.Destroy()
	if destroyed then
		return
	end

	destroyed = true
	Config.ESPEnabled = false

	for index = #connections, 1, -1 do
		local connection = connections[index]

		if connection then
			pcall(function()
				connection:Disconnect()
			end)
		end

		connections[index] = nil
	end

	clearAllDrawings()

	table.clear(connections)
	table.clear(stateByPlayer)
	table.clear(Hooks)
	for name, callback in pairs(Defaults) do
		Hooks[name] = callback
	end
	table.clear(warned)

	if Environment.KantHubESPDestroy == ESP.Destroy then
		Environment.KantHubESPDestroy = nil
	end
end

ESP.RefreshPlayers()

connect(Players.PlayerAdded, createPlayerDrawings)
connect(Players.PlayerRemoving, removePlayerDrawings)

connect(RunService.RenderStepped, function()
	if destroyed then
		return
	end

	if not Config.ESPEnabled then
		hideAllVisible()
		return
	end

	local camera = workspace.CurrentCamera
	if not camera then
		hideAllVisible()
		return
	end

	local ok = safeCall("Update", updateESP, camera)
	if not ok then
		hideAllVisible()
	end
end)

Environment.KantHubESPDestroy = ESP.Destroy

return ESP
end;
};
G2L_MODULES[G2L["8"]] = {
Closure = function()
    local script = G2L["8"];local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local globalEnv  = (getgenv and getgenv()) or _G
local mouseMover = mousemoverel or mouse_move

if not (Drawing and Drawing.new) then
	warn("[Aim] Drawing library is not available.")
	return {Config = {},Destroy = function() end}
end

local Aim = {}

Aim.Config = {
	AimbotEnabled = false,
	VisibleCheck = true,
	TeamCheck = false,
	AimbotPart = "Head", -- «Голова» или «Тело»
	SmoothAimbot = 2,
	FOVRadius = 60,
	FOVColor = Color3.fromRGB(255, 255, 255),
	ShowFOV = false,
	Prediction = 0,
	OffsetY = 0,
}

local Config = Aim.Config
local destroyed = false
local connections = {}
local playerList = {}

local Vector2new = Vector2.new
local Vector3new = Vector3.new
local mathmax = math.max
local mathclamp = math.clamp
local mathsqrt = math.sqrt

---------------------------------------------------------------------
-- УПРАВЛЕНИЕ СОЕДИНЕНИЯМИ
---------------------------------------------------------------------

local function connect(signal, callback)
	if destroyed then
		return nil
	end

	if not signal or type(callback) ~= "function" then
		return nil
	end

	local success, connection = pcall(function()
		return signal:Connect(callback)
	end)

	if not success then
		warn("[Aim] Connection error: " .. tostring(connection))
		return nil
	end

	connections[#connections + 1] = connection

	return connection
end


---------------------------------------------------------------------
-- КЭШ ИГРОКА
---------------------------------------------------------------------

local function refreshPlayers(excluded)
	if destroyed then
		return false
	end

	table.clear(playerList)

	local success, players = pcall(function()
		return Players:GetPlayers()
	end)

	if not success then
		warn("[Aim] Player refresh error: " .. tostring(players))
		return false
	end

	for _, player in ipairs(players) do
		if player ~= LocalPlayer
			and player ~= excluded
			and player.Parent == Players then

			playerList[#playerList + 1] = player
		end
	end

	return true
end

---------------------------------------------------------------------
-- ВАЛИДАЦИЯ КОМАНДЫ
---------------------------------------------------------------------
local function isEnemyByTeam(player)
	if not player or player == LocalPlayer then
		return false
	end

	if LocalPlayer.Neutral or player.Neutral then
		return true
	end

	local localTeam = LocalPlayer.Team
	local targetTeam = player.Team

	if not localTeam or not targetTeam then
		return true
	end

	return localTeam ~= targetTeam
end

---------------------------------------------------------------------
-- КРЮЧКИ AIM
---------------------------------------------------------------------
local AimDefaults = {}

function AimDefaults.GetCharacter(player)
	return player.Character
end

function AimDefaults.IsAlive(character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

function AimDefaults.IsEnemy(player)
	if not Config.TeamCheck then
		return true
	end

	return isEnemyByTeam(player)
end

function AimDefaults.GetAimPart(character)
	if Config.AimbotPart == "Head" then
		return character:FindFirstChild("Head")
	end

	return character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("Head")
end

function AimDefaults.GetAimPosition(part)
	local position = part.Position

	if Config.OffsetY ~= 0 then
		position += Vector3new(0, Config.OffsetY, 0)
	end

	if Config.Prediction > 0 then
		position += part.AssemblyLinearVelocity * Config.Prediction
	end

	return position
end

function AimDefaults.GetIgnoreList()
	return { LocalPlayer.Character }
end

local Hooks = table.clone(AimDefaults)

function Aim.SetHook(name, callback)
	if destroyed then
		return false
	end

	if type(name) ~= "string" then
		return false
	end

	if type(callback) ~= "function" then
		return false
	end

	if type(AimDefaults[name]) ~= "function" then
		warn("[Aim] Unknown hook: " .. name)
		return false
	end

	Hooks[name] = callback

	return true
end

function Aim.ResetHook(name)
	if destroyed then
		return false
	end

	if name then
		if type(name) ~= "string" or not AimDefaults[name] then
			return false
		end

		Hooks[name] = AimDefaults[name]
		return true
	end

	Hooks = table.clone(AimDefaults)

	return true
end

local function defuseIsEnemy(player)
	if not player then
		return false
	end

	local localStats = LocalPlayer:FindFirstChild("PlayerStates")
	local localTeam = localStats and localStats:FindFirstChild("Team")

	local targetStats = player:FindFirstChild("PlayerStates")
	local targetTeam = targetStats and targetStats:FindFirstChild("Team")

	return localTeam ~= nil
		and targetTeam ~= nil
		and localTeam.Value ~= targetTeam.Value
end

if game.PlaceId == 112757576021097 then
	Aim.SetHook("IsEnemy", function(player)
		return not Config.TeamCheck or defuseIsEnemy(player)
	end)
end

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.2
FOVCircle.NumSides = 64
FOVCircle.Filled = false
FOVCircle.Transparency = 1
FOVCircle.Visible = false

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true


local function updateRayFilter()
	if destroyed then
		return false
	end

	local success, ignoreList = pcall(Hooks.GetIgnoreList)

	if not success then
		warn("[Aim] Ignore list error: " .. tostring(ignoreList))
		return false
	end

	if type(ignoreList) ~= "table" then
		return false
	end

	local validInstances = {}

	for _, instance in ipairs(ignoreList) do
		if typeof(instance) == "Instance" then
			validInstances[#validInstances + 1] = instance
		end
	end

	local updated, err = pcall(function()
		rayParams.FilterDescendantsInstances = validInstances
	end)

	if not updated then
		warn("[Aim] Ray filter error: " .. tostring(err))
		return false
	end

	return true
end

local function isVisible(camera, aimPosition, character)
	local origin = camera.CFrame.Position
	local result = workspace:Raycast(origin, aimPosition - origin, rayParams)

	return result == nil or result.Instance:IsDescendantOf(character)
end

local function getClosestTarget(camera)
	local radius = Config.FOVRadius
	local bestDistanceSquared = radius * radius
	local bestDelta

	local center = camera.ViewportSize / 2
	local worldToViewport = camera.WorldToViewportPoint
	local visibleCheck = Config.VisibleCheck

	for index = 1, #playerList do
		local player = playerList[index]

		if Hooks.IsEnemy(player) == true then
			local character = Hooks.GetCharacter(player)

			if character and Hooks.IsAlive(character) then
				local part = Hooks.GetAimPart(character)

				if part then
					local aimPosition = Hooks.GetAimPosition(part)
					local screenPosition, onScreen =
						worldToViewport(camera, aimPosition)

					if onScreen and screenPosition.Z > 0 then
						local dx = screenPosition.X - center.X
						local dy = screenPosition.Y - center.Y
						local distanceSquared = dx * dx + dy * dy

						if distanceSquared <= bestDistanceSquared
							and (not visibleCheck
								or isVisible(camera, aimPosition, character)) then

							bestDistanceSquared = distanceSquared
							bestDelta = Vector2new(dx, dy)
						end
					end
				end
			end
		end
	end

	if not bestDelta then
		return nil
	end

	return bestDelta, mathsqrt(bestDistanceSquared)
end

local function updateAim(camera)
	if not mouseMover then
		return
	end

	local delta, distance = getClosestTarget(camera)

	if not delta or distance <= 1.5 then
		return
	end

	local mouseDelta = UserInputService:GetMouseDelta()

	if mouseDelta.Magnitude > 1.2 and mouseDelta:Dot(delta) < 0 then
		return
	end

	local smooth = mathmax(1, Config.SmoothAimbot)

	mouseMover(
		mathclamp(delta.X / smooth, -500, 500),
		mathclamp(delta.Y / smooth, -500, 500)
	)
end

function Aim.GetClosestTarget()
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end

	return getClosestTarget(camera)
end

function Aim.SetEnabled(state)
	Config.AimbotEnabled = state == true
end

function Aim.SetFOVVisible(state)
	Config.ShowFOV = state == true
end


function Aim.Destroy()
	if destroyed then
		return
	end

	destroyed = true

	Config.AimbotEnabled = false
	Config.ShowFOV = false

	for index = #connections, 1, -1 do
		local connection = connections[index]

		if connection then
			pcall(function()
				connection:Disconnect()
			end)
		end

		connections[index] = nil
	end

	table.clear(connections)
	table.clear(playerList)

	pcall(function()
		FOVCircle.Visible = false
		FOVCircle:Remove()
	end)

	Hooks = table.clone(AimDefaults)

	if globalEnv.KantHubAimDestroy == Aim.Destroy then
		globalEnv.KantHubAimDestroy = nil
	end
end

if globalEnv.KantHubAimDestroy then
	pcall(globalEnv.KantHubAimDestroy)
end

refreshPlayers()
updateRayFilter()

connect(Players.PlayerAdded, function()
	refreshPlayers()
end)

connect(Players.PlayerRemoving, function(player)
	refreshPlayers(player)
end)

connect(LocalPlayer.CharacterAdded, function()
	updateRayFilter()
end)

connect(RunService.RenderStepped, function()
	if destroyed then
		return
	end

	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	if Config.ShowFOV then
		FOVCircle.Position = camera.ViewportSize / 2
		FOVCircle.Radius = Config.FOVRadius
		FOVCircle.Color = Config.FOVColor
		FOVCircle.Visible = true
	else
		FOVCircle.Visible = false
	end

	if Config.AimbotEnabled then
		local success, err = pcall(updateAim, camera)
		if not success then
			warn("[Aim] Update error: " .. tostring(err))
		end
	end
end)

globalEnv.KantHubAimDestroy = Aim.Destroy

return Aim
end;
};
G2L_MODULES[G2L["9"]] = {
Closure = function()
    local script = G2L["9"];local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local lp     = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Polichinelos")

local Exercise = { Running = false }

local session = 0
local random  = Random.new()
local track
local pauseConnection

local function stopAnimation()
	if track then
		track:Stop(0.1)
		track = nil
	end
end

local function loadAnimation(activity)
	stopAnimation()
	local humanoid = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	local folder = lp.PlayerScripts:FindFirstChild("Animations")
	local animation = folder and folder:FindFirstChild(activity)
	if animator and animation then
		track = animator:LoadAnimation(animation)
		track.Looped = false
		if activity == "BarraFixa" then
			track.Priority = Enum.AnimationPriority.Action2
		end
	end
end

local function isPaused()
	return lp:GetAttribute("AtividadeFisicaPausada") == true
end

function Exercise.Stop()
	session += 1
	if pauseConnection then
		pauseConnection:Disconnect()
		pauseConnection = nil
	end
	if Exercise.Running then
		Exercise.Running = false
		remote:FireServer("Stop")
	end
	stopAnimation()
end

function Exercise.SetPaused(paused)
	if Exercise.Running then
		remote:FireServer(paused and "Pause" or "Resume")
	end
end

-- config is read while waiting, so interval changes apply while running
-- onAutoStop runs only when the module gives up on its own
function Exercise.Start(activity, config, onAutoStop)
	Exercise.Stop()
	local current = session
	Exercise.Running = true

	local humanoid = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid:UnequipTools() end
	loadAnimation(activity)
	remote:FireServer("Start", activity)

	pauseConnection = lp:GetAttributeChangedSignal("AtividadeFisicaPausada"):Connect(function()
		if isPaused() and track then track:Stop(0.1) end
	end)

	task.spawn(function()
		task.wait(1)
		local failures = 0
		while current == session do
			if lp:GetAttribute("AtividadeFisica") ~= activity then
				failures += 1
				if failures > 5 then break end
				loadAnimation(activity)
				remote:FireServer("Start", activity)
				task.wait(2)
				continue
			end
			failures = 0

			if not isPaused() then
				remote:FireServer("Add")
				if track then track:Play() end
			end

			-- Rolled once per rep, so the random delay stays stable while waiting
			local roll = random:NextNumber(0.8, 1.2)
			local startedAt = os.clock()
			repeat
				task.wait(0.1)
				local interval = config.Interval * (config.Randomize and roll or 1)
			until current ~= session or os.clock() - startedAt >= math.max(interval, 0.5)
		end

		if current == session then
			Exercise.Stop()
			if onAutoStop then onAutoStop() end
		end
	end)
end

return Exercise
end;
};
G2L_MODULES[G2L["a"]] = {
Closure = function()
    local script = G2L["a"];local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService   = game:GetService("TextChatService")

local COOLDOWN = 1

local Chars = {
	Names = { "nemokjk", "157loki", "oboina05", "maxlenke", "davixx13xx", "oespiritosanto" },
}

local lastSend = 0

local function sendChat(message)
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local channels = TextChatService:FindFirstChild("TextChannels")
		local channel = channels and channels:FindFirstChild("RBXGeneral")
		if not channel then return false end
		return (pcall(channel.SendAsync, channel, message))
	end
	local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
	local say = events and events:FindFirstChild("SayMessageRequest")
	if not say then return false end
	return (pcall(say.FireServer, say, message, "All"))
end

function Chars.Send(name, prefix)
	if os.clock() - lastSend < COOLDOWN then return end
	lastSend = os.clock()
	task.spawn(function()
		if not sendChat(prefix .. "char me " .. name) then
			warn("[KantHub] Could not send the chat command.")
		end
	end)
end

return Chars
end;
};
G2L_MODULES[G2L["b"]] = {
Closure = function()
    local script = G2L["b"];-- ModuleScript: Work (client). Passed to UIBuilder as Context.Work.
-- Trash and grass jobs share the same movement code (no interface).
local Players            = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local PromptService      = game:GetService("ProximityPromptService")

local lp = Players.LocalPlayer

local function criarAutoTrabalho()
	local CONFIG = {
		SpeedMultiplier = 1.3,
		ArriveMargin = 0.5,
		WaypointReach = 2.5,
		StuckTime = 1.5,
		TripTimeout = 60,
		MaxRepaths = 8,
		IgnoreTime = 15,
		NomeDaTool = "lixo",      -- lowercase
		EsperaTool = 3,           -- wait for the tool after pickup
		EsperaGrama = 0.2,        -- minimum time on the grass before leaving
		IntervaloTentativa = 1.1,
		LimiteDesativado = 10,    -- give up if the prompt stays disabled
		PassoAnalise = 2,         -- direct route sampling step
		DistanciaPulo = 4,
		IntervaloPulo = 0.06,
		QuedaMaxima = 8,
		IgnorarCortada = 30,
		TentativasGrama = 4,      -- max activations per visit
		EsperaCorte = 2,          -- wait for each activation to be confirmed
		DesativadoCorte = 1.5,    -- disabled this long = already cut
		IgnorarFalhaGrama = 60,
		ToolGrama = "cortador de grama", -- lowercase
		IntervaloAviso = 10,
		AlcanceGrama = 6,         -- used when the prompt range is 0
	}

	local modulo = { ativo = false, modo = nil, estado = "", aoMudar = nil }
	local sessao = 0
	local conexoes = {}
	local ignorados = setmetatable({}, { __mode = "k" })
	local duracaoOriginal = setmetatable({}, { __mode = "k" }) -- HoldDuration before zeroing
	local falhasGrama = setmetatable({}, { __mode = "k" })
	local acelerado, velocidadeNormal
	local ultimoAviso = 0

	local function avisar(estado)
		if modulo.estado == estado then return end
		modulo.estado = estado
		if modulo.aoMudar then modulo.aoMudar() end
	end

	local function restaurarVelocidade()
		if acelerado then
			acelerado.WalkSpeed = velocidadeNormal
			acelerado = nil
		end
	end

	local function obterPersonagem()
		local char = lp.Character
		if not char then return nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not (hum and root and hum.Health > 0) then return nil end
		return char, hum, root
	end

	local function contemLixo(recipiente)
		if not recipiente then return false end
		for _, item in ipairs(recipiente:GetChildren()) do
			if item:IsA("Tool") and item.Name:lower() == CONFIG.NomeDaTool then
				return true
			end
		end
		return false
	end

	local function temLixo()
		return contemLixo(lp.Character) or contemLixo(lp:FindFirstChildOfClass("Backpack"))
	end

	local function instantaneo(item)
		if item:IsA("ProximityPrompt") then
			if duracaoOriginal[item] == nil then duracaoOriginal[item] = item.HoldDuration end
			item.HoldDuration = 0
		end
	end

	local function alcanceGrama(prompt)
		local alcance = prompt.MaxActivationDistance
		return alcance >= 1 and alcance or CONFIG.AlcanceGrama
	end

	local function posicaoDoPrompt(prompt)
		local pai = prompt.Parent
		if not pai then return nil end
		if pai:IsA("Attachment") then return pai.WorldPosition end
		if pai:IsA("BasePart") then return pai.Position end
		if pai:IsA("Model") then return pai:GetPivot().Position end
		local parte = pai:FindFirstChildWhichIsA("BasePart", true)
		return parte and parte.Position
	end

	-- the object is the folder child holding the prompt; in groups, the prompt's parent
	local function objetoDoPrompt(prompt, pasta)
		local topo = prompt
		while topo.Parent and topo.Parent ~= pasta do
			topo = topo.Parent
		end
		local quantos = 0
		for _, item in ipairs(topo:GetDescendants()) do
			if item:IsA("ProximityPrompt") then
				quantos += 1
				if quantos > 1 then break end
			end
		end
		if quantos <= 1 then return topo end
		local pai = prompt.Parent
		return pai:IsA("Attachment") and pai.Parent or pai
	end

	local function visivel(objeto)
		if objeto:IsA("BasePart") and objeto.Transparency < 1 then return true end
		for _, item in ipairs(objeto:GetDescendants()) do
			if item:IsA("BasePart") and item.Transparency < 1 then return true end
		end
		return false
	end

	-- picked = left the folder or became invisible
	local function foiPego(prompt, objeto, pasta)
		return not prompt:IsDescendantOf(pasta)
			or not objeto:IsDescendantOf(pasta)
			or not visivel(objeto)
	end

	local function maisProximo(pasta, soVisiveis)
		local _, _, root = obterPersonagem()
		if not root then return nil end
		local origem, agora = root.Position, os.clock()
		local melhor, menor = nil, math.huge
		for _, prompt in ipairs(pasta:GetDescendants()) do
			if prompt:IsA("ProximityPrompt") and prompt.Enabled and (ignorados[prompt] or 0) <= agora then
				local posicao = posicaoDoPrompt(prompt)
				if posicao then
					local distancia = (posicao - origem).Magnitude
					-- visibility check is expensive: only for possible winners
					if distancia < menor
						and (not soVisiveis or visivel(objetoDoPrompt(prompt, pasta))) then
						melhor, menor = prompt, distancia
					end
				end
			end
		end
		return melhor
	end

	local function distanciaPlana(a, b)
		return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
	end

	local function parametrosRaio()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.RespectCanCollide = true
		params.IgnoreWater = true
		local excluir = {}
		for _, jogador in ipairs(Players:GetPlayers()) do
			if jogador.Character then table.insert(excluir, jogador.Character) end
		end
		params.FilterDescendantsInstances = excluir
		return params
	end

	local function alturaDoPulo(hum)
		if hum.UseJumpPower then
			return hum.JumpPower ^ 2 / (2 * workspace.Gravity)
		end
		return hum.JumpHeight
	end

	local function alturaDosPes(hum, root)
		local pernas = hum.RigType == Enum.HumanoidRigType.R6 and 2 or hum.HipHeight
		return root.Position.Y - root.Size.Y / 2 - pernas
	end

	local function devePular(hum, root, direcao, params)
		if hum.FloorMaterial == Enum.Material.Air then return false end
		local plano = direcao * Vector3.new(1, 0, 1)
		if plano.Magnitude < 0.5 then return false end
		local frente = plano.Unit * math.min(CONFIG.DistanciaPulo, plano.Magnitude)
		local base = Vector3.new(root.Position.X, alturaDosPes(hum, root), root.Position.Z)

		local baixo = workspace:Raycast(base + Vector3.yAxis * 0.6, frente, params)
		if not baixo or baixo.Normal.Y > 0.6 then return false end -- clear or ramp
		local alto = base + Vector3.yAxis * (alturaDoPulo(hum) - 0.3)
		return workspace:Raycast(alto, frente, params) == nil
	end

	-- does the straight line have solid ground and only jumpable obstacles?
	local function rotaDireta(hum, root, alvo, chegada, params)
		local plano = (alvo - root.Position) * Vector3.new(1, 0, 1)
		local total = plano.Magnitude - chegada * 0.6
		if total <= 0 then return true end
		local direcao = plano.Unit
		local pulo = alturaDoPulo(hum) - 0.3
		local chao = alturaDosPes(hum, root)
		local posicao = Vector3.new(root.Position.X, chao, root.Position.Z)

		local andado = 0
		while andado < total do
			local passo = math.min(CONFIG.PassoAnalise, total - andado)
			andado += passo
			local origem = Vector3.new(posicao.X, chao + pulo, posicao.Z)
			if workspace:Raycast(origem, direcao * passo, params) then return false end -- too high
			local abaixo = workspace:Raycast(origem + direcao * passo,
				Vector3.new(0, -(pulo + CONFIG.QuedaMaxima), 0), params)
			if not abaixo then return false end -- hole
			chao = abaixo.Position.Y
			posicao += direcao * passo
		end
		return math.abs(chao - alvo.Y) <= chegada
	end

	local function vigiaTravamento(root)
		local posicao, momento = root.Position, os.clock()
		return function()
			if (root.Position - posicao).Magnitude > 1 then
				posicao, momento = root.Position, os.clock()
				return false
			end
			return os.clock() - momento > CONFIG.StuckTime
		end
	end

	local function vigiaPulo(hum, root, params)
		local proximo = 0
		return function(destino)
			local agora = os.clock()
			if agora < proximo then return end
			proximo = agora + CONFIG.IntervaloPulo
			if devePular(hum, root, destino - root.Position, params) then
				hum.Jump = true
			end
		end
	end

	-- straight line shortcut; pathfinding takes over if stuck
	local function andarDireto(prompt, hum, root, alvo, chegada, params, vivo, limite)
		local travado = vigiaTravamento(root)
		local pular = vigiaPulo(hum, root, params)
		local ultimoMove = 0
		while vivo() and os.clock() < limite do
			if not prompt.Parent or not root.Parent or hum.Health <= 0 then return false end
			if (root.Position - alvo).Magnitude <= chegada then return true end

			local agora = os.clock()
			if agora - ultimoMove >= 1 then
				ultimoMove = agora
				hum:MoveTo(alvo)
			end
			pular(alvo)
			if travado() then return false end
			task.wait()
		end
		return false
	end

	local function andarAte(prompt, hum, root, vivo, insistir, alvoFixo, alcanceFixo)
		local alvo = alvoFixo or posicaoDoPrompt(prompt)
		if not alvo then return false end

		local alcance = alcanceFixo or (insistir and alcanceGrama(prompt)) or prompt.MaxActivationDistance
		local chegada = math.max(alcance - CONFIG.ArriveMargin, 1)
		local desvio = (root.Position - alvo) * Vector3.new(1, 0, 1)
		local lado = desvio.Magnitude > 0.01 and desvio.Unit or Vector3.xAxis
		local destino = alvo + lado * math.min(alcance * 0.6, desvio.Magnitude)
		local limite = os.clock() + CONFIG.TripTimeout
		local params = parametrosRaio()

		if rotaDireta(hum, root, alvo, chegada, params)
			and andarDireto(prompt, hum, root, alvo, chegada, params, vivo, limite) then
			return true
		end

		local caminho = PathfindingService:CreatePath({
			AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4,
		})

		for _ = 1, CONFIG.MaxRepaths do
			if not vivo() or os.clock() >= limite then return false end
			if (root.Position - alvo).Magnitude <= chegada then return true end

			local ok = pcall(caminho.ComputeAsync, caminho, root.Position, destino)
			if not vivo() then return false end
			if not ok or caminho.Status ~= Enum.PathStatus.Success then
				task.wait(0.3)
				continue
			end

			local pontos = caminho:GetWaypoints()
			local indice, indiceAtual, ultimoMove = 2, 0, 0
			local bloqueado = false
			local conexaoBloqueio = caminho.Blocked:Connect(function(i)
				if i >= indice then bloqueado = true end
			end)
			local travado = vigiaTravamento(root)
			local pular = vigiaPulo(hum, root, params)
			local resultado

			while vivo() and not bloqueado and os.clock() < limite do
				if not prompt.Parent or not root.Parent or hum.Health <= 0 then
					resultado = false
					break
				end
				if (root.Position - alvo).Magnitude <= chegada then
					resultado = true
					break
				end

				local ponto = pontos[indice]
				while ponto and distanciaPlana(root.Position, ponto.Position) <= CONFIG.WaypointReach do
					indice += 1
					ponto = pontos[indice]
				end
				local proximo = ponto and ponto.Position or alvo

				local agora = os.clock()
				if indice ~= indiceAtual or agora - ultimoMove >= 1 then
					if indice ~= indiceAtual and ponto and ponto.Action == Enum.PathWaypointAction.Jump then
						hum.Jump = true
					end
					indiceAtual, ultimoMove = indice, agora
					hum:MoveTo(proximo)
				end
				pular(proximo)

				if travado() then
					hum.Jump = true
					break
				end
				task.wait()
			end

			conexaoBloqueio:Disconnect()
			if resultado ~= nil then return resultado end
		end
		if insistir and vivo() then
			warn("[Grass] pathfinding failed (" .. caminho.Status.Name .. "), walking in a straight line")
			return andarDireto(prompt, hum, root, alvo, chegada, params, vivo, os.clock() + 8)
		end
		return false
	end

	-- true: done | false: give up on this target | nil: out of range, walk again
	local function repetirPrompt(prompt, vivo, rotulo, concluiu)
		local tentativas, desativadoDesde = 0, nil
		while vivo() do
			local feito = concluiu(tentativas)
			if feito ~= nil then return feito end
			local _, _, root = obterPersonagem()
			local posicao = posicaoDoPrompt(prompt)
			if not (root and posicao) then return false end
			if (root.Position - posicao).Magnitude > prompt.MaxActivationDistance then return nil end

			if prompt.Enabled then
				desativadoDesde = nil
				tentativas += 1
				avisar(rotulo .. " " .. tentativas .. "x")
				fireproximityprompt(prompt)
			else
				desativadoDesde = desativadoDesde or os.clock()
				if os.clock() - desativadoDesde > CONFIG.LimiteDesativado then return false end
			end
			task.wait(CONFIG.IntervaloTentativa)
		end
		return false
	end

	local function coletar(prompt, pasta, vivo, acao)
		if not prompt:IsDescendantOf(pasta) then return false end
		local objeto = objetoDoPrompt(prompt, pasta)
		return repetirPrompt(prompt, vivo, acao, function(tentativas)
			if acao == "coletando" and temLixo() then return true end
			if foiPego(prompt, objeto, pasta) then
				-- gone before the first try means another player took it
				return tentativas > 0
			end
			return nil
		end)
	end

	local function entregar(prompt, vivo)
		return repetirPrompt(prompt, vivo, "entregando", function()
			if not temLixo() then return true end
			return nil
		end)
	end

	local function marcadaComoCortada(instancia)
		for nome, valor in pairs(instancia:GetAttributes()) do
			local n = nome:lower()
			if valor == true and (n:find("cortad") or n == "cut" or n == "iscut") then
				return true
			end
		end
		return false
	end

	-- part state before cutting, compared afterwards
	local function fotografar(objeto)
		local foto = {}
		local function guardar(item)
			if item:IsA("BasePart") then
				foto[item] = {
					transparencia = item.Transparency,
					volume = item.Size.X * item.Size.Y * item.Size.Z,
					altura = item.Position.Y,
				}
			end
		end
		guardar(objeto)
		for _, item in ipairs(objeto:GetDescendants()) do guardar(item) end
		return foto
	end

	local function gramaMudou(prompt, objeto, pasta, foto)
		if not prompt:IsDescendantOf(pasta) or not objeto:IsDescendantOf(pasta) then
			return true
		end
		if marcadaComoCortada(prompt) or marcadaComoCortada(objeto) then return true end
		for parte, antes in pairs(foto) do
			if not parte:IsDescendantOf(pasta)
				or parte.Transparency - antes.transparencia >= 0.3
				or parte.Size.X * parte.Size.Y * parte.Size.Z < antes.volume * 0.8
				or antes.altura - parte.Position.Y > 1 then
				return true
			end
		end
		return false
	end

	-- odd attempt: fireproximityprompt | even (or on failure): hold the prompt
	local function acionarGrama(prompt, tentativa)
		if tentativa % 2 == 1 then
			local ok, erro = pcall(fireproximityprompt, prompt)
			if ok then return end
			warn("[Grass] fireproximityprompt failed:", erro)
		end
		local duracao = duracaoOriginal[prompt] or 0
		local ok, erro = pcall(function()
			prompt.HoldDuration = duracao
			prompt:InputHoldBegin()
			task.wait(duracao + 0.15)
			prompt:InputHoldEnd()
		end)
		pcall(function() prompt.HoldDuration = 0 end)
		if not ok then warn("[Grass] could not hold the prompt:", erro) end
	end

	local function acharCortador(recipiente)
		if not recipiente then return nil end
		for _, item in ipairs(recipiente:GetChildren()) do
			if item:IsA("Tool") and item.Name:lower():find(CONFIG.ToolGrama, 1, true) then
				return item
			end
		end
		return nil
	end

	local function equiparCortador()
		local char, hum = obterPersonagem()
		if not char then return nil end
		local tool = acharCortador(char)
		if tool then return tool end
		tool = acharCortador(lp:FindFirstChildOfClass("Backpack"))
		if tool then
			hum:EquipTool(tool)
			task.wait(0.3) -- give the game time to enable the prompts
		end
		return tool
	end

	-- true: cut | false: give up on this grass | nil: out of range
	local function cortar(prompt, pasta, vivo)
		if not prompt:IsDescendantOf(pasta) then return false end
		local objeto = objetoDoPrompt(prompt, pasta)
		local foto = fotografar(objeto)

		for tentativa = 1, CONFIG.TentativasGrama do
			if not vivo() then return false end
			if tentativa > 1 and gramaMudou(prompt, objeto, pasta, foto) then return true end

			local _, _, root = obterPersonagem()
			local posicao = posicaoDoPrompt(prompt)
			if not (root and posicao) then return false end
			if (root.Position - posicao).Magnitude > alcanceGrama(prompt) then return nil end
			-- disabled before any try means another player is using it
			if not prompt.Enabled then return tentativa > 1 end

			avisar("cortando " .. tentativa .. "x")
			local tool = equiparCortador()
			if not vivo() then return false end
			-- widen the range only during the activation, then restore it
			local alcanceAntes = prompt.MaxActivationDistance
			prompt.MaxActivationDistance = alcanceGrama(prompt)
			task.wait()
			acionarGrama(prompt, tentativa)
			prompt.MaxActivationDistance = alcanceAntes
			if tool then pcall(tool.Activate, tool) end

			local inicio, desativadoDesde = os.clock(), nil
			while vivo() do
				if gramaMudou(prompt, objeto, pasta, foto) then return true end
				local agora = os.clock()
				if prompt.Enabled then
					desativadoDesde = nil
					if agora - inicio >= CONFIG.EsperaCorte then break end
				else
					desativadoDesde = desativadoDesde or agora
					if agora - desativadoDesde >= CONFIG.DesativadoCorte then return true end
					-- cap for a prompt that keeps flickering
					if agora - inicio >= CONFIG.EsperaCorte + CONFIG.DesativadoCorte then break end
				end
				task.wait(0.1)
			end
		end

		if vivo() then
			warn("[Grass] cut not confirmed:", prompt:GetFullName())
		end
		return false
	end

	-- with "pasta" confirms pickup or cut; without it (trash bin) confirms delivery
	local function interagir(prompt, vivo, pasta, acao)
		local _, hum, root = obterPersonagem()
		if not root then return false end

		acelerado, velocidadeNormal = hum, hum.WalkSpeed
		local base = velocidadeNormal
		local grama = acao == "cortando"
		if grama then
			local posicao = posicaoDoPrompt(prompt)
			print(string.format("[Grass] distance: %.1f | range: %.1f | speed: %.1f | anchored: %s | sitting: %s",
				posicao and (posicao - root.Position).Magnitude or -1, prompt.MaxActivationDistance,
				velocidadeNormal, tostring(root.Anchored), tostring(hum.Sit)))
			-- some games zero the speed when the tool is equipped
			if base < 1 then base = game:GetService("StarterPlayer").CharacterWalkSpeed end
		end
		hum.WalkSpeed = base * CONFIG.SpeedMultiplier
		local ok, chegou = pcall(andarAte, prompt, hum, root, vivo, grama)
		-- if the session ended, parar() already restored the speed
		if not vivo() then return false end
		restaurarVelocidade()

		if not ok then warn("[AutoWork]", chegou) end
		if grama then print("[Grass] reached the target:", ok and chegou == true) end
		if ok and chegou then
			local resultado
			if acao == "cortando" then
				resultado = cortar(prompt, pasta, vivo)
			elseif pasta then
				resultado = coletar(prompt, pasta, vivo, acao)
			else
				resultado = entregar(prompt, vivo)
			end
			if resultado ~= false then return resultado == true end
		end
		if vivo() then ignorados[prompt] = os.clock() + CONFIG.IgnoreTime end
		return false
	end

	function modulo.parar()
		if not modulo.ativo then return end
		modulo.ativo, modulo.modo = false, nil
		sessao += 1
		for _, conexao in ipairs(conexoes) do conexao:Disconnect() end
		table.clear(conexoes)
		restaurarVelocidade()
		local _, hum, root = obterPersonagem()
		if root then hum:MoveTo(root.Position) end
		avisar("")
	end

	local function procurarPasta(...)
		local pasta = workspace:FindFirstChild("Map")
		for _, nome in ipairs({ "Sistemas", "Jobs", ... }) do
			pasta = pasta and pasta:FindFirstChild(nome)
		end
		return pasta
	end

	-- holding the tool: deliver; otherwise: collect
	local function cicloLixo(vivo, lixos, lixeiras)
		local carregando = temLixo()
		local prompt = maisProximo(carregando and lixeiras or lixos, not carregando)
		if not prompt then
			avisar("procurando")
			task.wait(1)
		elseif carregando then
			avisar("entregando")
			interagir(prompt, vivo)
		else
			avisar("coletando")
			if interagir(prompt, vivo, lixos, "coletando") then
				local limite = os.clock() + CONFIG.EsperaTool
				while vivo() and not temLixo() and os.clock() < limite do
					task.wait(0.1)
				end
			end
		end
	end

	local function diagnosticar(gramas, tool)
		if os.clock() - ultimoAviso < CONFIG.IntervaloAviso then return end
		ultimoAviso = os.clock()
		local total, desativados, invisiveis, pausados = 0, 0, 0, 0
		for _, prompt in ipairs(gramas:GetDescendants()) do
			if prompt:IsA("ProximityPrompt") then
				total += 1
				if not prompt.Enabled then
					desativados += 1
				elseif (ignorados[prompt] or 0) > os.clock() then
					pausados += 1
				elseif not visivel(objetoDoPrompt(prompt, gramas)) then
					invisiveis += 1
				end
			end
		end
		warn(string.format(
			"[Grass] nothing to cut | mower: %s | prompts: %d | disabled: %d | invisible: %d | ignored: %d",
			tool and tool.Name or "not found", total, desativados, invisiveis, pausados))
	end

	local function posicaoDaGrama(objeto)
		if objeto:IsA("BasePart") then return objeto.Position end
		if objeto:IsA("Model") then return objeto:GetPivot().Position end
		return nil
	end

	local function listarGramas(pasta, lista)
		for _, item in ipairs(pasta:GetChildren()) do
			if item:IsA("BasePart") or item:IsA("Model") then
				table.insert(lista, item)
			elseif item:IsA("Folder") then
				listarGramas(item, lista)
			end
		end
		return lista
	end

	-- no prompt: walk onto the grass and activate the mower
	local function cortarPassando(vivo, gramas, tool)
		local _, hum, root = obterPersonagem()
		if not root then task.wait(1) return end

		local lista = listarGramas(gramas, {})
		local alvoGrama, menor = nil, math.huge
		for _, objeto in ipairs(lista) do
			if (ignorados[objeto] or 0) <= os.clock() and visivel(objeto) then
				local distancia = distanciaPlana(root.Position, posicaoDaGrama(objeto))
				if distancia < menor then alvoGrama, menor = objeto, distancia end
			end
		end

		if not (alvoGrama and tool) then
			avisar(tool and "procurando" or "sem cortador")
			if os.clock() - ultimoAviso >= CONFIG.IntervaloAviso then
				ultimoAviso = os.clock()
				warn(string.format("[Grass] no target | mower: %s | grass: %d | folder items: %d",
					tool and tool.Name or "not found", #lista, #gramas:GetChildren()))
			end
			task.wait(1)
			return
		end

		avisar("cortando")
		print(string.format("[Grass] going to %s (%s), distance %.1f",
			alvoGrama:GetFullName(), alvoGrama.ClassName, menor))
		local foto = fotografar(alvoGrama)
		local posicao = posicaoDaGrama(alvoGrama)
		local alvo = Vector3.new(posicao.X, root.Position.Y, posicao.Z)

		acelerado, velocidadeNormal = hum, hum.WalkSpeed
		local base = velocidadeNormal
		if base < 1 then base = game:GetService("StarterPlayer").CharacterWalkSpeed end
		hum.WalkSpeed = base * CONFIG.SpeedMultiplier
		local ok, chegou = pcall(andarAte, alvoGrama, hum, root, vivo, true, alvo, 4)
		if not vivo() then return end
		restaurarVelocidade()
		if not ok then warn("[Grass]", chegou) end

		local cortada = false
		if ok and chegou then
			local limite = os.clock() + CONFIG.EsperaCorte * 2
			while vivo() and not cortada and os.clock() < limite do
				tool = equiparCortador()
				if tool then pcall(tool.Activate, tool) end
				task.wait(0.4)
				cortada = gramaMudou(alvoGrama, alvoGrama, gramas, foto)
			end
		end
		if not vivo() then return end
		print("[Grass] arrived:", ok and chegou == true, "| cut confirmed:", cortada)
		ignorados[alvoGrama] = os.clock() + (cortada and CONFIG.IgnorarCortada or CONFIG.IgnorarFalhaGrama)
	end

	local function cicloGrama(vivo, gramas)
		local tool = equiparCortador()
		if not vivo() then return end
		if not gramas:FindFirstChildWhichIsA("ProximityPrompt", true) then
			cortarPassando(vivo, gramas, tool)
			return
		end
		local prompt = maisProximo(gramas, true)
		if not prompt then
			avisar(tool and "procurando" or "sem cortador")
			diagnosticar(gramas, tool)
			task.wait(1)
			return
		end
		avisar("cortando")
		if interagir(prompt, vivo, gramas, "cortando") then
			falhasGrama[prompt] = nil
			ignorados[prompt] = os.clock() + CONFIG.IgnorarCortada
			task.wait(CONFIG.EsperaGrama)
		elseif vivo() then
			-- definitive failure, or out of range 3 times: skip it for a while
			falhasGrama[prompt] = (falhasGrama[prompt] or 0) + 1
			if (ignorados[prompt] or 0) > os.clock() or falhasGrama[prompt] >= 3 then
				falhasGrama[prompt] = nil
				ignorados[prompt] = os.clock() + CONFIG.IgnorarFalhaGrama
			end
		end
	end

	-- modo: "lixo" or "grama"; returns false if the folders do not exist
	function modulo.iniciar(modo)
		local ciclo, pastaA, pastaB
		if modo == "lixo" then
			ciclo = cicloLixo
			pastaA = procurarPasta("Recolher Lixo", "Lixos")
			pastaB = procurarPasta("Recolher Lixo", "Lixeiras")
			if not (pastaA and pastaB) then return false end
		else
			ciclo = cicloGrama
			pastaA = procurarPasta("Cortar Grama", "Gramas")
			if not pastaA then return false end
		end

		modulo.parar()
		modulo.ativo, modulo.modo = true, modo
		sessao += 1
		local minha = sessao
		local function vivo() return minha == sessao end

		for _, pasta in ipairs({ pastaA, pastaB }) do
			for _, item in ipairs(pasta:GetDescendants()) do instantaneo(item) end
			table.insert(conexoes, pasta.DescendantAdded:Connect(instantaneo))
		end
		table.insert(conexoes, PromptService.PromptShown:Connect(instantaneo))

		task.spawn(function()
			while vivo() do
				ciclo(vivo, pastaA, pastaB)
				task.wait(0.1)
			end
		end)
		return true
	end

	return modulo
end

return criarAutoTrabalho()
end;
};
G2L_MODULES[G2L["d"]] = {
Closure = function()
    local script = G2L["d"];local Loader = {}

local URL          = "https://raw.githubusercontent.com/Crack-rbx/KantHub/c095b5d232e4d14f7e93317058d61303f760f644/Modules/UI-Engine.lua"
local RETRY_DELAY  = 0.75
local MAX_ATTEMPTS = 3

local Cache     = nil
local Loading   = false
local LastError = nil

local function fetchSource()
	local lastErr
	for attempt = 1, MAX_ATTEMPTS do
		local ok, body = pcall(game.HttpGet, game, URL, true)
		if ok and type(body) == "string" and #body > 0 then return body end
		lastErr = ok and "empty response" or tostring(body)
		if attempt < MAX_ATTEMPTS then task.wait(RETRY_DELAY * attempt)end end
	return nil,("Failed to download the file after %d attempts: %s"):format(MAX_ATTEMPTS,
		tostring(lastErr))
end

local function compileAndRun(source)
	local chunk, compileErr = loadstring(source, "=UIEngine")
	if not chunk then return nil, "Compilation error:" .. tostring(compileErr)end
	local ok, result = xpcall(chunk, function(err)return debug.traceback(tostring(err), 2)end)
	if not ok then return nil, "Error while running:" .. tostring(result)end
	if result == nil then return nil, "The file did not return a valid Engine"end
	return result
end

function Loader:Load(force)
	if Cache ~= nil and not force then return Cache end

	-- предотвращает повторные загрузки, если функция Load() вызывается параллельно
	if Loading then while Loading do task.wait()
		end return Cache, (Cache == nil) and LastError or nil end

	Loading = true
	LastError = nil

	local engine, err
	local source, fetchErr = fetchSource()
	
	if source then engine, err = compileAndRun(source)
	else err = fetchErr end
	if engine ~= nil then Cache = engine
	else LastError = err end

	Loading = false
	return engine, err
end

return Loader
end;
};
G2L_MODULES[G2L["e"]] = {
Closure = function()
    local script = G2L["e"];local UIBuilder = {}

local State = {
	Initializing = false,
	Initialized  = false,

	UI      = nil,
	Window  = nil,
	Config  = nil,
	Tabs    = nil,
	Context = nil, -- { GetMovement = function, Others, Exercise, Work, Chars = modules }
}

---------------------------------------------------------------------
-- UTILITIES
---------------------------------------------------------------------
local function SafeCall(label, callback, ...)
	if type(callback) ~= "function" then
		return false, ("Invalid callback: %s"):format(tostring(label))
	end

	local results = table.pack(pcall(callback, ...))

	if not results[1] then
		local err = tostring(results[2])
		warn(("[UIBuilder] %s failed: %s"):format(label, err))
		return false, err
	end

	return true, table.unpack(results, 2, results.n)
end

local function ValidateTable(value, name)
	if type(value) ~= "table" then
		return false, ("%s must be a table"):format(name)
	end
	return true
end

local function GetOptionalMethod(object, methodName)
	if type(object) ~= "table" then
		return nil
	end

	local method = object[methodName]
	if type(method) == "function" then
		return method
	end

	return nil
end

-- Calls a method on the Movement class instance (with self), if the instance exists.
local function CallMovement(methodName, label, ...)
	local context = State.Context
	local movement = context and context.GetMovement and context.GetMovement()

	if not movement or type(movement[methodName]) ~= "function" then
		return false
	end

	return SafeCall(label, movement[methodName], movement, ...)
end

-- Calls a method from the Others module (Fullbright / AntiAFK), using self.
local function CallOthers(methodName, label, ...)
	local context = State.Context
	local others = context and context.Others

	if not others or type(others[methodName]) ~= "function" then
		return false
	end

	return SafeCall(label, others[methodName], others, ...)
end

-- Calls a plain function (no self) from the Exercise, Work or Chars module.
local function CallModule(moduleName, functionName, ...)
	local module = State.Context and State.Context[moduleName]

	if not module or type(module[functionName]) ~= "function" then
		return false
	end

	return SafeCall(moduleName .. "." .. functionName, module[functionName], ...)
end

---------------------------------------------------------------------
-- VALIDATION
---------------------------------------------------------------------
local function ValidateDependencies(UI, window, Config)
	local valid, err

	valid, err = ValidateTable(UI, "UI")
	if not valid then return false, err end

	valid, err = ValidateTable(Config, "Config")
	if not valid then return false, err end

	if not window then
		return false, "Window is unavailable"
	end

	if type(window.CreateTab) ~= "function" then
		return false, "Window does not expose CreateTab"
	end

	return true
end

---------------------------------------------------------------------
-- ADAPTER: converts UIBuilder calls into the engine's real API
-- (Tab: CreateToggle / CreateDropdown / CreateSlider / CreateColorpicker / CreateKeybind)
---------------------------------------------------------------------
local function BuildHelpers()
	local H = {}

	function H.Toggle(tab, label, config, key, onChange)
		return tab:CreateToggle(label, config[key] == true, function(value)
			config[key] = value
			if onChange then onChange(value) end
		end)
	end

	function H.Dropdown(tab, title, subtitle, options, config, key, onChange)
		return tab:CreateDropdown(title, subtitle, options, config[key], function(value)
			config[key] = value
			if onChange then onChange(value) end
		end)
	end

	function H.Slider(tab, title, subtitle, minVal, maxVal, config, key, step, onChange)
		return tab:CreateSlider(title, subtitle, minVal, maxVal, config[key], function(value)
			config[key] = value
			if onChange then onChange(value) end
		end, step)
	end

	function H.Color(tab, title, subtitle, config, key, onChange)
		return tab:CreateColorpicker(title, subtitle, config[key], function(value)
			config[key] = value
			if onChange then onChange(value) end
		end)
	end

	function H.Keybind(tab, title, subtitle, defaultKey, onChange)
		return tab:CreateKeybind(title, subtitle, defaultKey, onChange)
	end

	return H
end

---------------------------------------------------------------------
-- TABS
---------------------------------------------------------------------
local function CreateOverlayTab(UI, window, Config)
	local tab = window:CreateTab("ESP")
	local config = Config.ESP

	tab:CreateSection("Control")

	UI.Toggle(tab, "Enable ESP",            config, "ESPEnabled")
	UI.Toggle(tab, "Enable Bounding Boxes", config, "ESPBox")
	UI.Toggle(tab, "Enable Tracers",        config, "ESPTracer")

	tab:CreateSection("Settings")

	UI.Dropdown(
		tab,
		"Tracer Origin",
		"Choose where tracers originate from on the screen.",
		{ "Top", "Center", "Bottom" },
		config,
		"TracerOrigin"
	)

	UI.Toggle(tab, "Show Player Names", config, "ESPName")
	UI.Toggle(tab, "Show Health",       config, "ESPHealth")
	UI.Toggle(tab, "Show Distance",     config, "ESPDistance")
	UI.Toggle(tab, "Enable Team Check", config, "TeamCheck")

	UI.Color(tab, "Bounding Box Color", "Set the color of player bounding boxes.", config, "BoxColor")
	UI.Color(tab, "Tracer Color",       "Set the color of player tracers.",       config, "TracerColor")

	return tab
end

local function CreateAimTab(UI, window, Config)
	local tab = window:CreateTab("Aimbot")
	local config = Config.Aimbot

	tab:CreateSection("Control")

	UI.Toggle(tab, "Enable Aimbot",    config, "AimbotEnabled")
	UI.Toggle(tab, "Enable Team Check", config, "TeamCheck")

	UI.Toggle(tab, "Visibility Check", config, "VisibleCheck")
	
	tab:CreateSection("Settings")

	UI.Dropdown(
		tab,
		"Target Part",
		"Choose which body part to prioritize when selecting a target.",
		{ "Head", "Body" },
		config,
		"AimbotPart"
	)

	UI.Slider(
		tab,
		"Smoothness",
		"Adjust how smoothly aiming transitions toward the selected target.",
		1, 20,
		config,
		"SmoothAimbot",
		1
	)

	UI.Slider(
		tab,
		"FOV Radius",
		"Adjust the radius of the field-of-view detection area.",
		20, 400,
		config,
		"FOVRadius",
		1
	)

	UI.Toggle(tab, "Show FOV Indicator", config, "ShowFOV")

	return tab
end

local function notify(window, kind: string, title: string, content: string?)
	window:Notify({ Type = kind, Title = title, Content = content, Duration = 3 })
end

local function CreateExercisesTab(UI, window, Config)
	local tab = window:CreateTab("Exercises")

	Config.Exercises = Config.Exercises or {}
	local config = Config.Exercises

	--// Default configuration
	config.Activity  = config.Activity or "Jumping Jacks"
	config.Interval  = tonumber(config.Interval) or 1.5
	config.Randomize = config.Randomize == true
	-- Toggles do not fire on creation, so nothing is running yet
	config.Enabled   = false
	config.Paused    = false

	--// Available activities
	local ACTIVITIES = {
		["Jumping Jacks"] = "Polichinelos",
		["Push-ups"]      = "Flexões",
		["Pull-ups"]      = "BarraFixa",
	}

	local OPTIONS = { "Jumping Jacks", "Push-ups", "Pull-ups" }

	local RESTART_DELAY = 0.35

	if not ACTIVITIES[config.Activity] then
		config.Activity = OPTIONS[1]
	end

	-- Handles are assigned below; the controller needs them
	local status, enabledToggle, pausedToggle
	local pendingRestart: thread? = nil

	local function refreshStatus()
		if not config.Enabled then
			status.Set("Stopped")
			return
		end

		status.Set(string.format("%s: %s every %.1fs%s",
			config.Paused and "Paused" or "Running",
			config.Activity,
			config.Interval,
			config.Randomize and " (±20%)" or ""
			))
	end

	local function cancelRestart()
		if pendingRestart then
			task.cancel(pendingRestart)
			pendingRestart = nil
		end
	end

	--// Resets state and visuals without touching the module
	local function markStopped()
		cancelRestart()
		config.Enabled = false
		config.Paused  = false
		-- Handles use dot calls: ":Set" would pass the handle as the value
		enabledToggle.Set(false)
		pausedToggle.Set(false)
		refreshStatus()
	end

	local function stop()
		CallModule("Exercise", "Stop")
		markStopped()
	end

	local function start(): boolean
		CallModule("Work", "parar")
		window.State:Set("activity", "Exercise")

		local function onAutoStop()
			markStopped()
			notify(window, "Warning", "Exercise interrupted", "The server stopped responding to it.")
		end

		local ok = CallModule("Exercise", "Start", ACTIVITIES[config.Activity], config, onAutoStop)
		if not ok then
			notify(window, "Error", "Could not start exercise", config.Activity)
			return false
		end

		if config.Paused then
			CallModule("Exercise", "SetPaused", true)
		end

		return true
	end

	-- Only an activity change needs a restart
	local function scheduleRestart()
		refreshStatus()
		if not config.Enabled then
			return
		end

		cancelRestart()
		pendingRestart = task.delay(RESTART_DELAY, function()
			pendingRestart = nil
			if config.Enabled and not start() then
				stop()
			end
		end)
	end

	status = tab:CreateParagraph("Status", "Stopped")

	tab:CreateSection("Control")

	enabledToggle = tab:CreateToggle("Auto Exercise", false, function(enabled)
		if not enabled then
			stop()
			notify(window, "Info", "Exercise stopped")
			return
		end

		config.Enabled = true
		if start() then
			refreshStatus()
			notify(window, "Success", "Exercise started", config.Activity)
		else
			stop()
		end
	end)

	pausedToggle = tab:CreateToggle("Pause", false, function(paused)
		if paused and not config.Enabled then
			pausedToggle.Set(false)
			notify(window, "Warning", "Nothing to pause", "Enable Auto Exercise first.")
			return
		end

		config.Paused = paused
		if config.Enabled then
			CallModule("Exercise", "SetPaused", paused)
		end
		refreshStatus()
	end)

	tab:CreateSection("Settings")

	tab:CreateDropdown("Activity", "Exercise to perform.", OPTIONS, config.Activity, function(value)
		config.Activity = value
		scheduleRestart()
	end)

	tab:CreateSlider("Interval", "Seconds between reps.", 0.5, 10, config.Interval, function(value)
		-- The running module reads this from the same table
		config.Interval = value
		refreshStatus()
	end, 0.1)

	tab:CreateToggle("Randomize Interval (±20%)", config.Randomize, function(value)
		-- The running module reads this from the same table
		config.Randomize = value
		refreshStatus()
	end)

	window.State:Subscribe("activity", function(activity)
		if activity == "Job" and config.Enabled then
			markStopped()
		end
	end)

	return tab
end

local function CreateJobsTab(UI, window, Config)
	local tab = window:CreateTab("Jobs")

	Config.Jobs = Config.Jobs or {}
	local config = Config.Jobs

	--// The dropdown does not fire on creation, so no job is running yet
	config.Job = "None"

	local MODES = {
		["Trash Collection"] = "lixo",
		["Grass Cutting"]    = "grama",
	}

	local OPTIONS = { "None", "Trash Collection", "Grass Cutting" }

	local status, jobDropdown

	local function stop()
		CallModule("Work", "parar")
		config.Job = "None"
		status.Set("Stopped")
	end

	local function start(job)
		-- Stop conflicting modules and let the Exercises tab update itself
		CallModule("Exercise", "Stop")
		window.State:Set("activity", "Job")

		local ok, started = CallModule("Work", "iniciar", MODES[job])

		if not ok or not started then
			notify(window, "Error", "Could not start job", "Job folders were not found on the map.")
			jobDropdown.Set("None")
			return
		end

		config.Job = job
		status.Set("Running: " .. job)
		notify(window, "Success", "Job started", job)
	end

	status = tab:CreateParagraph("Status", "Stopped")

	jobDropdown = tab:CreateDropdown(
		"Active Job",
		"Stops the current exercise.",
		OPTIONS,
		"None",
		function(job)
			if job == "None" then
				stop()
			else
				start(job)
			end
		end
	)

	window.State:Subscribe("activity", function(activity)
		if activity == "Exercise" and config.Job ~= "None" then
			jobDropdown.Set("None")
		end
	end)

	return tab
end

local function CreateCharsTab(UI, window, Config)
	local tab = window:CreateTab("Chars")

	Config.Chars = Config.Chars or {}
	local config = Config.Chars

	config.Prefix   = config.Prefix or ";"
	config.Selected = config.Selected or "Select..."

	local PREFIXES      = { ";", ":", "!", "/", "." }
	local SEND_COOLDOWN = 1

	local chars = State.Context and State.Context.Chars
	local names = chars and chars.Names or {}

	if not table.find(names, config.Selected) then
		config.Selected = "Select..."
	end

	local status
	local lastSend = 0

	local function refreshStatus()
		status.Set(config.Selected == "Select..."
			and "Pick a character below."
			or ("Ready: " .. config.Selected .. " (prefix " .. config.Prefix .. ")"))
	end

	status = tab:CreateParagraph("Selection", "")

	-- Selecting only marks the name; sending is explicit and repeatable
	local sendButton = tab:CreateButton("Send Command", "Sends it in chat.", function()
		if config.Selected == "Select..." then
			notify(window, "Warning", "No character selected")
			return
		end

		if os.clock() - lastSend < SEND_COOLDOWN then
			return
		end
		lastSend = os.clock()

		if CallModule("Chars", "Send", config.Selected, config.Prefix) then
			notify(window, "Success", "Command sent", config.Selected)
		else
			notify(window, "Error", "Command failed", config.Selected)
		end
	end)
	sendButton.Text = "Send"

	tab:CreateList({
		Title    = "Character",
		Items    = names,
		Default  = config.Selected,
		Search   = true,
		Callback = function(name)
			config.Selected = name or "Select..."
			refreshStatus()
		end,
	})

	tab:CreateDropdown("Command Prefix", "Used by the chat command.", PREFIXES, config.Prefix, function(prefix)
		config.Prefix = prefix
		refreshStatus()
	end)

	refreshStatus()

	return tab
end

local function CreateSettingsTab(UI, window, Config)
	local tab = window:CreateTab("Settings")

	Config.Settings = Config.Settings or {}
	local config = Config.Settings

	-- Without this the keybind would show "P" while the menu still uses RightControl
	if typeof(config.MenuKey) ~= "EnumItem" then
		config.MenuKey = Enum.KeyCode.RightControl
	end

	-- The keybind callback only fires on rebind, so apply the saved key now
	local function applyMenuKey(key: Enum.KeyCode): boolean
		local windowReference = State.Window or window
		local setMenuKey = GetOptionalMethod(windowReference, "SetMenuKey")
		if not setMenuKey then
			warn("[KantHub] UI window does not expose SetMenuKey.")
			return false
		end

		SafeCall("Update menu key", setMenuKey, windowReference, key)
		return true
	end

	applyMenuKey(config.MenuKey)

	local function addFeatureToggle(title: string, key: string, module: string, label: string)
		UI.Toggle(tab, title, config, key, function(enabled)
			config[key] = enabled
			CallOthers(module, label .. " toggle", enabled)
			notify(window, "Info", label .. (enabled and " enabled" or " disabled"))
		end)
	end

	tab:CreateSection("Gameplay")
	addFeatureToggle("Fullbright", "Fullbright", "Fullbright", "Fullbright")
	addFeatureToggle("Anti-AFK", "AntiAFK", "AntiAFK", "Anti-AFK")

	tab:CreateSection("Interface")
	UI.Keybind(
		tab,
		"Menu Toggle Key",
		"Click, then press a key. Esc cancels.",
		config.MenuKey,
		function(key)
			config.MenuKey = key
			if applyMenuKey(key) then
				notify(window, "Success", "Menu key updated", key.Name)
			end
		end
	)

	return tab
end

local function CreateCreditsTab(window)
	local tab = window:CreateTab("Credits")

	local function addLink(title: string, url: string)
		local button = tab:CreateButton(title, (url:gsub("^https://", "")), function()
			if typeof(setclipboard) == "function" and pcall(setclipboard, url) then
				notify(window, "Success", "Link copied", url)
			else
				notify(window, "Info", title, url)
			end
		end)
		button.Text = "Copy"
	end

	tab:CreateCard(
		"Credits",
		"This hub was carefully crafted to deliver a smooth, reliable, and consistent user experience."
			.. "\n\nDeveloped by Crack-RBX and TavssDev."
			.. "\n• Crack-RBX: UI design and integration."
			.. "\n• TavssDev: Core development."
	)

	tab:CreateSection("Official Sources")
	addLink("ScriptBlox Profile", "https://scriptblox.com/u/CrackRBX")
	addLink("RScript Profile", "https://rscripts.net/@crackrbx")
	addLink("GitHub Repository", "https://github.com/Crack-rbx/KantHub/")

	return tab
end

local function Build(UI, window, Config)
	-- one statement per tab keeps the on-screen order deterministic
	local tabs = {}
	tabs.ESP       = CreateOverlayTab(UI, window, Config)
	tabs.Aimbot    = CreateAimTab(UI, window, Config)
	tabs.Exercises = CreateExercisesTab(UI, window, Config)
	tabs.Jobs      = CreateJobsTab(UI, window, Config)
	tabs.Chars     = CreateCharsTab(UI, window, Config)
	tabs.Settings  = CreateSettingsTab(UI, window, Config)
	tabs.Credits   = CreateCreditsTab(window)
	return tabs
end

---------------------------------------------------------------------
-- PUBLIC API
---------------------------------------------------------------------
-- Returns (true, tabs) on success or (false, message) on failure.
function UIBuilder.Init(UI, window, Config, Context)
	if State.Initialized then
		return true, State.Tabs
	end

	if State.Initializing then
		return false, "UIBuilder is already initializing"
	end

	State.Initializing = true

	local valid, err = ValidateDependencies(UI, window, Config)
	if not valid then
		State.Initializing = false
		return false, err
	end

	State.Context = Context or {}
	State.Window  = window

	local helpers = BuildHelpers()

	local success, tabs = SafeCall("Interface construction", Build, helpers, window, Config)

	State.Initializing = false

	if not success then
		State.Window = nil
		return false, tabs
	end

	State.UI          = helpers
	State.Config      = Config
	State.Tabs        = tabs
	State.Initialized = true

	return true, tabs
end

function UIBuilder.IsInitialized()
	return State.Initialized
end

function UIBuilder.GetTabs()
	return State.Tabs
end

function UIBuilder.Reset()
	CallModule("Exercise", "Stop")
	CallModule("Work", "parar")

	State.Initialized  = false
	State.Initializing = false

	State.UI      = nil
	State.Window  = nil
	State.Config  = nil
	State.Tabs    = nil
	State.Context = nil

	return true
end

return UIBuilder
end;
};
-- StarterGui.Brazilian-Army.Scripts.Loader
local function C_3()
local script = G2L["3"];
	---------------------------------------------------------------------
	-- SERVICES
	---------------------------------------------------------------------
	local Players = game:GetService("Players")
	
	local LocalPlayer = Players.LocalPlayer
	local ScreenGui = script.Parent.Parent
	
	---------------------------------------------------------------------
	-- FOLDERS
	---------------------------------------------------------------------
	local ModulesFolder = ScreenGui:WaitForChild("Modules")
	local UIModules     = ModulesFolder:WaitForChild("UI Modules")
	local FuncModules   = ModulesFolder:WaitForChild("Functions Modules")
	
	---------------------------------------------------------------------
	-- CONFIGURATION
	---------------------------------------------------------------------
	local Config = {
		Settings = {
			Fullbright = false,
			AntiAFK = false,
			MenuKey = Enum.KeyCode.RightControl,
		},
	
		ESP = {
			ESPEnabled = false,
			ESPName = false,
			ESPBox = false,
			ESPTracer = false,
			ESPHealth = false,
			ESPDistance = false,
	
			TeamCheck = false,
			TracerOrigin = "Bottom",
	
			BoxColor = Color3.fromRGB(255, 255, 255),
			TracerColor = Color3.fromRGB(255, 255, 255),
		},
	
		Aimbot = {
			AimbotEnabled = false,
			VisibleCheck = true,
			TeamCheck = false,
			AimbotPart = "Head",
	
			SmoothAimbot = 2,
			FOVRadius = 60,
			FOVColor = Color3.fromRGB(255, 255, 255),
			ShowFOV = false,
	
			Prediction = 0,
			OffsetY = 0,
		},
	
		Fly = {
			FLY_ENABLE = false,
			FLY_SPEED = 50,
			SPRINT_MULTIPLIER = 2.5,
	
			ASCEND_KEY = Enum.KeyCode.Space,
			DESCEND_KEY = Enum.KeyCode.LeftControl,
			TOGGLE_KEY = Enum.KeyCode.F,
		},
	
		Noclip = {
			NoclipEnabled = false,
		},
		
		Exercises = {
			Activity = "Jumping Jacks",
			Interval = 1.5,
			Randomize = false,
		},
	
		Jobs = {},
	
		Chars = {
			Prefix = ";",
		}
	}
	
	---------------------------------------------------------------------
	-- RUNTIME STATE
	---------------------------------------------------------------------
	local State = {
		Initializing = false,
		Initialized = false,
		Destroyed = false,
	
		Engine = nil,
		Window = nil,
		Tabs = nil,
	
		Modules = {},
		Connections = {},
	}
	
	---------------------------------------------------------------------
	-- UTILITIES
	---------------------------------------------------------------------
	local function IsAlive()
		return not State.Destroyed
	end
	
	local function SafeCall(label, callback, ...)
		if type(callback) ~= "function" then
			return false, ("Invalid callback: %s"):format(tostring(label))
		end
	
		local results = table.pack(pcall(callback, ...))
	
		if not results[1] then
			local message = tostring(results[2])
			warn(("[KantHub] %s failed: %s"):format(tostring(label), message))
			return false, message
		end
	
		return true, table.unpack(results, 2, results.n)
	end
	
	local function Connect(signal, callback, label)
		if not IsAlive() then
			return nil
		end
	
		if not signal or type(signal.Connect) ~= "function" then
			warn(("[KantHub] Invalid signal: %s"):format(tostring(label or "unknown")))
			return nil
		end
	
		local success, connection = SafeCall(label or "Signal connection", signal.Connect, signal, callback)
	
		if not success or not connection then
			return nil
		end
	
		table.insert(State.Connections, connection)
	
		return connection
	end
	
	local function DisconnectAll()
		for index = #State.Connections, 1, -1 do
			local connection = State.Connections[index]
	
			SafeCall("Connection disconnection", function()
				if connection.Connected then
					connection:Disconnect()
				end
			end)
	
			State.Connections[index] = nil
		end
	end
	
	local function GetOptionalMethod(object, methodName)
		if type(object) ~= "table" and typeof(object) ~= "Instance" then
			return nil
		end
	
		local success, method = pcall(function()
			return object[methodName]
		end)
	
		if success and type(method) == "function" then
			return method
		end
	
		return nil
	end
	
	local function CallOptionalMethod(object, methodName, label, passSelf)
		local method = GetOptionalMethod(object, methodName)
	
		if not method then
			return true
		end
	
		if passSelf then
			return SafeCall(label or methodName, method, object)
		end
	
		return SafeCall(label or methodName, method)
	end
	
	local function ValidateInstance(instance, expectedClass, label)
		if not instance then
			error(("%s is unavailable."):format(label), 2)
		end
	
		if not instance:IsA(expectedClass) then
			error(("%s must be a %s."):format(label, expectedClass), 2)
		end
	
		return instance
	end
	
	---------------------------------------------------------------------
	-- MODULE LOADING
	---------------------------------------------------------------------
	-- optional = true: se o módulo falhar (ex.: executor sem Drawing),
	-- o hub continua funcionando sem ele.
	local function RequireModule(parent, moduleName, optional)
		local moduleScript = parent:FindFirstChild(moduleName)
	
		if not moduleScript then
			if optional then
				warn(("[KantHub] Optional module '%s' was not found."):format(moduleName))
				return nil
			end
			error(("Module '%s' was not found."):format(moduleName), 2)
		end
	
		ValidateInstance(moduleScript, "ModuleScript", moduleName)
	
		local success, result = SafeCall(("Require module '%s'"):format(moduleName), require, moduleScript)
	
		if not success then
			if optional then
				return nil
			end
			error(("Failed to load module '%s': %s"):format(moduleName, tostring(result)), 2)
		end
	
		if type(result) ~= "table" then
			if optional then
				warn(("[KantHub] Module '%s' is unavailable in this executor."):format(moduleName))
				return nil
			end
			error(("Module '%s' must return a table."):format(moduleName), 2)
		end
	
		return result
	end
	
	local function ValidateMethod(moduleTable, methodName, moduleName)
		if type(moduleTable[methodName]) ~= "function" then
			error(("Module '%s' is missing required method '%s'."):format(moduleName, methodName), 2)
		end
	end
	
	local function LoadModules()
		local modules = State.Modules
	
		-- Cada módulo é registrado imediatamente, para que Destroy()
		-- consiga limpar os já carregados se um posterior falhar.
		modules.Aim      = RequireModule(FuncModules, "Aimbot", true)
		modules.ESP      = RequireModule(FuncModules, "ESP", true)
		modules.Others   = RequireModule(FuncModules, "Others")
	
		modules.UIBuilder = RequireModule(UIModules, "UIBuilder")
		modules.Loader    = RequireModule(UIModules, "LoadUI")
		modules.Exercise = RequireModule(FuncModules, "Exercise", true)
		modules.Work     = RequireModule(FuncModules, "Work", true)
		modules.Chars    = RequireModule(FuncModules, "Chars", true)
	
		ValidateMethod(modules.Others, "Fullbright", "Others")
		ValidateMethod(modules.Others, "AntiAFK", "Others")
		ValidateMethod(modules.UIBuilder, "Init", "UIBuilder")
		ValidateMethod(modules.Loader, "Load", "LoadUI")
	
		return modules
	end
	
	---------------------------------------------------------------------
	-- CONFIGURATION BINDING
	---------------------------------------------------------------------
	-- A UI escreve diretamente em Config.ESP / Config.Aimbot.
	-- Para os módulos enxergarem essas mudanças, a tabela de config do módulo
	-- passa a ser a fonte única: copiamos os valores padrão para ela e
	-- apontamos Config.ESP / Config.Aimbot para a mesma tabela.
	local function BindModuleConfig(moduleName, configKey)
		local module = State.Modules[moduleName]
	
		if not module then
			return true
		end
	
		if type(module.Config) ~= "table" then
			return false, ("%s does not expose a Config table."):format(moduleName)
		end
	
		for key, value in pairs(Config[configKey]) do
			module.Config[key] = value
		end
	
		Config[configKey] = module.Config
	
		return true
	end
	
	local function BindAllConfigs()
		local success, err = BindModuleConfig("Aim", "Aimbot")
		if not success then
			error(err, 2)
		end
	
		success, err = BindModuleConfig("ESP", "ESP")
		if not success then
			error(err, 2)
		end
	
		return true
	end
	
	---------------------------------------------------------------------
	-- HUB CREATION
	---------------------------------------------------------------------
	local function CreateHub()
		local modules = State.Modules
		local loaderModule = modules.Loader
	
		local called, engine, loadErr = SafeCall("UI Engine loading", function()
			return loaderModule:Load()
		end)
	
		if not called then
			error("Unable to load UI Engine: " .. tostring(engine), 2)
		end
	
		if not engine then
			error("UI Engine loader returned nil: " .. tostring(loadErr), 2)
		end
	
		if type(engine.Config) ~= "table" or type(engine.Config.Menuname) ~= "table" then
			error("UI Engine returned an invalid configuration structure.", 2)
		end
	
		if type(engine.CreateHub) ~= "function" then
			error("UI Engine is missing CreateHub().", 2)
		end
	
		State.Engine = engine
	
		engine.Config.Menuname.Title = "Kant Hub - Brazilian Army(Delta EB)"
		engine.Config.Menuname.Sub = "Kant Hub"
		engine.Config.MenuKey = Config.Settings.MenuKey
	
		local createSuccess, windowOrError = SafeCall("Hub window creation", engine.CreateHub, engine)
	
		if not createSuccess then
			error("Unable to create Hub window: " .. tostring(windowOrError), 2)
		end
	
		local window = windowOrError
	
		if not window then
			error("UI Engine failed to create the Hub window.", 2)
		end
	
		if type(window.CreateTab) ~= "function" then
			error("Hub window does not expose CreateTab().", 2)
		end
	
		State.Window = window
	
		-----------------------------------------------------------------
		-- UI BUILDER
		-----------------------------------------------------------------
		-- O UIBuilder cria seus próprios helpers em cima da API real da engine
		-- (Tab:CreateToggle, CreateSlider etc.); o primeiro argumento é mantido
		-- apenas por compatibilidade.
		local context = {
			Others = modules.Others,
			Exercise = modules.Exercise,
			Work = modules.Work,
			Chars = modules.Chars,
			GetMovement = function()
				return State.Modules.MovementInstance
			end,
		}
	
		-- SafeCall devolve (pcall ok, retorno1, retorno2): aqui o retorno1 do
		-- UIBuilder.Init é o seu próprio sucesso e o retorno2 são as abas/erro.
		local called2, built, tabsOrError = SafeCall(
			"UIBuilder initialization",
			modules.UIBuilder.Init,
			engine,
			window,
			Config,
			context
		)
	
		if not called2 then
			error("Unable to initialize UIBuilder: " .. tostring(built), 2)
		end
	
		if not built then
			error("Unable to initialize UIBuilder: " .. tostring(tabsOrError), 2)
		end
	
		State.Tabs = tabsOrError
	
		return window
	end
	
	---------------------------------------------------------------------
	-- SHUTDOWN
	---------------------------------------------------------------------
	local function Destroy()
		if State.Destroyed then
			return true
		end
	
		State.Destroyed = true
		State.Initializing = false
	
		print("[KantHub] Shutting down...")
	
		Config.Settings.Fullbright = false
		Config.Settings.AntiAFK = false
	
		DisconnectAll()
	
		local modules = State.Modules
	
		-- Aim e ESP expõem Destroy como função de módulo (sem self).
		if modules.Aim then
			CallOptionalMethod(modules.Aim, "Destroy", "Aim controller destruction", false)
		end
	
		if modules.ESP then
			CallOptionalMethod(modules.ESP, "Destroy", "ESP module destruction", false)
		end
	
		-- Others e Movement usam método com ':' (precisam de self).
		if modules.Others then
			CallOptionalMethod(modules.Others, "Destroy", "Others destruction", true)
		end
	
		if modules.MovementInstance then
			CallOptionalMethod(modules.MovementInstance, "Destroy", "Movement instance destruction", true)
			modules.MovementInstance = nil
		end
	
		CallOptionalMethod(State.Window, "Destroy", "Window destruction", true)
		CallOptionalMethod(State.Engine, "Destroy", "Engine destruction", true)
	
		if modules.UIBuilder and type(modules.UIBuilder.Reset) == "function" then
			SafeCall("UIBuilder reset", modules.UIBuilder.Reset)
		end
	
		State.Window = nil
		State.Engine = nil
		State.Tabs = nil
		State.Modules = {}
	
		State.Initialized = false
	
		print("[KantHub] Shutdown completed.")
	
		return true
	end
	
	---------------------------------------------------------------------
	-- INITIALIZATION
	---------------------------------------------------------------------
	local function Initialize()
		if State.Destroyed then
			return false, "The controller has already been destroyed."
		end
	
		if State.Initialized then
			return true
		end
	
		if State.Initializing then
			return false, "Initialization is already in progress."
		end
	
		State.Initializing = true
	
		local success, result = SafeCall("Controller initialization", function()
			ValidateInstance(ScreenGui, "ScreenGui", "ScreenGui")
			ValidateInstance(ModulesFolder, "Folder", "Modules folder")
			ValidateInstance(UIModules, "Folder", "UI Modules folder")
			ValidateInstance(FuncModules, "Folder", "Functions Modules folder")
	
			LoadModules()
			BindAllConfigs()
			CreateHub()
	
			return true
		end)
	
		State.Initializing = false
	
		if not success then
			Destroy()
			return false, result
		end
	
		State.Initialized = true
	
		-- O botão X da engine só destrói a janela. Aqui encerramos também
		-- ESP, Aimbot, Fly etc. quando a ScreenGui da engine for destruída.
		local window = State.Window
		if window and typeof(window.ScreenGui) == "Instance" then
			Connect(window.ScreenGui.Destroying, Destroy, "Window ScreenGui destroying")
		end
	
		print("[KantHub] KantHub initialized successfully.")
	
		return true
	end
	
	---------------------------------------------------------------------
	-- EXECUTION
	---------------------------------------------------------------------
	local initialized, initializationError = Initialize()
	
	if not initialized then
		warn("[KantHub] Initialization failed: " .. tostring(initializationError))
		return
	end
	
	---------------------------------------------------------------------
	-- LIFECYCLE
	---------------------------------------------------------------------
	Connect(script.Destroying, Destroy, "Loader destruction")
end;
task.spawn(C_3);

return G2L["1"], require;
