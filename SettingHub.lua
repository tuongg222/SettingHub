
--[[
    SETTINGHUB v1.0
    Snow White Edition
    Roblox Delta Android
    Standalone UI Preview
    Does not modify Roblox CoreGui controls.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer

local CONFIG_FILE = "SettingHub_Config.json"

-- =========================================
-- CONFIGURATION
-- =========================================

local Theme = {
    Background = Color3.fromRGB(17, 19, 24),
    Panel = Color3.fromRGB(30, 33, 40),
    Secondary = Color3.fromRGB(43, 47, 56),
    White = Color3.fromRGB(245, 246, 249),
    Gray = Color3.fromRGB(160, 165, 175),
    Accent = Color3.fromRGB(220, 225, 235),
    Black = Color3.fromRGB(15, 16, 20),
}

local Default = {
    Jump = {
        X = 0.83,
        Y = 0.72,
        Size = 68,
    },

    Joystick = {
        X = 0.20,
        Y = 0.72,
        Size = 92,
    }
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

-- =========================================
-- SAFE GUI PARENT
-- =========================================

local function getParent()
    if typeof(gethui) == "function" then
        local success, result = pcall(gethui)

        if success and result then
            return result
        end
    end

    return game:GetService("CoreGui")
end

local GUI_PARENT = getParent()

pcall(function()
    local old = GUI_PARENT:FindFirstChild("SettingHub")

    if old then
        old:Destroy()
    end
end)

-- =========================================
-- GUI CREATION
-- =========================================

local Screen = Instance.new("ScreenGui")
Screen.Name = "SettingHub"
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success = pcall(function()
    Screen.Parent = GUI_PARENT
end)

if not success then
    Screen.Parent = Player:WaitForChild("PlayerGui")
end

local function Create(class, props, parent)
    local obj = Instance.new(class)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent

    return obj
end

local function Corner(obj, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function Stroke(obj, color, thickness)
    Create("UIStroke", {
        Color = color or Theme.Gray,
        Thickness = thickness or 1,
        Transparency = 0.55,
    }, obj)
end

local function Label(parent, text, size, position)
    return Create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.White,
        TextSize = size or 13,
        Font = Enum.Font.GothamMedium,
        Position = position or UDim2.new(),
        Size = UDim2.new(1, 0, 0, 24),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function Button(parent, text, callback)
    local button = Create("TextButton", {
        BackgroundColor3 = Theme.Secondary,
        Text = text,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        Size = UDim2.new(1, 0, 0, 36),
    }, parent)

    Corner(button, 9)
    Stroke(button)

    button.Activated:Connect(callback)

    return button
end

-- =========================================
-- MAIN WINDOW
-- =========================================

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(720, 1280)

local windowWidth = math.min(370, viewport.X - 24)
local windowHeight = math.min(590, viewport.Y - 50)

local Main = Create("Frame", {
    Name = "Main",
    BackgroundColor3 = Theme.Background,
    Size = UDim2.fromOffset(windowWidth, windowHeight),
    Position = UDim2.new(0.5, -windowWidth/2, 0.5, -windowHeight/2),
}, Screen)

Corner(Main, 15)
Stroke(Main, Theme.Accent, 1.4)

-- =========================================
-- HEADER
-- =========================================

local Header = Create("Frame", {
    BackgroundColor3 = Theme.White,
    Size = UDim2.new(1, 0, 0, 55),
}, Main)

Corner(Header, 14)

local Title = Create("TextLabel", {
    BackgroundTransparency = 1,
    Text = "SETTING HUB",
    TextColor3 = Theme.Black,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    Position = UDim2.fromOffset(15, 5),
    Size = UDim2.new(0.7, 0, 0, 27),
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Subtitle = Create("TextLabel", {
    BackgroundTransparency = 1,
    Text = "SNOW WHITE EDITION",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    Position = UDim2.fromOffset(16, 31),
    Size = UDim2.new(0.7, 0, 0, 14),
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Minimize = Create("TextButton", {
    BackgroundColor3 = Theme.Black,
    Text = "—",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -45, 0, 11),
}, Header)

Corner(Minimize, 8)

-- =========================================
-- WINDOW DRAG
-- =========================================

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- =========================================
-- CONTENT
-- =========================================

local Content = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 65),
    Size = UDim2.new(1, -24, 1, -77),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Gray,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, Main)

local List = Create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

local function Section(text)
    local label = Label(Content, text, 12)
    label.Size = UDim2.new(1, 0, 0, 25)
    label.TextColor3 = Theme.Accent

    return label
end

-- =========================================
-- PREVIEW
-- =========================================

Section("CONTROL PREVIEW")

local Preview = Create("Frame", {
    BackgroundColor3 = Theme.Panel,
    Size = UDim2.new(1, 0, 0, 205),
    ClipsDescendants = true,
}, Content)

Corner(Preview, 12)
Stroke(Preview)

local PreviewTitle = Label(Preview, "MOBILE HUD SIMULATION", 10,
    UDim2.fromOffset(12, 5))

PreviewTitle.TextColor3 = Theme.Gray

local function createControl(name, text, size, color)
    local control = Create("TextButton", {
        Name = name,
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Theme.Black,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
    }, Preview)

    Corner(control, size)
    Stroke(control, Theme.White, 2)

    return control
end

local Jump = createControl("JumpPreview", "JUMP",
    Default.Jump.Size, Theme.White)

local Joystick = createControl("JoystickPreview", "MOVE",
    Default.Joystick.Size, Theme.Accent)

local function ApplyLayout()
    for name, data in pairs(Layout) do
        local obj = name == "Jump" and Jump or Joystick

        obj.Position = UDim2.fromScale(data.X, data.Y)
        obj.Size = UDim2.fromOffset(data.Size, data.Size)
    end
end

ApplyLayout()

-- =========================================
-- HISTORY
-- =========================================

local function Snapshot()
    return {
        Jump = table.clone(Layout.Jump),
        Joystick = table.clone(Layout.Joystick),
    }
end

local function Restore(data)
    Layout = {
        Jump = table.clone(data.Jump),
        Joystick = table.clone(data.Joystick),
    }

    ApplyLayout()
end

local function SaveHistory()
    table.insert(UndoStack, Snapshot())

    if #UndoStack > 30 then
        table.remove(UndoStack, 1)
    end

    table.clear(RedoStack)
end

local function Undo()
    if #UndoStack == 0 then return end

    table.insert(RedoStack, Snapshot())

    local previous = table.remove(UndoStack)
    Restore(previous)
end

local function Redo()
    if #RedoStack == 0 then return end

    table.insert(UndoStack, Snapshot())

    local nextState = table.remove(RedoStack)
    Restore(nextState)
end

-- =========================================
-- CONTROL DRAG
-- =========================================

local function EnableControlDrag(obj, name)
    local moving = false
    local start
    local current

    obj.InputBegan:Connect(function(input)
        if not State.Edit or State.Locked then return end

        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then

            moving = true
            start = input.Position
            current = obj.Position

            State.Selected = name
            SaveHistory()
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not moving then return end

        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then

            local delta = input.Position - start

            local newX = current.X.Scale +
                delta.X / math.max(Preview.AbsoluteSize.X, 1)

            local newY = current.Y.Scale +
                delta.Y / math.max(Preview.AbsoluteSize.Y, 1)

            newX = math.clamp(newX, 0.12, 0.88)
            newY = math.clamp(newY, 0.20, 0.88)

            obj.Position = UDim2.fromScale(newX, newY)

            Layout[name].X = newX
            Layout[name].Y = newY
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            moving = false
        end
    end)
end

EnableControlDrag(Jump, "Jump")
EnableControlDrag(Joystick, "Joystick")

-- =========================================
-- EDITOR
-- =========================================

Section("EDITOR")

local function makeRow()
    local row = Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
    }, Content)

    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)

    return row
end

local function smallButton(parent, text, callback)
    local b = Button(parent, text, callback)
    b.Size = UDim2.new(0.5, -3, 1, 0)

    return b
end

local row1 = makeRow()

smallButton(row1, "UNDO", Undo)
smallButton(row1, "REDO", Redo)

local row2 = makeRow()

smallButton(row2, "SELECT JUMP", function()
    State.Selected = "Jump"
end)

smallButton(row2, "SELECT MOVE", function()
    State.Selected = "Joystick"
end)

local row3 = makeRow()

smallButton(row3, "SIZE -", function()
    SaveHistory()

    local data = Layout[State.Selected]
    data.Size = math.clamp(data.Size - 8, 35, 150)

    ApplyLayout()
end)

smallButton(row3, "SIZE +", function()
    SaveHistory()

    local data = Layout[State.Selected]
    data.Size = math.clamp(data.Size + 8, 35, 150)

    ApplyLayout()
end)

-- =========================================
-- PRESETS
-- =========================================

Section("PRESET PROFILES")

local function SetPreset(jumpX, jumpY, jumpSize,
    moveX, moveY, moveSize)

    SaveHistory()

    Layout.Jump = {
        X = jumpX,
        Y = jumpY,
        Size = jumpSize,
    }

    Layout.Joystick = {
        X = moveX,
        Y = moveY,
        Size = moveSize,
    }

    ApplyLayout()
end

local presets = makeRow()

smallButton(presets, "DEFAULT", function()
    SetPreset(0.83, 0.72, 68, 0.20, 0.72, 92)
end)

smallButton(presets, "COMPACT", function()
    SetPreset(0.85, 0.76, 52, 0.18, 0.76, 70)
end)

local presets2 = makeRow()

smallButton(presets2, "LARGE", function()
    SetPreset(0.80, 0.70, 90, 0.22, 0.70, 120)
end)

-- =========================================
-- SAVE / LOAD
-- =========================================

Section("CONFIGURATION")

local function SaveConfig()
    local data = {
        Layout = Layout,
        Version = "1.0",
    }

    local encoded = HttpService:JSONEncode(data)

    if typeof(writefile) == "function" then
        local ok = pcall(function()
            writefile(CONFIG_FILE, encoded)
        end)

        return ok
    end

    return false
end

local function LoadConfig()
    if typeof(readfile) ~= "function" then
        return false
    end

    local ok, result = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)

    if not ok or type(result) ~= "table"
    or type(result.Layout) ~= "table" then
        return false
    end

    local jump = result.Layout.Jump
    local joystick = result.Layout.Joystick

    if type(jump) ~= "table"
    or type(joystick) ~= "table" then
        return false
    end

    local function valid(d)
        return type(d.X) == "number"
            and type(d.Y) == "number"
            and type(d.Size) == "number"
            and d.X >= 0 and d.X <= 1
            and d.Y >= 0 and d.Y <= 1
            and d.Size >= 35 and d.Size <= 150
    end

    if not valid(jump) or not valid(joystick) then
        return false
    end

    Layout = {
        Jump = table.clone(jump),
        Joystick = table.clone(joystick),
    }

    ApplyLayout()

    return true
end

local saveRow = makeRow()

smallButton(saveRow, "SAVE", function()
    local ok = SaveConfig()

    PreviewTitle.Text = ok
        and "CONFIGURATION SAVED"
        or "SAVE API NOT AVAILABLE"
end)

smallButton(saveRow, "LOAD", function()
    local ok = LoadConfig()

    PreviewTitle.Text = ok
        and "CONFIGURATION LOADED"
        or "NO VALID CONFIGURATION"
end)

-- =========================================
-- SETTINGS
-- =========================================

Section("SETTINGS")

local settings = makeRow()

smallButton(settings, "EDIT: ON", function()
    State.Edit = not State.Edit

    settings:FindFirstChildOfClass("TextButton").Text =
        State.Edit and "EDIT: ON" or "EDIT: OFF"
end)

smallButton(settings, "LOCK: OFF", function()
    State.Locked = not State.Locked

    settings:GetChildren()[2].Text =
        State.Locked and "LOCK: ON" or "LOCK: OFF"
end)

local settings2 = makeRow()

smallButton(settings2, "SNOW: ON", function()
    State.Snow = not State.Snow
end)

smallButton(settings2, "PREVIEW: ON", function()
    State.Preview = not State.Preview

    Jump.Visible = State.Preview
    Joystick.Visible = State.Preview
end)

local settings3 = makeRow()

smallButton(settings3, "PERFORMANCE", function()
    State.Performance = not State.Performance
    State.Snow = not State.Performance
end)

smallButton(settings3, "RESET SELECTED", function()
    SaveHistory()

    Layout[State.Selected] =
        table.clone(Default[State.Selected])

    ApplyLayout()
end)

local resetRow = makeRow()

smallButton(resetRow, "RESET ALL", function()
    SaveHistory()

    Layout = {
        Jump = table.clone(Default.Jump),
        Joystick = table.clone(Default.Joystick),
    }

    ApplyLayout()
end)

-- =========================================
-- SNOW EFFECT
-- =========================================

local SnowLayer = Create("Frame", {
    Name = "SnowLayer",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    ClipsDescendants = true,
}, Screen)

local snowRunning = true
local snowCount = 0

task.spawn(function()
    while snowRunning and Screen.Parent do
        if State.Snow and not State.Performance then
            local limit = State.Performance and 0 or 14

            if snowCount < limit then
                snowCount += 1

                local size = math.random(2, 5) / 2

                local flake = Create("Frame", {
                    BackgroundColor3 = Theme.White,
                    BackgroundTransparency = 0.25,
                    BorderSizePixel = 0,
                    Position = UDim2.new(
                        math.random(0, 100) / 100, 0,
                        -0.03, 0
                    ),
                    Size = UDim2.fromOffset(size, size),
                    ZIndex = 20,
                }, SnowLayer)

                Corner(flake, 10)

                local duration = math.random(5, 9)

                local tween = TweenService:Create(
                    flake,
                    TweenInfo.new(
                        duration,
                        Enum.EasingStyle.Linear
                    ),
                    {
                        Position = UDim2.new(
                            flake.Position.X.Scale
                                + math.random(-8, 8) / 100,
                            0, 1.05, 0
                        ),
                        BackgroundTransparency = 1,
                    }
                )

                tween:Play()

                tween.Completed:Connect(function()
                    flake:Destroy()
                    snowCount = math.max(0, snowCount - 1)
                end)
            end
        end

        task.wait(State.Performance and 1 or 0.35)
    end
end)

-- =========================================
-- MINIMIZE
-- =========================================

local mini = false

Minimize.Activated:Connect(function()
    mini = not mini

    Content.Visible = not mini

    Main.Size = mini
        and UDim2.fromOffset(windowWidth, 55)
        or UDim2.fromOffset(windowWidth, windowHeight)

    Minimize.Text = mini and "+" or "—"
end)

-- =========================================
-- INITIALIZE
-- =========================================

LoadConfig()

print("SettingHub v1.0 loaded successfully.")
print("Snow White Edition")
print("UI Preview only - CoreGui controls unchanged.")
