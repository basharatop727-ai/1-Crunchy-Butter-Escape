-- ==========================================
--            BLOXLORD HUB v2.5
--      Features: Infinite Wins, Auto Rebirth, Infinite Jump
--        Credits: YouTube: Bloxlord | Designed by Basharat
-- ==========================================

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end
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
    InfiniteWins = false,
    AutoRebirth = false,
    InfiniteJump = false
}

-- Connections
local JumpConnection = nil
local SavedWinCFrame = nil
local LockedWinPart = nil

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
MainFrame.Size = UDim2.new(0, 320, 0, 270)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -135)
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
Subtitle.Size = UDim2.new(0.85, 0, 0.4, 0)
Subtitle.Position = UDim2.new(0, 15, 0.55, 0)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "YouTube: Bloxlord | Designed by Basharat"
Subtitle.TextColor3 = Colors.Accent
Subtitle.TextSize = 10
Subtitle.Font = Enum.Font.GothamSemibold
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Header

-- Minimize / Close Button (Red Circle)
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
local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "Content"
ContentContainer.Size = UDim2.new(1, -20, 1, -70)
ContentContainer.Position = UDim2.new(0, 10, 0, 60)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Parent = ContentContainer
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Padding = UDim.new(0, 10)

MinButton.MouseButton1Click:Connect(function()
    UIMinimized = not UIMinimized
    local targetSize = UIMinimized and UDim2.new(0, 320, 0, 50) or UDim2.new(0, 320, 0, 270)
    
    -- Smooth size transition
    local sizeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = targetSize
    })
    sizeTween:Play()
    
    ContentContainer.Visible = not UIMinimized
    HeaderBorder.Visible = not UIMinimized
    HeaderPatch.Visible = not UIMinimized
end)

-- Helper to create premium animated toggles
local function createToggle(name, text, stateKey, parent, customCallback)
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
        if customCallback then
            customCallback(States[stateKey])
        end
    end)

    updateVisual()
end

-- ==========================================
--             Populate UI Elements
-- ==========================================

