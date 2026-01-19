--// FREEZE NPCs GUI TOGGLE - NPC OR DIE
--// RAW / LOCAL
--// Botón + Drag seguro + Re-ejecutar destruye todo

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- ========================
-- TOGGLE GLOBAL TOTAL
-- ========================
if _G.FreezeNPC_GUI_Loaded then
    -- Apagar freeze
    _G.FreezeNPC_Active = false

    if _G.FreezeNPC_Loop then
        _G.FreezeNPC_Loop:Disconnect()
        _G.FreezeNPC_Loop = nil
    end

    if _G.FreezeNPC_GUI then
        _G.FreezeNPC_GUI:Destroy()
        _G.FreezeNPC_GUI = nil
    end

    _G.FreezeNPC_GUI_Loaded = false
    return
end

_G.FreezeNPC_GUI_Loaded = true
_G.FreezeNPC_Active = false

-- ========================
-- GUI
-- ========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FreezeNPC_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui
_G.FreezeNPC_GUI = ScreenGui

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 200, 0, 60)
Frame.Position = UDim2.new(0.5, -100, 0.4, 0)
Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Frame.BorderSizePixel = 0
Frame.Active = true

local UICorner = Instance.new("UICorner", Frame)
UICorner.CornerRadius = UDim.new(0, 12)

local Button = Instance.new("TextButton", Frame)
Button.Size = UDim2.new(1, -20, 1, -20)
Button.Position = UDim2.new(0, 10, 0, 10)
Button.Text = "FREEZE NPCs : OFF"
Button.Font = Enum.Font.GothamBold
Button.TextSize = 14
Button.TextColor3 = Color3.new(1,1,1)
Button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
Button.BorderSizePixel = 0

local BtnCorner = Instance.new("UICorner", Button)
BtnCorner.CornerRadius = UDim.new(0, 10)

-- ========================
-- DRAG SEGURO (MÓVIL)
-- ========================
local dragging, dragStart, startPos

Frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position
    end
end)

Frame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ========================
-- FUNCIONES FREEZE
-- ========================
local function isNPC(model)
    return model:IsA("Model")
       and model:FindFirstChild("Humanoid")
       and model:FindFirstChild("HumanoidRootPart")
       and not Players:GetPlayerFromCharacter(model)
end

local function startFreeze()
    if _G.FreezeNPC_Loop then return end

    _G.FreezeNPC_Loop = RunService.Heartbeat:Connect(function()
        if not _G.FreezeNPC_Active then return end

        for _, m in pairs(workspace:GetChildren()) do
            if isNPC(m) then
                local hum = m.Humanoid
                local root = m.HumanoidRootPart

                hum.WalkSpeed = 0
                hum.JumpPower = 0
                hum.AutoRotate = false

                root.Anchored = true
                root.Velocity = Vector3.zero
                root.RotVelocity = Vector3.zero

                local animator = hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _, anim in pairs(animator:GetPlayingAnimationTracks()) do
                        anim:Stop()
                    end
                end
            end
        end
    end)
end

local function stopFreeze()
    if _G.FreezeNPC_Loop then
        _G.FreezeNPC_Loop:Disconnect()
        _G.FreezeNPC_Loop = nil
    end
end

-- ========================
-- BOTÓN TOGGLE
-- ========================
Button.MouseButton1Click:Connect(function()
    _G.FreezeNPC_Active = not _G.FreezeNPC_Active

    if _G.FreezeNPC_Active then
        Button.Text = "FREEZE NPCs : ON"
        Button.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
        startFreeze()
    else
        Button.Text = "FREEZE NPCs : OFF"
        Button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        stopFreeze()
    end
end)
