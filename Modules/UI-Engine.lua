--
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")

local Config = {}
Config.MenuKey  = Enum.KeyCode.RightControl
Config.Menuname = {
	Title = "Unknown",
	Sub   = "Unknown"
}
-- Centralized duration/animation style
Config.Animation = {
	Fast      = 0.12,
	Normal    = 0.18,
	Slow      = 0.28,
	Style     = Enum.EasingStyle.Quad,
	Direction = Enum.EasingDirection.Out,
}

-- Centralized theme. Can be overridden by Hub via UI:SetTheme({...}).
-- All colors used by the components are defined here-no
-- "magic" colors scattered throughout the components (see the THEME section below).
Config.Theme = {
	-- 60% fundo, 30% superfícies, 10% destaque. Neutros com matiz azulado.
	Background = Color3.fromRGB(24, 26, 32),
	TopBar = Color3.fromRGB(30, 33, 41),
	Sidebar = Color3.fromRGB(28, 30, 38),
	Card = Color3.fromRGB(36, 39, 48),
	CardHover = Color3.fromRGB(44, 48, 58),
	Border = Color3.fromRGB(56, 61, 74),
	BorderActive = Color3.fromRGB(96, 104, 124),
	Text = Color3.fromRGB(242, 244, 250),
	SecondaryText = Color3.fromRGB(170, 176, 190),
	DisabledText = Color3.fromRGB(118, 124, 138),
	Accent = Color3.fromRGB(128, 160, 255),
	AccentHover = Color3.fromRGB(148, 176, 255),
	Toggle = Color3.fromRGB(66, 71, 86),
	Button = Color3.fromRGB(50, 54, 66),
	ButtonHover = Color3.fromRGB(60, 65, 79),
	Scrollbar = Color3.fromRGB(96, 104, 124),
	Floating = Color3.fromRGB(30, 33, 41),
	Danger = Color3.fromRGB(68, 32, 38),
	DangerText = Color3.fromRGB(255, 138, 138),
	ThumbOn = Color3.fromRGB(18, 22, 36),
	ThumbOff = Color3.fromRGB(214, 218, 228),
	OnAccentText = Color3.fromRGB(18, 22, 36),
	Success = Color3.fromRGB(96, 208, 140),
	Warning = Color3.fromRGB(236, 190, 84),
	Info = Color3.fromRGB(124, 170, 255),
}

-- NOTE: The background transparency API uses 0..1 (the native standard for
-- Roblox / ImageTransparency), not 0..100. This is consistent throughout the module.
-- The background state (image/transparency) is NOT stored in Config: Config
-- is shared by all Hubs, so saving a specific Hub's state
-- here would leak or overwrite data between Hubs. Each Hub stores
-- its own state in `BackgroundState` (inside CreateHub).

-- Optional preset palettes. Never applied automatically-only when the
-- developer calls UI:SetThemePreset(name). Each preset only needs to list
-- the keys it wants to override; SetTheme() already merges over the base Theme.
Config.ThemePresets = {
	Dark = {}, -- o tema base já é o escuro
	Midnight = {
		Background = Color3.fromRGB(8, 10, 18), TopBar = Color3.fromRGB(12, 15, 26),
		Sidebar = Color3.fromRGB(10, 13, 22), Card = Color3.fromRGB(15, 18, 30),
		Border = Color3.fromRGB(30, 34, 50), Accent = Color3.fromRGB(110, 140, 255),
		OnAccentText = Color3.fromRGB(255, 255, 255),
	},
	Light = {
		Background = Color3.fromRGB(244, 245, 250),
		TopBar = Color3.fromRGB(234, 236, 244),
		Sidebar = Color3.fromRGB(238, 240, 247),
		Card = Color3.fromRGB(253, 253, 255),
		CardHover = Color3.fromRGB(244, 246, 252),
		Border = Color3.fromRGB(214, 218, 230),
		BorderActive = Color3.fromRGB(150, 156, 176),
		Text = Color3.fromRGB(34, 37, 48),
		SecondaryText = Color3.fromRGB(86, 92, 110),
		DisabledText = Color3.fromRGB(140, 145, 160),
		Accent = Color3.fromRGB(58, 88, 196),
		AccentHover = Color3.fromRGB(46, 72, 170),
		Toggle = Color3.fromRGB(196, 201, 216),
		Button = Color3.fromRGB(230, 233, 242),
		ButtonHover = Color3.fromRGB(218, 222, 234),
		Scrollbar = Color3.fromRGB(160, 166, 186),
		Floating = Color3.fromRGB(253, 253, 255),
		Danger = Color3.fromRGB(252, 228, 230),
		DangerText = Color3.fromRGB(176, 32, 44),
		ThumbOn = Color3.fromRGB(253, 253, 255),
		ThumbOff = Color3.fromRGB(253, 253, 255),
		OnAccentText = Color3.fromRGB(253, 253, 255),
		Success = Color3.fromRGB(26, 128, 72),
		Warning = Color3.fromRGB(146, 98, 0),
		Info = Color3.fromRGB(36, 100, 200),
	},
	Purple = {
		Accent = Color3.fromRGB(170, 110, 255), AccentHover = Color3.fromRGB(150, 90, 235),
		OnAccentText = Color3.fromRGB(255, 255, 255),
	},
	Red = {
		Accent = Color3.fromRGB(230, 60, 60), AccentHover = Color3.fromRGB(210, 45, 45),
		OnAccentText = Color3.fromRGB(255, 255, 255),
	},
	Blue = {
		Accent = Color3.fromRGB(70, 130, 240), AccentHover = Color3.fromRGB(55, 110, 220),
		OnAccentText = Color3.fromRGB(255, 255, 255),
	},
	Green = {
		Accent = Color3.fromRGB(70, 190, 120), AccentHover = Color3.fromRGB(55, 170, 105),
		OnAccentText = Color3.fromRGB(0, 0, 0),
	},
}

local MainUIEngine = {}
MainUIEngine.Config = Config

local function warnInvalid(msg: string)
	warn("[MainUIEngine] " .. msg)
end

--=============================================================
-- UTILITIES (pure - do not retain Hub state)
--=============================================================

