local TARGET_PLACE_ID = 113708293010070

if game.PlaceId ~= TARGET_PLACE_ID then

	warn(string.format("[BallTP] PlaceId is %d (expected %d). Running anyway for testing.", game.PlaceId, TARGET_PLACE_ID))

end



local Players = game:GetService("Players")

local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer



local BALL_BUTTON = Enum.KeyCode.ButtonY

local BALL_KEY_FALLBACK = Enum.KeyCode.K

local CARRIER_BUTTON = Enum.KeyCode.ButtonB



local function getBasePart(obj)

	if not obj then return nil end

	if obj:IsA("BasePart") then

		return obj

	end

	if obj:IsA("Tool") then

		local handle = obj:FindFirstChild("Handle")

		if handle and handle:IsA("BasePart") then

			return handle

		end

	end

	if obj:IsA("Model") then

		if obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then

			return obj.PrimaryPart

		end

		local part = obj:FindFirstChildWhichIsA("BasePart", true)

		if part then

			return part

		end

	end

	return obj:FindFirstChildWhichIsA("BasePart", true)

end



local function getball()

	-- 1. Exact/common names first

	for _, name in ipairs({ "Ball", "SnapBall", "Football" }) do

		local found = workspace:FindFirstChild(name, true)

		local part = getBasePart(found)

		if part then

			return part

		end

	end



	-- 2. Any descendant with "ball" in its name

	for _, desc in ipairs(workspace:GetDescendants()) do

		if desc:IsA("BasePart") and desc.Name:lower():find("ball") then

			return desc

		end

	end



	-- 3. Equipped/carried Football tool on any player

	for _, p in ipairs(Players:GetPlayers()) do

		local char = p.Character

		local tool = char and (char:FindFirstChild("Football") or char:FindFirstChildWhichIsA("Tool"))

		local part = getBasePart(tool)

		if part then

			return part

		end

	end



	return nil

end



local function teleportToBall()

	local character = LocalPlayer.Character

	if not character then

		warn("[BallTP] No LocalPlayer.Character")

		return

	end



	local ballPart = getball()

	if not ballPart then

		warn("[BallTP] Could not find any ball BasePart in workspace or characters")

		return

	end



	local vel = ballPart.AssemblyLinearVelocity

	local targetPos = ballPart.Position + (vel * 0.1) + Vector3.new(0, 2.5, 0)

	print(string.format("[BallTP] Teleporting to %s at (%.1f, %.1f, %.1f)", ballPart:GetFullName(), targetPos.X, targetPos.Y, targetPos.Z))

	character:PivotTo(CFrame.lookAt(targetPos, ballPart.Position))

end



UserInputService.InputBegan:Connect(function(input, gameProcessed)

	if input.KeyCode == BALL_BUTTON or input.KeyCode == BALL_KEY_FALLBACK then

		teleportToBall()

		return

	end



	if gameProcessed then return end



	if input.KeyCode == CARRIER_BUTTON then

		for _, p in ipairs(Players:GetPlayers()) do

			if p ~= LocalPlayer then

				local c = p.Character

				if c and c:FindFirstChildOfClass("Tool") then

					local character = LocalPlayer.Character

					if character then

						character:PivotTo(c:GetPivot() * CFrame.new(0, 0, -3))

					end

					break

				end

			end

		end

	end

end)
