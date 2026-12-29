--!strict
--[=[
 ██╗  ██╗ █████╗ ███╗   ██╗████████╗ ██╗  ██╗██╗   ██╗██████╗
 ██║ ██╔╝██╔══██╗████╗  ██║╚══██╔══╝ ██║  ██║██║   ██║██╔══██╗
 █████╔╝ ███████║██╔██╗ ██║   ██║    ███████║██║   ██║██████╔╝
 ██╔═██╗ ██╔══██║██║╚██╗██║   ██║    ██╔══██║██║   ██║██╔══██╗
 ██║  ██╗██║  ██║██║ ╚████║   ██║    ██║  ██║╚██████╔╝██████╔╝
 ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═╝  ╚═╝ ╚═════╝ ╚═════╝
                    @TavssDev @Crack-RBX
--]=]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local LISTER_REF = "bc33a1230288f8fb34bdea3cbe32eb4d951adcf3"
local LISTER_URL = "https://raw.githubusercontent.com/Crack-rbx/KantHub/" .. LISTER_REF .. "/Modules/ListScripts.lua"

local LOG_PREFIX       = "[KantHub]"
local LOADER_ATTRIBUTE = "KantHubLoader"
local SHUTDOWN_KEY     = "KantHubShutdown"
local MAX_LISTER_BYTES = 256 * 1024
local FETCH_TIMEOUT    = 30
local FADE_DURATION    = 1
local DISPLAY_DURATION = 2
local DIM_TRANSPARENCY = 0.65
local BORDER_COLOR     = Color3.fromRGB(40, 40, 43)

local localPlayer = Players.LocalPlayer

while not localPlayer do
    task.wait()
    localPlayer = Players.LocalPlayer
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- UI
---------------------------------------------------------------------
local function create(className: string, properties: { [string]: any }, parent: Instance?): any
    local instance = Instance.new(className) :: any

    for property, value in properties do
        instance[property] = value
    end

    instance.Parent = parent

    return instance
end

local screenGui: ScreenGui = create("ScreenGui", {
    Name           = "Loader",
    -- None lets the dim background cover notches and cutouts too.
    ScreenInsets   = Enum.ScreenInsets.None,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    ResetOnSpawn   = false,
    DisplayOrder   = 999,
})

screenGui:SetAttribute(LOADER_ATTRIBUTE, true)

local background: Frame = create("Frame", {
    Name                   = "Background",
    Size                   = UDim2.fromScale(1, 1),
    BackgroundColor3       = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel        = 0,
}, screenGui)

local canvas: CanvasGroup = create("CanvasGroup", {
    Size                   = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    GroupTransparency      = 1,
    ZIndex                 = 2,
}, screenGui)

local panel: Frame = create("Frame", {
    AnchorPoint      = Vector2.new(0.5, 0.5),
    Position         = UDim2.fromScale(0.5, 0.5),
    Size             = UDim2.fromScale(0.3, 0.1),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel  = 0,
}, canvas)

create("UICorner", { CornerRadius = UDim.new(0.1, 0) }, panel)
create("UIStroke", { Thickness = 1.8, Color = BORDER_COLOR }, panel)
-- Keeps the panel readable on phones and reasonable on large screens.
create("UISizeConstraint", { MinSize = Vector2.new(260, 80), MaxSize = Vector2.new(560, 140) }, panel)

local title: TextLabel = create("TextLabel", {
    Size                   = UDim2.fromScale(1, 0.78),
    BackgroundTransparency = 1,
    Text                   = "Kant-Hub",
    TextColor3             = Color3.fromRGB(251, 251, 251),
    TextScaled             = true,
    FontFace               = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic),
}, panel)

create("UIStroke", { Thickness = 1.5, Color = BORDER_COLOR }, title)

local credit: TextLabel = create("TextLabel", {
    AnchorPoint            = Vector2.new(1, 1),
    Position               = UDim2.fromScale(0.97, 0.97),
    Size                   = UDim2.fromScale(0.5, 0.18),
    BackgroundTransparency = 1,
    Text                   = "Created by TavssDev",
    TextColor3             = Color3.fromRGB(162, 162, 171),
    TextScaled             = true,
    TextXAlignment         = Enum.TextXAlignment.Right,
    FontFace               = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
}, panel)

