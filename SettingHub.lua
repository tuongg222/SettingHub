--[[
    SETTINGHUB 2.0 - MINIMAL EDITION
    Roblox Studio / LocalScript
    Muc dich: giao dien HUD xem truoc va tuy chinh bo cuc tren Android.

    Dat file nay trong StarterPlayer > StarterPlayerScripts.
    Day la ban giao dien xem truoc: cac nut Joystick, Nhay, Shift Lock,
    Chay khong dieu khien nhan vat trong game cua nguoi khac.
    Muon dieu khien nhan vat trong trai nghiem cua ban, can tich hop
    rieng voi he thong dieu khien cua chinh trai nghiem do.

    Khong dung executor API, gethui, CoreGui, writefile, readfile.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SettingHub")
if old then old:Destroy() end

local COLORS = {
    background = Color3.fromRGB(20, 22, 26),
    panel = Color3.fromRGB(30, 33, 39),
    panel2 = Color3.fromRGB(39, 43, 50),
    stroke = Color3.fromRGB(67, 72, 81),
    text = Color3.fromRGB(245, 246, 248),
    muted = Color3.fromRGB(160, 167, 178),
    accent = Color3.fromRGB(225, 229, 235),
    darkText = Color3.fromRGB(24, 26, 30),
    good = Color3.fromRGB(153, 190, 164),
}

local screen = Instance.new("ScreenGui")
screen.Name = "SettingHub"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 50
screen.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = object
    return c
end

local function stroke(object, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.stroke
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = object
    return s
end

local function make(className, props, parent)
    local object = Instance.new(className)
    for k, v in pairs(props or {}) do object[k] = v end
    object.Parent = parent
    return object
end

local panel = make("Frame", {
    Name = "BangDieuKhien",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(310, 390),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
}, screen)
corner(panel, 16)
stroke(panel, COLORS.stroke, 1)

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = panel

local header = make("Frame", {
    Name = "DauBang",
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundTransparency = 1,
}, panel)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 11),
    Size = UDim2.new(1, -80, 0, 24),
    Font = Enum.Font.GothamBold,
    Text = "SETTINGHUB",
    TextSize = 19,
    TextColor3 = COLORS.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(19, 36),
    Size = UDim2.new(1, -80, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "2.0  •  BẢNG TÙY CHỈNH HUD",
    TextSize = 9,
    TextColor3 = COLORS.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local close = make("TextButton", {
    Name = "Dong",
    Position = UDim2.new(1, -43, 0, 15),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = COLORS.panel2,
    Text = "×",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamMedium,
    TextSize = 20,
    AutoButtonColor = true,
}, header)
corner(close, 9)

local divider = make("Frame", {
    Position = UDim2.fromOffset(14, 65),
    Size = UDim2.new(1, -28, 0, 1),
    BackgroundColor3 = COLORS.stroke,
    BorderSizePixel = 0,
}, panel)

local body = make("ScrollingFrame", {
    Position = UDim2.fromOffset(14, 78),
    Size = UDim2.new(1, -28, 1, -92),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.stroke,
}, panel)

local list = make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

local function section(text, order)
    return make("TextLabel", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        Text = text,
        TextSize = 11,
        TextColor3 = COLORS.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, body)
end

local function actionButton(label, order, callback)
    local b = make("TextButton", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.panel,
        Text = label,
        TextColor3 = COLORS.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = true,
    }, body)
    corner(b, 9)
    stroke(b, COLORS.stroke, 1)
    b.Activated:Connect(callback)
    return b
end

local function sliderRow(label, order, minValue, maxValue, initial, suffix, changed)
    local wrap = make("Frame", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
    }, body)

    local title = make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -55, 0, 18),
        Font = Enum.Font.Gotham,
        Text = label,
        TextSize = 11,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, wrap)

    local valueLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(52, 18),
        Font = Enum.Font.GothamMedium,
        Text = tostring(initial) .. suffix,
        TextSize = 10,
        TextColor3 = COLORS.muted,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, wrap)

    local bar = make("Frame", {
        Position = UDim2.fromOffset(0, 27),
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, wrap)
    corner(bar, 5)

    local ratio = (initial - minValue) / (maxValue - minValue)
    local fill = make("Frame", {
        Size = UDim2.new(ratio, 0, 1, 0),
        BackgroundColor3 = COLORS.accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)

    local knob = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(ratio, 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = COLORS.text,
        BorderSizePixel = 0,
    }, bar)
    corner(knob, 7)

    local dragging = false
    local current = initial
    local function setFromX(x)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local a = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        current = math.floor(minValue + (maxValue - minValue) * a + 0.5)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        valueLabel.Text = tostring(current) .. suffix
        changed(current)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return wrap
end

section("CÁC NÚT HUD", 1)

local preview = make("Frame", {
    LayoutOrder = 2,
    Size = UDim2.new(1, 0, 0, 104),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, body)
corner(preview, 10)
stroke(preview, COLORS.stroke, 1)

local function previewControl(name, text, pos, size)
    local button = make("TextButton", {
        Name = name,
        Position = pos,
        Size = size,
        BackgroundColor3 = COLORS.panel2,
        BackgroundTransparency = 0.08,
        Text = text,
        TextColor3 = COLORS.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        AutoButtonColor = false,
    }, preview)
    corner(button, 9)
    stroke(button, COLORS.stroke, 1)
    return button
end

local joystick = previewControl("JoystickXemTruoc", "JOYSTICK", UDim2.fromOffset(9, 37), UDim2.fromOffset(82, 52))
local jump = previewControl("NutNhayXemTruoc", "NHẢY", UDim2.new(1, -62, 1, -48), UDim2.fromOffset(52, 39))
local shift = previewControl("NutKhoaHuong", "SHIFT", UDim2.new(1, -119, 0, 10), UDim2.fromOffset(50, 28))
local run = previewControl("NutChay", "CHẠY", UDim2.new(1, -62, 0, 10), UDim2.fromOffset(52, 28))

local note = make("TextLabel", {
    LayoutOrder = 3,
    Size = UDim2.new(1, 0, 0, 27),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Bản xem trước • Không điều khiển nhân vật",
    TextSize = 9,
    TextColor3 = COLORS.muted,
    TextWrapped = true,
}, body)

section("TÙY CHỈNH", 4)

local locked = false
local controls = {joystick, jump, shift, run}
local original = {}
for _, obj in ipairs(controls) do
    original[obj] = {Position = obj.Position, Size = obj.Size}
end

local function setLocked(value)
    locked = value
    for _, obj in ipairs(controls) do
        obj.Active = not value
    end
end

local lockButton
lockButton = actionButton("Khóa vị trí: TẮT", 5, function()
    setLocked(not locked)
    lockButton.Text = "Khóa vị trí: " .. (locked and "BẬT" or "TẮT")
end)

local function setAllTransparency(percent)
    local t = math.clamp(percent / 100, 0, 0.85)
    for _, obj in ipairs(controls) do
        obj.BackgroundTransparency = t
        local st = obj:FindFirstChildOfClass("UIStroke")
        if st then st.Transparency = math.clamp(t, 0, 0.7) end
    end
end

local currentSize = 100
local function setAllSize(percent)
    currentSize = percent
    local factor = percent / 100
    for _, obj in ipairs(controls) do
        local base = original[obj].Size
        obj.Size = UDim2.fromOffset(base.X.Offset * factor, base.Y.Offset * factor)
    end
end

sliderRow("Kích thước nút", 6, 70, 140, 100, "%", setAllSize)
sliderRow("Độ trong suốt", 7, 0, 80, 8, "%", setAllTransparency)

actionButton("Đặt lại bố cục", 8, function()
    for _, obj in ipairs(controls) do
        obj.Position = original[obj].Position
        obj.Size = original[obj].Size
    end
    setAllSize(100)
    setAllTransparency(8)
    setLocked(false)
    lockButton.Text = "Khóa vị trí: TẮT"
end)

-- Keo tha tung nut trong khung xem truoc.
local function makeDraggable(guiObject)
    local dragging = false
    local startInput
    local startPosition

    guiObject.InputBegan:Connect(function(input)
        if locked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input
            startPosition = guiObject.Position
        end
    end)

    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            startInput = startInput or input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging or locked then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startInput.Position
            guiObject.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            startInput = nil
        end
    end)
end

for _, obj in ipairs(controls) do makeDraggable(obj) end

-- Nut an/hien bang nho nam ngoai bang chinh.
local reopen = make("TextButton", {
    Name = "MoSettingHub",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.fromOffset(42, 42),
    BackgroundColor3 = COLORS.background,
    Text = "SH",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Visible = false,
}, screen)
corner(reopen, 14)
stroke(reopen, COLORS.stroke, 1)

local function hidePanel()
    panel.Visible = false
    reopen.Visible = true
end

local function showPanel()
    panel.Visible = true
    reopen.Visible = false
end

close.Activated:Connect(hidePanel)
reopen.Activated:Connect(showPanel)

-- Keo bang dieu khien bang thanh tieu de.
do
    local dragging = false
    local startPos, startInput
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input
            startPos = panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput.Position
            panel.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            startInput = nil
        end
    end)
end

-- Tu dong thu nho tren man hinh nho.
local function fitToScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local factor = math.min(1, (viewport.X - 24) / 310, (viewport.Y - 24) / 390)
    scale.Scale = math.clamp(factor, 0.72, 1)
end

fitToScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
end

print("[SettingHub 2.0] Giao dien da khoi tao. Day la ban xem truoc HUD.")
