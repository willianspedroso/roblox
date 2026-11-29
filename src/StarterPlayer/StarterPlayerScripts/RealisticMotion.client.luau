--!strict
-- Cinemática procedural e movimentos realistas para corpo, cabeça e braços (R15 e R6):
-- 1. Respiração natural quando parado
-- 2. Cabeça e tronco acompanham suavemente a direção da câmera
-- 3. Inclinação do corpo ao correr e fazer curvas
-- 4. Braços se erguem para equilíbrio no ar / pouso suave
-- 5. Gesto realista de braços e tronco ao usar poderes especiais

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local powerEffect = if remotes then remotes:FindFirstChild("PowerEffect") else nil

local currentPowerKick = 0
local lastPowerTick = 0

if powerEffect and powerEffect:IsA("RemoteEvent") then
	powerEffect.OnClientEvent:Connect(function(sourcePlayer: Player)
		if sourcePlayer == player then
			currentPowerKick = 1
			lastPowerTick = os.clock()
		end
	end)
end

local function clamp(value: number, minVal: number, maxVal: number): number
	return math.max(minVal, math.min(maxVal, value))
end

local function damp(current: number, target: number, sharpness: number, dt: number): number
	local alpha = 1 - math.exp(-sharpness * dt)
	return current + (target - current) * alpha
end

local function getMotor(character: Model, parentName: string, motorName: string): Motor6D?
	local parent = character:FindFirstChild(parentName)
	if not parent then
		return nil
	end
	local motor = parent:FindFirstChild(motorName)
	if motor and motor:IsA("Motor6D") then
		return motor
	end
	return nil
end

