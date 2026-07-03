-- ==========================================
--            BLOXLORD HUB v1.0
--      Features: Auto Win & Auto Rebirth
--        Credits: YouTube: Bloxlord
-- ==========================================

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Attempt to parent to CoreGui (standard for executors), fallback to PlayerGui
local ParentGui
local success, err = pcall(function()
    ParentGui = game:GetService("CoreGui")
end)
if not success or not ParentGui then
    ParentGui = PlayerGui
end

-- Destroy existing instances of the hub to prevent duplicate GUIs
if ParentGui:FindFirstChild("BloxlordHub") then
    ParentGui.BloxlordHub:Destroy()
end

-- State variables
local States = {
    AutoWin = false,
    AutoRebirth = false,
    CustomRebirthRemote = "",
    WinDelay = 0.5,
    RebirthDelay = 1.0
}

-- UI Design Palette (Premium Dark Mode)
local Colors = {
    Background = Color3.fromRGB(24, 24, 28),
    Border = Color3.fromRGB(45, 45, 52),
    Header = Color3.fromRGB(30, 30, 35),
    Accent = Color3.fromRGB(235, 54, 54), -- YouTuber Accent Red
    Text = Color3.fromRGB(240, 240, 245),
    TextMuted = Color3.fromRGB(150, 150, 160),
    ButtonDefault = Color3.fromRGB(38, 38, 44),
    ButtonHover = Color3.fromRGB(50, 50, 58),
    Active = Color3.fromRGB(46, 196, 114), -- Safe Green
    ActiveHover = Color3.fromRGB(56, 216, 128)
}

-- Create ScreenGui
local BloxlordHub = Instance.new("ScreenGui")
BloxlordHub.Name = "BloxlordHub"
BloxlordHub.Parent = ParentGui
BloxlordHub.ResetOnSpawn = false

-- Create Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Parent = BloxlordHub

-- Rounded corners for Main Frame
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Border stroke
local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Color = Colors.Border
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

-- Dragging Functionality
local dragging
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Header Frame
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundColor3 = Colors.Header
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

-- Hide bottom corners of Header to merge with Main Frame
local HeaderPatch = Instance.new("Frame")
HeaderPatch.Size = UDim2.new(1, 0, 0, 10)
HeaderPatch.Position = UDim2.new(0, 0, 1, -10)
HeaderPatch.BackgroundColor3 = Colors.Header
HeaderPatch.BorderSizePixel = 0
HeaderPatch.Parent = Header

-- Bottom border for Header
local HeaderBorder = Instance.new("Frame")
HeaderBorder.Size = UDim2.new(1, 0, 0, 1)
HeaderBorder.Position = UDim2.new(0, 0, 1, 0)
HeaderBorder.BackgroundColor3 = Colors.Border
HeaderBorder.BorderSizePixel = 0
HeaderBorder.Parent = Header

-- Title Text
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(0.6, 0, 0.5, 0)
Title.Position = UDim2.new(0, 15, 0.1, 0)
Title.BackgroundTransparency = 1
Title.Text = "Bloxlord Hub"
Title.TextColor3 = Colors.Text
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Subtitle Credits
local Subtitle = Instance.new("TextLabel")
Subtitle.Name = "Subtitle"
Subtitle.Size = UDim2.new(0.6, 0, 0.4, 0)
Subtitle.Position = UDim2.new(0, 15, 0.55, 0)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "YouTube: Bloxlord"
Subtitle.TextColor3 = Colors.Accent
Subtitle.TextSize = 11
Subtitle.Font = Enum.Font.GothamSemibold
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Header

-- Minimize / Close Button (Stylish Red Circle)
local MinButton = Instance.new("TextButton")
MinButton.Name = "Minimize"
MinButton.Size = UDim2.new(0, 18, 0, 18)
MinButton.Position = UDim2.new(1, -30, 0.5, -9)
MinButton.BackgroundColor3 = Colors.Accent
MinButton.Text = ""
MinButton.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(1, 0)
MinCorner.Parent = MinButton

local MinStroke = Instance.new("UIStroke")
MinStroke.Thickness = 1
MinStroke.Color = Colors.Border
MinStroke.Parent = MinButton

-- UI Toggle Logic (Open / Close)
local UIMinimized = false
local ContentContainer = Instance.new("ScrollingFrame") -- container for scrolling
ContentContainer.Name = "Content"
ContentContainer.Size = UDim2.new(1, -20, 1, -70)
ContentContainer.Position = UDim2.new(0, 10, 0, 60)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = 4
ContentContainer.ScrollBarImageColor3 = Colors.Border
ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 450)
ContentContainer.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Parent = ContentContainer
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Padding = UDim.new(0, 10)

