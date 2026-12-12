-- WEEKLY CODE SNIPER — interfaz visual segura
-- Coloca este código como LocalScript en StarterPlayerScripts.
-- Esta versión crea la interfaz y sus controles visuales.
-- No escucha eventos privados, no automatiza canjes ni compras y no carga código externo.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("WeeklyCodeSniperUI")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(13, 16, 23),
    panel = Color3.fromRGB(21, 25, 34),
    section = Color3.fromRGB(30, 36, 47),
    control = Color3.fromRGB(43, 50, 63),
    border = Color3.fromRGB(74, 91, 116),
    blue = Color3.fromRGB(75, 135, 220),
    green = Color3.fromRGB(67, 175, 105),
    white = Color3.fromRGB(238, 241, 247),
    muted = Color3.fromRGB(151, 162, 180),
    red = Color3.fromRGB(195, 72, 72),
}

local gui = Instance.new("ScreenGui")
gui.Name = "WeeklyCodeSniperUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function corner(obj, radius)
    local x = Instance.new("UICorner")
    x.CornerRadius = UDim.new(0, radius or 7)
    x.Parent = obj
end

local function stroke(obj, color, thickness, transparency)
    local x = Instance.new("UIStroke")
    x.Color = color or C.border
    x.Thickness = thickness or 1
    x.Transparency = transparency or 0
    x.Parent = obj
    return x
end

local function label(parent, text, size, pos, fontSize, color, bold)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Size = size
    x.Position = pos
    x.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    x.Text = text
    x.TextSize = fontSize or 11
    x.TextColor3 = color or C.white
    x.TextXAlignment = Enum.TextXAlignment.Left
    x.TextYAlignment = Enum.TextYAlignment.Center
    x.Parent = parent
    return x
end

local function makeButton(parent, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = color or C.control
    b.Text = text
    b.TextColor3 = C.white
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 6)
    stroke(b, C.border, 1, 0.15)
    return b
end

local function makeWindow(name, title, size, position, z)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = C.bg
    frame.BackgroundTransparency = 0.04
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ZIndex = z
    frame.Parent = gui
    corner(frame, 10)
    stroke(frame, C.border, 1.2, 0.05)

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 29)
    header.BackgroundColor3 = C.panel
    header.BorderSizePixel = 0
    header.ZIndex = z + 1
    header.Parent = frame
    corner(header, 10)

    local titleLabel = label(header, title, UDim2.new(1, -52, 1, 0), UDim2.fromOffset(10, 0), 11, C.white, true)
    titleLabel.ZIndex = z + 2

    local close = makeButton(header, "X", UDim2.fromOffset(19, 19), UDim2.new(1, -23, 0, 5), C.red)
    close.TextSize = 9
    close.ZIndex = z + 3
    close.Activated:Connect(function() frame.Visible = false end)

    -- Arrastre compatible con ratón y pantalla táctil.
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            dragInput = input
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    return frame, header, close
end

local function makeToggle(parent, text, y, initial, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -16, 0, 25)
    row.Position = UDim2.fromOffset(8, y)
    row.BackgroundColor3 = C.section
    row.BackgroundTransparency = 0.12
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 6)
    stroke(row, C.border, 1, 0.35)

    label(row, text, UDim2.new(1, -58, 1, 0), UDim2.fromOffset(8, 0), 10, C.white, true)
    local on = initial == true
    local toggle = makeButton(row, on and "ON" or "OFF", UDim2.fromOffset(43, 19),
        UDim2.new(1, -49, 0.5, -9.5), on and C.green or C.control)
    toggle.TextSize = 9
    local function refresh()
        toggle.Text = on and "ON" or "OFF"
        toggle.BackgroundColor3 = on and C.green or C.control
    end
    toggle.Activated:Connect(function()
        on = not on
        refresh()
        if callback then callback(on) end
    end)
    return function() return on end, toggle
end

-- Ventana principal
local main, mainHeader = makeWindow(
    "MainWindow", "WEEKLY CODE SNIPER",
    UDim2.fromOffset(236, 286), UDim2.new(1, -248, 0, 34), 10
)

local tabs = Instance.new("Frame")
tabs.BackgroundTransparency = 1
tabs.Size = UDim2.new(1, -14, 0, 25)
tabs.Position = UDim2.fromOffset(7, 34)
tabs.Parent = main

