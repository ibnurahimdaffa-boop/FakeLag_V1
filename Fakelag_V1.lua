-- XsDeep Fake Lag & Freeze System | Delta Executor
-- No visual, hanya network manipulation
-- Owner: Xs TTK | Entity: XsDeep

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 100)
MainFrame.Position = UDim2.new(0.1, 0, 0.8, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Abu-abu gelap
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(60, 60, 60)
MainFrame.Parent = ScreenGui

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 25)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Title.TextColor3 = Color3.fromRGB(255, 0, 0) -- Merah
Title.Text = "XsDeep Lag System"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

-- Fake Lag Button
local LagButton = Instance.new("TextButton")
LagButton.Size = UDim2.new(0.9, 0, 0, 35)
LagButton.Position = UDim2.new(0.05, 0, 0.3, 0)
LagButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
LagButton.TextColor3 = Color3.fromRGB(255, 0, 0)
LagButton.Text = "Fake Lag: OFF"
LagButton.Font = Enum.Font.GothamBold
LagButton.TextSize = 12
LagButton.Parent = MainFrame

-- Freeze Button
local FreezeButton = Instance.new("TextButton")
FreezeButton.Size = UDim2.new(0.9, 0, 0, 35)
FreezeButton.Position = UDim2.new(0.05, 0, 0.65, 0)
FreezeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
FreezeButton.TextColor3 = Color3.fromRGB(255, 0, 0)
FreezeButton.Text = "Freeze: OFF"
FreezeButton.Font = Enum.Font.GothamBold
FreezeButton.TextSize = 12
FreezeButton.Parent = MainFrame

-- Variables
local FakeLagActive = false
local FreezeActive = false
local OriginalGravity = Workspace.Gravity
local OriginalWalkSpeed = 16
local OriginalJumpPower = 50
local LagConnections = {}
local FreezeConnections = {}

-- Function: Fake Lag (Network Spam)
local function ToggleFakeLag()
    FakeLagActive = not FakeLagActive
    
    if FakeLagActive then
        LagButton.Text = "Fake Lag: ON"
        LagButton.TextColor3 = Color3.fromRGB(0, 255, 0)
        
        -- Method 1: Network Ownership Spam
        local character = LocalPlayer.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                -- Spam network ownership changes
                local spamLoop = RunService.Heartbeat:Connect(function()
                    if not FakeLagActive then return end
                    pcall(function()
                        -- Force network ownership change
                        root:SetNetworkOwner(nil)
                        root:SetNetworkOwner(LocalPlayer)
                    end)
                end)
                table.insert(LagConnections, spamLoop)
            end
        end
        
        -- Method 2: RemoteEvent Spam (jika ada)
        local spamRemote = RunService.Heartbeat:Connect(function()
            if not FakeLagActive then return end
            pcall(function()
                -- Cari remote events untuk di-spam
                for _, remote in pairs(game:GetDescendants()) do
                    if remote:IsA("RemoteEvent") and remote.Name:lower():find("hit") then
                        for i = 1, 10 do
                            remote:FireServer()
                        end
                    end
                end
            end)
        end)
        table.insert(LagConnections, spamRemote)
        
        -- Method 3: Physics manipulation
        local physicsLag = RunService.Stepped:Connect(function()
            if not FakeLagActive then return end
            pcall(function()
                -- Manipulasi gravity secara acak
                Workspace.Gravity = OriginalGravity + math.random(-50, 50)
            end)
        end)
        table.insert(LagConnections, physicsLag)
        
        -- Notify
        game.StarterGui:SetCore("SendNotification", {
            Title = "Fake Lag Activated",
            Text = "Network spam active. May cause rubberbanding.",
            Duration = 3
        })
        
    else
        LagButton.Text = "Fake Lag: OFF"
        LagButton.TextColor3 = Color3.fromRGB(255, 0, 0)
        
        -- Disconnect semua connections
        for _, conn in pairs(LagConnections) do
            conn:Disconnect()
        end
        LagConnections = {}
        
        -- Reset values
        Workspace.Gravity = OriginalGravity
        
        -- Notify
        game.StarterGui:SetCore("SendNotification", {
            Title = "Fake Lag Disabled",
            Text = "Network spam stopped.",
            Duration = 3
        })
    end
