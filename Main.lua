local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ================== SETTINGS ==================
local winX = 974.11
local winY = 310.96
local winZ = 1632.44

local waitInZone = 4.0
local waitAfterClaim = 2.0
local waitBetween = 4.0
local teleportHeight = 6
-- =============================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 360, 0, 320)
Frame.Position = UDim2.new(0.5, -180, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = Frame

-- Draggable
local dragging = false
Frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = Frame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(0, 120, 70)
Title.Text = "AUTO WIN"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

-- Close
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 45, 0, 45)
CloseBtn.Position = UDim2.new(1, -50, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextScaled = true
CloseBtn.Parent = Frame
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Button
local AutoBtn = Instance.new("TextButton")
AutoBtn.Size = UDim2.new(0.85, 0, 0, 80)
AutoBtn.Position = UDim2.new(0.075, 0, 0, 70)
AutoBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 80)
AutoBtn.Text = "START AUTO WIN"
AutoBtn.TextColor3 = Color3.new(1,1,1)
AutoBtn.TextScaled = true
AutoBtn.Font = Enum.Font.GothamBold
AutoBtn.Parent = Frame

-- Status
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(0.85, 0, 0, 70)
Status.Position = UDim2.new(0.075, 0, 0, 170)
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.fromRGB(255, 230, 100)
Status.TextScaled = true
Status.Text = "Ready"
Status.Parent = Frame

local autoEnabled = false
local connection = nil

local function claimReward()
	local rewardGui = player.PlayerGui:FindFirstChild("Reward")
	if rewardGui then
		local claim = rewardGui:FindFirstChild("Claim", true)
		if claim then
			firesignal(claim.MouseButton1Click)
		end
	end
end

local function doCycle()
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	hrp.CFrame = CFrame.new(winX, winY + teleportHeight, winZ)
	wait(waitInZone)
	
	claimReward()
	wait(waitAfterClaim)
	
	hrp.CFrame = CFrame.new(winX + 130, winY + 45, winZ)
	wait(waitBetween)
end

AutoBtn.MouseButton1Click:Connect(function()
	autoEnabled = not autoEnabled
	
	if autoEnabled then
		AutoBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
		AutoBtn.Text = "STOP AUTO WIN"
		Status.Text = "Running..."
		
		connection = RunService.Heartbeat:Connect(function()
			if autoEnabled then
				pcall(doCycle)
			end
		end)
	else
		AutoBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 80)
		AutoBtn.Text = "START AUTO WIN"
		Status.Text = "Stopped"
		if connection then connection:Disconnect() end
	end
end)

print("Auto Win loaded")
