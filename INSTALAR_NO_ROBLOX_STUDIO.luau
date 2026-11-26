-- COLE ESTE CODIGO NA "COMMAND BAR" DO ROBLOX STUDIO E APERTE ENTER / CORRER!
-- Ele atualiza automaticamente todas as pastas e scripts do jogo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterPlayerScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")

local function upsert(parent, className, name, source)
	local old = parent:FindFirstChild(name)
	if old then old:Destroy() end
	local inst = Instance.new(className)
	inst.Name = name
	if source then inst.Source = source end
	inst.Parent = parent
	return inst
end

local shared = upsert(ReplicatedStorage, "Folder", "Shared", nil)

upsert(shared, "ModuleScript", "Characters", [===[
--!strict
-- Definições dos personagens, Titans gigantes, preços em Moedas e configuração de Game Pass (Robux).

export type CharacterConfig = {
	Id: string,
	DisplayName: string,
	Scale: number,
	WalkSpeed: number,
	JumpPower: number,
	SuitColor: Color3,
	AccentColor: Color3,
	HeadType: "Camera" | "Speaker" | "TV" | "TitanTV" | "TitanCamera" | "TitanSpeaker" | "TitanClock" | "Juggernaut" | "Skibidi",
	PowerName: string,
	PowerDescription: string,
	Cooldown: number,
	PowerRange: number,
	PowerForce: number,
	PowerDamage: number,
	CoinPrice: number, -- 0 = grátis desde o início
}

local Characters = {}

-- Substitua 0 pelo ID do seu Game Pass no Creator Hub depois de publicar o jogo!
Characters.VipGamePassId = 0

Characters.Order = {
	"Cameraman",
	"Speakerman",
	"TVMan",
	"Skibidi",
	"TitanCameraman",
	"TitanSpeakerman",
	"TitanTVMan",
	"Juggernaut",
	"TitanClockman",
}

Characters.List = {
	Cameraman = {
		Id = "Cameraman",
		DisplayName = "Cameraman",
		Scale = 1.0,
		WalkSpeed = 22,
		JumpPower = 55,
		SuitColor = Color3.fromRGB(35, 38, 45),
		AccentColor = Color3.fromRGB(0, 170, 255),
		HeadType = "Camera",
		PowerName = "Flash Azul",
		PowerDescription = "Clarão azul que empurra os alvos!",
		Cooldown = 2.5,
		PowerRange = 24,
		PowerForce = 65,
		PowerDamage = 15,
		CoinPrice = 0,
	},
	Speakerman = {
		Id = "Speakerman",
		DisplayName = "Speakerman",
		Scale = 1.05,
		WalkSpeed = 23,
		JumpPower = 60,
		SuitColor = Color3.fromRGB(30, 30, 35),
		AccentColor = Color3.fromRGB(255, 65, 65),
		HeadType = "Speaker",
		PowerName = "Onda Sonora",
		PowerDescription = "Explosão de som ao redor!",
		Cooldown = 3.0,
		PowerRange = 28,
		PowerForce = 80,
		PowerDamage = 18,
		CoinPrice = 0,
	},
	TVMan = {
		Id = "TVMan",
		DisplayName = "TV Man",
		Scale = 1.05,
		WalkSpeed = 22,
		JumpPower = 58,
		SuitColor = Color3.fromRGB(28, 25, 38),
		AccentColor = Color3.fromRGB(175, 70, 255),
		HeadType = "TV",
		PowerName = "Raio Roxo",
		PowerDescription = "Dispara energia roxa da TV!",
		Cooldown = 3.0,
		PowerRange = 30,
		PowerForce = 75,
		PowerDamage = 20,
		CoinPrice = 0,
	},
	Skibidi = {
		Id = "Skibidi",
		DisplayName = "Ultra Banheiro",
		Scale = 1.15,
		WalkSpeed = 30,
		JumpPower = 65,
		SuitColor = Color3.fromRGB(245, 245, 245),
		AccentColor = Color3.fromRGB(255, 210, 50),
		HeadType = "Skibidi",
		PowerName = "Turbo Giro",
		PowerDescription = "Avança super rápido derrubando tudo!",
		Cooldown = 2.5,
		PowerRange = 26,
		PowerForce = 85,
		PowerDamage = 20,
		CoinPrice = 0,
	},
	TitanCameraman = {
		Id = "TitanCameraman",
		DisplayName = "Titan Cameraman",
		Scale = 2.6,
		WalkSpeed = 28,
		JumpPower = 85,
		SuitColor = Color3.fromRGB(25, 32, 48),
		AccentColor = Color3.fromRGB(0, 195, 255),
		HeadType = "TitanCamera",
		PowerName = "Canhão Azul",
		PowerDescription = "Super onda de plasma azul!",
		Cooldown = 3.5,
		PowerRange = 50,
		PowerForce = 125,
		PowerDamage = 40,
		CoinPrice = 45,
	},
	TitanSpeakerman = {
		Id = "TitanSpeakerman",
		DisplayName = "Titan Speakerman",
		Scale = 2.6,
		WalkSpeed = 30,
		JumpPower = 90,
		SuitColor = Color3.fromRGB(45, 20, 22),
		AccentColor = Color3.fromRGB(255, 55, 55),
		HeadType = "TitanSpeaker",
		PowerName = "Grito Sônico",
		PowerDescription = "Explosão vermelha gigante!",
		Cooldown = 3.5,
		PowerRange = 52,
		PowerForce = 135,
		PowerDamage = 42,
		CoinPrice = 60,
	},
	TitanTVMan = {
		Id = "TitanTVMan",
		DisplayName = "Titan TV Man",
		Scale = 2.8,
		WalkSpeed = 28,
		JumpPower = 95,
		SuitColor = Color3.fromRGB(22, 18, 32),
		AccentColor = Color3.fromRGB(190, 60, 255),
		HeadType = "TitanTV",
		PowerName = "Mega Raio Titan",
		PowerDescription = "Onda roxa gigante + Super Pulo!",
		Cooldown = 4.0,
		PowerRange = 55,
		PowerForce = 140,
		PowerDamage = 45,
		CoinPrice = 75,
	},
	Juggernaut = {
		Id = "Juggernaut",
		DisplayName = "Titan Juggernaut",
		Scale = 2.9,
		WalkSpeed = 27,
		JumpPower = 90,
		SuitColor = Color3.fromRGB(45, 22, 22),
		AccentColor = Color3.fromRGB(255, 70, 40),
		HeadType = "Juggernaut",
		PowerName = "Soco Sônico",
		PowerDescription = "Impacto vermelho devastador!",
		Cooldown = 4.0,
		PowerRange = 55,
		PowerForce = 150,
		PowerDamage = 50,
		CoinPrice = 90,
	},
	TitanClockman = {
		Id = "TitanClockman",
		DisplayName = "Titan Clockman",
		Scale = 3.2,
		WalkSpeed = 32,
		JumpPower = 105,
		SuitColor = Color3.fromRGB(165, 125, 35),
		AccentColor = Color3.fromRGB(255, 225, 65),
		HeadType = "TitanClock",
		PowerName = "Explosão do Tempo",
		PowerDescription = "Onda dourada colossal + Espada!",
		Cooldown = 3.5,
		PowerRange = 65,
		PowerForce = 165,
		PowerDamage = 65,
		CoinPrice = 120,
	},
} :: { [string]: CharacterConfig }

return Characters
]===])