local function setupCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local rootPart = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not rootPart then
		return
	end

	-- Motores R15
	local neckR15 = getMotor(character, "Head", "Neck")
	local waistR15 = getMotor(character, "UpperTorso", "Waist")
	local rightShoulderR15 = getMotor(character, "RightUpperArm", "RightShoulder")
	local leftShoulderR15 = getMotor(character, "LeftUpperArm", "LeftShoulder")
	local rightElbowR15 = getMotor(character, "RightLowerArm", "RightElbow")
	local leftElbowR15 = getMotor(character, "LeftLowerArm", "LeftElbow")

	-- Motores R6 (fallback caso o avatar seja R6)
	local neckR6 = getMotor(character, "Torso", "Neck")
	local rootJointR6 = getMotor(character, "HumanoidRootPart", "RootJoint")
	local rightShoulderR6 = getMotor(character, "Torso", "Right Shoulder")
	local leftShoulderR6 = getMotor(character, "Torso", "Left Shoulder")

	local isR15 = waistR15 ~= nil or rightShoulderR15 ~= nil

	-- Estado suavizado
	local smoothYaw = 0
	local smoothPitch = 0
	local smoothForwardLean = 0
	local smoothSideLean = 0
	local smoothAirLift = 0
	local smoothLandDip = 0
	local prevVerticalVel = 0
	local prevLookYaw = 0
	local breathPhase = 0

	local stateConn = humanoid.StateChanged:Connect(function(_oldState, newState)
		if newState == Enum.HumanoidStateType.Landed then
			local impact = clamp(math.abs(prevVerticalVel) / 70, 0.2, 1.0)
			smoothLandDip = impact
		end
	end)

	local stepConn: RBXScriptConnection
	stepConn = RunService.Stepped:Connect(function(_time: number, dt: number)
		if not character.Parent or humanoid.Health <= 0 then
			stepConn:Disconnect()
			stateConn:Disconnect()
			return
		end

		local safeDt = math.min(dt, 0.05)
		breathPhase += safeDt * 2.4

		local velocity = rootPart.AssemblyLinearVelocity
		local horizSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		local vertVel = velocity.Y
		prevVerticalVel = vertVel

		-- Direção da câmera em relação ao personagem
		local camera = Workspace.CurrentCamera
		local targetYaw = 0
		local targetPitch = 0
		if camera then
			local camLook = camera.CFrame.LookVector
			local localLook = rootPart.CFrame:VectorToObjectSpace(camLook)
			targetYaw = clamp(math.atan2(-localLook.X, -localLook.Z), -0.65, 0.65)
			targetPitch = clamp(math.asin(clamp(localLook.Y, -0.85, 0.85)), -0.45, 0.5)
		end

		-- Inclinação ao correr e fazer curvas + cadência natural da caminhada
		local localVel = rootPart.CFrame:VectorToObjectSpace(velocity)
		local speedRatio = clamp(horizSpeed / math.max(humanoid.WalkSpeed, 16), 0, 1.3)
		local targetForwardLean = clamp(-localVel.Z / 35, -0.25, 0.25) * 0.85

		local rootLook = rootPart.CFrame.LookVector
		local currentLookYaw = math.atan2(rootLook.X, rootLook.Z)
		local yawDelta = math.atan2(math.sin(currentLookYaw - prevLookYaw), math.cos(currentLookYaw - prevLookYaw))
		prevLookYaw = currentLookYaw
		local turnRate = clamp(yawDelta / math.max(safeDt, 0.016), -6, 6)
		local targetSideLean = clamp(-turnRate * 0.04 * speedRatio, -0.22, 0.22)

		-- Equilíbrio no ar
		local state = humanoid:GetState()
		local isAirborne = state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping
		local targetAirLift = if isAirborne then clamp(vertVel / 45, -0.5, 0.8) else 0

		-- Decaimento do impacto de pouso e do gesto de poder
		smoothLandDip = damp(smoothLandDip, 0, 10, safeDt)
		if os.clock() - lastPowerTick > 0.45 then
			currentPowerKick = damp(currentPowerKick, 0, 8, safeDt)
		end

		smoothYaw = damp(smoothYaw, targetYaw, 10, safeDt)
		smoothPitch = damp(smoothPitch, targetPitch, 10, safeDt)
		smoothForwardLean = damp(smoothForwardLean, targetForwardLean, 8, safeDt)
		smoothSideLean = damp(smoothSideLean, targetSideLean, 9, safeDt)
		smoothAirLift = damp(smoothAirLift, targetAirLift, 8, safeDt)

		-- Respiração sutil (quando parado) e balanço natural de caminhada humana
		local walkWeight = if isAirborne then 0 else clamp(speedRatio, 0, 1)
		local idleWeight = 1 - walkWeight
		local breath = math.sin(breathPhase) * 0.025 * idleWeight
		local walkCycle = _time * (7.5 + speedRatio * 3.0)
		local walkSway = math.sin(walkCycle) * 0.06 * walkWeight
		local walkArmSwing = math.sin(walkCycle) * 0.18 * walkWeight

		if isR15 then
			if waistR15 then
				local waistPitch = -smoothForwardLean * 0.55 - smoothLandDip * 0.22 + breath * 0.8 + currentPowerKick * 0.18
				local waistYaw = smoothYaw * 0.35 + walkSway
				local waistRoll = smoothSideLean + math.cos(walkCycle) * 0.03 * walkWeight
				waistR15.Transform = waistR15.Transform * CFrame.Angles(waistPitch, waistYaw, waistRoll)
			end

			if neckR15 then
				neckR15.Transform = neckR15.Transform * CFrame.Angles(smoothPitch * 0.75 - breath * 0.4, smoothYaw * 0.65 - walkSway * 0.5, -smoothSideLean * 0.3)
			end

			if rightShoulderR15 then
				local armRaise = (smoothAirLift * 0.45) + (currentPowerKick * 1.15) + (breath * 1.4) + walkArmSwing
				local armOut = -0.06 - (math.abs(smoothAirLift) * 0.2) - (currentPowerKick * 0.15)
				rightShoulderR15.Transform = rightShoulderR15.Transform * CFrame.Angles(armRaise, 0, armOut)
			end

			if leftShoulderR15 then
				local armRaise = (smoothAirLift * 0.45) + (currentPowerKick * 0.65) + (breath * 1.4) - walkArmSwing
				local armOut = 0.06 + (math.abs(smoothAirLift) * 0.2) + (currentPowerKick * 0.15)
				leftShoulderR15.Transform = leftShoulderR15.Transform * CFrame.Angles(armRaise, 0, armOut)
			end

			if rightElbowR15 then
				local elbowBend = 0.14 + (walkWeight * 0.28) + (currentPowerKick * 0.35)
				rightElbowR15.Transform = rightElbowR15.Transform * CFrame.Angles(elbowBend, 0, 0)
			end

			if leftElbowR15 then
				local elbowBend = 0.14 + (walkWeight * 0.28) + (currentPowerKick * 0.25)
				leftElbowR15.Transform = leftElbowR15.Transform * CFrame.Angles(elbowBend, 0, 0)
			end
		else
			if rootJointR6 then
				local leanPitch = -smoothForwardLean * 0.45 - smoothLandDip * 0.18
				rootJointR6.Transform = rootJointR6.Transform * CFrame.Angles(leanPitch, smoothSideLean, smoothYaw * 0.25 + walkSway)
			end

			if neckR6 then
				neckR6.Transform = neckR6.Transform * CFrame.Angles(smoothPitch * 0.75, 0, -smoothYaw * 0.65)
			end

			if rightShoulderR6 then
				local raise = (smoothAirLift * 0.45) + (currentPowerKick * 1.05) + (breath * 1.2) + walkArmSwing
				rightShoulderR6.Transform = rightShoulderR6.Transform * CFrame.Angles(0, 0, raise)
			end

			if leftShoulderR6 then
				local raise = (smoothAirLift * 0.45) + (currentPowerKick * 0.6) + (breath * 1.2) - walkArmSwing
				leftShoulderR6.Transform = leftShoulderR6.Transform * CFrame.Angles(0, 0, -raise)
			end
		end
	end)
end

if player.Character then
	task.spawn(setupCharacter, player.Character)
end
player.CharacterAdded:Connect(setupCharacter)
