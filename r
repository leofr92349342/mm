--[[ Silent Reach + Invisible Box Hitbox + ESP - CLEAN VERSION (No Offensive Text) ]]
_G.HitboxSize = 16
_G.Reach = 8
_G.HitboxEnabled = true
_G.ReachEnabled = true
_G.ESPEnabled = true
_G.KeyBindHigher = "c"
_G.KeyBindLower = "x"
_G.KeyBindToggleHitbox = "t"
_G.KeyBindToggleReach = "r"
_G.KeyBindToggleESP = "u"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer
local mouse = plr:GetMouse()

local FakeHitboxes = {}  -- Invisible reach boxes
local Highlights = {}    -- ESP

local char = plr.Character or plr.CharacterAdded:Wait()
plr.CharacterAdded:Connect(function(c) char = c end)

-- GUI (your original style, fully fixed)
local gui = Instance.new("ScreenGui")
gui.Name = "ReachGUI"
gui.ResetOnSpawn = false
gui.Parent = plr:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 280, 0, 140)
frame.Position = UDim2.new(0, 10, 0.5, -70)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(255, 100, 100)
stroke.Thickness = 2

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Silent Reach + Invisible Box + ESP"
title.TextColor3 = Color3.fromRGB(255, 100, 100)
title.Font = Enum.Font.GothamBold
title.TextSize = 16

local status = Instance.new("TextLabel", frame)
status.Position = UDim2.new(0, 10, 0, 35)
status.Size = UDim2.new(1, -20, 0, 25)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(0, 255, 0)
status.Font = Enum.Font.Gotham
status.TextSize = 15
status.TextXAlignment = Enum.TextXAlignment.Left

local keys = Instance.new("TextLabel", frame)
keys.Position = UDim2.new(0, 10, 0, 62)
keys.Size = UDim2.new(1, -20, 0, 70)
keys.BackgroundTransparency = 1
keys.Text = "[C] ↑ Hitbox | [X] ↓ Hitbox\n[T] Toggle Box | [R] Toggle Reach\n[U] Toggle ESP | Reach: ".._G.Reach
keys.TextColor3 = Color3.fromRGB(200, 200, 200)
keys.Font = Enum.Font.Gotham
keys.TextSize = 13
keys.TextXAlignment = Enum.TextXAlignment.Left
keys.TextYAlignment = Enum.TextYAlignment.Top
keys.TextWrapped = true

local function updateStatus()
    status.Text = "Box: "..(_G.HitboxEnabled and "ON" or "OFF").." | Size: ".._G.HitboxSize.." | Reach: ".._G.Reach.." | ESP: "..(_G.ESPEnabled and "ON" or "OFF")
end
updateStatus()

-- Create or update invisible hitbox box (welded to HRP for perfect reach)
local function UpdateFakeHitbox(player)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    local root = player.Character.HumanoidRootPart
    local box = FakeHitboxes[player]
    if _G.HitboxEnabled then
        if not box then
            box = Instance.new("Part")
            box.Name = "FakeHitbox"
            box.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
            box.Transparency = 1  -- Completely invisible
            box.CanCollide = false
            box.Anchored = false
            box.Massless = true
            box.Material = Enum.Material.ForceField
            box.Color = Color3.new(1, 0, 0)  -- Red but invisible anyway
            
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = root
            weld.Part1 = box
            weld.Parent = box
            
            box.CFrame = root.CFrame
            box.Parent = player.Character
            FakeHitboxes[player] = box
        else
            box.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
            box.CFrame = root.CFrame
        end
    else
        if box then
            box:Destroy()
            FakeHitboxes[player] = nil
        end
    end
end

-- ESP Setup
local function AddESP(p)
    local function onAdded(c)
        task.wait(0.5)
        local hl = Instance.new("Highlight")
        hl.Name = "ESPHighlight"
        hl.FillColor = Color3.fromRGB(50, 255, 50)
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillTransparency = _G.ESPEnabled and 0.5 or 1
        hl.OutlineTransparency = _G.ESPEnabled and 0 or 1
        hl.Adornee = c
        hl.Parent = c
        Highlights[p] = hl
    end
    if p.Character then onAdded(p.Character) end
    p.CharacterAdded:Connect(onAdded)
end

for _, p in Players:GetPlayers() do
    if p ~= plr then AddESP(p) end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= plr then AddESP(p) end
end)
Players.PlayerRemoving:Connect(function(p)
    if FakeHitboxes[p] then FakeHitboxes[p]:Destroy() end
    if Highlights[p] then Highlights[p]:Destroy() end
end)

