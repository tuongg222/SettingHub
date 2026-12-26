--[[
    SETTINGHUB v1.1
    Snow White Edition
    Standalone mobile HUD editor / preview.

    IMPORTANT:
    - This is a visual preview only.
    - It does NOT move or modify Roblox's real JumpButton or joystick.
    - It does not access CoreGui or change game controls.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
if not player then
    warn("SettingHub: LocalPlayer is unavailable.")
    return
end

local playerGui = player:WaitForChild("PlayerGui")
local CONFIG_FILE = "SettingHub_Config.json"

-- Remove an older copy.
local oldGui = playerGui:FindFirstChild("SettingHub")
if oldGui then
    oldGui:Destroy()
end

local Theme = {
    Background = Color3.fromRGB(17, 19, 24),
    Panel = Color3.fromRGB(30, 33, 40),
    Secondary = Color3.fromRGB(43, 47, 56),
    White = Color3.fromRGB(245, 246, 249),
    Gray = Color3.fromRGB(160, 165, 175),
    Accent = Color3.fromRGB(220, 225, 235),
    Black = Color3.fromRGB(15, 16, 20),
    Green = Color3.fromRGB(130, 210, 160),
}

local Default = {
    Jump = { X = 0.83, Y = 0.72, Size = 68 },
    Joystick = { X = 0.20, Y = 0.72, Size = 92 },
}

local State = {
    Edit = true,
    Locked = false,
    Snow = true,
    Performance = false,
    Preview = true,
    Selected = "Jump",
}

local Layout = {
    Jump = table.clone(Default.Jump),
    Joystick = table.clone(Default.Joystick),
}

local UndoStack = {}
local RedoStack = {}
local MAX_HISTORY = 30

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10),
    }, object)
end

local function addStroke(object, color, thickness)
    create("UIStroke", {
        Color = color or Theme.Gray,
        Thickness = thickness or 1,
        Transparency = 0.5,
    }, object)
end

local function makeLabel(parent, text, size, position, height)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.White,
        TextSize = size or 13,
        Font = Enum.Font.GothamMedium,
        Position = position or UDim2.new(),
        Size = UDim2.new(1, 0, 0, height or 24),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function snapshot()
    return {
        Jump = table.clone(Layout.Jump),
        Joystick = table.clone(Layout.Joystick),
    }
end

local function restore(data)
    Layout = {
        Jump = table.clone(data.Jump),
        Joystick = table.clone(data.Joystick),
    }
end

local function saveHistory()
    table.insert(UndoStack, snapshot())
    if #UndoStack > MAX_HISTORY then
        table.remove(UndoStack, 1)
    end
    table.clear(RedoStack)
end

local function undo()
    if #UndoStack == 0 then
        return false
    end
    table.insert(RedoStack, snapshot())
    restore(table.remove(UndoStack))
    return true
end

local function redo()
    if #RedoStack == 0 then
        return false
    end
    table.insert(UndoStack, snapshot())
    restore(table.remove(RedoStack))
    return true
end

local Screen = create("ScreenGui", {
    Name = "SettingHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 50,
}, playerGui)

-- Snow is created first so it stays behind the editor.
local SnowLayer = create("Frame", {
    Name = "SnowLayer",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ClipsDescendants = true,
    ZIndex = 1,
}, Screen)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(720, 1280)
local windowWidth = math.max(280, math.min(370, viewport.X - 24))
local windowHeight = math.max(390, math.min(590, viewport.Y - 40))

local Main = create("Frame", {
    Name = "Main",
    BackgroundColor3 = Theme.Background,
    Size = UDim2.fromOffset(windowWidth, windowHeight),
    Position = UDim2.new(0.5, -windowWidth / 2, 0.5, -windowHeight / 2),
    ZIndex = 5,
}, Screen)
addCorner(Main, 15)
addStroke(Main, Theme.Accent, 1.4)

local Header = create("Frame", {
    Name = "Header",
    BackgroundColor3 = Theme.White,
    Size = UDim2.new(1, 0, 0, 55),
    ZIndex = 6,
}, Main)
addCorner(Header, 14)

create("TextLabel", {
    BackgroundTransparency = 1,
    Text = "SETTING HUB",
    TextColor3 = Theme.Black,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    Position = UDim2.fromOffset(15, 5),
    Size = UDim2.new(0.7, 0, 0, 27),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 7,
}, Header)

