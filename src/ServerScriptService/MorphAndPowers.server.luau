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

local function addSuitTie(folder: Folder, torso: BasePart, s: number, tieColor: Color3)
	-- Colarinho branco da camisa
	createWeldPart(folder, torso, {
		Name = "SuitCollar",
		Size = Vector3.new(0.85, 0.22, 0.55) * s,
		Offset = CFrame.new(0, 0.72 * s, -0.32 * s),
		Color = Color3.fromRGB(240, 242, 248),
		Material = Enum.Material.Fabric,
	})
	-- Nó da gravata
	createWeldPart(folder, torso, {
		Name = "TieKnot",
		Size = Vector3.new(0.24, 0.22, 0.18) * s,
		Offset = CFrame.new(0, 0.58 * s, -0.56 * s),
		Color = tieColor,
		Material = Enum.Material.Fabric,
	})
	-- Corpo da gravata
	createWeldPart(folder, torso, {
		Name = "TieBlade",
		Size = Vector3.new(0.26, 0.95, 0.12) * s,
		Offset = CFrame.new(0, 0.05 * s, -0.56 * s) * CFrame.Angles(math.rad(-2), 0, 0),
		Color = tieColor,
		Material = Enum.Material.Fabric,
	})
	-- Ponta da gravata
	createWeldPart(folder, torso, {
		Name = "TieTip",
		Size = Vector3.new(0.18, 0.18, 0.12) * s,
		Offset = CFrame.new(0, -0.45 * s, -0.55 * s) * CFrame.Angles(0, 0, math.rad(45)),
		Color = tieColor,
		Material = Enum.Material.Fabric,
	})
end

local function addArticulatedHand(folder: Folder, handPart: BasePart, s: number, side: number, suitColor: Color3, accentColor: Color3, isR15: boolean)
	if isR15 then
		handPart.Transparency = 1
	end

	local handOffsetY = if isR15 then 0 else -0.85 * s
	local gloveColor = Color3.new(
		math.clamp(suitColor.R * 0.75 + 0.08, 0, 1),
		math.clamp(suitColor.G * 0.75 + 0.08, 0, 1),
		math.clamp(suitColor.B * 0.75 + 0.1, 0, 1)
	)

	-- Punho / bracelete com detalhe brilhante
	createWeldPart(folder, handPart, {
		Name = "WristCuff",
		Size = Vector3.new(0.56, 0.18, 0.56) * s,
		Offset = CFrame.new(0, handOffsetY + 0.22 * s, 0),
		Color = accentColor,
		Material = Enum.Material.Metal,
	})

	-- Palma da mão esculpida
	createWeldPart(folder, handPart, {
		Name = "HandPalm",
		Size = Vector3.new(0.46, 0.48, 0.58) * s,
		Offset = CFrame.new(0, handOffsetY - 0.05 * s, 0),
		Color = gloveColor,
		Material = Enum.Material.SmoothPlastic,
	})

	-- 4 dedos articulados (indicador, médio, anelar, mínimo)
	local fingerConfigs = {
		{ z = -0.21, len = 0.34, curl = -12 },
		{ z = -0.07, len = 0.38, curl = -15 },
		{ z = 0.07, len = 0.35, curl = -18 },
		{ z = 0.21, len = 0.28, curl = -22 },
	}
	for i, f in ipairs(fingerConfigs) do
		local baseOffset = CFrame.new(-side * 0.02 * s, handOffsetY - 0.36 * s, f.z * s)
			* CFrame.Angles(0, 0, math.rad(side * f.curl))
		createWeldPart(folder, handPart, {
			Name = "FingerBase_" .. i,
			Size = Vector3.new(0.11, f.len * 0.6, 0.11) * s,
			Offset = baseOffset,
			Color = gloveColor,
			Material = Enum.Material.SmoothPlastic,
		})
		createWeldPart(folder, handPart, {
			Name = "FingerTip_" .. i,
			Size = Vector3.new(0.095, f.len * 0.52, 0.095) * s,
			Offset = baseOffset * CFrame.new(0, -f.len * 0.45 * s, 0) * CFrame.Angles(0, 0, math.rad(side * (f.curl * 1.1))),
			Color = gloveColor,
			Material = Enum.Material.SmoothPlastic,
		})
	end

	-- Polegar articulado na lateral interna
	local thumbBase = CFrame.new(-side * 0.18 * s, handOffsetY - 0.12 * s, -0.30 * s)
		* CFrame.Angles(math.rad(-25), 0, math.rad(-side * 35))
	createWeldPart(folder, handPart, {
		Name = "ThumbBase",
		Size = Vector3.new(0.12, 0.24, 0.12) * s,
		Offset = thumbBase,
		Color = gloveColor,
		Material = Enum.Material.SmoothPlastic,
	})
	createWeldPart(folder, handPart, {
		Name = "ThumbTip",
		Size = Vector3.new(0.10, 0.18, 0.10) * s,
		Offset = thumbBase * CFrame.new(0, -0.17 * s, 0) * CFrame.Angles(0, 0, math.rad(side * 20)),
		Color = gloveColor,
		Material = Enum.Material.SmoothPlastic,
	})
end

local function buildMorphVisuals(character: Model, config: Characters.CharacterConfig)
	local oldFolder = character:FindFirstChild("MorphParts")
	if oldFolder then
		oldFolder:Destroy()
	end

	local head = character:FindFirstChild("Head") :: BasePart?
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	local rightHandR15 = character:FindFirstChild("RightHand") :: BasePart?
	local leftHandR15 = character:FindFirstChild("LeftHand") :: BasePart?
	local rightArm = (rightHandR15 or character:FindFirstChild("Right Arm")) :: BasePart?
	local leftArm = (leftHandR15 or character:FindFirstChild("Left Arm")) :: BasePart?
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
			item.Transparency = 0
			item.Color = config.SuitColor
		end
	end

	local folder = Instance.new("Folder")
	folder.Name = "MorphParts"
	folder.Parent = character

	local s = config.Scale

	if config.HeadType ~= "Skibidi" then
		if torso then
			addSuitTie(folder, torso, s, config.AccentColor)
		end
		if rightArm then
			addArticulatedHand(folder, rightArm, s, 1, config.SuitColor, config.AccentColor, rightHandR15 ~= nil)
		end
		if leftArm then
			addArticulatedHand(folder, leftArm, s, -1, config.SuitColor, config.AccentColor, leftHandR15 ~= nil)
		end
	end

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