local function createCorner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function createStroke(parent: Instance, color: Color3, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	-- Sem isto, em TextButton/TextBox o contorno é aplicado no TEXTO, não na borda.
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function createLabel(parent: Instance, props)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Font = props.Font or Enum.Font.Gotham
	lbl.TextSize = props.TextSize or 12
	lbl.LineHeight = props.TextWrapped and 1.3 or 1
	lbl.TextColor3 = props.TextColor3 or Color3.fromRGB(255, 255, 255)
	lbl.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	lbl.TextWrapped = props.TextWrapped
	lbl.Text = props.Text or ""
	lbl.Size = props.Size or UDim2.new(1, 0, 0, 16)
	lbl.Position = props.Position or UDim2.new(0, 0, 0, 0)
	if props.AutomaticSize then
		lbl.AutomaticSize = props.AutomaticSize
	end
	lbl.Parent = parent
	return lbl
end

-- Handles the local player's PlayerGui. Used instead of StarterGui: StarterGui
-- only clones the UI for the character at spawn (serves as a "template"); the Hub
-- needs to appear immediately and survive respawns, so the correct parent
-- for the runtime UI is always the LocalPlayer's PlayerGui.
local function getPlayerGui(): PlayerGui
	local player = Players.LocalPlayer
	if not player then
		error("[MainUIEngine] This module should be used in a client context (where LocalPlayer does not exist).")
	end
	return player:WaitForChild("PlayerGui") :: PlayerGui
end

--=============================================================
-- GLOBAL TweenInfo CACHE
--=============================================================
-- TweenInfo.new is called dozens of times per second (hover, toggles,
-- tab switching, drags). Since almost all calls use the same triple
-- (duration, style, direction) from Config.Animation, we cache the
-- instances instead of recreating them for each tween. This is a cache of
-- immutable values (it is not the "state" of any Hub), so it can safely be
-- global-it does not violate the isolation between Hubs.
local tweenInfoCache: { [string]: TweenInfo } = {}

local function getTweenInfo(duration: number, style: Enum.EasingStyle, direction: Enum.EasingDirection): TweenInfo
	local key = duration .. "_" .. style.Name .. "_" .. direction.Name
	local info = tweenInfoCache[key]
	if not info then
		info = TweenInfo.new(duration, style, direction)
		tweenInfoCache[key] = info
	end
	return info
end

--=============================================================
-- HUB
--=============================================================

function MainUIEngine:CreateHub()
	local UI = {}
	local AllTabs: {{Button:TextButton,Content:ScrollingFrame,Indicator:Frame,Name:string}}={}

	-- Local clones of the Hub: No Hub reads from or writes to the global configuration after that.
	local Theme = table.clone(Config.Theme)
	local OriginalTheme = table.clone(Config.Theme) -- kept for UI:ResetTheme()
	local Animation = table.clone(Config.Animation)
	local MenuKey: Enum.KeyCode = Config.MenuKey

	function UI:SetMenuKey(key: Enum.KeyCode)
		if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
			MenuKey = key
		end
	end

	local Connections: { RBXScriptConnection } = {}
	local Destroyed = false

	local function track(conn: RBXScriptConnection): RBXScriptConnection
		if Destroyed then
			conn:Disconnect()
			return conn
		end
		table.insert(Connections, conn)
		return conn
	end

	--=========================================================
	-- TWEEN SYSTEM
	--=========================================================
	-- `activeTweens` is indexed by Instance -> property name -> Tween
	-- that currently controls that property. This prevents the bug where
	-- two independent tweens on the SAME Instance (e.g., one affecting
	-- Position, the other Size) would cancel each other out even without an actual conflict
	--: now we only cancel the previous tween that controlled any of the
	-- SAME properties that the new tween will control.
	local activeTweens: { [Instance]: { [string]: Tween } } = {}

	local function tween(instance:Instance,props:{[string]:any},duration:number?,
		style:Enum.EasingStyle?,direction:Enum.EasingDirection?):Tween?
		if Destroyed then
			-- Never start a new animation after a Destroy call-this prevents
			-- wasting resources animating instances that are about to disappear and prevents
			-- Completed callbacks from running logic for a dead Hub.
			return nil
		end

		local info = getTweenInfo(
			duration or Animation.Normal,
			style or Animation.Style,
			direction or Animation.Direction
		)

		local instanceTweens = activeTweens[instance]
		if not instanceTweens then
			instanceTweens = {}
			activeTweens[instance] = instanceTweens
		end

		-- Cancels only the previous tweens that controlled any of the
		-- properties that this new tween is about to take over. A
		-- single Tween can be registered under multiple properties (a
		-- single call to tween() with multiple props), so we avoid canceling
		-- the same Tween more than once.
		local alreadyCanceled: { [Tween]: boolean } = {}
		for propName in pairs(props) do
			local previous = instanceTweens[propName]
			if previous and not alreadyCanceled[previous] then
				alreadyCanceled[previous] = true
				previous:Cancel()
			end
		end

		local t = TweenService:Create(instance, info, props)
		for propName in pairs(props) do
			instanceTweens[propName] = t
		end

		local completedConn: RBXScriptConnection
		completedConn = t.Completed:Connect(function()
			local currentInstanceTweens = activeTweens[instance]
			if currentInstanceTweens then
				for propName in pairs(props) do
					if currentInstanceTweens[propName] == t then
						currentInstanceTweens[propName] = nil
					end
				end
				if next(currentInstanceTweens) == nil then
					activeTweens[instance] = nil
				end
			end
			completedConn:Disconnect()
		end)

		t:Play()
		return t
	end

	--=========================================================
	-- THEME SYSTEM
	--=========================================================

	local ThemeRegistry: { { any } } = {}
	local function registerTheme(inst: Instance?, prop: string, key: string)
		if not inst or Theme[key] == nil then return end
		(inst :: any)[prop] = Theme[key]
		table.insert(ThemeRegistry, { inst, prop, key })
	end

	local ThemeRefreshers: { () -> () } = {}
	local function registerRefresher(fn: () -> ())
		table.insert(ThemeRefreshers, fn)
	end

	--=========================================================
	-- INTERACTION STATES (hover, pressed, focus, disabled)
	--=========================================================
	-- `getBase` devolve a cor atual de repouso, então tema e seleção são respeitados.
	-- `visual` é o que muda de aparência; `trigger` é quem recebe o input.
	local function interactive(trigger: GuiButton, visual: GuiObject?, getBase: () -> Color3)
		local target = (visual or trigger) :: GuiObject
		local hovering, pressing = false, false
		trigger.AutoButtonColor = false

		local ring = Instance.new("UIStroke")
		ring.Name = "FocusRing"
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Thickness = 2
		ring.Color = Theme.Accent
		ring.Enabled = false
		ring.Parent = trigger

		local function refresh()
			local amount = 0
			if not trigger:GetAttribute("Disabled") then
				amount = pressing and 0.14 or (hovering and 0.07 or 0)
			end
			tween(target, { BackgroundColor3 = getBase():Lerp(Theme.Text, amount) }, Animation.Fast)
		end
		local function isPointer(input: InputObject): boolean
			return input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
		end

		track(trigger.MouseEnter:Connect(function() hovering = true; refresh() end))
		track(trigger.MouseLeave:Connect(function() hovering, pressing = false, false; refresh() end))
		track(trigger.InputBegan:Connect(function(input)
			if isPointer(input) then pressing = true; refresh() end
		end))
		track(trigger.InputEnded:Connect(function(input)
			if isPointer(input) then pressing = false; refresh() end
		end))
		track(trigger.SelectionGained:Connect(function()
			ring.Color = Theme.Accent
			ring.Enabled = true
		end))
		track(trigger.SelectionLost:Connect(function() ring.Enabled = false end))
	end

	-- Ícones desenhados com barras: mesma espessura, nítidos em qualquer escala.
	local function createIcon(parent: GuiObject, kind: string, colorKey: string)
		local holder = Instance.new("Frame")
		holder.Name = "Icon"
		holder.Size = UDim2.new(0, 16, 0, 16)
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.new(0.5, 0, 0.5, 0)
		holder.BackgroundTransparency = 1
		holder.Parent = parent

		local function bar(x: number, y: number, length: number, rotation: number)
			local b = Instance.new("Frame")
			b.Size = UDim2.new(0, length, 0, 2)
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.new(0, x, 0, y)
			b.Rotation = rotation
			b.BorderSizePixel = 0
			b.Parent = holder
			registerTheme(b, "BackgroundColor3", colorKey)
			return b
		end

		if kind == "close" then
			bar(8, 8, 14, 45); bar(8, 8, 14, -45)
		elseif kind == "minimize" then
			bar(8, 8, 12, 0)
		else -- chevron
			local left, right = bar(5, 8, 8, 45), bar(11, 8, 8, -45)
			return holder, function(open: boolean)
				left.Rotation = open and -45 or 45
				right.Rotation = open and 45 or -45
			end
		end
		return holder, nil
	end

	--=========================================================
	-- SIGNAL SYSTEM (lightweight internal event bus)
	--=========================================================
	-- A minimal Signal implementation so internal systems (and user code)
	-- do not have to nest callbacks. Every Signal created through this Hub
	-- is tracked so Destroy() can disconnect all of its listeners.
	local AllSignalDisconnectors: { () -> () } = {}

	local function newSignal()
		local listeners: { [number]: (...any) -> () } = {}
		local nextId = 0
		local Signal = {}

		function Signal:Connect(fn: (...any) -> ())
			nextId += 1
			local id = nextId
			listeners[id] = fn
			local disconnected = false
			local disconnect = function()
				if disconnected then return end
				disconnected = true
				listeners[id] = nil
			end
			table.insert(AllSignalDisconnectors, disconnect)
			return { Disconnect = disconnect }
		end

		function Signal:Fire(...)
			-- Snapshot before iterating: a listener disconnecting itself (or
			-- another listener) mid-fire must not corrupt the iteration.
			local snapshot = {}
			for id, fn in pairs(listeners) do
				snapshot[id] = fn
			end
			for _, fn in pairs(snapshot) do
				pcall(fn, ...)
			end
		end

		function Signal:DisconnectAll()
			table.clear(listeners)
		end

		return Signal
	end

	--=========================================================
	-- GLOBAL STATE SYSTEM (opt-in shared state between components)
	--=========================================================
	local StateValues: { [string]: any } = {}
	local StateSignals: { [string]: any } = {}

	local function getStateSignal(key: string)
		local sig = StateSignals[key]
		if not sig then
			sig = newSignal()
			StateSignals[key] = sig
		end
		return sig
	end

	local HubStateAPI = {}
	function HubStateAPI:Set(key: string, value: any)
		StateValues[key] = value
		getStateSignal(key):Fire(value)
	end
	function HubStateAPI:Get(key: string): any
		return StateValues[key]
	end
	function HubStateAPI:Subscribe(key: string, fn: (any) -> ())
		return getStateSignal(key):Connect(fn)
	end
	function HubStateAPI:Remove(key: string)
		StateValues[key] = nil
		if StateSignals[key] then
			StateSignals[key]:DisconnectAll()
			StateSignals[key] = nil
		end
	end
	UI.State = HubStateAPI

	--=========================================================
	-- CONFIG / SAVE & LOAD SYSTEM
	--=========================================================
	-- Deliberately separated from component visuals: components only ever
	-- register a Get/Set pair under a string key. Persistence itself goes
	-- through `ConfigStorage`, an abstraction layer so the Hub never assumes
	-- a specific storage backend is available in the running environment.
	local ConfigRegistry: { [string]: { Get: () -> any, Set: (any) -> () } } = {}

	-- Default storage: in-memory only (per Hub instance/session). This is
	-- intentionally NOT a fake persistent store - it does not pretend to
	-- survive a script reset. Replace UI.Config.Storage with an
	-- implementation backed by DataStoreService (server-side) or a
	-- file-write executor (exploit environments) to get real persistence;
	-- everything above this abstraction (CreateConfig/Save/Load) stays the same.
	local InMemoryConfigs: { [string]: { [string]: any } } = {}
	local ConfigStorage = {
		Read = function(name: string): { [string]: any }?
			local data = InMemoryConfigs[name]
			if not data then return nil end
			return table.clone(data)
		end,
		Write = function(name: string, data: { [string]: any })
			InMemoryConfigs[name] = table.clone(data)
		end,
		Delete = function(name: string)
			InMemoryConfigs[name] = nil
		end,
		Exists = function(name: string): boolean
			return InMemoryConfigs[name] ~= nil
		end,
	}

	local function attachConfigKey(handle: { [string]: any }, valueKind: string)
		-- valueKind restricts what SetConfigKey will accept, so a component
		-- cannot accidentally register a serializer for a type it cannot
		-- actually hold (keeps (de)serialization predictable and safe).
		handle.SetConfigKey = function(_self, key: string)
			if type(key) ~= "string" or key == "" then
				warnInvalid("SetConfigKey: key must be a non-empty string")
				return handle
			end
			ConfigRegistry[key] = {
				Get = function() return handle.Get() end,
				Set = function(v: any) handle.Set(v) end,
				Kind = valueKind,
			}
			return handle
		end
	end

	--=========================================================
	-- HOTKEY MANAGER (global, chord-aware)
	--=========================================================
	local HotkeyRegistry:{[string]:{Key:Enum.KeyCode,Ctrl:boolean,
		Shift:boolean,Alt:boolean,Callback:()->()}}={}
	local HotkeyOrder: { string } = {} -- preserves registration order for ClearHotkeys/introspection

	local function modifiersHeldMatch(entry): boolean
		local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) 
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		local shiftHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) 
			or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		local altHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) 
			or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
		if entry.Ctrl and not ctrlHeld then return false end
		if entry.Shift and not shiftHeld then return false end
		if entry.Alt and not altHeld then return false end
		return true
	end

	--=========================================================
	-- HUB STATUS (all local - isolated among multiple Hubs)
	--=========================================================

	local HubState = {
		Dragging = false,
		DragStart = nil :: Vector3?,
		DragStartFramePos = nil :: UDim2?,
		ActiveDrag = nil :: ((Vector3) -> ())?,
		KeybindCapture = nil :: ((Enum.KeyCode) -> ())?,
		KeybindCancel = nil :: (() -> ())?,
	}

	local BackgroundState = {
		Image = "",
		Transparency = 0,
	}

	-- The camera is local to the Hub (it is no longer a module variable shared
	-- by all Hubs-reassigning it within a Hub should not affect
	-- the others).
	local Camera = workspace.CurrentCamera

	-- Ensures that at most one "custom" drag is active at a time (slider OR
	-- color picker, never both), without interfering with the drag of the
	-- main window, which uses `HubState.Dragging` separately.
	local function beginDrag(applyFn: (Vector3) -> (), inputPosition: Vector3)
		if HubState.ActiveDrag then return end
		HubState.ActiveDrag = applyFn
		applyFn(inputPosition)
	end

	local function endDrag()
		HubState.Dragging = false
		HubState.DragStart = nil
		HubState.DragStartFramePos = nil
		HubState.ActiveDrag = nil
	end

	--=========================================================
	-- VISUAL OUTLINE
	--=========================================================

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "KantHub"
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = game:GetService("CoreGui")
	UI.ScreenGui = ScreenGui

	local MainFrame = Instance.new("CanvasGroup")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.new(0.4, 0, 0.6, 0)
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Theme.Background
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = true
	MainFrame.Parent = ScreenGui
	createCorner(MainFrame, 10)
	local MainStroke = createStroke(MainFrame, Theme.Border, 1.2)
	registerTheme(MainFrame, "BackgroundColor3", "Background")
	registerTheme(MainStroke, "Color", "Border")

	local SizeConstraint = Instance.new("UISizeConstraint")
	SizeConstraint.MinSize = Vector2.new(440, 320)
	SizeConstraint.MaxSize = Vector2.new(680, 480)
	SizeConstraint.Parent = MainFrame

	local CustomBackground = Instance.new("ImageLabel")
	CustomBackground.Name = "CustomBackground"
	CustomBackground.Size = UDim2.new(1, 0, 1, 0)
	CustomBackground.BackgroundTransparency = 1
	CustomBackground.ImageTransparency = 1
	CustomBackground.ZIndex = 0
	CustomBackground.Parent = MainFrame

	local TopBar = Instance.new("Frame")
	TopBar.Name = "TopBar"
	TopBar.Size = UDim2.new(1, 0, 0, 48)
	TopBar.BackgroundColor3 = Theme.TopBar
	TopBar.BorderSizePixel = 0
	TopBar.Parent = MainFrame
	createCorner(TopBar, 10)
	registerTheme(TopBar, "BackgroundColor3", "TopBar")

	local TopBarFill = Instance.new("Frame")
	TopBarFill.Size = UDim2.new(1, 0, 0, 12)
	TopBarFill.Position = UDim2.new(0, 0, 1, -12)
	TopBarFill.BackgroundColor3 = Theme.TopBar
	TopBarFill.BorderSizePixel = 0
	TopBarFill.Parent = TopBar
	registerTheme(TopBarFill, "BackgroundColor3", "TopBar")

	local TopBarLine = Instance.new("Frame")
	TopBarLine.Size = UDim2.new(1, 0, 0, 1)
	TopBarLine.Position = UDim2.new(0, 0, 1, -1)
	TopBarLine.BackgroundColor3 = Theme.Border
	TopBarLine.BorderSizePixel = 0
	TopBarLine.Parent = TopBar
	registerTheme(TopBarLine, "BackgroundColor3", "Border")

	track(TopBar.InputBegan:Connect(function(input)
		if Destroyed then return end
		if HubState.ActiveDrag then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			HubState.Dragging = true
			HubState.DragStart = input.Position
			HubState.DragStartFramePos = MainFrame.Position
		end
	end))

	local TitleLabel = createLabel(TopBar, {
		Text = Config.Menuname.Title,
		Size = UDim2.new(1, -120, 1, 0),
		Position = UDim2.new(0, 16, 0, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Theme.Text,
	})
	registerTheme(TitleLabel, "TextColor3", "Text")

	local function createWindowButton(name: string, kind: string, offset: number,
		iconKey: string, hoverKey: string): TextButton
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Size = UDim2.new(0, 44, 0, 44)
		btn.Position = UDim2.new(1, offset, 0.5, 0)
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.Parent = TopBar
		createCorner(btn, 8)
		registerTheme(btn, "BackgroundColor3", hoverKey)
		createIcon(btn, kind, iconKey)
		interactive(btn, nil, function() return Theme[hoverKey] end)
		track(btn.MouseEnter:Connect(function() tween(btn, { BackgroundTransparency = 0 }, Animation.Fast) end))
		track(btn.MouseLeave:Connect(function() tween(btn, { BackgroundTransparency = 1 }, Animation.Fast) end))
		return btn
	end

	local MinButton = createWindowButton("MinButton", "minimize", -52, "SecondaryText", "Button")
	local CloseButton = createWindowButton("CloseButton", "close", -4, "DangerText", "Danger")

	local FloatingOpenBtn = Instance.new("TextButton")
	FloatingOpenBtn.Name = "FloatingOpenBtn"
	FloatingOpenBtn.Size = UDim2.new(0, 144, 0, 48)
	FloatingOpenBtn.Position = UDim2.new(1, -20, 1, -20)
	FloatingOpenBtn.AnchorPoint = Vector2.new(1, 1)
	FloatingOpenBtn.BackgroundColor3 = Theme.Floating
	FloatingOpenBtn.Visible = false
	FloatingOpenBtn.AutoButtonColor = false
	FloatingOpenBtn.Text = ""
	FloatingOpenBtn.Parent = ScreenGui
	createCorner(FloatingOpenBtn, 24)
	registerTheme(FloatingOpenBtn, "BackgroundColor3", "Floating")
	local FloatingStroke = createStroke(FloatingOpenBtn, Theme.Accent, 1.2)
	registerTheme(FloatingStroke, "Color", "Accent")
	interactive(FloatingOpenBtn, nil, function() return Theme.Floating end)

	local FloatTitle = createLabel(FloatingOpenBtn, {
		Text = Config.Menuname.Sub,
		Size = UDim2.new(1, 0, 1, 0),
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	registerTheme(FloatTitle, "TextColor3", "Text")

	local menuGeneration = 0

	-- Internal function (without `self`) used throughout the Hub. The public method
	-- `UI:ToggleMenu(...)` (defined below) is just a wrapper -
	-- if this function were assigned directly as `UI.ToggleMenu`, calling
	-- `UI:ToggleMenu(true)` would pass `UI` (the implicit `self` from the
	-- `:` syntax) instead of the `visible` parameter, breaking the toggle.
	local function toggleMenuInternal(visible: boolean?)
		if Destroyed then return end
		if visible == nil then
			visible = not MainFrame.Visible
		end

		menuGeneration += 1
		local thisGeneration = menuGeneration

		if visible then
			FloatingOpenBtn.Visible = false
			MainFrame.Visible = true
			MainFrame.GroupTransparency = 1
			tween(MainFrame, { GroupTransparency = 0 }, Animation.Normal)
		else
			FloatingOpenBtn.Visible = true
			local t = tween(MainFrame, { GroupTransparency = 1 }, Animation.Normal)
			if t then
				t.Completed:Once(function()
					if Destroyed then return end
					if thisGeneration ~= menuGeneration then return end
					MainFrame.Visible = false
					MainFrame.GroupTransparency = 0
				end)
			else
				MainFrame.Visible = false
				MainFrame.GroupTransparency = 0
			end
		end
	end

	function UI:ToggleMenu(visible: boolean?)
		toggleMenuInternal(visible)
	end

	track(MinButton.MouseButton1Click:Connect(function()
		toggleMenuInternal(false)
	end))

	track(CloseButton.MouseButton1Click:Connect(function()
		UI:Destroy()
	end))

	track(FloatingOpenBtn.MouseButton1Click:Connect(function()
		toggleMenuInternal(true)
	end))

	local ContentArea = Instance.new("Frame")
	ContentArea.Name = "ContentArea"
	ContentArea.Size = UDim2.new(1, 0, 1, -48)
	ContentArea.Position = UDim2.new(0, 0, 0, 48)
	ContentArea.BackgroundTransparency = 1
	ContentArea.Parent = MainFrame

	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, 144, 1, 0)
	Sidebar.BackgroundColor3 = Theme.Sidebar
	Sidebar.BorderSizePixel = 0
	Sidebar.ClipsDescendants = true
	Sidebar.Parent = ContentArea
	registerTheme(Sidebar, "BackgroundColor3", "Sidebar")

	local SidebarDivider = Instance.new("Frame")
	SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
	SidebarDivider.Position = UDim2.new(1, 0, 0, 0)
	SidebarDivider.AnchorPoint = Vector2.new(1, 0)
	SidebarDivider.BackgroundColor3 = Theme.Border
	SidebarDivider.BorderSizePixel = 0
	SidebarDivider.Parent = Sidebar
	registerTheme(SidebarDivider, "BackgroundColor3", "Border")

	local TabButtonsScroll = Instance.new("ScrollingFrame")
	TabButtonsScroll.Name = "TabButtonsScroll"
	TabButtonsScroll.Size = UDim2.new(1, 0, 1, -12)
	TabButtonsScroll.Position = UDim2.new(0, 0, 0, 8)
	TabButtonsScroll.BackgroundTransparency = 1
	TabButtonsScroll.BorderSizePixel = 0
	TabButtonsScroll.ScrollBarThickness = 2
	TabButtonsScroll.ScrollBarImageColor3 = Theme.Scrollbar
	TabButtonsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabButtonsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabButtonsScroll.Parent = Sidebar
	registerTheme(TabButtonsScroll, "ScrollBarImageColor3", "Scrollbar")

	local TabLayout = Instance.new("UIListLayout")
	TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	TabLayout.Padding = UDim.new(0, 4)
	TabLayout.Parent = TabButtonsScroll

	local TabPadding = Instance.new("UIPadding")
	TabPadding.PaddingLeft = UDim.new(0, 8)
	TabPadding.PaddingRight = UDim.new(0, 8)
	TabPadding.PaddingTop = UDim.new(0, 4)
	TabPadding.PaddingBottom = UDim.new(0, 8)
	TabPadding.Parent = TabButtonsScroll

	local PageContainer = Instance.new("Frame")
	PageContainer.Name = "PageContainer"
	PageContainer.Size = UDim2.new(1, -144, 1, 0)
	PageContainer.Position = UDim2.new(0, 144, 0, 0)
	PageContainer.BackgroundTransparency = 1
	PageContainer.Parent = ContentArea

	local PageHeader = createLabel(PageContainer, {
		Text = "Home",
		Size = UDim2.new(1, -32, 0, 24),
		Position = UDim2.new(0, 16, 0, 12),
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = Theme.Text,
	})
	registerTheme(PageHeader, "TextColor3", "Text")

	local Pages = Instance.new("Frame")
	Pages.Name = "Pages"
	Pages.Size = UDim2.new(1, 0, 1, -48)
	Pages.Position = UDim2.new(0, 0, 0, 48)
	Pages.BackgroundTransparency = 1
	Pages.Parent = PageContainer

	--=========================================================
	-- TOOLTIP LAYER
	--=========================================================
	-- Sits on the ScreenGui (not inside MainFrame) so it can be positioned
	-- freely and is never clipped by ClipsDescendants on the window.
	local TooltipLabel = Instance.new("TextLabel")
	TooltipLabel.Name = "TooltipLayer"
	TooltipLabel.AutomaticSize = Enum.AutomaticSize.XY
	TooltipLabel.Size = UDim2.new(0, 0, 0, 0)
	TooltipLabel.BackgroundColor3 = Theme.TopBar
	TooltipLabel.Font = Enum.Font.Gotham
	TooltipLabel.TextSize = 12
	TooltipLabel.TextColor3 = Theme.Text
	TooltipLabel.Text = ""
	TooltipLabel.Visible = false
	TooltipLabel.ZIndex = 500
	TooltipLabel.Parent = ScreenGui
	createCorner(TooltipLabel, 8)
	local TooltipStroke = createStroke(TooltipLabel, Theme.Border, 1)
	registerTheme(TooltipLabel, "BackgroundColor3", "TopBar")
	registerTheme(TooltipLabel, "TextColor3", "Text")
	registerTheme(TooltipStroke, "Color", "Border")
	local TooltipPadding = Instance.new("UIPadding")
	TooltipPadding.PaddingLeft = UDim.new(0, 8)
	TooltipPadding.PaddingRight = UDim.new(0, 8)
	TooltipPadding.PaddingTop = UDim.new(0, 4)
	TooltipPadding.PaddingBottom = UDim.new(0, 4)
	TooltipPadding.Parent = TooltipLabel

	local function addTooltip(target: GuiObject, text: string?)
		if not text or text == "" then return end
		track(target.MouseEnter:Connect(function()
			if Destroyed then return end
			TooltipLabel.Text = text
			TooltipLabel.Visible = true
			TooltipLabel.BackgroundTransparency = 1
			TooltipLabel.TextTransparency = 1
			tween(TooltipLabel, {BackgroundTransparency=0,TextTransparency=0},Animation.Fast)
		end))
		track(target.MouseMoved:Connect(function(x, y)
			if Destroyed or not TooltipLabel.Visible then return end
			-- Intelligent positioning: flips to the left/above whenever the
			-- tooltip would otherwise spill past the viewport edge.
			local vp = ScreenGui.AbsoluteSize
			local estWidth = math.max(24, TooltipLabel.AbsoluteSize.X)
			local posX = x + 14
			local posY = y + 14
			if posX + estWidth > vp.X then posX = x - estWidth - 10 end
			if posY + 26 > vp.Y then posY = y - 30 end
			TooltipLabel.Position = UDim2.new(0, math.max(4, posX), 0, math.max(4, posY))
		end))
		track(target.MouseLeave:Connect(function()
			if Destroyed then return end
			local t = tween(TooltipLabel,{BackgroundTransparency=1,TextTransparency=1},Animation.Fast)
			if t then
				t.Completed:Once(function()
					if Destroyed then return end
					TooltipLabel.Visible = false
				end)
			else
				TooltipLabel.Visible = false
			end
		end))
	end

	--=========================================================
	-- NOTIFICATION STACK
	--=========================================================
	local NotificationHolder = Instance.new("Frame")
	NotificationHolder.Name = "NotificationHolder"
	NotificationHolder.AnchorPoint = Vector2.new(1, 1)
	NotificationHolder.Position = UDim2.new(1, -16, 1, -16)
	NotificationHolder.Size = UDim2.new(0, 280, 1, -32)
	NotificationHolder.BackgroundTransparency = 1
	NotificationHolder.ZIndex = 400
	NotificationHolder.Parent = ScreenGui

	local NotificationLayout = Instance.new("UIListLayout")
	NotificationLayout.SortOrder = Enum.SortOrder.LayoutOrder
	NotificationLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	NotificationLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	NotificationLayout.Padding = UDim.new(0, 8)
	NotificationLayout.Parent = NotificationHolder

	local MAX_VISIBLE_NOTIFICATIONS = 5
	local activeNotificationCount = 0
	local NotificationQueue: { () -> () } = {}

	local function tryDequeueNotification()
		if Destroyed then return end
		if activeNotificationCount >= MAX_VISIBLE_NOTIFICATIONS then return end
		local next_ = table.remove(NotificationQueue, 1)
		if next_ then
			next_()
		end
	end

	--=========================================================
	-- COMMAND PALETTE OVERLAY
	--=========================================================
	local PaletteOverlay = Instance.new("TextButton") 
	-- TextButton so a click on it (outside the panel) closes the palette
	PaletteOverlay.Name = "CommandPaletteOverlay"
	PaletteOverlay.Size = UDim2.new(1, 0, 1, 0)
	PaletteOverlay.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	PaletteOverlay.BackgroundTransparency = 1
	PaletteOverlay.Text = ""
	PaletteOverlay.AutoButtonColor = false
	PaletteOverlay.Visible = false
	PaletteOverlay.ZIndex = 600
	PaletteOverlay.Parent = ScreenGui

	local PalettePanel = Instance.new("TextButton") -- absorve cliques dentro do painel
	PalettePanel.Text = ""
	PalettePanel.AutoButtonColor = false
	PalettePanel.Selectable = false
	PalettePanel.Name = "CommandPalettePanel"
	PalettePanel.AnchorPoint = Vector2.new(0.5, 0)
	PalettePanel.Position = UDim2.new(0.5, 0, 0.12, 0)
	PalettePanel.Size = UDim2.new(0, 420, 0, 76)
	PalettePanel.BackgroundColor3 = Theme.TopBar
	PalettePanel.ClipsDescendants = true
	PalettePanel.ZIndex = 601
	PalettePanel.Parent = PaletteOverlay
	createCorner(PalettePanel, 10)
	local PaletteStroke = createStroke(PalettePanel, Theme.BorderActive, 1.2)
	registerTheme(PalettePanel, "BackgroundColor3", "TopBar")
	registerTheme(PaletteStroke, "Color", "BorderActive")

	local PaletteInput = Instance.new("TextBox")
	PaletteInput.Size = UDim2.new(1, -32, 0, 40)
	PaletteInput.Position = UDim2.new(0, 16, 0, 30)
	PaletteInput.BackgroundTransparency = 1
	PaletteInput.Font = Enum.Font.Gotham
	PaletteInput.TextSize = 14
	PaletteInput.TextColor3 = Theme.Text
	PaletteInput.PlaceholderText = "Type a command..."
	local PaletteTitle = createLabel(PalettePanel, {
		Text = "Commands", TextSize = 12, Font = Enum.Font.GothamMedium,
		Size = UDim2.new(1, -32, 0, 16), Position = UDim2.new(0, 16, 0, 12),
	})
	PaletteTitle.ZIndex = 602
	registerTheme(PaletteTitle, "TextColor3", "SecondaryText")
	PaletteInput.PlaceholderColor3 = Theme.SecondaryText
	PaletteInput.Text = ""
	PaletteInput.ClearTextOnFocus = false
	PaletteInput.TextXAlignment = Enum.TextXAlignment.Left
	PaletteInput.ZIndex = 602
	PaletteInput.Parent = PalettePanel
	registerTheme(PaletteInput, "TextColor3", "Text")

	local PaletteResults = Instance.new("ScrollingFrame")
	PaletteResults.Size = UDim2.new(1, -16, 0, 0)
	PaletteResults.Position = UDim2.new(0, 8, 0, 76)
	PaletteResults.BackgroundTransparency = 1
	PaletteResults.BorderSizePixel = 0
	PaletteResults.ScrollBarThickness = 2
	PaletteResults.ScrollBarImageColor3 = Theme.Scrollbar
	PaletteResults.CanvasSize = UDim2.new(0, 0, 0, 0)
	PaletteResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
	PaletteResults.ZIndex = 602
	PaletteResults.Parent = PalettePanel
	registerTheme(PaletteResults, "ScrollBarImageColor3", "Scrollbar")

	local PaletteResultsLayout = Instance.new("UIListLayout")
	PaletteResultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	PaletteResultsLayout.Padding = UDim.new(0, 4)
	PaletteResultsLayout.Parent = PaletteResults

	local PaletteEmptyLabel = createLabel(PalettePanel, {
		Text = "No commands found. Try another word.",
		Size = UDim2.new(1, -24, 0, 20),
		Position = UDim2.new(0, 12, 0, 84),
		TextColor3 = Theme.SecondaryText,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 12,
	})
	PaletteEmptyLabel.Visible = false
	PaletteEmptyLabel.ZIndex = 602
	registerTheme(PaletteEmptyLabel, "TextColor3", "SecondaryText")

	--=========================================================
	-- DIALOG OVERLAY (supports stacking: each Dialog() call adds its own layer)
	--=========================================================
	local DialogLayerCount = 0

	local function createDialogBase(zBase: number)
		local Overlay = Instance.new("TextButton")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
		Overlay.BackgroundTransparency = 1
		Overlay.Text = ""
		Overlay.AutoButtonColor = false
		Overlay.ZIndex = zBase
		Overlay.Parent = ScreenGui
		-- The overlay blocks input to everything behind it (Modal = true also
		-- helps for gamepad/selection focus); a click on it counts as "cancel".

		local Panel = Instance.new("TextButton") -- clicar no painel não fecha o diálogo
		Panel.Text = ""
		Panel.AutoButtonColor = false
		Panel.Selectable = false
		Panel.AnchorPoint = Vector2.new(0.5, 0.5)
		Panel.Position = UDim2.new(0.5, 0, 0.5, 0)
		Panel.Size = UDim2.new(0, math.min(360, ScreenGui.AbsoluteSize.X - 32), 0, 0)
		Panel.AutomaticSize = Enum.AutomaticSize.Y
		Panel.BackgroundColor3 = Theme.Card
		Panel.ZIndex = zBase + 1
		Panel.Parent = Overlay
		createCorner(Panel, 10)
		local Stroke = createStroke(Panel, Theme.BorderActive, 1.2)
		registerTheme(Panel, "BackgroundColor3", "Card")
		registerTheme(Stroke, "Color", "BorderActive")

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 16)
		Padding.PaddingBottom = UDim.new(0, 16)
		Padding.PaddingLeft = UDim.new(0, 16)
		Padding.PaddingRight = UDim.new(0, 16)
		Padding.Parent = Panel

		local Layout = Instance.new("UIListLayout")
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, 12)
		Layout.Parent = Panel

		return Overlay, Panel
	end

	-- UI:Dialog({ Title, Content, Buttons = { { Text, Callback, Danger? }, ... } })
	function UI:Dialog(opts: { [string]: any }?)
		if Destroyed then return end
		opts = opts or {}
		DialogLayerCount += 1
		local zBase = 700 + DialogLayerCount * 10

		local Overlay, Panel = createDialogBase(zBase)

		local closed = false
		local dialogConns: { RBXScriptConnection } = {}
		local function closeDialog()
			if closed then return end
			closed = true
			for _, c in ipairs(dialogConns) do pcall(function() c:Disconnect() end) end
			table.clear(dialogConns)
			DialogLayerCount = math.max(0, DialogLayerCount - 1)
			local t = tween(Overlay, { BackgroundTransparency = 1 }, Animation.Fast)
			if t then
				t.Completed:Once(function() pcall(function() Overlay:Destroy() end) end)
			else
				pcall(function() Overlay:Destroy() end)
			end
		end

		if opts.Title and opts.Title ~= "" then
			local TitleLbl = createLabel(Panel, {
				Text = opts.Title, Size = UDim2.new(1, 0, 0, 18),
				AutomaticSize = Enum.AutomaticSize.Y,
				Font = Enum.Font.GothamBold,TextSize=16,TextColor3=Theme.Text, TextWrapped = true,})
			registerTheme(TitleLbl, "TextColor3", "Text")
		end
		if opts.Content and opts.Content ~= "" then
			local ContentLbl = createLabel(Panel, {
				Text = opts.Content, Size = UDim2.new(1, 0, 0, 14),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = 14, TextColor3 = Theme.SecondaryText, TextWrapped = true,
			})
			registerTheme(ContentLbl, "TextColor3", "SecondaryText")
		end

		local ButtonRow = Instance.new("Frame")
		ButtonRow.Size = UDim2.new(1, 0, 0, 44)
		ButtonRow.BackgroundTransparency = 1
		ButtonRow.Parent = Panel
		local RowLayout = Instance.new("UIListLayout")
		RowLayout.FillDirection = Enum.FillDirection.Horizontal
		RowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		RowLayout.Padding = UDim.new(0, 8)
		RowLayout.Parent = ButtonRow

		local buttons = typeof(opts.Buttons) == "table" and opts.Buttons or {
			{ Text = "OK", Callback = function() end },
		}

		-- Hierarquia: o último botão não destrutivo é o primário; os demais, contorno.
		local primaryIndex = 0
		for i, def in ipairs(buttons) do
			if not def.Danger then primaryIndex = i end
		end
		local count = math.max(1, #buttons)
		for i, def in ipairs(buttons) do
			local Btn = Instance.new("TextButton")
			Btn.Size = UDim2.new(1 / count, -math.ceil(8 * (count - 1) / count), 1, 0)
			Btn.Font = Enum.Font.GothamBold
			Btn.TextSize = 14
			Btn.TextTruncate = Enum.TextTruncate.AtEnd
			Btn.Text = tostring(def.Text or "OK")
			local bgKey = def.Danger and "Danger" or (i == primaryIndex and "Accent" or "Card")
			local fgKey = def.Danger and "DangerText" or (i == primaryIndex and "OnAccentText" or "Text")
			Btn.BackgroundColor3 = Theme[bgKey]
			Btn.TextColor3 = Theme[fgKey]
			Btn.Parent = ButtonRow
			createCorner(Btn, 8)
			if bgKey == "Card" then createStroke(Btn, Theme.BorderActive, 1) end
			interactive(Btn, nil, function() return Theme[bgKey] end)
			table.insert(dialogConns, Btn.MouseButton1Click:Connect(function()
				if def.Callback then pcall(def.Callback) end
				closeDialog()
			end))
		end

		table.insert(dialogConns, Overlay.MouseButton1Click:Connect(function()
			closeDialog()
		end))
		table.insert(dialogConns, ScreenGui.Destroying:Connect(closeDialog))

		Overlay.BackgroundTransparency = 1
		tween(Overlay, { BackgroundTransparency = 0.45 }, Animation.Normal)
		Panel.Position = UDim2.new(0.5, 0, 0.46, 0)
		tween(Panel, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Animation.Normal)

		return { Close = closeDialog }
	end

	-- Convenience wrapper: UI:ConfirmDialog({ Title, Content, OnConfirm, OnCancel })
	function UI:ConfirmDialog(opts: { [string]: any }?)
		opts = opts or {}
		return UI:Dialog({
			Title = opts.Title,
			Content = opts.Content,
			Buttons = {
				{ Text = opts.CancelText or "Cancel", Callback = opts.OnCancel },
				{ Text = opts.ConfirmText or "Confirm", Danger = opts.Danger,Callback=opts.OnConfirm},
			},
		})
	end

	--=========================================================
	-- NOTIFICATION MANAGER
	--=========================================================
	local NOTIF_TYPE_KEY = { Info = "Info", 
		Success = "Success", Warning = "Warning", Error = "DangerText" }

	local NOTIF_GLYPH = { Info = "i", Success = "✓", Warning = "!", Error = "×" }

	local function spawnNotification(opts: { [string]: any })
		if Destroyed then return end
		activeNotificationCount += 1

		local kind = tostring(opts.Type or "Info")
		if not NOTIF_TYPE_KEY[kind] then kind = "Info" end
		local accentKey = NOTIF_TYPE_KEY[kind]

		local Card = Instance.new("CanvasGroup")
		Card.Size = UDim2.new(1, 0, 0, 0)
		Card.AutomaticSize = Enum.AutomaticSize.Y
		Card.GroupTransparency = 1
		Card.LayoutOrder = math.floor(os.clock() * 1000) -- mais nova embaixo
		Card.Parent = NotificationHolder
		createCorner(Card, 8)
		local Stroke = createStroke(Card, Theme.Border, 1)
		registerTheme(Card, "BackgroundColor3", "Card")
		registerTheme(Stroke, "Color", "Border")

		local Body = Instance.new("Frame")
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.Parent = Card

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 12)
		Padding.PaddingBottom = UDim.new(0, 16)
		Padding.PaddingLeft = UDim.new(0, 40)
		Padding.PaddingRight = UDim.new(0, 44)
		Padding.Parent = Body

		local Layout = Instance.new("UIListLayout")
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, 4)
		Layout.Parent = Body

		-- Símbolo + cor: o tipo não depende só da cor.
		local Glyph = createLabel(Card, {
			Text = NOTIF_GLYPH[kind], Font = Enum.Font.GothamBold, TextSize = 16,
			Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 16, 0, 12),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		registerTheme(Glyph, "TextColor3", accentKey)

		local TitleLbl = createLabel(Body, {
			Text = tostring(opts.Title or ""), Size = UDim2.new(1, 0, 0, 16),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true,
		})
		TitleLbl.LayoutOrder = 1
		registerTheme(TitleLbl, "TextColor3", "Text")

		if opts.Content and opts.Content ~= "" then
			local ContentLbl = createLabel(Body, {
				Text = tostring(opts.Content), Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.Y, TextSize = 12, TextWrapped = true,
			})
			ContentLbl.LayoutOrder = 2
			registerTheme(ContentLbl, "TextColor3", "SecondaryText")
		end

		if typeof(opts.Action) == "table" then
			local ActionBtn = Instance.new("TextButton")
			ActionBtn.LayoutOrder = 3
			ActionBtn.Size = UDim2.new(0, 96, 0, 44)
			ActionBtn.Text = tostring(opts.Action.Text or "Open")
			ActionBtn.TextSize = 12
			ActionBtn.Font = Enum.Font.GothamBold
			ActionBtn.Parent = Body
			createCorner(ActionBtn, 8)
			registerTheme(ActionBtn, "BackgroundColor3", "Button")
			registerTheme(ActionBtn, "TextColor3", "Text")
			interactive(ActionBtn, nil, function() return Theme.Button end)
			track(ActionBtn.MouseButton1Click:Connect(function()
				if opts.Action.Callback then pcall(opts.Action.Callback) end
			end))
		end

		local CloseBtn = Instance.new("TextButton")
		CloseBtn.Size = UDim2.new(0, 44, 0, 44)
		CloseBtn.Position = UDim2.new(1, 0, 0, 0)
		CloseBtn.AnchorPoint = Vector2.new(1, 0)
		CloseBtn.BackgroundTransparency = 1
		CloseBtn.Text = ""
		CloseBtn.Parent = Card
		createIcon(CloseBtn, "close", "SecondaryText")

		local DurationBar = Instance.new("Frame")
		DurationBar.Size = UDim2.new(1, 0, 0, 2)
		DurationBar.Position = UDim2.new(0, 0, 1, -2)
		DurationBar.BorderSizePixel = 0
		DurationBar.Parent = Card
		registerTheme(DurationBar, "BackgroundColor3", accentKey)

		local duration = math.max(0.1, tonumber(opts.Duration) or 4)
		local remaining = duration
		local removed, paused = false, false
		local heartbeat: RBXScriptConnection? = nil

		local function finishRemoval()
			if removed then return end
			removed = true
			if heartbeat then heartbeat:Disconnect() end
			activeNotificationCount = math.max(0, activeNotificationCount - 1)
			tween(Card, { GroupTransparency = 1 }, Animation.Fast)
			task.delay(Animation.Fast, function()
				pcall(function() Card:Destroy() end)
				tryDequeueNotification()
			end)
		end

		tween(Card, { GroupTransparency = 0 }, Animation.Normal)

		track(CloseBtn.MouseButton1Click:Connect(finishRemoval))
		track(Card.MouseEnter:Connect(function() paused = true end))
		track(Card.MouseLeave:Connect(function() paused = false end))

		heartbeat = track(RunService.Heartbeat:Connect(function(dt)
			if Destroyed or removed or paused then return end
			remaining -= dt
			DurationBar.Size = UDim2.new(math.clamp(remaining / duration, 0, 1), 0, 0, 2)
			if remaining <= 0 then
				finishRemoval()
			end
		end))
	end

	-- UI:Notify({ Title, Content, Type = "Info"|"Success"|"Warning"|"Error", 
	-- Duration, Action = { Text, Callback } })
	function UI:Notify(opts: { [string]: any }?)
		if Destroyed then return end
		opts = opts or {}
		if activeNotificationCount >= MAX_VISIBLE_NOTIFICATIONS then
			table.insert(NotificationQueue, function() spawnNotification(opts) end)
			return
		end
		spawnNotification(opts)
	end

	--=========================================================
	-- COMMAND PALETTE
	--=========================================================
	local CommandRegistry: { [string]: { Name: string, Description: string?, 
		Category: string?, Icon: string?, Callback: () -> () } } = {}
	local CommandOrder: { string } = {}
	local CommandPaletteEnabled = true
	local CommandPaletteKey = Enum.KeyCode.K
	local paletteOpen = false
	local paletteResultButtons: { { Frame: Frame, Name: string } } = {}
	local paletteSelectedIndex = 1

	local function clearPaletteResults()
		for _, child in ipairs(PaletteResults:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		table.clear(paletteResultButtons)
	end

	local openCommandPalette
	local closeCommandPalette

	local function highlightPaletteSelection()
		for i, entry in ipairs(paletteResultButtons) do
			entry.Frame.BackgroundColor3 = (i == paletteSelectedIndex) 
				and Theme.Accent or Theme.Button
			local lbl = entry.Frame:FindFirstChild("Label") :: TextLabel?
			if lbl then
				lbl.TextColor3 = (i == paletteSelectedIndex) and Theme.OnAccentText or Theme.Text
			end
		end
	end

	local function executePaletteSelection()
		local entry = paletteResultButtons[paletteSelectedIndex]
		if not entry then return end
		local cmd = CommandRegistry[entry.Name]
		if cmd then pcall(cmd.Callback) end
	end

	local function rebuildPaletteResults(query: string)
		clearPaletteResults()
		query = string.lower(query or "")

		-- Simple relevance ranking: exact prefix match first, then
		-- substring anywhere in the name, then substring in the
		-- description/category. Cheap enough to run on every keystroke
		-- even with a few hundred registered commands.
		local scored: { { Name: string, Score: number } } = {}
		for _, name in ipairs(CommandOrder) do
			local cmd = CommandRegistry[name]
			if cmd then
				if query == "" then
					table.insert(scored, { Name = name, Score = 0 })
				else
					local lname = string.lower(cmd.Name)
					local ldesc = string.lower(cmd.Description or "")
					local lcat = string.lower(cmd.Category or "")
					local score: number? = nil
					if lname:sub(1, #query) == query then
						score = 3
					elseif lname:find(query, 1, true) then
						score = 2
					elseif ldesc:find(query, 1, true) or lcat:find(query, 1, true) then
						score = 1
					end
					if score then
						table.insert(scored, { Name = name, Score = score })
					end
				end
			end
		end
		table.sort(scored, function(a, b) return a.Score > b.Score end)

		PaletteEmptyLabel.Visible = (#scored == 0)

		for i, s in ipairs(scored) do
			local cmd = CommandRegistry[s.Name]
			if cmd then
				local Row = Instance.new("TextButton")
				Row.Text = ""
				Row.AutoButtonColor = false
				Row.ZIndex = 603
				Row.Size = UDim2.new(1, 0, 0, 44)
				Row.BackgroundColor3 = Theme.Button
				Row.LayoutOrder = i
				Row.Parent = PaletteResults
				createCorner(Row, 8)
				local index = i
				Row.MouseEnter:Connect(function()
					paletteSelectedIndex = index
					highlightPaletteSelection()
				end)
				Row.MouseButton1Click:Connect(function()
					paletteSelectedIndex = index
					executePaletteSelection()
					closeCommandPalette()
				end)

				local Label = createLabel(Row, {
					Name = "Label",
					Text = cmd.Category and (cmd.Name .. "   ·   " .. cmd.Category) or cmd.Name,
					Size = UDim2.new(1, -16, 1, 0),
					Position = UDim2.new(0, 8, 0, 0),
					TextSize = 14, TextColor3 = Theme.Text,
				})
				Label.ZIndex = 604
				Label.Name = "Label"

				table.insert(paletteResultButtons, { Frame = Row, Name = s.Name })
			end
		end

		paletteSelectedIndex = 1
		highlightPaletteSelection()
	end

	local paletteInputConns: { RBXScriptConnection } = {}

	-- Forward-declared because the global INPUT section above (evaluated at
	-- Hub-creation time, but only ever CALLED later on real key presses)
	-- needs to reference these before their bodies are assigned here.
	openCommandPalette = function()
		if Destroyed or paletteOpen or not CommandPaletteEnabled then return end
		paletteOpen = true
		PaletteOverlay.Visible = true
		PaletteOverlay.BackgroundTransparency = 1
		tween(PaletteOverlay, { BackgroundTransparency = 0.4 }, Animation.Normal)
		local width = math.min(420, ScreenGui.AbsoluteSize.X - 32)
		PalettePanel.Size = UDim2.new(0, width, 0, 76)
		PaletteInput.Text = ""
		rebuildPaletteResults("")
		PaletteInput:CaptureFocus()

		local function resizeToResults()
			local count = #paletteResultButtons
			-- 4,5 linhas visíveis: o item cortado indica que há rolagem.
			local listHeight = count == 0 and 36 or math.min(count * 48 - 4, 214)
			PaletteResults.Size = UDim2.new(1, -16, 0, listHeight)
			tween(PalettePanel, { Size = UDim2.new(0, width, 0, 76 + listHeight + 8) }, Animation.Fast)
		end
		resizeToResults()

		table.insert(paletteInputConns,
			PaletteInput:GetPropertyChangedSignal("Text"):Connect(function()
				rebuildPaletteResults(PaletteInput.Text)
				resizeToResults()
			end))
	end

	closeCommandPalette = function()
		if Destroyed or not paletteOpen then return end
		paletteOpen = false
		for _, c in ipairs(paletteInputConns) do pcall(function() c:Disconnect() end) end
		table.clear(paletteInputConns)
		local t = tween(PaletteOverlay, { BackgroundTransparency = 1 }, Animation.Fast)
		if t then
			t.Completed:Once(function()
				if not paletteOpen then PaletteOverlay.Visible = false end
			end)
		else
			PaletteOverlay.Visible = false
		end
	end

	track(PaletteOverlay.MouseButton1Click:Connect(closeCommandPalette))

	track(PaletteInput.FocusLost:Connect(function(enterPressed)
		-- Sem Enter não fecha: fechar aqui cancelaria o clique/toque num resultado.
		if enterPressed then
			executePaletteSelection()
			closeCommandPalette()
		end
	end))

	track(UserInputService.InputBegan:Connect(function(input, gpe)
		if Destroyed or not paletteOpen then return end
		if input.KeyCode == Enum.KeyCode.Escape then
			closeCommandPalette()
		elseif input.KeyCode == Enum.KeyCode.Down then
			if #paletteResultButtons > 0 then
				paletteSelectedIndex = math.min(paletteSelectedIndex + 1, #paletteResultButtons)
				highlightPaletteSelection()
			end
		elseif input.KeyCode == Enum.KeyCode.Up then
			if #paletteResultButtons > 0 then
				paletteSelectedIndex = math.max(paletteSelectedIndex - 1, 1)
				highlightPaletteSelection()
			end
		end
	end))

	function UI:RegisterCommand(def: { [string]: any })
		if typeof(def) ~= "table" or type(def.Name) ~= "string" or def.Name == "" then
			warnInvalid("RegisterCommand: a non-empty 'Name' is required")
			return
		end
		CommandRegistry[def.Name] = {
			Name = def.Name,
			Description = def.Description,
			Category = def.Category,
			Icon = def.Icon,
			Callback = def.Callback or function() end,
		}
		if not table.find(CommandOrder, def.Name) then
			table.insert(CommandOrder, def.Name)
		end
		if def.Keybind then
			UI:RegisterHotkey({ Name = "__command_" .. def.Name,
				Key = def.Keybind, Callback = def.Callback })
		end
	end

	function UI:UnregisterCommand(name: string)
		CommandRegistry[name] = nil
		local idx = table.find(CommandOrder, name)
		if idx then table.remove(CommandOrder, idx) end
	end

	function UI:ClearCommands()
		table.clear(CommandRegistry)
		table.clear(CommandOrder)
	end

	function UI:CommandPalette(opts: { [string]: any }?)
		opts = opts or {}
		if opts.Keybind then CommandPaletteKey = opts.Keybind end
		CommandPaletteEnabled = true
	end

	function UI:SetCommandPaletteEnabled(enabled: boolean)
		CommandPaletteEnabled = enabled and true or false
		if not CommandPaletteEnabled then closeCommandPalette() end
	end

	--=========================================================
	-- ACCOUNTABILITY
	--=========================================================

	local function updateResponsiveness()
		if Destroyed then return end
		if not Camera then return end
		local vp = Camera.ViewportSize
		local compact = vp.X <= 640 or vp.Y <= 480
		if compact then
			SizeConstraint.MinSize = Vector2.new(300, 240)
			SizeConstraint.MaxSize = Vector2.new(
				math.max(300, vp.X - 32), math.max(240, vp.Y - 32))
			MainFrame.Size = UDim2.new(0.92, 0, 0.84, 0)
		else
			SizeConstraint.MinSize = Vector2.new(440, 320)
			SizeConstraint.MaxSize = Vector2.new(680, 480)
			MainFrame.Size = UDim2.new(0.4, 0, 0.6, 0)
		end
		local side = vp.X <= 480 and 104 or 144
		Sidebar.Size = UDim2.new(0, side, 1, 0)
		PageContainer.Size = UDim2.new(1, -side, 1, 0)
		PageContainer.Position = UDim2.new(0, side, 0, 0)
	end

	local cameraViewportConn: RBXScriptConnection? = nil

	local function watchCamera(cam: Camera?)
		if cameraViewportConn then
			cameraViewportConn:Disconnect()
			cameraViewportConn = nil
		end
		Camera = cam
		if Camera then
			cameraViewportConn = track(Camera:GetPropertyChangedSignal("ViewportSize")
				:Connect(updateResponsiveness))
		end
		updateResponsiveness()
	end

	watchCamera(workspace.CurrentCamera)

	track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if Destroyed then return end
		watchCamera(workspace.CurrentCamera)
	end))

	--=========================================================
	-- INPUT (drag from window, custom drag, menu key, keyboard shortcut capture)
	--=========================================================

	track(UserInputService.InputChanged:Connect(function(input)
		if Destroyed then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then

			if HubState.Dragging and HubState.DragStart and HubState.DragStartFramePos then
				local delta = input.Position - HubState.DragStart
				MainFrame.Position = UDim2.new(
					HubState.DragStartFramePos.X.Scale, HubState.DragStartFramePos.X.Offset + delta.X,
					HubState.DragStartFramePos.Y.Scale, HubState.DragStartFramePos.Y.Offset + delta.Y
				)
			end

			if HubState.ActiveDrag then
				HubState.ActiveDrag(input.Position)
			end
		end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			endDrag()
		end
	end))

	track(UserInputService.WindowFocusReleased:Connect(function()
		-- Safety net: if the input is lost without a corresponding
		-- InputEnded (window switch, Alt-Tab, etc.), this ensures that the
		-- Hub does not get "stuck" in drag mode.
		endDrag()
	end))

	track(UserInputService.InputBegan:Connect(function(input, gpe)
		if Destroyed then return end

		if HubState.KeybindCapture then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local capture = HubState.KeybindCapture
				HubState.KeybindCapture = nil
				HubState.KeybindCancel = nil
				capture(input.KeyCode)
			end
			return
		end

		if not gpe and input.KeyCode == MenuKey then
			toggleMenuInternal()
			return
		end

		-- Hotkeys and the Command Palette shortcut must never fire while the
		-- player is typing in ANY TextBox (this one's search boxes included),
		-- and must respect gameProcessedEvent like any other UI shortcut.
		if gpe then return end
		if UserInputService:GetFocusedTextBox() then return end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

		if CommandPaletteEnabled and input.KeyCode == CommandPaletteKey then
			local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) 
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			if ctrlHeld then
				openCommandPalette()
				return
			end
		end

		for _, name in ipairs(HotkeyOrder) do
			local entry = HotkeyRegistry[name]
			if entry and entry.Key == input.KeyCode and modifiersHeldMatch(entry) then
				pcall(entry.Callback)
			end
		end
	end))

	--=========================================================
	-- COMPONENT HELPERS
	--=========================================================

	local function createCardContainer(parent: Instance, height: number): Frame
		local Container = Instance.new("Frame")
		Container.Size = UDim2.new(1, 0, 0, height)
		Container.BackgroundColor3 = Theme.Card
		Container.BorderSizePixel = 0
		Container.Parent = parent
		createCorner(Container, 8)
		local Stroke = createStroke(Container, Theme.Border, 1)
		registerTheme(Container, "BackgroundColor3", "Card")
		registerTheme(Stroke, "Color", "Border")
		return Container
	end

	local function createTitleSub(container: Instance,
		title: string?, subtitle: string?, rightPad: number?, topAlign: boolean?): (TextLabel, TextLabel)
		rightPad = rightPad or 88
		local hasSub = subtitle ~= nil and subtitle ~= ""
		local TitleLbl = createLabel(container, {
			Text = title or "",
			Size = UDim2.new(1, -(rightPad + 16), 0, 18),
			-- Sem subtítulo, o título fica centrado no cabeçalho de 60px.
			Position = UDim2.new(0, 16, 0, (hasSub or topAlign) and 12 or 21),
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			TextColor3 = Theme.Text,
		})
		TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		registerTheme(TitleLbl, "TextColor3", "Text")

		local SubLbl = createLabel(container, {
			Text = subtitle or "",
			Size = UDim2.new(1, -(rightPad + 16), 0, 16),
			Position = UDim2.new(0, 16, 0, 30),
			TextSize = 12,
			TextColor3 = Theme.SecondaryText,
		})
		SubLbl.TextTruncate = Enum.TextTruncate.AtEnd
		SubLbl.Visible = hasSub
		registerTheme(SubLbl, "TextColor3", "SecondaryText")

		return TitleLbl, SubLbl
	end

	--=========================================================
	-- CreateTab
	--=========================================================

	function UI:CreateTab(tabName: string)
		if type(tabName) ~= "string" or tabName == "" then
			warnInvalid("CreateTab: Invalid name; using 'Tab'")
			tabName = "Tab"
		end

		local Tab = {}

		local TabPage: ScrollingFrame? = nil
		local function TabContent_isActive(): boolean
			return TabPage ~= nil and TabPage.Visible
		end

		local TabButton = Instance.new("TextButton")
		TabButton.Name = tabName .. "TabBtn"
		TabButton.Size = UDim2.new(1, 0, 0, 44)
		TabButton.BackgroundColor3 = Theme.Card
		TabButton.BackgroundTransparency = 1
		TabButton.Text = tabName
		TabButton.TextSize = 14
		TabButton.Font = Enum.Font.GothamMedium
		TabButton.TextTruncate = Enum.TextTruncate.AtEnd
		TabButton.TextColor3 = Theme.SecondaryText
		TabButton.AutoButtonColor = false
		TabButton.Parent = TabButtonsScroll
		createCorner(TabButton, 8)
		registerTheme(TabButton, "BackgroundColor3", "Card")

		local ActiveIndicator = Instance.new("Frame")
		ActiveIndicator.Size = UDim2.new(0, 3, 0.6, 0)
		ActiveIndicator.Position = UDim2.new(0, 4, 0.5, 0)
		ActiveIndicator.AnchorPoint = Vector2.new(0, 0.5)
		ActiveIndicator.BackgroundColor3 = Theme.Accent
		ActiveIndicator.BackgroundTransparency = 1
		ActiveIndicator.BorderSizePixel = 0
		ActiveIndicator.Parent = TabButton
		registerTheme(ActiveIndicator, "BackgroundColor3", "Accent")

		interactive(TabButton, nil, function() return Theme.Card end)
		track(TabButton.MouseEnter:Connect(function()
			if not TabContent_isActive() then tween(TabButton, { BackgroundTransparency = 1 }, Animation.Fast) end
		end))
		track(TabButton.MouseLeave:Connect(function()
			if not TabContent_isActive() then tween(TabButton, { BackgroundTransparency = 1 }, Animation.Fast) end
		end))

		local TabContent = Instance.new("ScrollingFrame")
		TabPage = TabContent
		TabContent.Name = tabName .. "Page"
		TabContent.Size = UDim2.new(1, 0, 1, 0)
		TabContent.BackgroundTransparency = 1
		TabContent.BorderSizePixel = 0
		TabContent.ScrollBarThickness = 2
		TabContent.ScrollBarImageColor3 = Theme.Scrollbar
		TabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
		TabContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
		TabContent.Visible = false
		TabContent.Parent = Pages
		registerTheme(TabContent, "ScrollBarImageColor3", "Scrollbar")

		local ContentLayout = Instance.new("UIListLayout")
		ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ContentLayout.Padding = UDim.new(0, 8)
		ContentLayout.Parent = TabContent

		local ContentPadding = Instance.new("UIPadding")
		ContentPadding.PaddingTop = UDim.new(0, 4)
		ContentPadding.PaddingBottom = UDim.new(0, 16)
		ContentPadding.PaddingLeft = UDim.new(0, 16)
		ContentPadding.PaddingRight = UDim.new(0, 16)
		ContentPadding.Parent = TabContent

		local function activateTab()
			if Destroyed then return end
			for _, t in ipairs(AllTabs) do
				if t.Button ~= TabButton then
					t.Content.Visible = false
				end
				tween(t.Button, { TextColor3 = Theme.SecondaryText,
					BackgroundTransparency = 1 }, Animation.Fast)
				tween(t.Indicator, { BackgroundTransparency = 1 }, Animation.Fast)
			end

			TabContent.Visible = true
			tween(TabButton, { TextColor3 = Theme.Text, BackgroundTransparency = 0 }, Animation.Fast)
			tween(ActiveIndicator, { BackgroundTransparency = 0 }, Animation.Fast)
			PageHeader.Text = tabName
		end

		track(TabButton.MouseButton1Click:Connect(activateTab))

		table.insert(AllTabs, {
			Button = TabButton,
			Content = TabContent,
			Indicator = ActiveIndicator,
			Name = tabName,
		})

		if #AllTabs == 1 then
			TabContent.Visible = true
			TabButton.TextColor3 = Theme.Text
			TabButton.BackgroundTransparency = 0
			ActiveIndicator.BackgroundTransparency = 0
			PageHeader.Text = tabName
		end

		--=====================================================
		-- Tab:CreateCard
		--=====================================================

		function Tab:CreateCard(title: string?, description: string?): Frame
			local Card = Instance.new("Frame")
			Card.Size = UDim2.new(1, 0, 0, 0)
			Card.AutomaticSize = Enum.AutomaticSize.Y
			Card.BackgroundColor3 = Theme.Card
			Card.BorderSizePixel = 0
			Card.Parent = TabContent
			createCorner(Card, 8)
			local Stroke = createStroke(Card, Theme.Border, 1)
			registerTheme(Card, "BackgroundColor3", "Card")
			registerTheme(Stroke, "Color", "Border")

			local Padding = Instance.new("UIPadding")
			Padding.PaddingTop = UDim.new(0, 16)
			Padding.PaddingBottom = UDim.new(0, 16)
			Padding.PaddingLeft = UDim.new(0, 16)
			Padding.PaddingRight = UDim.new(0, 16)
			Padding.Parent = Card

			local Layout = Instance.new("UIListLayout")
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
			Layout.Padding = UDim.new(0, 8)
			Layout.Parent = Card

			local TitleLbl = createLabel(Card, {
				Text = title or "",
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.Y,
				Font = Enum.Font.GothamBold,
				TextSize = 16,
				TextColor3 = Theme.Text,
				TextWrapped = true,
			})
			registerTheme(TitleLbl, "TextColor3", "Text")

			if description and description ~= "" then
				local DescLbl = createLabel(Card, {
					Text = description,
					Size = UDim2.new(1, 0, 0, 14),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextSize = 14,
					TextColor3 = Theme.SecondaryText,
					TextWrapped = true,
				})
				registerTheme(DescLbl, "TextColor3", "SecondaryText")
			end

			return Card
		end

		--=====================================================
		-- Tab:CreateToggle
		--=====================================================

		function Tab:CreateToggle(title: string?, 
			defaultState: boolean?, callback: ((boolean) -> ())?)
			if typeof(defaultState) ~= "boolean" then
				defaultState = false
			end
			callback = callback or function() end
			local state = defaultState :: boolean

			local Container = createCardContainer(TabContent, 48)
			local Label = createLabel(Container, {
				Text = title or "",
				Size = UDim2.new(1, -80, 1, 0),
				Position = UDim2.new(0, 16, 0, 0),
				Font = Enum.Font.GothamMedium,
				TextSize = 14,
				TextColor3 = Theme.Text,
			})
			registerTheme(Label, "TextColor3", "Text")

			local Track = Instance.new("Frame")
			Track.Size = UDim2.new(0, 44, 0, 24)
			Track.Position = UDim2.new(1, -16, 0.5, 0)
			Track.AnchorPoint = Vector2.new(1, 0.5)
			Track.BackgroundColor3 = state and Theme.Accent or Theme.Toggle
			Track.BorderSizePixel = 0
			Track.Parent = Container
			createCorner(Track, 12)

			local Thumb = Instance.new("Frame")
			Thumb.Size = UDim2.new(0, 16, 0, 16)
			Thumb.Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0)
			Thumb.AnchorPoint = Vector2.new(0, 0.5)
			Thumb.BackgroundColor3 = state and Theme.ThumbOn or Theme.ThumbOff
			Thumb.BorderSizePixel = 0
			Thumb.Parent = Track
			createCorner(Thumb, 14)

			registerRefresher(function()
				Track.BackgroundColor3 = state and Theme.Accent or Theme.Toggle
				Thumb.BackgroundColor3 = state and Theme.ThumbOn or Theme.ThumbOff
			end)

			local ClickBtn = Instance.new("TextButton")
			ClickBtn.Size = UDim2.new(1, 0, 1, 0)
			ClickBtn.BackgroundTransparency = 1
			ClickBtn.Text = ""
			ClickBtn.Parent = Container

			local function updateToggle(newState: boolean, fireCallback: boolean)
				if Destroyed then return end
				local resolved = newState and true or false
				local changed = resolved ~= state
				state = resolved
				tween(Track, { BackgroundColor3 = state 
					and Theme.Accent or Theme.Toggle }, Animation.Fast)
				tween(Thumb, {
					Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
					BackgroundColor3 = state and Theme.ThumbOn or Theme.ThumbOff,
				}, Animation.Fast)
				if fireCallback and changed then
					pcall(callback, state)
				end
			end

			track(ClickBtn.MouseButton1Click:Connect(function()
				updateToggle(not state, true)
			end))

			interactive(ClickBtn, Container, function() return Theme.Card end)
			createCorner(ClickBtn, 8)

			local Handle = {
				Set = function(v: boolean) updateToggle(v, true) end,
				Get = function() return state end,
			}
			attachConfigKey(Handle, "boolean")
			return Handle
		end

		--=====================================================
		-- Tab:CreateDropdown
		--=====================================================

		function Tab:CreateDropdown(title: string?, 
			subtitle: string?, options: { any }?, defaultOption: any, callback: ((any) -> ())?)
			if typeof(options) ~= "table" then options = {} end
			local rawOptions = options :: { any }

			local cleanOptions: { any } = {}
			do
				local seen: { [any]: boolean } = {}
				for _, opt in ipairs(rawOptions) do
					if seen[opt] then
						warnInvalid(("CreateDropdown '%s': duplicate option '%s' ignored"):format(
							tostring(title), tostring(opt)))
					else
						seen[opt] = true
						table.insert(cleanOptions, opt)
					end
				end
			end

			if #cleanOptions == 0 then
				warnInvalid(("CreateDropdown '%s': no options provided"):format(tostring(title)))
			end

			local current = defaultOption
			if not table.find(cleanOptions, current) then
				current = cleanOptions[1]
			end
			local open = false
			callback = callback or function() end

			local HEADER_HEIGHT = 60

			local Container = createCardContainer(TabContent, HEADER_HEIGHT)
			Container.ClipsDescendants = true
			createTitleSub(Container, title, subtitle, 136)

			local SelectorBtn = Instance.new("TextButton")
			SelectorBtn.Size = UDim2.new(0, 128, 0, 44)
			SelectorBtn.Position = UDim2.new(1, -12, 0, 8)
			SelectorBtn.AnchorPoint = Vector2.new(1, 0)
			SelectorBtn.BackgroundColor3 = Theme.Button
			SelectorBtn.Text = current ~= nil and tostring(current) or "Select"
			SelectorBtn.TextTruncate = Enum.TextTruncate.AtEnd
			SelectorBtn.TextSize = 12
			SelectorBtn.Font = Enum.Font.GothamBold
			SelectorBtn.TextColor3 = Theme.Text
			SelectorBtn.AutoButtonColor = false
			SelectorBtn.Parent = Container
			createCorner(SelectorBtn, 8)
			local SelectorPadding = Instance.new("UIPadding")
			SelectorPadding.PaddingLeft = UDim.new(0, 8)
			SelectorPadding.PaddingRight = UDim.new(0, 28)
			SelectorPadding.Parent = SelectorBtn
			local Chevron, setChevron = createIcon(SelectorBtn, "chevron", "SecondaryText")
			Chevron.Position = UDim2.new(1, 16, 0.5, 0)
			local SelStroke = createStroke(SelectorBtn, Theme.Border, 1)
			registerTheme(SelectorBtn, "BackgroundColor3", "Button")
			registerTheme(SelectorBtn, "TextColor3", "Text")
			registerTheme(SelStroke, "Color", "Border")
			interactive(SelectorBtn, nil, function() return Theme.Button end)

			local DropList = Instance.new("Frame")
			DropList.Size = UDim2.new(1, -24, 0, 0)
			DropList.AutomaticSize = Enum.AutomaticSize.Y
			DropList.Position = UDim2.new(0, 12, 0, HEADER_HEIGHT)
			DropList.BackgroundTransparency = 1
			DropList.ClipsDescendants = false
			DropList.Parent = Container

			local ListLayout = Instance.new("UIListLayout")
			ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ListLayout.Padding = UDim.new(0, 4)
			ListLayout.Parent = DropList

			local entries: { { Value: any, Button: TextButton } } = {}

			local function setIndicator()
				SelectorBtn.Text = current ~= nil and tostring(current) or "Select"
				if setChevron then setChevron(open) end
			end

			local function resizeContainer()
				if open then
					tween(Container, {
						Size = UDim2.new(1, 0, 0, HEADER_HEIGHT + 
							8 + ListLayout.AbsoluteContentSize.Y),
					}, Animation.Normal)
				else
					tween(Container, { Size = UDim2.new(1, 0, 0, HEADER_HEIGHT) }, Animation.Normal)
				end
			end

			track(ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				if Destroyed then return end
				if open then resizeContainer() end
			end))

			local function setOptionVisual(entry: { Value: any, 
				Button: TextButton }, isSelected: boolean, animate: boolean)
				local bg = isSelected and Theme.Accent or Theme.Button
				local fg = isSelected and Theme.OnAccentText or Theme.SecondaryText
				if animate then
					tween(entry.Button, { BackgroundColor3 = bg }, Animation.Fast)
				else
					entry.Button.BackgroundColor3 = bg
				end
				entry.Button.TextColor3 = fg
				entry.Button.Text = (isSelected and "✓  " or "") .. tostring(entry.Value)
			end

			local function selectOption(opt: any, fireCallback: boolean)
				if Destroyed then return end
				local changed = opt ~= current
				current = opt
				setIndicator()
				for _, entry in ipairs(entries) do
					setOptionVisual(entry, entry.Value == current, true)
				end
				if fireCallback and changed then
					pcall(callback, current)
				end
			end

			for _, opt in ipairs(cleanOptions) do
				local OptBtn = Instance.new("TextButton")
				OptBtn.Size = UDim2.new(1, 0, 0, 44)
				OptBtn.Text = tostring(opt)
				OptBtn.TextSize = 12
				OptBtn.Font = Enum.Font.Gotham
				OptBtn.AutoButtonColor = false
				OptBtn.Parent = DropList
				createCorner(OptBtn, 8)

				local entry = { Value = opt, Button = OptBtn }
				table.insert(entries, entry)
				setOptionVisual(entry, opt == current, false)

				interactive(OptBtn, nil, function()
					return opt == current and Theme.Accent or Theme.Button
				end)

				track(OptBtn.MouseButton1Click:Connect(function()
					selectOption(opt, true)
					open = false
					setIndicator()
					resizeContainer()
				end))
			end

			registerRefresher(function()
				for _, entry in ipairs(entries) do
					setOptionVisual(entry, entry.Value == current, false)
				end
			end)

			track(SelectorBtn.MouseButton1Click:Connect(function()
				if Destroyed or #entries == 0 then return end
				open = not open
				setIndicator()
				resizeContainer()
			end))

			local Handle = {
				Set = function(opt: any)
					if not table.find(cleanOptions, opt) then
						warnInvalid(("Dropdown Set(): '%s' is not a valid option")
							:format(tostring(opt)))
						return
					end
					selectOption(opt, true)
				end,
				Get = function() return current end,
			}
			attachConfigKey(Handle, "string")
			return Handle
		end

		--=====================================================
		-- Tab:CreateSlider
		--=====================================================

		function Tab:CreateSlider(title: string?,subtitle: string?, minVal: number?, maxVal: number?, 
			defaultVal: number?, callback: ((number) -> ())?, step: number?)
			local minV = tonumber(minVal) or 0
			local maxV = tonumber(maxVal) or (minV + 100)
			if maxV <= minV then
				warnInvalid(("CreateSlider '%s': maxVal <= minVal, correcting")
					:format(tostring(title)))
				maxV = minV + 1
			end

			local stepV = tonumber(step)
			if stepV and stepV <= 0 then stepV = nil end

			local defV = tonumber(defaultVal)
			if defV == nil then defV = minV end
			defV = math.clamp(defV, minV, maxV)
			callback = callback or function() end

			-- Number of decimal places required to represent a
			-- number accurately, including scientific notation (e.g.,
			-- "1e-06", which Lua automatically uses for very
			-- small floats via tostring/%.14g). The previous version simply
			-- returned 0 in this case, which destroyed the precision of small values
			-- such as 0.000001.
			local function countDecimals(n: number): number
				if n ~= n or n == math.huge or n == -math.huge then
					return 0
				end
				if n == 0 then return 0 end

				local text = tostring(math.abs(n))

				local mantissa, exponent = text:match("^(%d+%.?%d*)[eE]([%+%-]?%d+)$")
				if mantissa then
					local mantDecimals = 0
					local dotPos = mantissa:find("%.")
					if dotPos then
						mantDecimals = #mantissa - dotPos
					end
					local expNum = tonumber(exponent) :: number
					return math.max(0, mantDecimals - expNum)
				end

				local dotPos = text:find("%.")
				if not dotPos then return 0 end
				return #text - dotPos
			end

			local decimals: number
			if stepV then
				decimals = countDecimals(stepV)
			else
				decimals = math.max(countDecimals(minV), countDecimals(maxV), countDecimals(defV))
			end
			decimals = math.min(decimals, 12)

			local roundMult = decimals > 0 and (10 ^ decimals) or nil

			local function roundToStep(v: number): number
				if stepV then
					v = minV + math.floor(((v - minV) / stepV) + 0.5) * stepV
				end
				if roundMult then
					-- Reapplies rounding based on the slider's precision
					-- even after snapping by step: floating-point
					-- above (e.g., 0.1 + 0.2) can introduce noise
					-- such as 0.30000000000000004, and this cleans up that noise without
					-- losing the configured precision.
					v = math.floor(v * roundMult + 0.5) / roundMult
				end
				return math.clamp(v, minV, maxV)
			end

			local function formatVal(v: number): string
				if decimals > 0 then
					return string.format("%." .. decimals .. "f", v)
				end
				return tostring(math.floor(v + 0.5))
			end

			local current = roundToStep(defV)

			local Container = createCardContainer(TabContent, 88)
			createTitleSub(Container, title, subtitle, 80, true)

			local ValPill = Instance.new("Frame")
			ValPill.Size = UDim2.new(0, 64, 0, 24)
			ValPill.Position = UDim2.new(1, -16, 0, 12)
			ValPill.AnchorPoint = Vector2.new(1, 0)
			ValPill.BackgroundColor3 = Theme.Button
			ValPill.BorderSizePixel = 0
			ValPill.Parent = Container
			createCorner(ValPill, 20)
			registerTheme(ValPill, "BackgroundColor3", "Button")

			local ValLbl = createLabel(ValPill, {
				Text = formatVal(current), Size = UDim2.new(1, 0, 1, 0),
				Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			registerTheme(ValLbl, "TextColor3", "Text")

			local Track = Instance.new("Frame")
			Track.Size = UDim2.new(1, -32, 0, 6)
			Track.Position = UDim2.new(0, 16, 1, -24)
			Track.BackgroundColor3 = Theme.Toggle
			Track.BorderSizePixel = 0
			Track.Parent = Container
			createCorner(Track, 6)
			registerTheme(Track, "BackgroundColor3", "Toggle")

			local function pctOf(v: number): number
				return math.clamp((v - minV) / (maxV - minV), 0, 1)
			end

			local Fill = Instance.new("Frame")
			Fill.Size = UDim2.new(pctOf(current), 0, 1, 0)
			Fill.BackgroundColor3 = Theme.Accent
			Fill.BorderSizePixel = 0
			Fill.Parent = Track
			createCorner(Fill, 6)
			registerTheme(Fill, "BackgroundColor3", "Accent")

			local Knob = Instance.new("Frame")
			Knob.Size = UDim2.new(0, 16, 0, 16)
			Knob.Position = UDim2.new(pctOf(current), 0, 0.5, 0)
			Knob.AnchorPoint = Vector2.new(0.5, 0.5)
			Knob.BackgroundColor3 = Theme.Accent
			Knob.BorderSizePixel = 0
			Knob.ZIndex = 3
			Knob.Parent = Track
			createCorner(Knob, 8)
			registerTheme(Knob, "BackgroundColor3", "Accent")

			local DragBtn = Instance.new("TextButton")
			DragBtn.Size = UDim2.new(1, 0, 0, 44)
			DragBtn.Position = UDim2.new(0, 0, 1, -44)
			DragBtn.BackgroundTransparency = 1
			DragBtn.Text = ""
			DragBtn.Parent = Container

			local function applyValue(val: number, fireCallback: boolean)
				if Destroyed then return end
				local newVal = roundToStep(val)
				local changed = newVal ~= current
				current = newVal
				local p = pctOf(current)
				ValLbl.Text = formatVal(current)
				tween(Fill, { Size = UDim2.new(p, 0, 1, 0) }, Animation.Fast)
				tween(Knob, { Position = UDim2.new(p, 0, 0.5, 0) }, Animation.Fast)
				if fireCallback and changed then
					pcall(callback, current)
				end
			end

			local function updateFromInputPos(inputPos: Vector3)
				local trackStart = Track.AbsolutePosition.X
				local trackWidth = math.max(1, Track.AbsoluteSize.X)
				local p = math.clamp((inputPos.X - trackStart) / trackWidth, 0, 1)
				applyValue(minV + (maxV - minV) * p, true)
			end

			track(DragBtn.InputBegan:Connect(function(input)
				if Destroyed then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					beginDrag(updateFromInputPos, input.Position)
				end
			end))

			local Handle = {
				Set = function(val: number)
					local v = tonumber(val)
					if v == nil then return end
					applyValue(v, true)
				end,
				Get = function() return current end,
			}
			attachConfigKey(Handle, "number")
			return Handle
		end

		--=====================================================
		-- Tab:CreateButton
		--=====================================================

		function Tab:CreateButton(title: string?, subtitle: string?, callback: (() -> ())?)
			callback = callback or function() end

			local Container = createCardContainer(TabContent, 60)
			createTitleSub(Container, title, subtitle, 104)

			local ActBtn = Instance.new("TextButton")
			ActBtn.Size = UDim2.new(0, 96, 0, 44)
			ActBtn.Position = UDim2.new(1, -8, 0.5, 0)
			ActBtn.AnchorPoint = Vector2.new(1, 0.5)
			ActBtn.Text = "Run"
			ActBtn.TextSize = 14
			ActBtn.Font = Enum.Font.GothamBold
			ActBtn.Parent = Container
			createCorner(ActBtn, 8)
			registerTheme(ActBtn, "BackgroundColor3", "Button")
			registerTheme(ActBtn, "TextColor3", "Text")
			interactive(ActBtn, nil, function() return Theme.Button end)

			-- Estados controlados por atributo:
			-- button:SetAttribute("Disabled", true) / button:SetAttribute("Loading", true)
			local idleText = ActBtn.Text
			local function refreshState()
				local loading = ActBtn:GetAttribute("Loading") == true
				local disabled = ActBtn:GetAttribute("Disabled") == true
				if loading then
					if ActBtn.Text ~= "Loading…" then idleText = ActBtn.Text end
					ActBtn.Text = "Loading…"
				elseif ActBtn.Text == "Loading…" then
					ActBtn.Text = idleText
				end
				ActBtn.TextColor3 = (loading or disabled) and Theme.DisabledText or Theme.Text
			end
			track(ActBtn:GetAttributeChangedSignal("Loading"):Connect(refreshState))
			track(ActBtn:GetAttributeChangedSignal("Disabled"):Connect(refreshState))
			registerRefresher(refreshState)

			-- O callback roda em outra thread; o botão mostra "Loading…" até ele terminar.
			track(ActBtn.MouseButton1Click:Connect(function()
				if Destroyed or ActBtn:GetAttribute("Disabled") or ActBtn:GetAttribute("Loading") then
					return
				end
				ActBtn:SetAttribute("Loading", true)
				task.spawn(function()
					pcall(callback)
					if not Destroyed then ActBtn:SetAttribute("Loading", false) end
				end)
			end))

			return ActBtn
		end

		--=====================================================
		-- Tab:CreateColorpicker
		--=====================================================

		function Tab:CreateColorpicker(title: string?, 
			subtitle: string?, defaultColor: Color3?, callback: ((Color3) -> ())?)
			if typeof(defaultColor) ~= "Color3" then
				defaultColor = Color3.fromRGB(255, 255, 255)
			end
			callback = callback or function() end

			local color = defaultColor :: Color3
			local h, s, v = color:ToHSV()
			local open = false

			local HEADER_HEIGHT = 60
			local EXPANDED_HEIGHT = 112

			local Container = createCardContainer(TabContent, HEADER_HEIGHT)
			Container.ClipsDescendants = true
			createTitleSub(Container, title, subtitle, 72)

			local PreviewBtn = Instance.new("TextButton")
			PreviewBtn.Size = UDim2.new(0, 56, 0, 44)
			PreviewBtn.Position = UDim2.new(1, -8, 0, 8)
			PreviewBtn.AnchorPoint = Vector2.new(1, 0)
			PreviewBtn.BackgroundColor3 = color
			PreviewBtn.Text = ""
			PreviewBtn.AutoButtonColor = false
			PreviewBtn.Parent = Container
			createCorner(PreviewBtn, 8)
			local PreviewStroke = createStroke(PreviewBtn, Theme.BorderActive, 1)
			registerTheme(PreviewStroke, "Color", "BorderActive")
			track(PreviewBtn.SelectionGained:Connect(function() PreviewStroke.Thickness = 2 end))
			track(PreviewBtn.SelectionLost:Connect(function() PreviewStroke.Thickness = 1 end))

			local Panel = Instance.new("Frame")
			Panel.Size = UDim2.new(1, -32, 0, 96)
			Panel.Position = UDim2.new(0, 16, 0, HEADER_HEIGHT + 4)
			Panel.BackgroundTransparency = 1
			Panel.Parent = Container

			local SVBox = Instance.new("Frame")
			SVBox.Size = UDim2.new(1, -36, 1, 0)
			SVBox.BackgroundTransparency = 1
			SVBox.BorderSizePixel = 0
			SVBox.ClipsDescendants = false
			SVBox.Parent = Panel

			local SVGradientLayer = Instance.new("Frame")
			SVGradientLayer.Size = UDim2.new(1, 0, 1, 0)
			SVGradientLayer.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			SVGradientLayer.BorderSizePixel = 0
			SVGradientLayer.ClipsDescendants = true
			SVGradientLayer.Parent = SVBox
			createCorner(SVGradientLayer, 6)

			local WhiteGrad = Instance.new("Frame")
			WhiteGrad.Size = UDim2.new(1, 0, 1, 0)
			WhiteGrad.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			WhiteGrad.BorderSizePixel = 0
			WhiteGrad.Parent = SVGradientLayer
			local WhiteGradient = Instance.new("UIGradient")
			WhiteGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			WhiteGradient.Parent = WhiteGrad

			local BlackGrad = Instance.new("Frame")
			BlackGrad.Size = UDim2.new(1, 0, 1, 0)
			BlackGrad.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			BlackGrad.BorderSizePixel = 0
			BlackGrad.Parent = SVGradientLayer
			local BlackGradient = Instance.new("UIGradient")
			BlackGradient.Rotation = 90
			BlackGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			})
			BlackGradient.Parent = BlackGrad

			-- SVDot/HueDot are "sights" that require guaranteed contrast
			-- regardless of hue or saturation; that is why they continue to use
			-- fixed black and white instead of theme colors (this is a
			-- functional requirement, not an aesthetic one).
			local SVDot = Instance.new("Frame")
			SVDot.Size = UDim2.new(0, 10, 0, 10)
			SVDot.AnchorPoint = Vector2.new(0.5, 0.5)
			SVDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			SVDot.ZIndex = 5
			SVDot.Parent = SVBox
			createCorner(SVDot, 10)
			createStroke(SVDot, Color3.fromRGB(0, 0, 0), 1.5)

			local HueBar = Instance.new("Frame")
			HueBar.Size = UDim2.new(0, 24, 1, 0)
			HueBar.Position = UDim2.new(1, 0, 0, 0)
			HueBar.AnchorPoint = Vector2.new(1, 0)
			HueBar.BorderSizePixel = 0
			HueBar.Parent = Panel
			createCorner(HueBar, 6)

			local HueGradient = Instance.new("UIGradient")
			HueGradient.Rotation = 90
			HueGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0 / 6, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(6 / 6, Color3.fromRGB(255, 0, 0)),
			})
			HueGradient.Parent = HueBar

			local HueDot = Instance.new("Frame")
			HueDot.Size = UDim2.new(1, 4, 0, 4)
			HueDot.AnchorPoint = Vector2.new(0.5, 0.5)
			HueDot.Position = UDim2.new(0.5, 0, 0, 0)
			HueDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			HueDot.BorderSizePixel = 0
			HueDot.ZIndex = 5
			HueDot.Parent = HueBar
			createCorner(HueDot, 2)

			local function updateVisuals()
				SVGradientLayer.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				SVDot.Position = UDim2.new(s, 0, 1 - v, 0)
				HueDot.Position = UDim2.new(0.5, 0, h, 0)
				PreviewBtn.BackgroundColor3 = color
			end
			updateVisuals()

			track(SVBox.InputBegan:Connect(function(input)
				if Destroyed then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					beginDrag(function(pos)
						if Destroyed then return end
						local relX = math.clamp((pos.X - 
							SVBox.AbsolutePosition.X) / math.max(1, SVBox.AbsoluteSize.X), 0, 1)
						local relY = math.clamp((pos.Y - 
							SVBox.AbsolutePosition.Y) / math.max(1, SVBox.AbsoluteSize.Y), 0, 1)
						s = relX
						v = 1 - relY
						color = Color3.fromHSV(h, s, v)
						updateVisuals()
						pcall(callback, color)
					end, input.Position)
				end
			end))

			track(HueBar.InputBegan:Connect(function(input)
				if Destroyed then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					beginDrag(function(pos)
						if Destroyed then return end
						h = math.clamp((pos.Y - HueBar.AbsolutePosition.Y) / 
							math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
						color = Color3.fromHSV(h, s, v)
						updateVisuals()
						pcall(callback, color)
					end, input.Position)
				end
			end))

			local sizeTween: Tween? = nil

			track(PreviewBtn.MouseButton1Click:Connect(function()
				if Destroyed then return end
				open = not open
				if sizeTween then
					sizeTween:Cancel()
				end
				sizeTween = tween(Container, {
					Size = open
						and UDim2.new(1, 0, 0, HEADER_HEIGHT + EXPANDED_HEIGHT)
						or UDim2.new(1, 0, 0, HEADER_HEIGHT),
				}, Animation.Normal)
			end))

			local Handle = {
				Set = function(newColor: Color3)
					if typeof(newColor) ~= "Color3" then
						warnInvalid("Colorpicker Set(): value is not a Color3")
						return
					end
					color = newColor
					h, s, v = color:ToHSV()
					updateVisuals()
					pcall(callback, color)
				end,
				Get = function() return color end,
			}
			attachConfigKey(Handle, "Color3")
			return Handle
		end

		--=====================================================
		-- Tab:CreateKeybind
		--=====================================================

		function Tab:CreateKeybind(title: string?, 
			subtitle: string?, defaultKey: Enum.KeyCode?, callback: ((Enum.KeyCode) -> ())?)
			if typeof(defaultKey) ~= "EnumItem" or defaultKey.EnumType ~= Enum.KeyCode then
				defaultKey = Enum.KeyCode.P
			end
			callback = callback or function() end
			local currentKey = defaultKey :: Enum.KeyCode
			local listening = false

			local Container = createCardContainer(TabContent, 60)
			createTitleSub(Container, title, subtitle or "Click and press a key", 120)

			local KeyBtn = Instance.new("TextButton")
			KeyBtn.Size = UDim2.new(0, 112, 0, 44)
			KeyBtn.Position = UDim2.new(1, -8, 0.5, 0)
			KeyBtn.AnchorPoint = Vector2.new(1, 0.5)
			KeyBtn.BackgroundColor3 = Theme.Button
			KeyBtn.Text = currentKey.Name
			KeyBtn.TextSize = 12
			KeyBtn.TextTruncate = Enum.TextTruncate.AtEnd
			KeyBtn.Font = Enum.Font.GothamBold
			KeyBtn.TextColor3 = Theme.Text
			KeyBtn.AutoButtonColor = false
			KeyBtn.Parent = Container
			createCorner(KeyBtn, 8)
			local KeyStroke = createStroke(KeyBtn, Theme.Border, 1)
			registerTheme(KeyBtn, "BackgroundColor3", "Button")
			registerTheme(KeyBtn, "TextColor3", "Text")
			interactive(KeyBtn, nil, function() return Theme.Button end)

			registerRefresher(function()
				KeyStroke.Color = listening and Theme.Accent or Theme.Border
			end)

			local captureFn: (Enum.KeyCode) -> ()
			local stopListening: () -> ()

			stopListening = function()
				listening = false
				if HubState.KeybindCapture == captureFn then
					HubState.KeybindCapture = nil
				end
				if HubState.KeybindCancel == stopListening then
					HubState.KeybindCancel = nil
				end
				tween(KeyStroke, { Color = Theme.Border }, Animation.Fast)
				KeyBtn.Text = currentKey.Name
			end

			captureFn = function(key: Enum.KeyCode)
				if Destroyed then return end
				if key == Enum.KeyCode.Escape then
					stopListening()
					return
				end
				currentKey = key
				stopListening()
				pcall(callback, currentKey)
			end

			track(KeyBtn.MouseButton1Click:Connect(function()
				if Destroyed then return end
				if listening then
					stopListening()
					return
				end
				-- Ensures that only one key capture is active in the Hub
				-- at a time: if another keybinding (from this or any
				-- other component) is already capturing, it cancels it
				-- properly first (exits `listening` mode, restores the
				-- original text/appearance, and clears its state) before this one
				-- takes over the capture.
				if HubState.KeybindCancel then
					HubState.KeybindCancel()
				end
				listening = true
				HubState.KeybindCapture = captureFn
				HubState.KeybindCancel = stopListening
				KeyBtn.Text = "Press a key"
				tween(KeyStroke, { Color = Theme.Accent }, Animation.Fast)
			end))

			local Handle = {
				Set = function(key: Enum.KeyCode)
					if typeof(key) ~= "EnumItem" or key.EnumType ~= Enum.KeyCode then
						warnInvalid("Keybind Set(): The value is not a valid Enum.KeyCode")
						return
					end
					currentKey = key
					KeyBtn.Text = key.Name
					pcall(callback, key)
				end,
				Get = function() return currentKey end,
			}
			attachConfigKey(Handle, "EnumItem")
			return Handle
		end

		--=====================================================
		-- SIMPLE / STATIC COMPONENTS
		-- (Label, Paragraph, Divider/Separator, Spacer, Badge, Status)
		--=====================================================

		function Tab:CreateLabel(text: string?)
			local Lbl = createLabel(TabContent, {
				Text = text or "",
				Size = UDim2.new(1, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.Y,
				Font = Enum.Font.GothamMedium,
				TextSize = 14,
				TextColor3 = Theme.Text,
				TextWrapped = true,
			})
			registerTheme(Lbl, "TextColor3", "Text")
			return {
				Set = function(t: string) Lbl.Text = t end,
				Get = function() return Lbl.Text end,
			}
		end

		function Tab:CreateParagraph(title: string?, body: string?)
			local Container = Instance.new("Frame")
			Container.Size = UDim2.new(1, 0, 0, 0)
			Container.AutomaticSize = Enum.AutomaticSize.Y
			Container.BackgroundTransparency = 1
			Container.Parent = TabContent

			local Layout = Instance.new("UIListLayout")
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
			Layout.Padding = UDim.new(0, 4)
			Layout.Parent = Container

			if title and title ~= "" then
				local TitleLbl = createLabel(Container, {
					Text = title, Size = UDim2.new(1, 0, 0, 15),
					AutomaticSize = Enum.AutomaticSize.Y,
					Font = Enum.Font.GothamBold, TextSize = 16, 
					TextColor3 = Theme.Text, TextWrapped = true,
				})
				registerTheme(TitleLbl, "TextColor3", "Text")
			end
			local BodyLbl = createLabel(Container, {
				Text = body or "", Size = UDim2.new(1, 0, 0, 13),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = 14, TextColor3 = Theme.SecondaryText, TextWrapped = true,
			})
			registerTheme(BodyLbl, "TextColor3", "SecondaryText")

			return {
				Set = function(t: string) BodyLbl.Text = t end,
				Get = function() return BodyLbl.Text end,
			}
		end

		function Tab:CreateDivider()
			local Line = Instance.new("Frame")
			Line.Size = UDim2.new(1, 0, 0, 1)
			Line.BackgroundColor3 = Theme.Border
			Line.BorderSizePixel = 0
			Line.BackgroundTransparency = 0.5
			Line.Parent = TabContent
			registerTheme(Line, "BackgroundColor3", "Border")
			return Line
		end
		Tab.CreateSeparator = Tab.CreateDivider

		function Tab:CreateSpacer(height: number?)
			local Spacer = Instance.new("Frame")
			Spacer.Size = UDim2.new(1, 0, 0, tonumber(height) or 8)
			Spacer.BackgroundTransparency = 1
			Spacer.Parent = TabContent
			return Spacer
		end

		function Tab:CreateSection(title: string?)
			-- A labeled group header. Returns the Tab itself so subsequent
			-- Tab:Create*() calls read naturally as "inside" the section
			-- (components are still added in LayoutOrder, top to bottom).
			local Header = createLabel(TabContent, {
				Text = string.upper(title or ""),
				Size = UDim2.new(1, 0, 0, 32),
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = Theme.SecondaryText,
			})
			registerTheme(Header, "TextColor3", "SecondaryText")
			Header.TextYAlignment = Enum.TextYAlignment.Bottom
			return Tab
		end

		function Tab:CreateBadge(text: string?, colorKey: string?)
			local key = (colorKey and Theme[colorKey]) and colorKey or "Accent"
			local Badge = Instance.new("Frame")
			Badge.Size = UDim2.new(0, 0, 0, 24)
			Badge.AutomaticSize = Enum.AutomaticSize.X
			Badge.BackgroundColor3 = (Theme :: any)[key]
			Badge.Parent = TabContent
			createCorner(Badge, 12)
			registerTheme(Badge, "BackgroundColor3", key)

			local Padding = Instance.new("UIPadding")
			Padding.PaddingLeft = UDim.new(0, 8)
			Padding.PaddingRight = UDim.new(0, 8)
			Padding.Parent = Badge

			local Lbl = createLabel(Badge, {
				Text = text or "", Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.OnAccentText,
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			registerTheme(Lbl, "TextColor3", "OnAccentText")

			return {
				Set = function(t: string) Lbl.Text = t end,
				Get = function() return Lbl.Text end,
			}
		end

		function Tab:CreateStatus(title: string?, state: string?)
			-- state: "Success" | "Warning" | "Error" | "Info" (defaults to Info)
			local stateKeyMap = { Success = "Success",
				Warning = "Warning", Error = "DangerText", Info = "Info" }
			local Container = createCardContainer(TabContent, 48)
			local Label = createLabel(Container, {
				Text = title or "", Size = UDim2.new(1, -128, 1, 0), Position = UDim2.new(0, 16, 0, 0),
				Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
			})
			registerTheme(Label, "TextColor3", "Text")

			local Dot = Instance.new("Frame")
			Dot.Size = UDim2.new(0, 8, 0, 8)
			Dot.Position = UDim2.new(1, -104, 0.5, 0)
			Dot.AnchorPoint = Vector2.new(0, 0.5)
			Dot.Parent = Container
			createCorner(Dot, 8)

			local StatusLbl = createLabel(Container, {
				Text = "", Size = UDim2.new(0, 72, 1, 0), Position = UDim2.new(1, -88, 0, 0),
				TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
			})

			local currentState = ""
			local function applyState(s: string)
				currentState = s
				local key = stateKeyMap[s] or "Info"
				Dot.BackgroundColor3 = (Theme :: any)[key]
				StatusLbl.TextColor3 = (Theme :: any)[key]
				StatusLbl.Text = s
			end
			registerRefresher(function() applyState(currentState) end)
			applyState(state or "Info")

			return {
				Set = function(s: string) applyState(s) end,
				Get = function() return currentState end,
			}
		end

		function Tab:CreateProgressBar(title: string?, min: number?, max: number?, default: number?)
			local minV = tonumber(min) or 0
			local maxV = tonumber(max) or 100
			if maxV <= minV then maxV = minV + 1 end
			local current = math.clamp(tonumber(default) or minV, minV, maxV)

			local Container = createCardContainer(TabContent, 56)
			createTitleSub(Container, title, "", 56, true)

			local PctLbl = createLabel(Container, {
				Text = "0%", Size = UDim2.new(0, 44, 0, 16), Position = UDim2.new(1, -16, 0, 12),
				AnchorPoint = Vector2.new(1, 0), Font = Enum.Font.GothamBold, TextSize = 12,
				TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Right,
			})
			registerTheme(PctLbl, "TextColor3", "Text")

			local Track = Instance.new("Frame")
			Track.Size = UDim2.new(1, -32, 0, 6)
			Track.Position = UDim2.new(0, 16, 1, -16)
			Track.BackgroundColor3 = Theme.Toggle
			Track.BorderSizePixel = 0
			Track.Parent = Container
			createCorner(Track, 6)
			registerTheme(Track, "BackgroundColor3", "Toggle")

			local Fill = Instance.new("Frame")
			Fill.BackgroundColor3 = Theme.Accent
			Fill.BorderSizePixel = 0
			Fill.Parent = Track
			createCorner(Fill, 6)
			registerTheme(Fill, "BackgroundColor3", "Accent")

			local function apply(v: number)
				current = math.clamp(v, minV, maxV)
				local p = (current - minV) / (maxV - minV)
				PctLbl.Text = string.format("%d%%", math.floor(p * 100 + 0.5))
				tween(Fill, { Size = UDim2.new(p, 0, 1, 0) }, Animation.Normal)
			end
			apply(current)

			return {
				Set = function(v: number) apply(tonumber(v) or current) end,
				Get = function() return current end,
			}
		end

		function Tab:CreateIconButton(icon: string?, title: string?, callback: (() -> ())?)
			-- No mandatory external assets: `icon` is shown as text (an emoji
			-- or a short glyph works well) unless it looks like an asset id,
			-- in which case an ImageLabel is used instead.
			callback = callback or function() end
			local Container = createCardContainer(TabContent, 48)

			local isAsset = type(icon) == "string" and icon:match("^rbxassetid://") ~= nil
			if isAsset then
				local Img = Instance.new("ImageLabel")
				Img.Size = UDim2.new(0, 20, 0, 20)
				Img.Position = UDim2.new(0, 16, 0.5, 0)
				Img.AnchorPoint = Vector2.new(0, 0.5)
				Img.BackgroundTransparency = 1
				Img.Image = icon
				Img.Parent = Container
			else
				createLabel(Container, {
					Text = icon or "•", Size = UDim2.new(0, 20, 1, 0), 
					Position = UDim2.new(0, 16, 0, 0),
					Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Center,
				})
			end

			local Label = createLabel(Container, {
				Text = title or "", Size = UDim2.new(1, -64, 1, 0), 
				Position = UDim2.new(0, 48, 0, 0),
				Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
			})
			registerTheme(Label, "TextColor3", "Text")

			local ClickBtn = Instance.new("TextButton")
			ClickBtn.Size = UDim2.new(1, 0, 1, 0)
			ClickBtn.BackgroundTransparency = 1
			ClickBtn.Text = ""
			ClickBtn.Parent = Container
			createCorner(ClickBtn, 8)
			interactive(ClickBtn, Container, function() return Theme.Card end)
			track(ClickBtn.MouseButton1Click:Connect(function()
				if Destroyed then return end
				pcall(callback)
			end))

			return Container
		end

		--=====================================================
		-- Tab:CreateTextbox
		--=====================================================

		function Tab:CreateTextbox(title: string?, subtitle: string?,
			defaultText: string?, placeholder: string?, callback: ((string) -> ())?)
			callback = callback or function() end
			local currentText = defaultText or ""

			local Container = createCardContainer(TabContent, 100)
			createTitleSub(Container, title, subtitle, 16, true)

			local Box = Instance.new("TextBox")
			Box.Size = UDim2.new(1, -32, 0, 44)
			Box.Position = UDim2.new(0, 16, 0, 48)
			Box.BackgroundColor3 = Theme.Button
			Box.Font = Enum.Font.Gotham
			Box.TextSize = 14
			Box.TextColor3 = Theme.Text
			Box.PlaceholderText = placeholder or ""
			Box.PlaceholderColor3 = Theme.SecondaryText
			Box.Text = currentText
			Box.ClearTextOnFocus = false
			Box.TextXAlignment = Enum.TextXAlignment.Left
			Box.Parent = Container
			createCorner(Box, 8)
			local BoxStroke = createStroke(Box, Theme.Border, 1)
			registerTheme(Box, "BackgroundColor3", "Button")
			registerTheme(Box, "TextColor3", "Text")
			registerTheme(BoxStroke, "Color", "Border")

			local Padding = Instance.new("UIPadding")
			Padding.PaddingLeft = UDim.new(0, 12)
			Padding.PaddingRight = UDim.new(0, 12)
			Padding.Parent = Box

			track(Box.Focused:Connect(function()
				BoxStroke.Color = Theme.Accent
				BoxStroke.Thickness = 2
			end))
			track(Box.FocusLost:Connect(function(enterPressed)
				BoxStroke.Color = Theme.Border
				BoxStroke.Thickness = 1
				if Destroyed then return end
				currentText = Box.Text
				pcall(callback, currentText, enterPressed)
			end))

			local Handle = {
				Set = function(t: string) currentText = t; Box.Text = t end,
				Get = function() return currentText end,
			}
			attachConfigKey(Handle, "string")
			return Handle
		end

		--=====================================================
		-- Tab:CreateSearchBox
		-- Filters this Tab's own components (matched by their visible label
		-- text) as the developer types. Cards whose title does not match are
		-- hidden rather than destroyed, so state (toggle values, etc.) is
		-- preserved while the filter is active.
		--=====================================================

		function Tab:CreateSearchBox(placeholder: string?, callback: ((string) -> ())?)
			callback = callback or function() end

			local Container = createCardContainer(TabContent, 80)
			createTitleSub(Container, "Search", "", 16, true)
			local Box = Instance.new("TextBox")
			Box.Size = UDim2.new(1, -32, 0, 44)
			Box.Position = UDim2.new(0, 16, 0, 32)
			Box.BackgroundTransparency = 1
			Box.Font = Enum.Font.Gotham
			Box.TextSize = 14
			Box.TextColor3 = Theme.Text
			Box.PlaceholderText = placeholder or "Search..."
			Box.PlaceholderColor3 = Theme.SecondaryText
			Box.Text = ""
			Box.ClearTextOnFocus = false
			Box.TextXAlignment = Enum.TextXAlignment.Left
			Box.Parent = Container
			registerTheme(Box, "TextColor3", "Text")

			track(Box:GetPropertyChangedSignal("Text"):Connect(function()
				if Destroyed then return end
				pcall(callback, Box.Text)
			end))

			return {
				Set = function(t: string) Box.Text = t end,
				Get = function() return Box.Text end,
			}
		end

		--=====================================================
		-- Tab:CreateList / CreateListBox
		--=====================================================

		function Tab:CreateList(opts: { [string]: any }?)
			opts = opts or {}
			local title = opts.Title
			local description = opts.Description
			local multiSelect = opts.MultiSelect and true or false
			local searchEnabled = opts.Search and true or false
			local callback = opts.Callback or function() end

			local items: { string } = {}
			do
				local seen: { [string]: boolean } = {}
				for _, it in ipairs(typeof(opts.Items) == "table" and opts.Items or {}) do
					local s = tostring(it)
					if not seen[s] then
						seen[s] = true
						table.insert(items, s)
					end
				end
			end

			local selected: { [string]: boolean } = {}
			if multiSelect then
				if typeof(opts.Default) == "table" then
					for _, v in ipairs(opts.Default) do selected[tostring(v)] = true end
				end
			else
				local def = opts.Default
				if def ~= nil and table.find(items, tostring(def)) then
					selected[tostring(def)] = true
				end
			end

			local HEADER_HEIGHT = (description and description ~= "") and 56 or 44
			local LIST_HEIGHT = 212 -- 4 linhas e meia: o corte indica rolagem

			local Outer = Instance.new("Frame")
			Outer.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT + (searchEnabled and 68 or 0) + 
				LIST_HEIGHT + 8)
			Outer.BackgroundColor3 = Theme.Card
			Outer.BorderSizePixel = 0
			Outer.Parent = TabContent
			createCorner(Outer, 8)
			local OuterStroke = createStroke(Outer, Theme.Border, 1)
			registerTheme(Outer, "BackgroundColor3", "Card")
			registerTheme(OuterStroke, "Color", "Border")

			createTitleSub(Outer, title, description, 136, true)

			local CountLbl = createLabel(Outer, {
				Text = "0", Size = UDim2.new(0, 112, 0, 18), Position = UDim2.new(1, -16, 0, 12),
				AnchorPoint = Vector2.new(1, 0), TextSize = 12, TextColor3 = Theme.SecondaryText,
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			registerTheme(CountLbl, "TextColor3", "SecondaryText")

			local searchQuery = ""
			local SearchBox: TextBox? = nil
			local yCursor = HEADER_HEIGHT

			if searchEnabled then
				local SearchLabel = createLabel(Outer, {
					Text = "Search", TextSize = 12,
					Size = UDim2.new(1, -32, 0, 16), Position = UDim2.new(0, 16, 0, yCursor),
				})
				registerTheme(SearchLabel, "TextColor3", "SecondaryText")
				local SearchContainer = Instance.new("Frame")
				SearchContainer.Size = UDim2.new(1, -32, 0, 44)
				SearchContainer.Position = UDim2.new(0, 16, 0, yCursor + 20)
				SearchContainer.BackgroundColor3 = Theme.Button
				SearchContainer.Parent = Outer
				createCorner(SearchContainer, 6)
				registerTheme(SearchContainer, "BackgroundColor3", "Button")

				SearchBox = Instance.new("TextBox")
				SearchBox.Size = UDim2.new(1, -16, 1, 0)
				SearchBox.Position = UDim2.new(0, 8, 0, 0)
				SearchBox.BackgroundTransparency = 1
				SearchBox.Font = Enum.Font.Gotham
				SearchBox.TextSize = 14
				SearchBox.TextColor3 = Theme.Text
				SearchBox.PlaceholderText = "Search..."
				SearchBox.PlaceholderColor3 = Theme.SecondaryText
				SearchBox.Text = ""
				SearchBox.ClearTextOnFocus = false
				SearchBox.TextXAlignment = Enum.TextXAlignment.Left
				SearchBox.Parent = SearchContainer
				registerTheme(SearchBox, "TextColor3", "Text")

				yCursor += 68
			end

			local ListScroll = Instance.new("ScrollingFrame")
			ListScroll.Size = UDim2.new(1, -16, 0, LIST_HEIGHT)
			ListScroll.Position = UDim2.new(0, 8, 0, yCursor)
			ListScroll.BackgroundTransparency = 1
			ListScroll.BorderSizePixel = 0
			ListScroll.ScrollBarThickness = 2
			ListScroll.ScrollBarImageColor3 = Theme.Scrollbar
			ListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			ListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			ListScroll.Parent = Outer
			registerTheme(ListScroll, "ScrollBarImageColor3", "Scrollbar")

			local ListLayout = Instance.new("UIListLayout")
			ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ListLayout.Padding = UDim.new(0, 4)
			ListLayout.Parent = ListScroll

			local EmptyLbl = createLabel(ListScroll, {
				Text = "No items yet", Size = UDim2.new(1, 0, 0, 44), TextColor3 = Theme.SecondaryText,
				TextXAlignment = Enum.TextXAlignment.Center, TextSize = 14, TextWrapped = true,
			})
			EmptyLbl.LayoutOrder = 0

			-- Opcional: opts.EmptyAction = { Text = "Add item", Callback = fn }
			local EmptyBtn: TextButton? = nil
			if typeof(opts.EmptyAction) == "table" then
				local btn = Instance.new("TextButton")
				btn.LayoutOrder = 1
				btn.Size = UDim2.new(1, 0, 0, 44)
				btn.Text = tostring(opts.EmptyAction.Text or "Add item")
				btn.Font = Enum.Font.GothamBold
				btn.TextSize = 14
				btn.Parent = ListScroll
				createCorner(btn, 8)
				registerTheme(btn, "BackgroundColor3", "Accent")
				registerTheme(btn, "TextColor3", "OnAccentText")
				interactive(btn, nil, function() return Theme.Accent end)
				track(btn.MouseButton1Click:Connect(function()
					if opts.EmptyAction.Callback then pcall(opts.EmptyAction.Callback) end
				end))
				EmptyBtn = btn
			end
			registerTheme(EmptyLbl, "TextColor3", "SecondaryText")

			local rows: { [string]: { Frame: Frame, Label: TextLabel, Check: TextLabel } } = {}

			local function updateCount()
				local n = 0
				for _ in pairs(selected) do n += 1 end
				CountLbl.Text = tostring(#items) .. (multiSelect 
					and (" (" .. n .. " selected)") or "")
			end

			local function fireCallback()
				if multiSelect then
					local out = {}
					for _, it in ipairs(items) do
						if selected[it] then table.insert(out, it) end
					end
					pcall(callback, out)
				else
					local picked = nil
					for _, it in ipairs(items) do
						if selected[it] then picked = it break end
					end
					pcall(callback, picked)
				end
			end

			local function visualizeRow(item: string)
				local row = rows[item]
				if not row then return end
				local isSel = selected[item] and true or false
				row.Frame.BackgroundColor3 = isSel and Theme.Accent or Theme.Button
				row.Label.TextColor3 = isSel and Theme.OnAccentText or Theme.Text
				row.Check.TextColor3 = Theme.OnAccentText
				row.Check.TextTransparency = isSel and 0 or 1
			end

			local function selectItem(item: string, isSelected: boolean)
				if not table.find(items, item) then return end
				if isSelected and not multiSelect then
					for k in pairs(selected) do selected[k] = nil end
				end
				selected[item] = isSelected or nil
				visualizeRow(item)
				updateCount()
			end

			local function applyFilter()
				local q = string.lower(searchQuery)
				local visible = 0
				for _, item in ipairs(items) do
					local row = rows[item]
					if row then
						row.Frame.Visible = (q == "" 
							or string.find(string.lower(item), q, 1, true) ~= nil)
						if row.Frame.Visible then visible += 1 end
					end
				end
				EmptyLbl.Text = #items == 0 and "No items yet" or "No matches. Try another search."
				EmptyLbl.Visible = visible == 0
				if EmptyBtn then EmptyBtn.Visible = #items == 0 end
			end

			local function rebuildRows()
				for _, row in pairs(rows) do row.Frame:Destroy() end
				table.clear(rows)

				for i, item in ipairs(items) do
					local Row = Instance.new("Frame")
					Row.Size = UDim2.new(1, 0, 0, 44)
					Row.BackgroundColor3 = Theme.Button
					Row.LayoutOrder = i + 1
					Row.Parent = ListScroll
					createCorner(Row, 8)

					local Check = createLabel(Row, {
						Text = "✓", Font = Enum.Font.GothamBold, TextSize = 14,
						Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(0, 12, 0, 0),
					})

					local Label = createLabel(Row, {
						Text = item, Size = UDim2.new(1, -48, 1, 0),
						Position = UDim2.new(0, 36, 0, 0),
						TextSize = 14, TextColor3 = Theme.Text,
					})

					local ClickBtn = Instance.new("TextButton")
					ClickBtn.Size = UDim2.new(1, 0, 1, 0)
					ClickBtn.BackgroundTransparency = 1
					ClickBtn.Text = ""
					ClickBtn.Parent = Row
					createCorner(ClickBtn, 8)
					interactive(ClickBtn, Row, function()
						return selected[item] and Theme.Accent or Theme.Button
					end)
					track(ClickBtn.MouseButton1Click:Connect(function()
						if Destroyed then return end
						selectItem(item, not selected[item])
						fireCallback()
					end))

					rows[item] = { Frame = Row, Label = Label, Check = Check }
					visualizeRow(item)
				end

				applyFilter()
				updateCount()
			end

			rebuildRows()

			if SearchBox then
				track(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
					if Destroyed then return end
					searchQuery = SearchBox.Text
					applyFilter()
				end))
			end

			local Handle = {}

			function Handle.Add(item: any)
				local s = tostring(item)
				if table.find(items, s) then return end
				table.insert(items, s)
				rebuildRows()
			end

			function Handle.Remove(item: any)
				local s = tostring(item)
				local idx = table.find(items, s)
				if not idx then return end
				table.remove(items, idx)
				selected[s] = nil
				rebuildRows()
			end

			function Handle.Clear()
				table.clear(items)
				table.clear(selected)
				rebuildRows()
			end

			function Handle.Refresh()
				rebuildRows()
			end

			function Handle.Set(item: any)
				selectItem(tostring(item), true)
				fireCallback()
			end

			function Handle.Get(): any
				for _, it in ipairs(items) do
					if selected[it] then return it end
				end
				return nil
			end

			function Handle.Select(item: any)
				selectItem(tostring(item), true)
				fireCallback()
			end

			function Handle.Deselect(item: any)
				selectItem(tostring(item), false)
				fireCallback()
			end

			function Handle.SetSelected(list: { any })
				for k in pairs(selected) do selected[k] = nil end
				if typeof(list) == "table" then
					for _, v in ipairs(list) do
						local s = tostring(v)
						if table.find(items, s) then selected[s] = true end
					end
				end
				for _, it in ipairs(items) do visualizeRow(it) end
				updateCount()
				fireCallback()
			end

			function Handle.GetSelected(): { string }
				local out = {}
				for _, it in ipairs(items) do
					if selected[it] then table.insert(out, it) end
				end
				return out
			end

			function Handle.ClearSelection()
				for k in pairs(selected) do selected[k] = nil end
				for _, it in ipairs(items) do visualizeRow(it) end
				updateCount()
				fireCallback()
			end

			-- Config integration uses GetSelected/SetSelected in MultiSelect
			-- mode (an array) and Get/Set otherwise (a single string), so
			-- List participates in Config:Save()/Load() like every other
			-- component via List:SetConfigKey(...).
			Handle.Get = multiSelect and Handle.GetSelected or Handle.Get
			Handle.Set = multiSelect and Handle.SetSelected or Handle.Set
			attachConfigKey(Handle, multiSelect and "array" or "string")

			return Handle
		end

		--=====================================================
		-- Tab:Create(kind, ...) - extensibility dispatcher for
		-- components registered via UI:RegisterComponent(name, factory)
		--=====================================================

		function Tab:Create(kind: string, ...)
			local factory = UI._ComponentRegistry[kind]
			if not factory then
				warnInvalid(("Tab:Create: no component registered under '%s'"):format(tostring(kind)))
				return nil
			end
			return factory(Tab, ...)
		end

		return Tab
	end

	--=========================================================
	-- Hub API
	--=========================================================

	function UI:SetBackground(imgName: string?, transparency: number?)
		if Destroyed then return end
		local img = imgName or ""
		local trans = tonumber(transparency)
		if trans == nil then trans = 0 end
		trans = math.clamp(trans, 0, 1)

		BackgroundState.Image = img
		BackgroundState.Transparency = trans

		CustomBackground.Image = img
		CustomBackground.ImageTransparency = (img == "") and 1 or trans
	end

	function UI:SetTheme(newTheme: { [string]: Color3 })
		if Destroyed then return end
		if typeof(newTheme) ~= "table" then
			warnInvalid("SetTheme: expects a color table")
			return
		end
		for key, value in pairs(newTheme) do
			if Theme[key] ~= nil and typeof(value) == "Color3" then
				Theme[key] = value
			end
		end
		for _, entry in ipairs(ThemeRegistry) do
			local inst, prop, key = entry[1], entry[2], entry[3]
			if inst and inst.Parent then
				pcall(function() (inst :: any)[prop] = Theme[key] end)
			end
		end
		for _, refresh in ipairs(ThemeRefreshers) do
			pcall(refresh)
		end
	end

	--=========================================================
	-- THEME: presets / getters
	--=========================================================

	function UI:GetTheme(): { [string]: Color3 }
		return table.clone(Theme)
	end

	function UI:ResetTheme()
		UI:SetTheme(OriginalTheme)
	end

	function UI:SetThemePreset(name: string)
		local preset = Config.ThemePresets[name]
		if not preset then
			warnInvalid(("SetThemePreset: unknown preset '%s'"):format(tostring(name)))
			return
		end
		-- Parte do tema base para não herdar cores do preset anterior.
		local merged = table.clone(OriginalTheme)
		for key, value in pairs(preset) do merged[key] = value end
		UI:SetTheme(merged)
	end

	--=========================================================
	-- HOTKEY MANAGER (public API)
	--=========================================================

	-- def = { Name, Key, Ctrl, Shift, Alt, Callback }
	function UI:RegisterHotkey(def: { [string]: any })
		if typeof(def) ~= "table" or type(def.Name) ~= "string" or def.Name == "" then
			warnInvalid("RegisterHotkey: a non-empty 'Name' is required")
			return
		end
		if typeof(def.Key) ~= "EnumItem" or def.Key.EnumType ~= Enum.KeyCode then
			warnInvalid(("RegisterHotkey '%s': Key must be an Enum.KeyCode"):format(def.Name))
			return
		end
		HotkeyRegistry[def.Name] = {
			Key = def.Key,
			Ctrl = def.Ctrl and true or false,
			Shift = def.Shift and true or false,
			Alt = def.Alt and true or false,
			Callback = def.Callback or function() end,
		}
		if not table.find(HotkeyOrder, def.Name) then
			table.insert(HotkeyOrder, def.Name)
		end
	end

	function UI:UnregisterHotkey(name: string)
		HotkeyRegistry[name] = nil
		local idx = table.find(HotkeyOrder, name)
		if idx then table.remove(HotkeyOrder, idx) end
	end

	function UI:SetHotkey(name: string, key: Enum.KeyCode)
		local entry = HotkeyRegistry[name]
		if not entry then
			warnInvalid(("SetHotkey: '%s' is not a registered hotkey"):format(tostring(name)))
			return
		end
		entry.Key = key
	end

	function UI:GetHotkey(name: string): Enum.KeyCode?
		local entry = HotkeyRegistry[name]
		return entry and entry.Key or nil
	end

	function UI:ClearHotkeys()
		table.clear(HotkeyRegistry)
		table.clear(HotkeyOrder)
	end

	--=========================================================
	-- SIGNAL FACTORY (public API)
	--=========================================================

	function UI:CreateSignal()
		return newSignal()
	end

	--=========================================================
	-- TOOLTIP (public API - attach a tooltip to any GuiObject, including
	-- ones created outside of Tab:Create* helpers)
	--=========================================================

	function UI:AddTooltip(target: GuiObject, text: string)
		addTooltip(target, text)
	end

	--=========================================================
	-- EXTENSIBILITY STUB
	--=========================================================
	-- Not a full plugin system yet (per spec, the architecture only needs to
	-- be *ready* for one). Registers a factory so Tab:Create(kind, ...) can
	-- dispatch to third-party component builders without MainUIEngine
	-- needing to know about them ahead of time.
	local ComponentRegistry: { [string]: (self: any, ...any) -> any } = {}

	function UI:RegisterComponent(name: string, factory: (self: any, ...any) -> any)
		if type(name) ~= "string" or name == "" then
			warnInvalid("RegisterComponent: name must be a non-empty string")
			return
		end
		ComponentRegistry[name] = factory
	end

	UI._ComponentRegistry = ComponentRegistry -- consumed by Tab:Create(...) below

	--=========================================================
	-- CONFIG / SAVE & LOAD (public API)
	--=========================================================

	UI.Config = { Storage = ConfigStorage }

	local function serializeValue(v: any): any
		local t = typeof(v)
		if t == "Color3" then
			return { __type = "Color3", R = v.R, G = v.G, B = v.B }
		elseif t == "EnumItem" then
			return { __type = "EnumItem", EnumType = tostring(v.EnumType), Name = v.Name }
		end
		return v -- boolean / number / string / plain array / plain table
	end

	local function deserializeValue(v: any): any
		if typeof(v) == "table" and v.__type == "Color3" then
			return Color3.new(v.R, v.G, v.B)
		elseif typeof(v) == "table" and v.__type == "EnumItem" then
			local enumTable = (Enum :: any)[v.EnumType]
			return enumTable and enumTable[v.Name] or nil
		end
		return v
	end

	function UI:CreateConfig(name: string)
		if type(name) ~= "string" or name == "" then
			warnInvalid("CreateConfig: name must be a non-empty string")
			name = "Default"
		end

		local ConfigHandle = {}

		function ConfigHandle:GetName(): string
			return name
		end

		function ConfigHandle:Exists(): boolean
			return ConfigStorage.Exists(name)
		end

		function ConfigHandle:Save()
			local data: { [string]: any } = {}
			for key, entry in pairs(ConfigRegistry) do
				local ok, value = pcall(entry.Get)
				if ok then
					data[key] = serializeValue(value)
				end
			end
			ConfigStorage.Write(name, data)
			return data
		end

		function ConfigHandle:Load()
			local data = ConfigStorage.Read(name)
			if not data then
				warnInvalid(("Config '%s': Load() found nothing to load"):format(name))
				return false
			end
			for key, raw in pairs(data) do
				local entry = ConfigRegistry[key]
				if entry then
					local ok = pcall(entry.Set, deserializeValue(raw))
					if not ok then
						warnInvalid(("Config '%s': failed to apply key '%s'"):format(name, key))
					end
				end
			end
			return true
		end

		function ConfigHandle:Reset()
			ConfigStorage.Delete(name)
		end

		function ConfigHandle:Delete()
			ConfigStorage.Delete(name)
		end

		return ConfigHandle
	end

	function UI:SaveConfig(name: string)
		return UI:CreateConfig(name):Save()
	end

	function UI:LoadConfig(name: string)
		return UI:CreateConfig(name):Load()
	end

	function UI:DeleteConfig(name: string)
		UI:CreateConfig(name):Delete()
	end

	function UI:Destroy()
		if Destroyed then
			return
		end
		Destroyed = true

		-- Cancel any active tweens before disconnecting/destroying, to
		-- prevent animations from remaining "in the air" while affecting instances that are
		-- about to disappear. Since the same tween may be registered under
		-- multiple properties of the same instance, we avoid canceling the
		-- same tween more than once.
		for _, instanceTweens in pairs(activeTweens) do
			local canceledTweens: { [Tween]: boolean } = {}
			for _, t in pairs(instanceTweens) do
				if not canceledTweens[t] then
					canceledTweens[t] = true
					pcall(function()
						t:Cancel()
					end)
				end
			end
		end
		table.clear(activeTweens)

		for _, conn in ipairs(Connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(Connections)

		table.clear(ThemeRegistry)
		table.clear(ThemeRefreshers)
		table.clear(AllTabs)

		-- Tear down the systems added on top of the base engine. Instances
		-- parented under ScreenGui (notifications, dialogs, the palette) are
		-- destroyed for free below when ScreenGui:Destroy() runs; here we
		-- only need to clear the non-Instance state that would otherwise
		-- keep dangling closures alive (and let stray callbacks fire).
		for _, disconnect in ipairs(AllSignalDisconnectors) do
			pcall(disconnect)
		end
		table.clear(AllSignalDisconnectors)
		for _, sig in pairs(StateSignals) do
			pcall(function() sig:DisconnectAll() end)
		end
		table.clear(StateSignals)
		table.clear(StateValues)
		table.clear(NotificationQueue)
		table.clear(HotkeyRegistry)
		table.clear(HotkeyOrder)
		table.clear(CommandRegistry)
		table.clear(CommandOrder)
		table.clear(ConfigRegistry)
		CommandPaletteEnabled = false

		endDrag()
		HubState.KeybindCapture = nil
		HubState.KeybindCancel = nil

		if cameraViewportConn then
			pcall(function() cameraViewportConn:Disconnect() end)
			cameraViewportConn = nil
		end

		if ScreenGui then
			pcall(function()
				ScreenGui:Destroy()
			end)
			ScreenGui = nil :: any
		end
	end

	-- Handles the case where ScreenGui is destroyed externally (e.g., another
	-- script calls ScreenGui:Destroy() directly). Since the
	-- Destroy() loop closes all Connections (including this one) before
	-- calling ScreenGui:Destroy(), there is no recursion when Destroy is called
	-- from UI:Destroy() itself.
	track(ScreenGui.Destroying:Connect(function()
		UI:Destroy()
	end))

	return UI
end

return MainUIEngine