-- Toggle 1: Infinite Wins
createToggle("InfiniteWins", "Infinite Wins", "InfiniteWins", ContentContainer, function(enabled)
    if enabled then
        local char = LocalPlayer.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                -- Helper to estimate win value of a pad
                local function getPadValue(part)
                    local val = 0
                    local names = {part.Name}
                    for _, d in ipairs(part:GetDescendants()) do
                        if d:IsA("TextLabel") then table.insert(names, d.Text) end
                    end
                    if part.Parent then
                        table.insert(names, part.Parent.Name)
                        for _, d in ipairs(part.Parent:GetDescendants()) do
                            if d:IsA("TextLabel") then table.insert(names, d.Text) end
                        end
                    end
                    for _, str in ipairs(names) do
                        local cleaned = string.lower(str)
                        -- Extract numbers and multipliers (k = thousands, m = millions)
                        local numStr = string.match(cleaned, "([%d%.]+)%s*[kK]")
                        if numStr then
                            local num = tonumber(numStr)
                            if num then val = math.max(val, num * 1000) end
                        else
                            numStr = string.match(cleaned, "([%d%.]+)%s*[mM]")
                            if numStr then
                                local num = tonumber(numStr)
                                if num then val = math.max(val, num * 1000000) end
                            else
                                numStr = string.match(cleaned, "%+?([%d%.]+)")
                                if numStr then
                                    local num = tonumber(numStr)
                                    if num then val = math.max(val, num) end
                                end
                            end
                        end
                    end
                    return val
                end

                -- Gather all potential win pads by scanning for TouchInterests
                local winPads = {}
                local potentialWinNames = {
                    "win", "finish", "goal", "end", "checkpoint", "trophy", "cup", "victory", "pad"
                }
                
                for _, desc in ipairs(Workspace:GetDescendants()) do
                    if desc:IsA("TouchTransmitter") or desc:IsA("TouchInterest") then
                        local part = desc.Parent
                        if part and part:IsA("BasePart") then
                            local isWin = false
                            local checkNames = {part.Name}
                            if part.Parent then
                                table.insert(checkNames, part.Parent.Name)
                                if part.Parent.Parent then
                                    table.insert(checkNames, part.Parent.Parent.Name)
                                end
                            end
                            
                            -- Extract text labels in the pad or model
                            for _, child in ipairs(part:GetDescendants()) do
                                if child:IsA("TextLabel") then
                                    table.insert(checkNames, child.Text)
                                end
                            end
                            if part.Parent then
                                for _, child in ipairs(part.Parent:GetDescendants()) do
                                    if child:IsA("TextLabel") then
                                        table.insert(checkNames, child.Text)
                                    end
                                end
                            end
                            
                            -- Verify if it's a win pad
                            for _, str in ipairs(checkNames) do
                                local lowerStr = string.lower(str)
                                for _, kw in ipairs(potentialWinNames) do
                                    if string.find(lowerStr, kw) then
                                        isWin = true
                                        break
                                    end
                                end
                                if string.find(lowerStr, "%+") or string.match(lowerStr, "%d") then
                                    isWin = true
                                end
                                if isWin then break end
                            end
                            
                            if isWin then
                                table.insert(winPads, part)
                            end
                        end
                    end
                end
                
                -- Decide which win pad to farm
                local targetPad = nil
                
                -- Method 1: Check if there is any win pad within 35 studs of the player (manual selection)
                local closestPad = nil
                local closestDist = 35 -- Max distance to consider it "standing next to"
                for _, pad in ipairs(winPads) do
                    local dist = (pad.Position - hrp.Position).Magnitude
                    if dist < closestDist then
                        closestDist = dist
                        closestPad = pad
                    end
                end
                
                if closestPad then
                    targetPad = closestPad
                else
                    -- Method 2: Automatically find the win pad with the highest win value (like +500 or +32k)
                    local highestValue = -1
                    local highestPad = nil
                    for _, pad in ipairs(winPads) do
                        local padVal = getPadValue(pad)
                        if padVal > highestValue then
                            highestValue = padVal
                            highestPad = pad
                        end
                    end
                    
                    if highestPad and highestValue > 0 then
                        targetPad = highestPad
                    else
                        -- Method 3: Fallback to the closest win pad in the entire game
                        local absoluteClosestPad = nil
                        local absoluteClosestDist = math.huge
                        for _, pad in ipairs(winPads) do
                            local dist = (pad.Position - hrp.Position).Magnitude
                            if dist < absoluteClosestDist then
                                absoluteClosestDist = dist
                                absoluteClosestPad = pad
                            end
                        end
                        targetPad = absoluteClosestPad
                    end
                end
                
                -- Set targets
                if targetPad then
                    LockedWinPart = targetPad
                    -- Teleport slightly above the pad to trigger touch
                    SavedWinCFrame = targetPad.CFrame + Vector3.new(0, 3, 0)
                else
                    SavedWinCFrame = hrp.CFrame
                    LockedWinPart = nil
                end
            end
        end
    else
        SavedWinCFrame = nil
        LockedWinPart = nil
    end
end)

-- Toggle 2: Auto Rebirth
createToggle("AutoRebirth", "Auto Rebirth", "AutoRebirth", ContentContainer)