upsert(ServerScriptService, "Script", "ArenaBuilder", [===[
--!strict
-- Constrói a cidade/arena gigante, Pads de Morph, Moedas, Torre Obby e Chefe Gigante!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Characters = require(Shared:WaitForChild("Characters"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage
end

local function ensureRemote(name: string): RemoteEvent
	local existing = remotes:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotes
	return remote
end

ensureRemote("RequestMorph")
ensureRemote("UsePower")
ensureRemote("PowerEffect")
ensureRemote("BuyVipPass")
ensureRemote("NotifyClient")

local oldArena = Workspace:FindFirstChild("GameArena")
if oldArena then
	oldArena:Destroy()
end

local arena = Instance.new("Folder")
arena.Name = "GameArena"
arena.Parent = Workspace

local padsFolder = Instance.new("Folder")
padsFolder.Name = "MorphPads"
padsFolder.Parent = arena

local targetsFolder = Instance.new("Folder")
targetsFolder.Name = "Targets"
targetsFolder.Parent = arena

local coinsFolder = Instance.new("Folder")
coinsFolder.Name = "Coins"
coinsFolder.Parent = arena

local bossFolder = Instance.new("Folder")
bossFolder.Name = "Boss"
bossFolder.Parent = arena

local function makePart(props: {
	Name: string,
	Size: Vector3,
	Position: Vector3,
	Color: Color3,
	Material: Enum.Material?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	Parent: Instance?,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name
	part.Size = props.Size
	part.Position = props.Position
	part.Color = props.Color
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Anchored = if props.Anchored ~= nil then props.Anchored else true
	part.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	part.Shape = props.Shape or Enum.PartType.Block
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = props.Parent or arena
	return part
end

-- Chão amplo da cidade para Titans gigantes
makePart({
	Name = "ArenaFloor",
	Size = Vector3.new(380, 2, 380),
	Position = Vector3.new(0, -1, 0),
	Color = Color3.fromRGB(45, 49, 60),
	Material = Enum.Material.Concrete,
})

makePart({
	Name = "RoadLineZ",
	Size = Vector3.new(8, 0.2, 350),
	Position = Vector3.new(0, 0.05, 0),
	Color = Color3.fromRGB(0, 200, 255),
	Material = Enum.Material.Neon,
	CanCollide = false,
})

makePart({
	Name = "RoadLineX",
	Size = Vector3.new(350, 0.2, 8),
	Position = Vector3.new(0, 0.05, 0),
	Color = Color3.fromRGB(255, 200, 50),
	Material = Enum.Material.Neon,
	CanCollide = false,
})

-- Spawn seguro
local spawnLoc = Instance.new("SpawnLocation")
spawnLoc.Name = "CitySpawn"
spawnLoc.Size = Vector3.new(14, 1, 14)
spawnLoc.Position = Vector3.new(0, 0.5, 85)
spawnLoc.Anchored = true
spawnLoc.Color = Color3.fromRGB(0, 170, 255)
spawnLoc.Material = Enum.Material.Neon
spawnLoc.Duration = 0
spawnLoc.Parent = arena

-- Pads de Transformação em fileira na frente do Spawn
local count = #Characters.Order
local spacing = 14
local startX = -((count - 1) * spacing) / 2

for index, charId in ipairs(Characters.Order) do
	local config = Characters.List[charId]
	local posX = startX + (index - 1) * spacing
	local pos = Vector3.new(posX, 0.4, 54)

	local pad = makePart({
		Name = "Pad_" .. charId,
		Size = Vector3.new(9.5, 0.8, 9.5),
		Position = pos,
		Color = config.AccentColor,
		Material = Enum.Material.Neon,
		Parent = padsFolder,
	})
	pad:SetAttribute("MorphId", charId)

	makePart({
		Name = "PadFrame_" .. charId,
		Size = Vector3.new(11, 0.5, 11),
		Position = Vector3.new(posX, 0.25, 54),
		Color = Color3.fromRGB(22, 22, 28),
		Material = Enum.Material.Metal,
		Parent = padsFolder,
	})

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Label"
	billboard.Size = UDim2.fromOffset(190, 76)
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = pad

	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 0.55)
	title.BackgroundTransparency = 1
	title.Text = config.DisplayName
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextStrokeTransparency = 0.2
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.Parent = billboard

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.fromScale(1, 0.45)
	sub.Position = UDim2.fromScale(0, 0.55)
	sub.BackgroundTransparency = 1
	sub.Text = if config.CoinPrice > 0 then ("🪙 " .. config.CoinPrice .. " Moedas") else "GRÁTIS"
	sub.TextColor3 = if config.CoinPrice > 0 then Color3.fromRGB(255, 225, 70) else Color3.fromRGB(110, 255, 140)
	sub.TextStrokeTransparency = 0.2
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.Parent = billboard
end

-- Prédios coloridos ao redor da cidade
local buildings = {
	{ pos = Vector3.new(-105, 18, -55), size = Vector3.new(34, 36, 34), color = Color3.fromRGB(35, 42, 58), accent = Color3.fromRGB(0, 180, 255) },
	{ pos = Vector3.new(105, 22, -55), size = Vector3.new(34, 44, 34), color = Color3.fromRGB(45, 32, 58), accent = Color3.fromRGB(185, 70, 255) },
	{ pos = Vector3.new(-110, 14, 45), size = Vector3.new(30, 28, 30), color = Color3.fromRGB(58, 34, 34), accent = Color3.fromRGB(255, 70, 70) },
	{ pos = Vector3.new(110, 14, 45), size = Vector3.new(30, 28, 30), color = Color3.fromRGB(34, 54, 48), accent = Color3.fromRGB(70, 255, 170) },
	{ pos = Vector3.new(-100, 16, -125), size = Vector3.new(36, 32, 36), color = Color3.fromRGB(60, 50, 30), accent = Color3.fromRGB(255, 215, 65) },
	{ pos = Vector3.new(100, 20, -125), size = Vector3.new(36, 40, 36), color = Color3.fromRGB(35, 45, 65), accent = Color3.fromRGB(0, 220, 255) },
}

for i, b in ipairs(buildings) do
	makePart({
		Name = "Building_" .. i,
		Size = b.size,
		Position = b.pos,
		Color = b.color,
	})
	makePart({
		Name = "BuildingTop_" .. i,
		Size = Vector3.new(b.size.X + 1, 2, b.size.Z + 1),
		Position = b.pos + Vector3.new(0, b.size.Y / 2 - 1, 0),
		Color = b.accent,
		Material = Enum.Material.Neon,
	})
end

-- Trampolins (Super Pulo)
local bounceCooldown: { [Model]: number } = {}
for i, pos in ipairs({
	Vector3.new(-52, 0.5, 10),
	Vector3.new(52, 0.5, 10),
	Vector3.new(-52, 0.5, -75),
	Vector3.new(52, 0.5, -75),
}) do
	local tramp = makePart({
		Name = "Trampolim_" .. i,
		Size = Vector3.new(11, 1, 11),
		Position = pos,
		Color = Color3.fromRGB(80, 255, 90),
		Material = Enum.Material.Neon,
	})
	tramp.Touched:Connect(function(hit)
		local char = hit.Parent
		if not char or not char:IsA("Model") then return end
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then return end
		local now = os.clock()
		if bounceCooldown[char] and now - bounceCooldown[char] < 0.5 then return end
		bounceCooldown[char] = now
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 130, root.AssemblyLinearVelocity.Z)
	end)
end

-- Desafio Torre Obby (à direita, dá +50 Moedas no topo!)
local obbyStart = Vector3.new(145, 4, 0)
local obbyColors = {
	Color3.fromRGB(255, 80, 80),
	Color3.fromRGB(255, 180, 50),
	Color3.fromRGB(80, 255, 120),
	Color3.fromRGB(0, 200, 255),
	Color3.fromRGB(190, 80, 255),
}
for step = 1, 6 do
	local platPos = obbyStart + Vector3.new(0, (step - 1) * 5.5, -(step - 1) * 11)
	makePart({
		Name = "ObbyStep_" .. step,
		Size = Vector3.new(10, 1.5, 9),
		Position = platPos,
		Color = obbyColors[((step - 1) % #obbyColors) + 1],
		Material = Enum.Material.Neon,
	})
end

local prizePad = makePart({
	Name = "ObbyPrizePad",
	Size = Vector3.new(14, 1.5, 14),
	Position = obbyStart + Vector3.new(0, 33, -68),
	Color = Color3.fromRGB(255, 225, 50),
	Material = Enum.Material.Neon,
})

local prizeBB = Instance.new("BillboardGui")
prizeBB.Size = UDim2.fromOffset(200, 60)
prizeBB.StudsOffset = Vector3.new(0, 5, 0)
prizeBB.AlwaysOnTop = true
prizeBB.Parent = prizePad
local prizeLbl = Instance.new("TextLabel")
prizeLbl.Size = UDim2.fromScale(1, 1)
prizeLbl.BackgroundTransparency = 1
prizeLbl.Text = "🏆 PRÊMIO OBBY (+50 Moedas)"
prizeLbl.TextColor3 = Color3.fromRGB(255, 235, 80)
prizeLbl.TextStrokeTransparency = 0.2
prizeLbl.Font = Enum.Font.GothamBlack
prizeLbl.TextScaled = true
prizeLbl.Parent = prizePad

local obbyCooldown: { [Player]: number } = {}
prizePad.Touched:Connect(function(hit)
	local char = hit.Parent
	local player = if char and char:IsA("Model") then Players:GetPlayerFromCharacter(char) else nil
	if not player then return end
	local now = os.clock()
	if obbyCooldown[player] and now - obbyCooldown[player] < 15 then return end
	obbyCooldown[player] = now
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Moedas")
	if coins and coins:IsA("IntValue") then
		coins.Value += 50
	end
	local notify = remotes:FindFirstChild("NotifyClient") :: RemoteEvent?
	if notify then
		notify:FireClient(player, "🏆 Você venceu o Obby! +50 Moedas!")
	end
end)

-- Moedas Douradas coletáveis espalhadas pela arena
local coinPositions = {
	Vector3.new(-25, 3, 25), Vector3.new(0, 3, 25), Vector3.new(25, 3, 25),
	Vector3.new(-45, 3, -25), Vector3.new(45, 3, -25),
	Vector3.new(-70, 3, -55), Vector3.new(70, 3, -55),
	Vector3.new(-105, 39, -55), Vector3.new(105, 47, -55),
	Vector3.new(0, 3, -110),
}

for i, pos in ipairs(coinPositions) do
	local coin = makePart({
		Name = "Moeda_" .. i,
		Size = Vector3.new(1, 4, 4),
		Position = pos,
		Color = Color3.fromRGB(255, 215, 40),
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Cylinder,
		CanCollide = false,
		Parent = coinsFolder,
	})
	coin.Orientation = Vector3.new(0, 0, 90)
	local active = true

	coin.Touched:Connect(function(hit)
		if not active then return end
		local char = hit.Parent
		local player = if char and char:IsA("Model") then Players:GetPlayerFromCharacter(char) else nil
		if not player then return end
		active = false
		coin.Transparency = 1

		local stats = player:FindFirstChild("leaderstats")
		local coins = stats and stats:FindFirstChild("Moedas")
		if coins and coins:IsA("IntValue") then
			coins.Value += 15
		end

		task.delay(8, function()
			coin.Transparency = 0
			active = true
		end)
	end)
end

-- Alvos Skibidi menores
for i, pos in ipairs({
	Vector3.new(-30, 4, -15),
	Vector3.new(0, 4, -20),
	Vector3.new(30, 4, -15),
	Vector3.new(-35, 4, -75),
	Vector3.new(35, 4, -75),
}) do
	local model = Instance.new("Model")
	model.Name = "SkibidiAlvo_" .. i

	local base = makePart({
		Name = "Root",
		Size = Vector3.new(5, 4, 5),
		Position = pos,
		Color = Color3.fromRGB(245, 245, 245),
		Anchored = false,
		Parent = model,
	})
	local head = makePart({
		Name = "Head",
		Size = Vector3.new(3, 3, 3),
		Position = pos + Vector3.new(0, 3.2, 0),
		Color = Color3.fromRGB(255, 205, 170),
		Anchored = false,
		Parent = model,
	})
	local w = Instance.new("WeldConstraint")
	w.Part0 = base
	w.Part1 = head
	w.Parent = head

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(130, 36)
	bb.StudsOffset = Vector3.new(0, 5, 0)
	bb.AlwaysOnTop = true
	bb.Parent = head
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Alvo (+10 Moedas)"
	lbl.TextColor3 = Color3.fromRGB(255, 230, 80)
	lbl.TextStrokeTransparency = 0.2
	lbl.Font = Enum.Font.GothamBold
	lbl.TextScaled = true
	lbl.Parent = bb

	model.PrimaryPart = base
	model.Parent = targetsFolder

	task.spawn(function()
		while model.Parent do
			task.wait(1.5)
			if not base.Parent then break end
			if base.Position.Y < -15 or (base.Position - pos).Magnitude > 110 then
				base.AssemblyLinearVelocity = Vector3.zero
				base.AssemblyAngularVelocity = Vector3.zero
				model:PivotTo(CFrame.new(pos))
			end
		end
	end)
end

-- CHEFE GIGANTE: Mega G-Man Skibidi com Barra de Vida!
local bossPos = Vector3.new(0, 12, -105)
local bossModel = Instance.new("Model")
bossModel.Name = "MegaChefeGMan"

local bossBase = makePart({
	Name = "Root",
	Size = Vector3.new(20, 16, 20),
	Position = bossPos,
	Color = Color3.fromRGB(235, 235, 240),
	Parent = bossModel,
})

local bossTank = makePart({
	Name = "Tank",
	Size = Vector3.new(18, 18, 6),
	Position = bossPos + Vector3.new(0, 7, 9),
	Color = Color3.fromRGB(215, 215, 225),
	Parent = bossModel,
})

local bossHead = makePart({
	Name = "Head",
	Size = Vector3.new(13, 13, 13),
	Position = bossPos + Vector3.new(0, 13, -1),
	Color = Color3.fromRGB(255, 200, 165),
	Parent = bossModel,
})

-- Óculos escuros e olhos laser vermelhos
makePart({
	Name = "Glasses",
	Size = Vector3.new(11, 3.2, 2),
	Position = bossHead.Position + Vector3.new(0, 1.5, -6.2),
	Color = Color3.fromRGB(15, 15, 20),
	Parent = bossModel,
})
for _, sx in ipairs({ -3, 3 }) do
	makePart({
		Name = "LaserEye",
		Size = Vector3.new(2.2, 1.8, 2.2),
		Position = bossHead.Position + Vector3.new(sx, 1.5, -6.5),
		Color = Color3.fromRGB(255, 40, 40),
		Material = Enum.Material.Neon,
		Parent = bossModel,
	})
end

local maxHp = 300
bossModel:SetAttribute("HP", maxHp)
bossModel:SetAttribute("MaxHP", maxHp)

local bossBB = Instance.new("BillboardGui")
bossBB.Name = "BossHUD"
bossBB.Size = UDim2.fromOffset(260, 70)
bossBB.StudsOffset = Vector3.new(0, 14, 0)
bossBB.AlwaysOnTop = true
bossBB.Parent = bossHead

local bossTitle = Instance.new("TextLabel")
bossTitle.Size = UDim2.fromScale(1, 0.5)
bossTitle.BackgroundTransparency = 1
bossTitle.Text = "👑 CHEFE G-MAN (+100 Moedas)"
bossTitle.TextColor3 = Color3.fromRGB(255, 90, 90)
bossTitle.TextStrokeTransparency = 0.1
bossTitle.Font = Enum.Font.GothamBlack
bossTitle.TextScaled = true
bossTitle.Parent = bossBB

local hpBg = Instance.new("Frame")
hpBg.Size = UDim2.new(1, 0, 0.35, 0)
hpBg.Position = UDim2.fromScale(0, 0.55)
hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
hpBg.Parent = bossBB
local hpBgCorner = Instance.new("UICorner")
hpBgCorner.CornerRadius = UDim.new(0, 8)
hpBgCorner.Parent = hpBg

local hpFill = Instance.new("Frame")
hpFill.Name = "Fill"
hpFill.Size = UDim2.fromScale(1, 1)
hpFill.BackgroundColor3 = Color3.fromRGB(255, 55, 55)
hpFill.Parent = hpBg
local hpFillCorner = Instance.new("UICorner")
hpFillCorner.CornerRadius = UDim.new(0, 8)
hpFillCorner.Parent = hpFill

bossModel:GetAttributeChangedSignal("HP"):Connect(function()
	local hp = (bossModel:GetAttribute("HP") :: number?) or 0
	local ratio = math.clamp(hp / maxHp, 0, 1)
	TweenService:Create(hpFill, TweenInfo.new(0.2), { Size = UDim2.fromScale(ratio, 1) }):Play()
end)

bossModel.PrimaryPart = bossBase
bossModel.Parent = bossFolder
]===])

upsert(ServerScriptService, "Script", "MorphAndPowers", [===[
--!strict
-- Sistema de Morphs 3D (incluindo Titans gigantes estilo Titan Clockman),
-- Loja com Moedas, Game Pass de Robux, Poderes e Chefe G-Man.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Characters = require(Shared:WaitForChild("Characters"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local requestMorph = remotes:WaitForChild("RequestMorph") :: RemoteEvent
local usePower = remotes:WaitForChild("UsePower") :: RemoteEvent
local powerEffect = remotes:WaitForChild("PowerEffect") :: RemoteEvent
local buyVipPass = remotes:WaitForChild("BuyVipPass") :: RemoteEvent
local notifyClient = remotes:WaitForChild("NotifyClient") :: RemoteEvent

local arena = Workspace:WaitForChild("GameArena")
local padsFolder = arena:WaitForChild("MorphPads")
local targetsFolder = arena:WaitForChild("Targets")
local bossFolder = arena:WaitForChild("Boss")

local lastPowerTime: { [Player]: number } = {}
local padTouchDebounce: { [Player]: number } = {}

local function createWeldPart(parentFolder: Folder, weldTo: BasePart, props: {
	Name: string,
	Size: Vector3,
	Offset: CFrame,
	Color: Color3,
	Material: Enum.Material?,
	Shape: Enum.PartType?,
	AddLight: boolean?,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name
	part.Size = props.Size
	part.Color = props.Color
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Shape = props.Shape or Enum.PartType.Block
	part.CanCollide = false
	part.Massless = true
	part.Anchored = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = weldTo.CFrame * props.Offset
	part.Parent = parentFolder

	if props.AddLight then
		local light = Instance.new("PointLight")
		light.Color = props.Color
		light.Range = 22
		light.Brightness = 2.5
		light.Parent = part
	end

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = weldTo
	weld.Part1 = part
	weld.Parent = part

	return part
end

local function addClockFace(part: Part, labelText: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = part
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(30, 22, 10)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function addWings(folder: Folder, torso: BasePart, s: number, color: Color3, bladeCount: number)
	for _, side in ipairs({ -1, 1 }) do
		for i = 1, bladeCount do
			local angleZ = math.rad(side * (20 + i * 18))
			local offset = CFrame.new(side * (1.4 + i * 0.45) * s, (0.6 + i * 0.35) * s, 0.9 * s)
				* CFrame.Angles(0, 0, -angleZ)
			createWeldPart(folder, torso, {
				Name = "WingBlade",
				Size = Vector3.new(0.45, 2.8, 0.25) * s,
				Offset = offset,
				Color = color,
				Material = Enum.Material.Neon,
			})
		end
	end
end

local function buildMorphVisuals(character: Model, config: Characters.CharacterConfig)
	local oldFolder = character:FindFirstChild("MorphParts")
	if oldFolder then
		oldFolder:Destroy()
	end

	local head = character:FindFirstChild("Head") :: BasePart?
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	local rightArm = (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not head or not root then
		return
	end

	local hideHead = config.HeadType ~= "Skibidi"
	head.Transparency = if hideHead then 1 else 0
	for _, child in ipairs(head:GetChildren()) do
		if child:IsA("Decal") then
			child.Transparency = if hideHead then 1 else 0
		end
	end

	for _, item in ipairs(character:GetChildren()) do
		if item:IsA("Accessory") then
			local handle = item:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				handle.Transparency = if hideHead then 1 else 0
			end
		elseif item:IsA("BasePart") and item.Name ~= "HumanoidRootPart" and item ~= head then
			item.Color = config.SuitColor
		end
	end

	local folder = Instance.new("Folder")
	folder.Name = "MorphParts"
	folder.Parent = character

	local s = config.Scale

	if config.HeadType == "Camera" or config.HeadType == "TitanCamera" then
		createWeldPart(folder, head, {
			Name = "CameraBody",
			Size = Vector3.new(1.6, 1.4, 2.1) * s,
			Offset = CFrame.new(0, 0.1 * s, -0.2 * s),
			Color = Color3.fromRGB(220, 225, 235),
			Material = Enum.Material.Metal,
		})
		createWeldPart(folder, head, {
			Name = "CameraLens",
			Size = Vector3.new(0.9, 0.9, 0.5) * s,
			Offset = CFrame.new(0, 0.1 * s, -1.25 * s),
			Color = config.AccentColor,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			AddLight = config.HeadType == "TitanCamera",
		})
		if config.HeadType == "TitanCamera" and torso then
			createWeldPart(folder, torso, {
				Name = "TitanCore",
				Size = Vector3.new(1.1, 1.1, 0.5) * s,
				Offset = CFrame.new(0, 0.1 * s, -0.65 * s),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				Shape = Enum.PartType.Ball,
				AddLight = true,
			})
			addWings(folder, torso, s, config.AccentColor, 2)
			for _, side in ipairs({ -1.5, 1.5 }) do
				createWeldPart(folder, torso, {
					Name = "ShoulderCannon",
					Size = Vector3.new(0.8, 0.8, 1.8) * s,
					Offset = CFrame.new(side * s, 0.9 * s, -0.3 * s),
					Color = Color3.fromRGB(50, 60, 80),
					Material = Enum.Material.Metal,
				})
			end
		end
	elseif config.HeadType == "Speaker" or config.HeadType == "TitanSpeaker" then
		createWeldPart(folder, head, {
			Name = "SpeakerBox",
			Size = Vector3.new(1.9, 1.8, 1.4) * s,
			Offset = CFrame.new(0, 0.15 * s, 0),
			Color = Color3.fromRGB(35, 35, 40),
			Material = Enum.Material.Metal,
		})
		createWeldPart(folder, head, {
			Name = "SpeakerCone",
			Size = Vector3.new(1.2, 1.2, 0.3) * s,
			Offset = CFrame.new(0, 0.15 * s, -0.7 * s),
			Color = config.AccentColor,
			Material = Enum.Material.Neon,
		})
		if config.HeadType == "TitanSpeaker" and torso then
			createWeldPart(folder, torso, {
				Name = "TitanCore",
				Size = Vector3.new(1.1, 1.1, 0.5) * s,
				Offset = CFrame.new(0, 0.1 * s, -0.65 * s),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				Shape = Enum.PartType.Ball,
				AddLight = true,
			})
			addWings(folder, torso, s, config.AccentColor, 2)
			for _, side in ipairs({ -1.6, 1.6 }) do
				createWeldPart(folder, torso, {
					Name = "ShoulderSpeaker",
					Size = Vector3.new(1.1, 1.2, 1.0) * s,
					Offset = CFrame.new(side * s, 0.8 * s, 0),
					Color = config.AccentColor,
					Material = Enum.Material.Neon,
				})
			end
		end
	elseif config.HeadType == "TV" or config.HeadType == "TitanTV" then
		local tvW = if config.HeadType == "TitanTV" then 2.6 else 2.0
		local tvH = if config.HeadType == "TitanTV" then 2.0 else 1.6
		createWeldPart(folder, head, {
			Name = "TVFrame",
			Size = Vector3.new(tvW, tvH, 1.4) * s,
			Offset = CFrame.new(0, 0.2 * s, 0),
			Color = Color3.fromRGB(25, 25, 30),
			Material = Enum.Material.Metal,
		})
		local screen = createWeldPart(folder, head, {
			Name = "TVScreen",
			Size = Vector3.new(tvW * 0.82, tvH * 0.78, 0.2) * s,
			Offset = CFrame.new(0, 0.2 * s, -0.68 * s),
			Color = config.AccentColor,
			Material = Enum.Material.Neon,
			AddLight = config.HeadType == "TitanTV",
		})
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.Parent = screen
		local faceLbl = Instance.new("TextLabel")
		faceLbl.Size = UDim2.fromScale(1, 1)
		faceLbl.BackgroundTransparency = 1
		faceLbl.Text = if config.HeadType == "TitanTV" then ">:D" else "^_^"
		faceLbl.TextColor3 = Color3.new(1, 1, 1)
		faceLbl.Font = Enum.Font.GothamBlack
		faceLbl.TextScaled = true
		faceLbl.Parent = gui

		if config.HeadType == "TitanTV" and torso then
			createWeldPart(folder, torso, {
				Name = "TitanCore",
				Size = Vector3.new(1.1, 1.1, 0.5) * s,
				Offset = CFrame.new(0, 0.1 * s, -0.65 * s),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				Shape = Enum.PartType.Ball,
				AddLight = true,
			})
			addWings(folder, torso, s, config.AccentColor, 2)
		end
	elseif config.HeadType == "Juggernaut" then
		createWeldPart(folder, head, {
			Name = "Helmet",
			Size = Vector3.new(2.2, 2.0, 2.2) * s,
			Offset = CFrame.new(0, 0.15 * s, 0),
			Color = Color3.fromRGB(50, 25, 25),
			Material = Enum.Material.Metal,
		})
		createWeldPart(folder, head, {
			Name = "Visor",
			Size = Vector3.new(1.7, 0.65, 0.35) * s,
			Offset = CFrame.new(0, 0.2 * s, -1.05 * s),
			Color = config.AccentColor,
			Material = Enum.Material.Neon,
			AddLight = true,
		})
		if torso then
			createWeldPart(folder, torso, {
				Name = "JuggernautCore",
				Size = Vector3.new(1.2, 1.2, 0.5) * s,
				Offset = CFrame.new(0, 0.1 * s, -0.65 * s),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				Shape = Enum.PartType.Ball,
				AddLight = true,
			})
			addWings(folder, torso, s, config.AccentColor, 2)
		end
	elseif config.HeadType == "TitanClock" then
		-- Cabeça de Relógio Dourado!
		createWeldPart(folder, head, {
			Name = "ClockCase",
			Size = Vector3.new(2.1, 2.1, 1.6) * s,
			Offset = CFrame.new(0, 0.2 * s, 0),
			Color = Color3.fromRGB(190, 145, 40),
			Material = Enum.Material.Metal,
		})
		local clockFace = createWeldPart(folder, head, {
			Name = "ClockFace",
			Size = Vector3.new(1.7, 1.7, 0.25) * s,
			Offset = CFrame.new(0, 0.2 * s, -0.8 * s),
			Color = Color3.fromRGB(255, 245, 200),
			Material = Enum.Material.Neon,
		})
		addClockFace(clockFace, "🕒")

		if torso then
			-- Torre de Relógio gigante atrás da cabeça!
			createWeldPart(folder, torso, {
				Name = "ClockTowerBack",
				Size = Vector3.new(2.0, 3.2, 0.7) * s,
				Offset = CFrame.new(0, 2.3 * s, 0.85 * s),
				Color = Color3.fromRGB(165, 120, 30),
				Material = Enum.Material.Metal,
			})
			local topClock = createWeldPart(folder, torso, {
				Name = "ClockTowerFace",
				Size = Vector3.new(1.6, 1.6, 0.2) * s,
				Offset = CFrame.new(0, 2.8 * s, 0.45 * s),
				Color = Color3.fromRGB(255, 240, 180),
				Material = Enum.Material.Neon,
			})
			addClockFace(topClock, "XII")

			-- Núcleo Dourado Brilhante no peito
			createWeldPart(folder, torso, {
				Name = "ClockCore",
				Size = Vector3.new(1.4, 1.4, 0.6) * s,
				Offset = CFrame.new(0, 0.1 * s, -0.65 * s),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				Shape = Enum.PartType.Ball,
				AddLight = true,
			})

			-- 6 Lâminas de Asas Douradas (3 de cada lado!)
			addWings(folder, torso, s, config.AccentColor, 3)

			-- Ombreiras Douradas
			for _, side in ipairs({ -1.5, 1.5 }) do
				createWeldPart(folder, torso, {
					Name = "ShoulderArmor",
					Size = Vector3.new(1.1, 0.9, 1.3) * s,
					Offset = CFrame.new(side * s, 0.65 * s, 0),
					Color = Color3.fromRGB(200, 155, 45),
					Material = Enum.Material.Metal,
				})
			end
		end

		-- Espada Dourada gigante na mão direita!
		if rightArm then
			createWeldPart(folder, rightArm, {
				Name = "GoldenSwordBlade",
				Size = Vector3.new(0.35, 4.5, 0.8) * s,
				Offset = CFrame.new(0, -1.8 * s, -1.6 * s) * CFrame.Angles(math.rad(-75), 0, 0),
				Color = config.AccentColor,
				Material = Enum.Material.Neon,
				AddLight = true,
			})
		end
	elseif config.HeadType == "Skibidi" then
		createWeldPart(folder, root, {
			Name = "ToiletBowl",
			Size = Vector3.new(3.8, 2.4, 3.8) * s,
			Offset = CFrame.new(0, -1.0 * s, 0),
			Color = Color3.fromRGB(245, 245, 245),
		})
		createWeldPart(folder, root, {
			Name = "ToiletTank",
			Size = Vector3.new(3.6, 2.8, 1.3) * s,
			Offset = CFrame.new(0, 0.3 * s, 1.6 * s),
			Color = Color3.fromRGB(230, 230, 235),
		})
	end
end

local function isUnlocked(player: Player, morphId: string): boolean
	local config = Characters.List[morphId]
	if not config then return false end
	if config.CoinPrice == 0 then return true end
	return player:GetAttribute("Unlocked_" .. morphId) == true or player:GetAttribute("IsVIP") == true
end

local function trySelectOrBuyMorph(player: Player, morphId: string)
	local config = Characters.List[morphId]
	if not config then return end

	if not isUnlocked(player, morphId) then
		local stats = player:FindFirstChild("leaderstats")
		local coins = stats and stats:FindFirstChild("Moedas")
		if coins and coins:IsA("IntValue") and coins.Value >= config.CoinPrice then
			coins.Value -= config.CoinPrice
			player:SetAttribute("Unlocked_" .. morphId, true)
			notifyClient:FireClient(player, "🎉 Desbloqueado: " .. config.DisplayName .. "!")
		else
			local currentCoins = if coins and coins:IsA("IntValue") then coins.Value else 0
			notifyClient:FireClient(player, "🪙 Precisa de " .. config.CoinPrice .. " Moedas! (Você tem " .. currentCoins .. ")")
			return
		end
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then return end

	character:ScaleTo(1)
	task.wait()
	character:ScaleTo(config.Scale)

	humanoid.UseJumpPower = true
	humanoid.WalkSpeed = config.WalkSpeed
	humanoid.JumpPower = config.JumpPower

	buildMorphVisuals(character, config)

	player:SetAttribute("CurrentMorph", morphId)
	local stats = player:FindFirstChild("leaderstats")
	local charStat = stats and stats:FindFirstChild("Personagem")
	if charStat and charStat:IsA("StringValue") then
		charStat.Value = config.DisplayName
	end
end

-- Pads no chão
for _, pad in ipairs(padsFolder:GetChildren()) do
	local morphId = pad:GetAttribute("MorphId")
	if typeof(morphId) == "string" and pad:IsA("BasePart") then
		pad.Touched:Connect(function(hit)
			local char = hit.Parent
			local player = if char and char:IsA("Model") then Players:GetPlayerFromCharacter(char) else nil
			if not player then return end
			local now = os.clock()
			if padTouchDebounce[player] and now - padTouchDebounce[player] < 1.2 then return end
			padTouchDebounce[player] = now
			if player:GetAttribute("CurrentMorph") ~= morphId then
				trySelectOrBuyMorph(player, morphId)
			end
		end)
	end
end

requestMorph.OnServerEvent:Connect(function(player: Player, morphId: unknown)
	if typeof(morphId) ~= "string" then return end
	trySelectOrBuyMorph(player, morphId)
end)

-- Botão VIP (Robux)
buyVipPass.OnServerEvent:Connect(function(player: Player)
	if Characters.VipGamePassId <= 0 then
		notifyClient:FireClient(player, "ℹ️ Para ativar Robux: publique o jogo e coloque o ID do Game Pass em Characters.luau!")
		return
	end
	MarketplaceService:PromptGamePassPurchase(player, Characters.VipGamePassId)
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, wasPurchased: boolean)
	if wasPurchased and passId == Characters.VipGamePassId then
		player:SetAttribute("IsVIP", true)
		notifyClient:FireClient(player, "👑 VIP ativado! Todos os Titans foram desbloqueados!")
	end
end)

-- Execução do Poder Especial
usePower.OnServerEvent:Connect(function(player: Player)
	local morphId = player:GetAttribute("CurrentMorph")
	if typeof(morphId) ~= "string" then morphId = "Cameraman" end
	local config = Characters.List[morphId]
	if not config then return end

	local now = os.clock()
	if lastPowerTime[player] and now - lastPowerTime[player] < config.Cooldown then return end
	lastPowerTime[player] = now

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end

	-- Onda de energia visível para todos
	local wave = Instance.new("Part")
	wave.Name = "PowerWave"
	wave.Shape = Enum.PartType.Ball
	wave.Size = Vector3.new(3, 3, 3)
	wave.Position = root.Position
	wave.Color = config.AccentColor
	wave.Material = Enum.Material.Neon
	wave.Transparency = 0.3
	wave.Anchored = true
	wave.CanCollide = false
	wave.Parent = Workspace

	local targetSize = Vector3.new(config.PowerRange * 2, config.PowerRange * 2, config.PowerRange * 2)
	local tween = TweenService:Create(wave, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetSize,
		Transparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function() wave:Destroy() end)

	if morphId == "Skibidi" then
		root.AssemblyLinearVelocity = root.CFrame.LookVector * 100 + Vector3.new(0, 22, 0)
	elseif morphId == "TitanTVMan" or morphId == "TitanClockman" then
		root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + Vector3.new(0, 65, 0)
	end

	-- Acerta alvos Skibidi menores
	local hits = 0
	for _, target in ipairs(targetsFolder:GetChildren()) do
		if target:IsA("Model") then
			local targetRoot = target:FindFirstChild("Root") :: BasePart?
			if targetRoot then
				local offset = targetRoot.Position - root.Position
				if offset.Magnitude <= config.PowerRange then
					local dir = if offset.Magnitude > 0.1 then offset.Unit else root.CFrame.LookVector
					targetRoot.AssemblyLinearVelocity = dir * config.PowerForce + Vector3.new(0, 55, 0)
					hits += 1
				end
			end
		end
	end

	if hits > 0 then
		local stats = player:FindFirstChild("leaderstats")
		local points = stats and stats:FindFirstChild("Pontos")
		local coins = stats and stats:FindFirstChild("Moedas")
		if points and points:IsA("IntValue") then points.Value += hits * 10 end
		if coins and coins:IsA("IntValue") then coins.Value += hits * 10 end
	end

	-- Acerta o Chefe Gigante G-Man!
	local boss = bossFolder:FindFirstChild("MegaChefeGMan")
	if boss and boss:IsA("Model") and boss.PrimaryPart then
		local hp = (boss:GetAttribute("HP") :: number?) or 0
		if hp > 0 and (boss.PrimaryPart.Position - root.Position).Magnitude <= config.PowerRange + 15 then
			local newHp = math.max(0, hp - config.PowerDamage)
			boss:SetAttribute("HP", newHp)
			if newHp <= 0 then
				-- Chefe derrotado! Dá +100 Moedas para o jogador
				local stats = player:FindFirstChild("leaderstats")
				local coins = stats and stats:FindFirstChild("Moedas")
				local points = stats and stats:FindFirstChild("Pontos")
				if coins and coins:IsA("IntValue") then coins.Value += 100 end
				if points and points:IsA("IntValue") then points.Value += 50 end
				notifyClient:FireClient(player, "💥 CHEFE DERROTADO! +100 Moedas!")

				-- Esconde o chefe temporariamente e revive depois de 8s
				for _, part in ipairs(boss:GetDescendants()) do
					if part:IsA("BasePart") then part.Transparency = 1; part.CanCollide = false end
				end
				task.delay(8, function()
					local maxHp = (boss:GetAttribute("MaxHP") :: number?) or 300
					boss:SetAttribute("HP", maxHp)
					for _, part in ipairs(boss:GetDescendants()) do
						if part:IsA("BasePart") then part.Transparency = 0; part.CanCollide = true end
					end
				end)
			end
		end
	end

	powerEffect:FireAllClients(player, morphId, root.Position)
end)

Players.PlayerAdded:Connect(function(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local moedas = Instance.new("IntValue")
	moedas.Name = "Moedas"
	moedas.Value = 30 -- Começa com 30 moedinhas de presente!
	moedas.Parent = leaderstats

	local pontos = Instance.new("IntValue")
	pontos.Name = "Pontos"
	pontos.Value = 0
	pontos.Parent = leaderstats

	local personagem = Instance.new("StringValue")
	personagem.Name = "Personagem"
	personagem.Value = "Cameraman"
	personagem.Parent = leaderstats

	if Characters.VipGamePassId > 0 then
		task.spawn(function()
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Characters.VipGamePassId)
			end)
			if ok and owns then
				player:SetAttribute("IsVIP", true)
			end
		end)
	end

	player.CharacterAdded:Connect(function()
		task.wait(0.4)
		local current = player:GetAttribute("CurrentMorph")
		local morphId = if typeof(current) == "string" then current else "Cameraman"
		trySelectOrBuyMorph(player, morphId)
	end)
end)
]===])

upsert(StarterPlayerScripts, "LocalScript", "PowersClient", [===[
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
]===])

print("ATUALIZADO COM SUCESSO! Agora clique em PLAY (F5)!")