local mainTab = makeButton(tabs, "Main", UDim2.new(0.32, -3, 1, 0), UDim2.fromOffset(0, 0), C.blue)
local settingsTab = makeButton(tabs, "Settings", UDim2.new(0.34, -3, 1, 0), UDim2.new(0.33, 2, 0, 0))
local aaTab = makeButton(tabs, "AA Helper", UDim2.new(0.33, -3, 1, 0), UDim2.new(0.67, 2, 0, 0))

local mainBody = Instance.new("Frame")
mainBody.BackgroundTransparency = 1
mainBody.Size = UDim2.new(1, -14, 1, -68)
mainBody.Position = UDim2.fromOffset(7, 64)
mainBody.Parent = main

label(mainBody, "Code Sniper", UDim2.new(1, 0, 0, 18), UDim2.fromOffset(2, 0), 10, C.muted, true)
makeToggle(mainBody, "Listen", 22, false)
makeToggle(mainBody, "Auto Submit", 51, false)
makeToggle(mainBody, "Auto Guess", 80, false)

label(mainBody, "Submit After Words", UDim2.new(1, -85, 0, 22), UDim2.fromOffset(5, 111), 10, C.white, true)
local wordCount = makeButton(mainBody, "1", UDim2.fromOffset(48, 20), UDim2.new(1, -53, 0, 112))
wordCount.Activated:Connect(function()
    local n = tonumber(wordCount.Text) or 1
    n = (n % 4) + 1
    wordCount.Text = tostring(n)
end)

local console = Instance.new("TextLabel")
console.Name = "Console"
console.Size = UDim2.new(1, -4, 0, 53)
console.Position = UDim2.fromOffset(2, 140)
console.BackgroundColor3 = Color3.fromRGB(8, 11, 16)
console.TextColor3 = C.muted
console.Text = "Interface ready."
console.TextSize = 9
console.Font = Enum.Font.Code
console.TextWrapped = true
console.TextXAlignment = Enum.TextXAlignment.Left
console.TextYAlignment = Enum.TextYAlignment.Top
console.Parent = mainBody
corner(console, 6)
stroke(console, C.border, 1, 0.3)

local clearBtn = makeButton(mainBody, "Clear", UDim2.new(0.48, -3, 0, 23), UDim2.fromOffset(2, 199))
local redeemBtn = makeButton(mainBody, "Redeem", UDim2.new(0.48, -3, 0, 23), UDim2.new(0.52, 1, 0, 199), C.green)
clearBtn.Activated:Connect(function() console.Text = "" end)
redeemBtn.Activated:Connect(function()
    console.Text = "Preview only — no code was submitted."
end)

local minimize = makeButton(mainHeader, "−", UDim2.fromOffset(19, 19), UDim2.new(1, -46, 0, 5), C.control)
minimize.ZIndex = 12
local collapsed = false
local fullSize = main.Size
minimize.Activated:Connect(function()
    collapsed = not collapsed
    if collapsed then
        TweenService:Create(main, TweenInfo.new(0.16), {Size = UDim2.fromOffset(236, 29)}):Play()
        tabs.Visible = false
        mainBody.Visible = false
        minimize.Text = "+"
    else
        TweenService:Create(main, TweenInfo.new(0.16), {Size = fullSize}):Play()
        tabs.Visible = true
        mainBody.Visible = true
        minimize.Text = "−"
    end
end)

-- Settings: ventana independiente
local settings, settingsHeader = makeWindow(
    "SettingsWindow", "SETTINGS",
    UDim2.fromOffset(214, 235), UDim2.new(0.5, -107, 0.30, 0), 20
)
settings.Visible = false
local settingsBody = Instance.new("Frame")
settingsBody.BackgroundTransparency = 1
settingsBody.Size = UDim2.new(1, 0, 1, -32)
settingsBody.Position = UDim2.fromOffset(0, 32)
settingsBody.Parent = settings