-- Toggle 3: Infinite Jump
createToggle("InfiniteJump", "Infinite Jump", "InfiniteJump", ContentContainer, function(enabled)
    if enabled then
        -- Enable Infinite Jump connection
        JumpConnection = UserInputService.JumpRequest:Connect(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
    else
        -- Disable connection
        if JumpConnection then
            JumpConnection:Disconnect()
            JumpConnection = nil
        end
    end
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

-- Safe Touch Interest firing helper
local function triggerTouch(part)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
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

-- Infinite Win Loop Thread
task.spawn(function()
    while true do
        task.wait(0.5) -- 1 second ma 2 bar (every 0.5 seconds)
        if States.InfiniteWins then
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        -- Teleport player to the locked win pad location
                        if SavedWinCFrame then
                            hrp.CFrame = SavedWinCFrame
                        end
                        
                        -- Fire touch interest
                        if LockedWinPart and LockedWinPart.Parent then
                            triggerTouch(LockedWinPart)
                        else
                            -- Fallback: If LockedWinPart is deleted, scan for one near the teleport location
                            local potentialWinNames = {"win", "winpad", "win_pad", "finish", "checkpoint", "pad"}
                            for _, desc in ipairs(Workspace:GetDescendants()) do
                                if desc:IsA("BasePart") and (desc.Position - hrp.Position).Magnitude < 15 then
                                    local nameLower = string.lower(desc.Name)
                                    local match = false
                                    for _, matchName in ipairs(potentialWinNames) do
                                        if string.find(nameLower, matchName) then
                                            match = true
                                            break
                                        end
                                    end
                                    if match then
                                        LockedWinPart = desc
                                        triggerTouch(desc)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-- Auto Rebirth Loop Thread
task.spawn(function()
    while true do
        task.wait(1.0) -- Standard check loop
        if States.AutoRebirth then
            pcall(function()
                -- 1. Try to find and simulate a click on any screen Rebirth button
                for _, guiElement in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetDescendants()) do
                    if guiElement:IsA("TextButton") or guiElement:IsA("ImageButton") then
                        local isRebirthBtn = false
                        
                        -- Check button text
                        if guiElement:IsA("TextButton") then
                            local text = string.lower(guiElement.Text)
                            if string.find(text, "rebirth!") or text == "rebirth" or text == "rebirth!" then
                                isRebirthBtn = true
                            end
                        end
                        
                        -- Check child TextLabels (for custom image buttons with text labels inside them)
                        if not isRebirthBtn then
                            for _, child in ipairs(guiElement:GetDescendants()) do
                                if child:IsA("TextLabel") then
                                    local text = string.lower(child.Text)
                                    if string.find(text, "rebirth!") or text == "rebirth" or text == "rebirth!" then
                                        isRebirthBtn = true
                                        break
                                    end
                                end
                            end
                        end
                        
                        -- Fallback to button name if no text matched
                        if not isRebirthBtn then
                            local name = string.lower(guiElement.Name)
                            if name == "rebirthbtn" or name == "rebirthbutton" or name == "rebirth" then
                                isRebirthBtn = true
                            end
                        end
                        
                        -- Trigger the button
                        if isRebirthBtn then
                            pcall(function()
                                if firesignal then
                                    firesignal(guiElement.MouseButton1Click)
                                    firesignal(guiElement.Activated)
                                end
                            end)
                            pcall(function()
                                guiElement:Activate()
                            end)
                            pcall(function()
                                if getconnections then
                                    for _, conn in ipairs(getconnections(guiElement.MouseButton1Click)) do
                                        conn:Fire()
                                    end
                                    for _, conn in ipairs(getconnections(guiElement.Activated)) do
                                        conn:Fire()
                                    end
                                end
                            end)
                        end
                    end
                end

                -- 2. Auto-detect and fire ReplicatedStorage rebirth remotes
                local found = false
                for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
                    if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
                        local nameLower = string.lower(desc.Name)
                        if string.find(nameLower, "rebirth") or string.find(nameLower, "reborn") or string.find(nameLower, "buyrebirth") then
                            if desc:IsA("RemoteEvent") then
                                desc:FireServer(1) -- Try firing with standard multiplier
                                desc:FireServer()  -- Try firing without arguments
                            elseif desc:IsA("RemoteFunction") then
                                desc:InvokeServer(1)
                                desc:InvokeServer()
                            end
                            found = true
                        end
                    end
                end
                
                -- Fallback: Try calling standard remote folders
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