create("TextLabel", {
    BackgroundTransparency = 1,
    Text = "SNOW WHITE EDITION  •  v1.1",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    Position = UDim2.fromOffset(16, 31),
    Size = UDim2.new(0.75, 0, 0, 14),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 7,
}, Header)

local Minimize = create("TextButton", {
    BackgroundColor3 = Theme.Black,
    Text = "—",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -45, 0, 11),
    ZIndex = 8,
}, Header)
addCorner(Minimize, 8)

local Content = create("ScrollingFrame", {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 65),
    Size = UDim2.new(1, -24, 1, -77),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Gray,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    BorderSizePixel = 0,
    ZIndex = 6,
}, Main)

create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

local function section(text)
    local label = makeLabel(Content, text, 12, nil, 25)
    label.TextColor3 = Theme.Accent
    label.Font = Enum.Font.GothamBold
    return label
end

local function makeRow()
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ZIndex = 6,
    }, Content)

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)

    return row
end

local function makeButton(parent, text, callback)
    local button = create("TextButton", {
        BackgroundColor3 = Theme.Secondary,
        Text = text,
        TextColor3 = Theme.White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Size = UDim2.new(1, 0, 0, 36),
        ZIndex = 7,
    }, parent)
    addCorner(button, 9)
    addStroke(button)
    button.Activated:Connect(callback)
    return button
end

local function smallButton(parent, text, callback)
    local button = makeButton(parent, text, callback)
    button.Size = UDim2.new(0.5, -3, 1, 0)
    return button
end

-- Preview panel.
section("CONTROL PREVIEW")

local Preview = create("Frame", {
    Name = "Preview",
    BackgroundColor3 = Theme.Panel,
    Size = UDim2.new(1, 0, 0, 205),
    ClipsDescendants = true,
    ZIndex = 6,
}, Content)
addCorner(Preview, 12)
addStroke(Preview)

local PreviewTitle = makeLabel(Preview, "MOBILE HUD SIMULATION", 10, UDim2.fromOffset(12, 5), 20)
PreviewTitle.TextColor3 = Theme.Gray
PreviewTitle.ZIndex = 8

local function createControl(name, text, size, color)
    local control = create("TextButton", {
        Name = name,
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Theme.Black,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        ZIndex = 9,
    }, Preview)
    addCorner(control, size)
    addStroke(control, Theme.White, 2)
    return control
end

local Jump = createControl("JumpPreview", "JUMP", Default.Jump.Size, Theme.White)
local Joystick = createControl("JoystickPreview", "MOVE", Default.Joystick.Size, Theme.Accent)

local function applyLayout()
    for name, data in pairs(Layout) do
        local object = name == "Jump" and Jump or Joystick
        object.Position = UDim2.fromScale(data.X, data.Y)
        object.Size = UDim2.fromOffset(data.Size, data.Size)
    end
end
applyLayout()

-- Unified drag handling prevents the window and preview controls from
-- independently processing the same touch.
local activeDrag = nil

local function beginDrag(kind, object, input)
    if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    if kind == "control" and (not State.Edit or State.Locked) then
        return
    end

    activeDrag = {
        Kind = kind,
        Object = object,
        Input = input,
        Start = input.Position,
        Original = object.Position,
    }

    if kind == "control" then
        State.Selected = object.Name == "JumpPreview" and "Jump" or "Joystick"
        saveHistory()
    end
end

Header.InputBegan:Connect(function(input)
    beginDrag("window", Main, input)
end)

Jump.InputBegan:Connect(function(input)
    beginDrag("control", Jump, input)
end)

Joystick.InputBegan:Connect(function(input)
    beginDrag("control", Joystick, input)
end)

