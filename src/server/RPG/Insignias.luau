--!strict
-- O grau que todos veem no personagem: ombreiras em placas e brilho na cor da classe.
local Insignias = {}
local GRUPO = "Insígnias do grau"
local v, rgb = Vector3.new, Color3.fromRGB
type Metal = { placa: Color3, friso: Color3 }
local METAIS: { [number]: Metal } = {
	[2] = { placa = rgb(104, 114, 126), friso = rgb(176, 186, 196) },
	[3] = { placa = rgb(190, 128, 40), friso = rgb(250, 208, 112) },
}
local CORES: { [string]: Color3 } = { guerreiro = rgb(255, 120, 60), arqueiro = rgb(112, 226, 110), mago = rgb(110, 160, 255) }

local function peca(grupo: Model, base: BasePart, nome: string, tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tamanho, cor, material
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
	local malha = Instance.new("SpecialMesh")
	malha.MeshType, malha.Parent = Enum.MeshType.Sphere, p
	p.CFrame = base.CFrame * pose
	local junta = Instance.new("WeldConstraint")
	junta.Part0, junta.Part1, junta.Parent = base, p, p
	p.Parent = grupo
	return p
end

-- Pode ser chamada de novo a qualquer momento: tira a anterior antes de vestir a nova.
function Insignias.vestir(personagem: Model, classe: string?, grau: number)
	local anterior = personagem:FindFirstChild(GRUPO)
	if anterior then anterior:Destroy() end
	personagem:SetAttribute("Grau", grau)
	local metal, cor = METAIS[grau], CORES[classe or ""]
	local tronco = personagem:FindFirstChild("UpperTorso") or personagem:FindFirstChild("Torso")
	-- A ombreira simples do traje sai de baixo da nova e volta sem ela.
	local traje = personagem:FindFirstChild("Traje da costa")
	if traje then
		for _, p in traje:GetChildren() do
			if p:IsA("BasePart") and (p.Name == "Espaldeira" or p.Name == "Debrum") then p.Transparency = if metal and cor then 1 else 0 end
		end
	end
	if not metal or not cor or not tronco or not tronco:IsA("BasePart") then return end
	local mestre = grau >= 3
	local grupo = Instance.new("Model")
	grupo.Name = GRUPO
	for lado, nome in { [-1] = "Left", [1] = "Right" } :: { [number]: string } do
		local braco = personagem:FindFirstChild(nome .. "UpperArm") or personagem:FindFirstChild(nome .. " Arm")
		if not braco or not braco:IsA("BasePart") then continue end
		local a = braco.Size
		local topo = a.Y / 2
		-- Duas placas que descem pelo braço, cada uma com a borda clara por baixo.
		for n = 0, 1 do
			local larga, alta = 1 - n * 0.09, 0.92 - n * 0.16
			local pose = CFrame.new(lado * (0.06 + n * 0.05), topo - 0.06 - n * 0.3, 0) * CFrame.Angles(0, 0, math.rad(lado * -(10 + n * 5)))
			peca(grupo, braco, "Friso", v((a.X + 0.44) * larga, alta * 0.8, (a.Z + 0.48) * larga), pose * CFrame.new(0, -0.14, 0), metal.friso, Enum.Material.Metal)
			peca(grupo, braco, "Placa", v((a.X + 0.46) * larga, alta, (a.Z + 0.5) * larga), pose, metal.placa, Enum.Material.Metal)
		end
		if mestre then
			-- Aba erguida ao lado do pescoço e uma pedra acesa em cada ombro.
			peca(grupo, braco, "Aba", v(0.16, 0.8, a.Z + 0.2), CFrame.new(-lado * a.X * 0.42, topo + 0.3, 0) * CFrame.Angles(0, 0, math.rad(lado * 16)), metal.placa, Enum.Material.Metal)
			peca(grupo, braco, "Pedra", v(0.26, 0.3, 0.26), CFrame.new(lado * (a.X / 2 + 0.2), topo - 0.02, 0), cor, Enum.Material.Neon)
		end
	end
	local faiscas = Instance.new("ParticleEmitter")
	faiscas.Texture, faiscas.Color = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(metal.friso, cor)
	faiscas.LightEmission, faiscas.LightInfluence, faiscas.Rate = 1, 0, if mestre then 12 else 5
	faiscas.Lifetime, faiscas.Speed, faiscas.SpreadAngle = NumberRange.new(0.9, 1.6), NumberRange.new(0.8, 1.8), Vector2.new(40, 40)
	faiscas.Acceleration, faiscas.Size = v(0, 1.4, 0), NumberSequence.new(if mestre then 0.26 else 0.18, 0)
	faiscas.Transparency = NumberSequence.new(0.25, 1)
	local base = peca(grupo, tronco, "Centro", v(1.6, 1.8, 1.4), CFrame.new(0, -0.6, 0), cor, Enum.Material.SmoothPlastic)
	base.Transparency = 1
	faiscas.Parent = base
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = cor, if mestre then 10 else 7, if mestre then 0.9 else 0.5, base
	grupo.Parent = personagem
end

return Insignias
