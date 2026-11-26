--!strict
-- Interface colorida estilo jogo de Titans:
-- Mostra Moedas, Botão de Poder [E], Menu de Personagens com preços e Botão Loja VIP (Robux).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Characters = require(Shared:WaitForChild("Characters"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local requestMorph = remotes:WaitForChild("RequestMorph") :: RemoteEvent
local usePower = remotes:WaitForChild("UsePower") :: RemoteEvent
local powerEffect = remotes:WaitForChild("PowerEffect") :: RemoteEvent
local buyVipPass = remotes:WaitForChild("BuyVipPass") :: RemoteEvent
local notifyClient = remotes:WaitForChild("NotifyClient") :: RemoteEvent

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KidsRoleplayHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Cartão no topo esquerdo: Personagem + Moedas
local infoFrame = Instance.new("Frame")
infoFrame.Size = UDim2.fromOffset(290, 94)
infoFrame.Position = UDim2.new(0, 16, 0, 16)
infoFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
infoFrame.BackgroundTransparency = 0.12
infoFrame.Parent = screenGui

local infoCorner = Instance.new("UICorner")
infoCorner.CornerRadius = UDim.new(0, 14)
infoCorner.Parent = infoFrame

local infoStroke = Instance.new("UIStroke")
infoStroke.Thickness = 2.5
infoStroke.Color = Color3.fromRGB(0, 170, 255)
infoStroke.Parent = infoFrame

local charNameLabel = Instance.new("TextLabel")
charNameLabel.Size = UDim2.new(1, -20, 0, 32)
charNameLabel.Position = UDim2.fromOffset(10, 6)
charNameLabel.BackgroundTransparency = 1
charNameLabel.Text = "Cameraman"
charNameLabel.TextColor3 = Color3.new(1, 1, 1)
charNameLabel.Font = Enum.Font.GothamBlack
charNameLabel.TextSize = 21
charNameLabel.TextXAlignment = Enum.TextXAlignment.Left
charNameLabel.Parent = infoFrame

local powerDescLabel = Instance.new("TextLabel")
powerDescLabel.Size = UDim2.new(1, -20, 0, 22)
powerDescLabel.Position = UDim2.fromOffset(10, 38)
powerDescLabel.BackgroundTransparency = 1
powerDescLabel.Text = "Flash Azul - [E]"
powerDescLabel.TextColor3 = Color3.fromRGB(190, 215, 255)
powerDescLabel.Font = Enum.Font.GothamMedium
powerDescLabel.TextSize = 13
powerDescLabel.TextXAlignment = Enum.TextXAlignment.Left
powerDescLabel.Parent = infoFrame

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Size = UDim2.new(1, -20, 0, 24)
coinsLabel.Position = UDim2.fromOffset(10, 62)
coinsLabel.BackgroundTransparency = 1
coinsLabel.Text = "🪙 Moedas: 30"
coinsLabel.TextColor3 = Color3.fromRGB(255, 225, 70)
coinsLabel.Font = Enum.Font.GothamBlack
coinsLabel.TextSize = 16
coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
coinsLabel.Parent = infoFrame

-- Atualiza contador de moedas automaticamente
task.spawn(function()
	local stats = player:WaitForChild("leaderstats")
	local moedas = stats:WaitForChild("Moedas") :: IntValue
	coinsLabel.Text = "🪙 Moedas: " .. moedas.Value
	moedas.Changed:Connect(function(val)
		coinsLabel.Text = "🪙 Moedas: " .. val
	end)
end)

-- Botão grande de Poder Especial
local powerBtn = Instance.new("TextButton")
powerBtn.Name = "PowerButton"
powerBtn.Size = UDim2.fromOffset(220, 68)
powerBtn.Position = UDim2.new(0.5, -110, 1, -90)
powerBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
powerBtn.Text = "⚡ PODER [E]"
powerBtn.TextColor3 = Color3.new(1, 1, 1)
powerBtn.Font = Enum.Font.GothamBlack
powerBtn.TextSize = 22
powerBtn.Parent = screenGui

local powerCorner = Instance.new("UICorner")
powerCorner.CornerRadius = UDim.new(0, 18)
powerCorner.Parent = powerBtn

local powerStroke = Instance.new("UIStroke")
powerStroke.Thickness = 3
powerStroke.Color = Color3.new(1, 1, 1)
powerStroke.Parent = powerBtn

-- Botão de Loja VIP (Robux)
local vipBtn = Instance.new("TextButton")
vipBtn.Size = UDim2.fromOffset(210, 44)
vipBtn.Position = UDim2.new(0, 16, 1, -64)
vipBtn.BackgroundColor3 = Color3.fromRGB(45, 195, 85)
vipBtn.Text = "👑 VIP ROBUX (Titans)"
vipBtn.TextColor3 = Color3.new(1, 1, 1)
vipBtn.Font = Enum.Font.GothamBlack
vipBtn.TextSize = 15
vipBtn.Parent = screenGui

local vipCorner = Instance.new("UICorner")
vipCorner.CornerRadius = UDim.new(0, 12)
vipCorner.Parent = vipBtn

vipBtn.MouseButton1Click:Connect(function()
	buyVipPass:FireServer()
end)

-- Botão para abrir/fechar menu de Personagens
local menuToggle = Instance.new("TextButton")
menuToggle.Size = UDim2.fromOffset(220, 42)
menuToggle.Position = UDim2.new(0, 16, 0, 122)
menuToggle.BackgroundColor3 = Color3.fromRGB(145, 65, 255)
menuToggle.Text = "🎭 PERSONAGENS"
menuToggle.TextColor3 = Color3.new(1, 1, 1)
menuToggle.Font = Enum.Font.GothamBlack
menuToggle.TextSize = 16
menuToggle.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 12)
toggleCorner.Parent = menuToggle

local morphList = Instance.new("ScrollingFrame")
morphList.Size = UDim2.fromOffset(230, 310)
morphList.Position = UDim2.new(0, 16, 0, 170)
morphList.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
morphList.BackgroundTransparency = 0.1
morphList.ScrollBarThickness = 6
morphList.CanvasSize = UDim2.fromOffset(0, #Characters.Order * 46 + 16)
morphList.Visible = true
morphList.Parent = screenGui

local listCorner = Instance.new("UICorner")
listCorner.CornerRadius = UDim.new(0, 14)
listCorner.Parent = morphList

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Parent = morphList

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 8)
listPad.Parent = morphList

local morphButtons: { [string]: TextButton } = {}

local function refreshButtons()
	local isVip = player:GetAttribute("IsVIP") == true
	for _, charId in ipairs(Characters.Order) do
		local config = Characters.List[charId]
		local btn = morphButtons[charId]
		if btn then
			local unlocked = config.CoinPrice == 0 or isVip or player:GetAttribute("Unlocked_" .. charId) == true
			btn.Text = if unlocked then config.DisplayName else (config.DisplayName .. " (🪙" .. config.CoinPrice .. ")")
		end
	end
end

for _, charId in ipairs(Characters.Order) do
	local config = Characters.List[charId]
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -18, 0, 38)
	btn.BackgroundColor3 = config.AccentColor
	btn.Text = config.DisplayName
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.Parent = morphList

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = btn

	morphButtons[charId] = btn
	player:GetAttributeChangedSignal("Unlocked_" .. charId):Connect(refreshButtons)

	btn.MouseButton1Click:Connect(function()
		requestMorph:FireServer(charId)
	end)
