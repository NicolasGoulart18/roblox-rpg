local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local function animateFire(light)
	if not light:IsA("PointLight") then
		return
	end

	local pulse = TweenInfo.new(0.37, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(light, pulse, { Brightness = 2.6, Range = 13 }):Play()
end

CollectionService:GetInstanceAddedSignal("LumeDaFogueira"):Connect(animateFire)
for _, light in CollectionService:GetTagged("LumeDaFogueira") do
	animateFire(light)
end
