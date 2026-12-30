--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local cameraBinding = "EnquadrarNascimentoDaVigilia"
local island = workspace:WaitForChild("Ponta da Vigília", 10)
local trail = island and island:WaitForChild("Trilha do Farol", 5)
local spawn = trail and trail:WaitForChild("Nascimento da Vigília", 5)
if not spawn or not spawn:IsA("SpawnLocation") then
	return
end

local function frameSpawn(character: Model)
	local deadline = os.clock() + 5
	local cameraFrames = 0

	RunService:BindToRenderStep(cameraBinding, Enum.RenderPriority.Camera.Value + 1, function()
		if player.Character ~= character or os.clock() >= deadline then
			RunService:UnbindFromRenderStep(cameraBinding)
			return
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local camera = workspace.CurrentCamera
		if not root or not root:IsA("BasePart") or not humanoid or not camera or camera.CameraSubject ~= humanoid then
			return
		end

		cameraFrames += 1
		if cameraFrames < 5 then
			return
		end

		RunService:UnbindFromRenderStep(cameraBinding)
		local distance = (camera.CFrame.Position - camera.Focus.Position).Magnitude
		if (root.Position - spawn.Position).Magnitude > 10 or camera.CameraType ~= Enum.CameraType.Custom
			or player.CameraMode == Enum.CameraMode.LockFirstPerson or distance < 1 then
			return
		end

		local focus = root.Position + Vector3.new(0, 1.5, 0)
		local eye = focus - spawn.CFrame.LookVector * math.clamp(distance, 8, 15) + Vector3.new(0, 2, 0)
		camera.CFrame = CFrame.lookAt(eye, focus)
		camera.Focus = CFrame.new(focus)
	end)
end

player.CharacterAdded:Connect(frameSpawn)
if player.Character then
	frameSpawn(player.Character)
end
