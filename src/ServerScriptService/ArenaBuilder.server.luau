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

-- Parede azul de tijolos perto do spawn
makePart({
	Name = "ParedeAzulDeTijolos",
	Size = Vector3.new(28, 16, 4),
	Position = Vector3.new(-30, 8, 85),
	Color = Color3.fromRGB(35, 115, 235),
	Material = Enum.Material.Brick,
})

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