MinButton.MouseButton1Click:Connect(function()
    UIMinimized = not UIMinimized
    local targetSize = UIMinimized and UDim2.new(0, 320, 0, 50) or UDim2.new(0, 320, 0, 420)
    
    -- Smooth size transition
    local sizeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = targetSize
    })
    sizeTween:Play()
    
    ContentContainer.Visible = not UIMinimized
    HeaderBorder.Visible = not UIMinimized
    HeaderPatch.Visible = not UIMinimized
end)

-- Helper to make premium animated buttons
local function createButton(name, text, color, parent, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, 0, 0, 45)
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Colors.Text
    button.TextSize = 14
    button.Font = Enum.Font.GothamMedium
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Colors.Border
    stroke.Parent = button

    -- Interactive animations
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = (button.BackgroundColor3 == Colors.Active) and Colors.ActiveHover or Colors.ButtonHover
        }):Play()
    end)

    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = (button.BackgroundColor3 == Colors.ActiveHover or button.BackgroundColor3 == Colors.Active) and Colors.Active or color
        }):Play()
    end)

    button.MouseButton1Click:Connect(callback)
    return button
end

-- Helper to create premium animated toggles
local function createToggle(name, text, stateKey, parent)
    local frame = Instance.new("Frame")
    frame.Name = name .. "Frame"
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.BackgroundColor3 = Colors.ButtonDefault
    frame.BorderSizePixel = 0
    frame.Parent = parent

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 8)
    frameCorner.Parent = frame

    local frameStroke = Instance.new("UIStroke")
    frameStroke.Thickness = 1
    frameStroke.Color = Colors.Border
    frameStroke.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Colors.Text
    label.TextSize = 14
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    -- Visual toggle switch
    local switch = Instance.new("TextButton")
    switch.Size = UDim2.new(0, 50, 0, 26)
    switch.Position = UDim2.new(1, -65, 0.5, -13)
    switch.BackgroundColor3 = Colors.ButtonHover
    switch.Text = ""
    switch.Parent = frame

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = UDim2.new(0, 3, 0.5, -10)
    knob.BackgroundColor3 = Colors.Text
    knob.BorderSizePixel = 0
    knob.Parent = switch

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local function updateVisual()
        local isEnabled = States[stateKey]
        local targetKnobPos = isEnabled and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        local targetColor = isEnabled and Colors.Active or Colors.ButtonHover
        
        TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = targetKnobPos
        }):Play()
        TweenService:Create(switch, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = targetColor
        }):Play()
    end

    switch.MouseButton1Click:Connect(function()
        States[stateKey] = not States[stateKey]
        updateVisual()
    end)

    updateVisual()
end

-- Helper to create Text Inputs
local function createTextInput(name, placeholder, parent, callback)
    local frame = Instance.new("Frame")
    frame.Name = name .. "Frame"
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.BackgroundColor3 = Colors.ButtonDefault
    frame.BorderSizePixel = 0
    frame.Parent = parent

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 8)
    frameCorner.Parent = frame

    local frameStroke = Instance.new("UIStroke")
    frameStroke.Thickness = 1
    frameStroke.Color = Colors.Border
    frameStroke.Parent = frame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 1, 0)
    box.Position = UDim2.new(0, 10, 0, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = ""
    box.PlaceholderColor3 = Colors.TextMuted
    box.TextColor3 = Colors.Text
    box.TextSize = 13
    box.Font = Enum.Font.Gotham
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.Parent = frame

    box.FocusLost:Connect(function(enterPressed)
        callback(box.Text)
    end)
end

-- ==========================================
--             Populate UI Elements
-- ==========================================

-- Toggles section
createToggle("AutoWin", "Auto Wins", "AutoWin", ContentContainer)
createToggle("AutoRebirth", "Auto Rebirth", "AutoRebirth", ContentContainer)

-- Delay Settings (Wins & Rebirths)
createTextInput("WinDelayInput", "Win Loop Delay (Default: 0.5s)", ContentContainer, function(val)
    local num = tonumber(val)
    if num then
        States.WinDelay = num
    end
end)

createTextInput("RebirthDelayInput", "Rebirth Loop Delay (Default: 1.0s)", ContentContainer, function(val)
    local num = tonumber(val)
    if num then
        States.RebirthDelay = num
    end
end)

-- Custom Rebirth Remote Input
createTextInput("CustomRebirth", "Custom Rebirth Remote Name (Optional)", ContentContainer, function(val)
    States.CustomRebirthRemote = val
end)

-- Utility Buttons
createButton("TeleportWin", "Teleport to Win Zone", Colors.ButtonDefault, ContentContainer, function()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    local winPart = findWinPart()
    if winPart then
        hrp.CFrame = winPart.CFrame + Vector3.new(0, 3, 0)
    else
        warn("No win part found! Try manual teleport.")
    end
end)

createButton("ResetChar", "Reset Character", Colors.ButtonDefault, ContentContainer, function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = 0
        end
    end
end)

createButton("DestroyUI", "Unload Script", Colors.Accent, ContentContainer, function()
    States.AutoWin = false
    States.AutoRebirth = false
    BloxlordHub:Destroy()
end)

-- Credits Footer
local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1, 0, 0, 30)
Footer.BackgroundTransparency = 1
Footer.Text = "Subscribe to Bloxlord on YouTube!"
Footer.TextColor3 = Colors.TextMuted
Footer.TextSize = 11
Footer.Font = Enum.Font.Gotham
Footer.Parent = ContentContainer