end

player:GetAttributeChangedSignal("IsVIP"):Connect(refreshButtons)
refreshButtons()

menuToggle.MouseButton1Click:Connect(function()
	morphList.Visible = not morphList.Visible
end)

local function refreshHUD()
	local morphId = player:GetAttribute("CurrentMorph")
	if typeof(morphId) ~= "string" then morphId = "Cameraman" end
	local config = Characters.List[morphId]
	if not config then return end
	charNameLabel.Text = config.DisplayName
	powerDescLabel.Text = config.PowerName .. " - [E]"
	powerBtn.BackgroundColor3 = config.AccentColor
	infoStroke.Color = config.AccentColor
end

player:GetAttributeChangedSignal("CurrentMorph"):Connect(refreshHUD)
refreshHUD()

local isCoolingDown = false
local function triggerPower()
	if isCoolingDown then return end
	local morphId = player:GetAttribute("CurrentMorph")
	if typeof(morphId) ~= "string" then morphId = "Cameraman" end
	local config = Characters.List[morphId]
	local cd = if config then config.Cooldown else 3.0

	usePower:FireServer()
	isCoolingDown = true
	powerBtn.BackgroundTransparency = 0.45
	powerBtn.Text = "⏳ RECARREGANDO..."

	task.delay(cd, function()
		isCoolingDown = false
		powerBtn.BackgroundTransparency = 0
		powerBtn.Text = "⚡ PODER [E]"
	end)
end

powerBtn.MouseButton1Click:Connect(triggerPower)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.E then
		triggerPower()
	end
end)

-- Banner de aviso no topo centro
local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.fromOffset(440, 46)
toastLabel.Position = UDim2.new(0.5, -220, 0, -60)
toastLabel.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
toastLabel.TextColor3 = Color3.fromRGB(255, 235, 90)
toastLabel.Font = Enum.Font.GothamBlack
toastLabel.TextSize = 18
toastLabel.Visible = false
toastLabel.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 12)
toastCorner.Parent = toastLabel

notifyClient.OnClientEvent:Connect(function(msg: string)
	toastLabel.Text = msg
	toastLabel.Visible = true
	toastLabel.Position = UDim2.new(0.5, -220, 0, 18)
	task.delay(3.2, function()
		toastLabel.Visible = false
	end)
end)

powerEffect.OnClientEvent:Connect(function(caster: Player, morphId: string)
	if caster ~= player then return end
	local config = Characters.List[morphId]
	if not config then return end
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = config.AccentColor
	flash.BackgroundTransparency = 0.72
	flash.ZIndex = 10
	flash.Parent = screenGui
	local tween = TweenService:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 })
	tween:Play()
	tween.Completed:Connect(function() flash:Destroy() end)
end)