create("UITextSizeConstraint", { MaxTextSize = 14 }, credit)

---------------------------------------------------------------------
-- LOADING
---------------------------------------------------------------------
local function isAlive(): boolean
    return screenGui.Parent ~= nil
end

local function destroy()
    screenGui:Destroy()
end

local function fade(canvasTarget: number, backgroundTarget: number)
    local info = TweenInfo.new(FADE_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    TweenService:Create(canvas, info, { GroupTransparency = canvasTarget }):Play()
    TweenService:Create(background, info, { BackgroundTransparency = backgroundTarget }):Play()

    task.wait(FADE_DURATION)
end

local function compile(source: string, chunkName: string): ((() -> ...any)?, string?)
    local ok, chunk, compileError = pcall(loadstring, source, chunkName)

    if not ok then
        return nil, "loadstring is unavailable: " .. tostring(chunk)
    end

    if type(chunk) ~= "function" then
        return nil, "compile error: " .. tostring(compileError)
    end

    return chunk :: any, nil
end

-- Returns the source for this place. May throw; the caller runs it under pcall.
local function fetchSource(): string
    local listerSource: string = (game :: any):HttpGet(LISTER_URL)

    assert(#listerSource > 0 and #listerSource <= MAX_LISTER_BYTES, "invalid lister size")

    local listerChunk, listerError = compile(listerSource, "=KantHub/Lister")

    if not listerChunk then
        error(listerError, 0)
    end

    local lister: any = listerChunk()

    assert(type(lister) == "table" and type(lister.getscript) == "function", "invalid lister")

    local source, sourceError = lister.getscript(game.PlaceId)

    if type(source) ~= "string" or source == "" then
        error(sourceError or "the lister returned no code", 0)
    end

    return source
end

local function fail(message: string)
    warn(LOG_PREFIX .. " " .. message)

    destroy()
end

local environment: any = (getgenv and getgenv()) or _G

local function closePreviousHub()
    local shutdown = environment[SHUTDOWN_KEY]

    if type(shutdown) ~= "function" then
        return
    end

    environment[SHUTDOWN_KEY] = nil

    local ok, err = pcall(shutdown)

    if not ok then
        warn(LOG_PREFIX .. " Failed to close the previous hub: " .. tostring(err))
    end
end

local started = false

local function run(): boolean
    if started or not isAlive() then
        return false
    end

    started = true

    local done = false
    local ok = false
    local result: any = nil
    local deadline = os.clock() + FETCH_TIMEOUT

    task.spawn(function()
        ok, result = pcall(fetchSource)
        done = true
    end)

    fade(0, DIM_TRANSPARENCY)
    task.wait(DISPLAY_DURATION)

    -- The loader stays visible until the download ends or times out.
    while not done and isAlive() and os.clock() < deadline do
        task.wait()
    end

    if not isAlive() then
        return false
    end

    if not done then
        fail("Download timed out.")

        return false
    end

    if not ok then
        fail("Download failed: " .. tostring(result))

        return false
    end

    local chunk, compileError = compile(result, "=KantHub/Script")

    if not chunk then
        fail(tostring(compileError))

        return false
    end

    fade(1, 1)

    -- A newer loader may have replaced this one during the fade.
    if not isAlive() then
        return false
    end

    destroy()

    -- Only close the old hub once the new one is ready to run.
    closePreviousHub()

    task.spawn(function()
        local success, runError = xpcall(chunk, debug.traceback)

        if not success then
            warn(LOG_PREFIX .. " Script error: " .. tostring(runError))
        end
    end)

    return true
end

---------------------------------------------------------------------
-- START
---------------------------------------------------------------------
local controller = { Run = run, Destroy = destroy, IsAlive = isAlive }

-- Destroying an older loader makes its pending run() stop.
for _, child in playerGui:GetChildren() do
    if child:IsA("ScreenGui") and child:GetAttribute(LOADER_ATTRIBUTE) == true then
        child:Destroy()
    end
end

screenGui.Parent = playerGui
task.spawn(run)
return screenGui, controller