-- Keybinds (fixed syntax, added toggles, clean notifications)
mouse.KeyDown:Connect(function(k)
    k = k:lower()
    if k == _G.KeyBindHigher then
        _G.HitboxSize = _G.HitboxSize + 2
        game.StarterGui:SetCore("SendNotification", {
            Title = "Reach Updated";
            Text = "Hitbox size: " .. _G.HitboxSize;
            Icon = "";
            Duration = 1;
        })
        updateStatus()
    elseif k == _G.KeyBindLower and _G.HitboxSize > 6 then
        _G.HitboxSize = _G.HitboxSize - 2
        game.StarterGui:SetCore("SendNotification", {
            Title = "Reach Updated";
            Text = "Hitbox size: " .. _G.HitboxSize;
            Icon = "";
            Duration = 1;
        })
        updateStatus()
    elseif k == _G.KeyBindToggleHitbox then
        _G.HitboxEnabled = not _G.HitboxEnabled
        for _, p in Players:GetPlayers() do
            if p ~= plr then UpdateFakeHitbox(p) end
        end
        game.StarterGui:SetCore("SendNotification", {
            Title = "Box Toggle";
            Text = _G.HitboxEnabled and "Enabled" or "Disabled";
            Icon = "";
            Duration = 1;
        })
        updateStatus()
    elseif k == _G.KeyBindToggleReach then
        _G.ReachEnabled = not _G.ReachEnabled
        game.StarterGui:SetCore("SendNotification", {
            Title = "Reach Toggle";
            Text = _G.ReachEnabled and "Enabled" or "Disabled";
            Icon = "";
            Duration = 1;
        })
        updateStatus()
    elseif k == _G.KeyBindToggleESP then
        _G.ESPEnabled = not _G.ESPEnabled
        for _, h in pairs(Highlights) do
            if h and h.Parent then
                h.FillTransparency = _G.ESPEnabled and 0.5 or 1
                h.OutlineTransparency = _G.ESPEnabled and 0 or 1
            end
        end
        game.StarterGui:SetCore("SendNotification", {
            Title = "ESP Toggle";
            Text = _G.ESPEnabled and "Enabled" or "Disabled";
            Icon = "";
            Duration = 1;
        })
        updateStatus()
    end
end)

-- Main Loop: Invisible boxes + ESP colors + Reach (cleaned, uses R6/R15 compatible parts)
RunService.Stepped:Connect(function()
    pcall(function()
        if not char:FindFirstChild("HumanoidRootPart") then return end
        local myHRP = char.HumanoidRootPart

        -- Update boxes and ESP for all players
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= plr and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local vHRP = v.Character.HumanoidRootPart
                local dist = (myHRP.Position - vHRP.Position).Magnitude

                -- ESP color (red when in reach range)
                if _G.ESPEnabled and Highlights[v] then
                    Highlights[v].FillColor = (dist <= _G.HitboxSize) and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
                end

                -- Update invisible box
                UpdateFakeHitbox(v)

                -- Reach: Auto-kill limbs if in range (fixed for R15, only if tool equipped)
                if _G.ReachEnabled and char:FindFirstChildOfClass("Tool") then
                    local toolHandle = char:FindFirstChildOfClass("Tool") and char:FindFirstChildOfClass("Tool"):FindFirstChild("Handle")
                    if toolHandle and v.Character:FindFirstChildOfClass("Humanoid") and v.Character.Humanoid.Health > 0 then
                        -- Check distance to tool
                        local toolDist = (toolHandle.Position - vHRP.Position).Magnitude
                        if toolDist <= _G.Reach then
                            -- Target limbs (R6: Left Arm/Leg; R15: LeftUpperArm/LeftHand, etc.)
                            local limbs = {"Left Arm", "LeftUpperArm", "LeftHand", "Left Leg", "LeftUpperLeg", "LeftFoot"}
                            for _, limbName in pairs(limbs) do
                                local limb = v.Character:FindFirstChild(limbName)
                                if limb and limb:IsA("BasePart") then
                                    limb:BreakJoints()
                                    limb.Transparency = 1
                                    limb.CanCollide = false
                                    limb.CFrame = myHRP.CFrame * CFrame.new(math.random(-2,2), math.random(-1,1), -3.5)
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end)

-- Clean up on player remove
Players.PlayerRemoving:Connect(function(p)
    if FakeHitboxes[p] then FakeHitboxes[p]:Destroy() end
    if Highlights[p] then Highlights[p]:Destroy() end
end)

print("Silent Reach + Box + ESP loaded - Clean & Ready!")
updateStatus()