UserInputService.InputChanged:Connect(function(input)
    if not activeDrag then
        return
    end

    local isMove = input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch

    if not isMove then
        return
    end

    -- Mouse movement is separate from the initial mouse button input.
    -- Touch movement is accepted while the active touch is moving.
    if activeDrag.Kind == "window" then
        local delta = input.Position - activeDrag.Start
        Main.Position = UDim2.new(
            activeDrag.Original.X.Scale,
            activeDrag.Original.X.Offset + delta.X,
            activeDrag.Original.Y.Scale,
            activeDrag.Original.Y.Offset + delta.Y
        )
    else
        local delta = input.Position - activeDrag.Start
        local width = math.max(Preview.AbsoluteSize.X, 1)
        local height = math.max(Preview.AbsoluteSize.Y, 1)
        local name = activeDrag.Object.Name == "JumpPreview" and "Jump" or "Joystick"
        local original = activeDrag.Original

        local x = math.clamp(original.X.Scale + delta.X / width, 0.12, 0.88)
        local y = math.clamp(original.Y.Scale + delta.Y / height, 0.20, 0.88)

        Layout[name].X = x
        Layout[name].Y = y
        activeDrag.Object.Position = UDim2.fromScale(x, y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not activeDrag then
        return
    end

    if input == activeDrag.Input
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        activeDrag = nil
    end
end)

-- Editor actions.
section("EDITOR")

local row1 = makeRow()
smallButton(row1, "UNDO", function()
    if undo() then
        applyLayout()
        PreviewTitle.Text = "UNDO APPLIED"
    else
        PreviewTitle.Text = "NOTHING TO UNDO"
    end
end)

smallButton(row1, "REDO", function()
    if redo() then
        applyLayout()
        PreviewTitle.Text = "REDO APPLIED"
    else
        PreviewTitle.Text = "NOTHING TO REDO"
    end
end)

local row2 = makeRow()
smallButton(row2, "SELECT JUMP", function()
    State.Selected = "Jump"
    PreviewTitle.Text = "SELECTED: JUMP"
end)
smallButton(row2, "SELECT MOVE", function()
    State.Selected = "Joystick"
    PreviewTitle.Text = "SELECTED: MOVE"
end)

local row3 = makeRow()
smallButton(row3, "SIZE -", function()
    saveHistory()
    local data = Layout[State.Selected]
    data.Size = math.clamp(data.Size - 8, 35, 150)
    applyLayout()
end)
smallButton(row3, "SIZE +", function()
    saveHistory()
    local data = Layout[State.Selected]
    data.Size = math.clamp(data.Size + 8, 35, 150)
    applyLayout()
end)

-- Presets.
section("PRESET PROFILES")

local function setPreset(jumpX, jumpY, jumpSize, moveX, moveY, moveSize)
    saveHistory()
    Layout.Jump = { X = jumpX, Y = jumpY, Size = jumpSize }
    Layout.Joystick = { X = moveX, Y = moveY, Size = moveSize }
    applyLayout()
    PreviewTitle.Text = "PRESET APPLIED"
end

local presetRow1 = makeRow()
smallButton(presetRow1, "DEFAULT", function()
    setPreset(0.83, 0.72, 68, 0.20, 0.72, 92)
end)
smallButton(presetRow1, "COMPACT", function()
    setPreset(0.85, 0.76, 52, 0.18, 0.76, 70)
end)

local presetRow2 = makeRow()
smallButton(presetRow2, "LARGE", function()
    setPreset(0.80, 0.70, 90, 0.22, 0.70, 120)
end)

-- Save/load support is optional and safely reports when the runtime does
-- not provide file APIs.
section("CONFIGURATION")

local function saveConfig()
    if type(writefile) ~= "function" then
        return false, "FILE API UNAVAILABLE"
    end

    local ok = pcall(function()
        local encoded = HttpService:JSONEncode({
            Layout = Layout,
            Version = "1.1",
        })
        writefile(CONFIG_FILE, encoded)
    end)

    return ok, ok and "CONFIGURATION SAVED" or "SAVE FAILED"
end

local function loadConfig()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return false, "FILE API UNAVAILABLE"
    end

    local existsOk, exists = pcall(isfile, CONFIG_FILE)
    if not existsOk or not exists then
        return false, "NO SAVED CONFIGURATION"
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)

    if not ok or type(data) ~= "table" or type(data.Layout) ~= "table" then
        return false, "INVALID CONFIGURATION"
    end

    local jump = data.Layout.Jump
    local joystick = data.Layout.Joystick

    local function valid(item)
        return type(item) == "table"
            and type(item.X) == "number"
            and type(item.Y) == "number"
            and type(item.Size) == "number"
            and item.X >= 0 and item.X <= 1
            and item.Y >= 0 and item.Y <= 1
            and item.Size >= 35 and item.Size <= 150
    end

    if not valid(jump) or not valid(joystick) then
        return false, "INVALID CONFIGURATION"
    end

    Layout = {
        Jump = { X = jump.X, Y = jump.Y, Size = jump.Size },
        Joystick = { X = joystick.X, Y = joystick.Y, Size = joystick.Size },
    }
    applyLayout()
    return true, "CONFIGURATION LOADED"
end