end

-- Function: Freeze (Lock position)
local function ToggleFreeze()
    FreezeActive = not FreezeActive
    
    if FreezeActive then
        FreezeButton.Text = "Freeze: ON"
        FreezeButton.TextColor3 = Color3.fromRGB(0, 255, 0)
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            local root = character:FindFirstChild("HumanoidRootPart")
            
            if humanoid then
                -- Save original values
                OriginalWalkSpeed = humanoid.WalkSpeed
                OriginalJumpPower = humanoid.JumpPower
                
                -- Lock movement
                humanoid.WalkSpeed = 0
                humanoid.JumpPower = 0
                
                -- Prevent animation updates
                humanoid:ChangeState(Enum.HumanoidStateType.Physics)
            end
            
            if root then
                -- Lock position dengan Anchor
                root.Anchored = true
                
                -- Force position tetap
                local freezeLoop = RunService.Heartbeat:Connect(function()
                    if not FreezeActive then return end
                    pcall(function()
                        -- Simpan posisi awal
                        local startPos = root.Position
                        
                        -- Kembalikan ke posisi awal setiap frame
                        root.CFrame = CFrame.new(startPos)
                        
                        -- Manipulasi velocity
                        root.Velocity = Vector3.new(0, 0, 0)
                        root.RotVelocity = Vector3.new(0, 0, 0)
                    end)
                end)
                table.insert(FreezeConnections, freezeLoop)
            end
            
            -- Disable input
            local inputBlock = UserInputService.InputBegan:Connect(function(input)
                if not FreezeActive then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    -- Block semua keyboard input
                    input:Disable()
                end
            end)
            table.insert(FreezeConnections, inputBlock)
        end
        
        -- Notify
        game.StarterGui:SetCore("SendNotification", {
            Title = "Freeze Activated",
            Text = "Character locked in place.",
            Duration = 3
        })
        
    else
        FreezeButton.Text = "Freeze: OFF"
        FreezeButton.TextColor3 = Color3.fromRGB(255, 0, 0)
        
        -- Disconnect connections
        for _, conn in pairs(FreezeConnections) do
            conn:Disconnect()
        end
        FreezeConnections = {}
        
        -- Restore character
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            local root = character:FindFirstChild("HumanoidRootPart")
            
            if humanoid then
                humanoid.WalkSpeed = OriginalWalkSpeed
                humanoid.JumpPower = OriginalJumpPower
                humanoid:ChangeState(Enum.HumanoidStateType.Running)
            end
            
            if root then
                root.Anchored = false
            end
        end
        
        -- Notify
        game.StarterGui:SetCore("SendNotification", {
            Title = "Freeze Disabled",
            Text = "Character movement restored.",
            Duration = 3
        })
    end
end

-- Button Events
LagButton.MouseButton1Click:Connect(ToggleFakeLag)
FreezeButton.MouseButton1Click:Connect(ToggleFreeze)

-- Drag System
local dragging, dragInput, dragStart, startPos

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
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

Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Auto-cleanup jika character mati/respawn
LocalPlayer.CharacterAdded:Connect(function()
    if FakeLagActive then
        -- Re-apply fake lag
        FakeLagActive = false
        ToggleFakeLag()
    end
    
    if FreezeActive then
        -- Re-apply freeze
        FreezeActive = false
        ToggleFreeze()
    end
end)

-- Initial Notification
game.StarterGui:SetCore("SendNotification", {
    Title = "XsDeep Lag System",
    Text = "Fake Lag & Freeze loaded. Drag title to move.",
    Duration = 5
})