makeToggle(settingsBody, "Auto Listen", 4, false)
makeToggle(settingsBody, "Spam Redeem", 33, false)
label(settingsBody, "Listen Key", UDim2.fromOffset(92, 23), UDim2.fromOffset(10, 64), 10, C.white, true)
local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.fromOffset(72, 21)
keyBox.Position = UDim2.new(1, -82, 0, 65)
keyBox.BackgroundColor3 = C.control
keyBox.TextColor3 = C.white
keyBox.Text = "C"
keyBox.PlaceholderText = "Key"
keyBox.ClearTextOnFocus = false
keyBox.Font = Enum.Font.GothamBold
keyBox.TextSize = 10
keyBox.Parent = settingsBody
corner(keyBox, 5)
stroke(keyBox, C.border, 1, 0.2)

label(settingsBody, "GUI Scale", UDim2.fromOffset(92, 23), UDim2.fromOffset(10, 95), 10, C.white, true)
local scaleValue = label(settingsBody, "100%", UDim2.fromOffset(55, 23), UDim2.new(1, -65, 0, 95), 10, C.blue, true)
local scaleSlider = Instance.new("TextButton")
scaleSlider.Size = UDim2.new(1, -20, 0, 8)
scaleSlider.Position = UDim2.fromOffset(10, 124)
scaleSlider.BackgroundColor3 = C.control
scaleSlider.Text = ""
scaleSlider.Parent = settingsBody
corner(scaleSlider, 5)
local scaleFill = Instance.new("Frame")
scaleFill.Size = UDim2.new(1, 0, 1, 0)
scaleFill.BackgroundColor3 = C.blue
scaleFill.BorderSizePixel = 0
scaleFill.Parent = scaleSlider
corner(scaleFill, 5)
local scale = 100
scaleSlider.Activated:Connect(function()
    scale = scale == 100 and 90 or (scale == 90 and 80 or (scale == 80 and 70 or 100))
    scaleValue.Text = tostring(scale) .. "%"
    scaleFill.Size = UDim2.new(scale / 100, 0, 1, 0)
end)

label(settingsBody, "Background ID", UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 144), 10, C.white, true)
local bgBox = Instance.new("TextBox")
bgBox.Size = UDim2.new(1, -20, 0, 22)
bgBox.Position = UDim2.fromOffset(10, 163)
bgBox.BackgroundColor3 = C.control
bgBox.TextColor3 = C.white
bgBox.PlaceholderText = "Image asset ID"
bgBox.Text = ""
bgBox.Font = Enum.Font.Gotham
bgBox.TextSize = 9
bgBox.ClearTextOnFocus = false
bgBox.Parent = settingsBody
corner(bgBox, 5)
stroke(bgBox, C.border, 1, 0.2)
local resetImage = makeButton(settingsBody, "Reset Image", UDim2.new(1, -20, 0, 21), UDim2.fromOffset(10, 191))
resetImage.Activated:Connect(function() bgBox.Text = "" end)

-- AA Helper: ventana independiente
local aa, aaHeader = makeWindow(
    "AAHelperWindow", "AA HELPER",
    UDim2.fromOffset(214, 190), UDim2.new(0.5, -107, 0.60, 0), 30
)
aa.Visible = false
local aaBody = Instance.new("Frame")
aaBody.BackgroundTransparency = 1
aaBody.Size = UDim2.new(1, 0, 1, -32)
aaBody.Position = UDim2.fromOffset(0, 32)
aaBody.Parent = aa

makeToggle(aaBody, "Anchor Character", 4, false)
makeToggle(aaBody, "Anti Ragdoll", 33, false)
makeToggle(aaBody, "Anti Lag", 62, false)
makeToggle(aaBody, "Auto Buy", 91, false)
makeToggle(aaBody, "Block Events", 120, false)

-- Las pestañas abren/cerran sus ventanas secundarias.
settingsTab.Activated:Connect(function()
    settings.Visible = not settings.Visible
    if settings.Visible then settingsTab.BackgroundColor3 = C.blue
    else settingsTab.BackgroundColor3 = C.control end
end)

aaTab.Activated:Connect(function()
    aa.Visible = not aa.Visible
    if aa.Visible then aaTab.BackgroundColor3 = C.blue
    else aaTab.BackgroundColor3 = C.control end
end)

mainTab.Activated:Connect(function()
    settings.Visible = false
    aa.Visible = false
    settingsTab.BackgroundColor3 = C.control
    aaTab.BackgroundColor3 = C.control
end)

print("[Weekly Code Sniper UI] Ready.")