-- ==========================================
--          Automation Core Logic
-- ==========================================

-- Function to search workspace for potential win pads/lines
function findWinPart()
    local potentialWinNames = {
        "win", "winpad", "win_pad", "finish", "finishpad", "finish_pad", 
        "goal", "goalpad", "goal_pad", "end", "endpad", "end_pad",
        "checkpoint", "trophy", "cup", "victory"
    }
    
    -- Scan workspace for parts matching name
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("BasePart") then
            local nameLower = string.lower(desc.Name)
            for _, matchName in ipairs(potentialWinNames) do
                if string.find(nameLower, matchName) then
                    return desc
                end
            end
        end
    end
    
    -- Fallback: Look for TouchTransmitter/TouchInterest in workspace
    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("TouchTransmitter") or desc:IsA("TouchInterest") then
            local p = desc.Parent
            if p and p:IsA("BasePart") then
                local nameLower = string.lower(p.Name)
                for _, matchName in ipairs(potentialWinNames) do
                    if string.find(nameLower, matchName) then
                        return p
                    end
                end
            end
        end
    end
    
    return nil
end

-- Safe Touch Interest firing helper
local function triggerTouch(part)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    -- Locate TouchInterest inside part
    local touchInterest = part:FindFirstChildWhichIsA("TouchTransmitter") or part:FindFirstChild("TouchInterest")
    
    if firetouchinterest then
        -- Execute in executor environment (instantly fires touch connection)
        firetouchinterest(hrp, part, 0)
        task.wait(0.05)
        firetouchinterest(hrp, part, 1)
    else
        -- Fallback: Teleport to part
        local originalCFrame = hrp.CFrame
        hrp.CFrame = part.CFrame
        task.wait(0.1)
        hrp.CFrame = originalCFrame
    end
end

-- Auto Win Loop Thread
task.spawn(function()
    while true do
        task.wait(States.WinDelay)
        if States.AutoWin then
            local winPart = findWinPart()
            if winPart then
                pcall(function()
                    triggerTouch(winPart)
                end)
            end
        end
    end
end)

-- Auto Rebirth Loop Thread
task.spawn(function()
    while true do
        task.wait(States.RebirthDelay)
        if States.AutoRebirth then
            pcall(function()
                -- Try Custom Remote if specified
                if States.CustomRebirthRemote ~= "" then
                    local customRemote = ReplicatedStorage:FindFirstChild(States.CustomRebirthRemote, true)
                    if customRemote then
                        if customRemote:IsA("RemoteEvent") then
                            customRemote:FireServer()
                        elseif customRemote:IsA("RemoteFunction") then
                            customRemote:InvokeServer()
                        end
                        return
                    end
                end
                
                -- Auto-detect rebirth remotes
                local found = false
                for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
                    if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
                        local nameLower = string.lower(desc.Name)
                        if string.find(nameLower, "rebirth") or string.find(nameLower, "reborn") or string.find(nameLower, "buyrebirth") then
                            if desc:IsA("RemoteEvent") then
                                desc:FireServer(1) -- Try firing with 1 (standard multiplier)
                                desc:FireServer()  -- Try firing without arguments
                            elseif desc:IsA("RemoteFunction") then
                                desc:InvokeServer(1)
                                desc:InvokeServer()
                            end
                            found = true
                        end
                    end
                end
                
                -- Fallback: Try calling standard remote folders if no match in parent
                if not found then
                    local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:FindFirstChild("Events")
                    if remotesFolder then
                        for _, desc in ipairs(remotesFolder:GetChildren()) do
                            local nameLower = string.lower(desc.Name)
                            if string.find(nameLower, "rebirth") or string.find(nameLower, "reborn") then
                                if desc:IsA("RemoteEvent") then
                                    desc:FireServer()
                                elseif desc:IsA("RemoteFunction") then
                                    desc:InvokeServer()
                                end
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-- Success Notification
pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Bloxlord Hub",
        Text = "Successfully loaded! Sub to Bloxlord.",
        Duration = 5
    })
end)