local saveRow = makeRow()
smallButton(saveRow, "SAVE", function()
    local _, message = saveConfig()
    PreviewTitle.Text = message
end)
smallButton(saveRow, "LOAD", function()
    local _, message = loadConfig()
    PreviewTitle.Text = message
end)

-- Settings with stable button references (no child-order assumptions).
section("SETTINGS")

local settingsRow1 = makeRow()
local editButton
local lockButton

editButton = smallButton(settingsRow1, "EDIT: ON", function()
    State.Edit = not State.Edit
    editButton.Text = State.Edit and "EDIT: ON" or "EDIT: OFF"
    PreviewTitle.Text = State.Edit and "EDITING ENABLED" or "EDITING DISABLED"
end)

lockButton = smallButton(settingsRow1, "LOCK: OFF", function()
    State.Locked = not State.Locked
    lockButton.Text = State.Locked and "LOCK: ON" or "LOCK: OFF"
    PreviewTitle.Text = State.Locked and "POSITIONS LOCKED" or "POSITIONS UNLOCKED"
end)

local settingsRow2 = makeRow()
local snowButton
local previewButton

snowButton = smallButton(settingsRow2, "SNOW: ON", function()
    State.Snow = not State.Snow
    snowButton.Text = State.Snow and "SNOW: ON" or "SNOW: OFF"
end)

previewButton = smallButton(settingsRow2, "PREVIEW: ON", function()
    State.Preview = not State.Preview
    Jump.Visible = State.Preview
    Joystick.Visible = State.Preview
    previewButton.Text = State.Preview and "PREVIEW: ON" or "PREVIEW: OFF"
end)

local settingsRow3 = makeRow()
local performanceButton

performanceButton = smallButton(settingsRow3, "PERFORMANCE: OFF", function()
    State.Performance = not State.Performance
    if State.Performance then
        State.Snow = false
    end
    snowButton.Text = State.Snow and "SNOW: ON" or "SNOW: OFF"
    performanceButton.Text = State.Performance and "PERFORMANCE: ON" or "PERFORMANCE: OFF"
end)

smallButton(settingsRow3, "RESET SELECTED", function()
    saveHistory()
    Layout[State.Selected] = table.clone(Default[State.Selected])
    applyLayout()
    PreviewTitle.Text = "SELECTED CONTROL RESET"
end)

local resetRow = makeRow()
smallButton(resetRow, "RESET ALL", function()
    saveHistory()
    Layout = {
        Jump = table.clone(Default.Jump),
        Joystick = table.clone(Default.Joystick),
    }
    applyLayout()
    PreviewTitle.Text = "ALL CONTROLS RESET"
end)

-- Snow effect: low particle count, behind the main panel, no input blocking.
local snowCount = 0
local snowAlive = true

task.spawn(function()
    while snowAlive and Screen.Parent do
        if State.Snow and not State.Performance and snowCount < 12 then
            snowCount += 1

            local flakeSize = math.random(2, 5)
            local flake = create("Frame", {
                BackgroundColor3 = Theme.White,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                Position = UDim2.new(math.random(0, 100) / 100, 0, -0.03, 0),
                Size = UDim2.fromOffset(flakeSize, flakeSize),
                ZIndex = 2,
            }, SnowLayer)
            addCorner(flake, 10)

            local duration = math.random(6, 10)
            local drift = math.random(-6, 6) / 100
            local tween = TweenService:Create(
                flake,
                TweenInfo.new(duration, Enum.EasingStyle.Linear),
                {
                    Position = UDim2.new(
                        math.clamp(flake.Position.X.Scale + drift, 0, 1),
                        0, 1.05, 0
                    ),
                    BackgroundTransparency = 1,
                }
            )

            tween:Play()
            tween.Completed:Connect(function()
                if flake.Parent then
                    flake:Destroy()
                end
                snowCount = math.max(0, snowCount - 1)
            end)
        end

        task.wait(State.Performance and 1 or 0.45)
    end
end)

-- Minimize and restore.
local minimized = false
Minimize.Activated:Connect(function()
    minimized = not minimized
    Content.Visible = not minimized
    Main.Size = minimized
        and UDim2.fromOffset(windowWidth, 55)
        or UDim2.fromOffset(windowWidth, windowHeight)
    Minimize.Text = minimized and "+" or "—"
end)

-- Cleanup state when the GUI is destroyed.
Screen.Destroying:Connect(function()
    snowAlive = false
    activeDrag = nil
end)

print("SettingHub v1.1 loaded. Visual preview only; Roblox controls are unchanged.")
