--!strict
-- O grau que todos veem no personagem: ombreiras, capa e brilho na cor da classe.
local Insignias = {}
local GRUPO = "Insígnias do grau"
local v, rgb = Vector3.new, Color3.fromRGB
type Metal = { placa: Color3, friso: Color3, couro: boolean? }
local METAIS: { [number]: Metal } = {
	[2] = { placa = rgb(92, 58, 36), friso = rgb(156, 104, 58), couro = true },
	[3] = { placa = rgb(104, 114, 126), friso = rgb(176, 186, 196) },
	[4] = { placa = rgb(58, 62, 72), friso = rgb(150, 158, 170) },
	[5] = { placa = rgb(190, 128, 40), friso = rgb(250, 208, 112) },
}
local CORES: { [string]: Color3 } = { guerreiro = rgb(255, 120, 60), arqueiro = rgb(112, 226, 110), mago = rgb(110, 160, 255) }
-- Pano da capa dos dois últimos graus, escuro e na cor da classe.
local PANOS: { [string]: Color3 } = { guerreiro = rgb(112, 26, 24), arqueiro = rgb(28, 62, 36), mago = rgb(38, 36, 96) }

local FAIXAS = { 2.7, 3.05, 2.85, 3.15, 2.75 }
local PELES = { rgb(86, 76, 68), rgb(112, 100, 88), rgb(66, 58, 52) }

-- A peça comum é arredondada. Pano e selo são retos.
local function reta(p: Part)
	local malha = p:FindFirstChildOfClass("SpecialMesh")
	if malha then malha:Destroy() end
end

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

-- A ombreira nova cobre a do traje. Trajes chama de novo quando troca a roupa.
function Insignias.ajustarTraje(personagem: Model)
	local traje = personagem:FindFirstChild("Traje da costa")
	if not traje then return end
	local coberta = personagem:FindFirstChild(GRUPO) ~= nil
	for _, p in traje:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Espaldeira" or p.Name == "Debrum") then p.Transparency = if coberta then 1 else 0 end
	end
end

-- Pode ser chamada de novo a qualquer momento: tira a anterior antes de vestir a nova.
function Insignias.vestir(personagem: Model, classe: string?, grau: number)
	local anterior = personagem:FindFirstChild(GRUPO)
	if anterior then anterior:Destroy() end
	personagem:SetAttribute("Grau", grau)
	local metal, cor = METAIS[grau], CORES[classe or ""]
	local tronco = personagem:FindFirstChild("UpperTorso") or personagem:FindFirstChild("Torso")
	if not metal or not cor or not tronco or not tronco:IsA("BasePart") then Insignias.ajustarTraje(personagem) return end
	local mestre = grau >= 5
	local material = if metal.couro then Enum.Material.Leather else Enum.Material.Metal
	local grupo = Instance.new("Model")
	grupo.Name = GRUPO
	for lado, nome in { [-1] = "Left", [1] = "Right" } :: { [number]: string } do
		local braco = personagem:FindFirstChild(nome .. "UpperArm") or personagem:FindFirstChild(nome .. " Arm")
		if not braco or not braco:IsA("BasePart") then continue end
		local a = braco.Size
		local topo = a.Y / 2
		-- Duas placas que descem pelo braço, cada uma com a borda clara por baixo.
		for n = 0, if metal.couro then 0 else 1 do
			local larga, alta = 1 - n * 0.09, 0.92 - n * 0.16
			local pose = CFrame.new(lado * (0.06 + n * 0.05), topo - 0.06 - n * 0.3, 0) * CFrame.Angles(0, 0, math.rad(lado * -(10 + n * 5)))
			peca(grupo, braco, "Friso", v((a.X + 0.44) * larga, alta * 0.8, (a.Z + 0.48) * larga), pose * CFrame.new(0, -0.14, 0), metal.friso, material)
			peca(grupo, braco, "Placa", v((a.X + 0.46) * larga, alta, (a.Z + 0.5) * larga), pose, metal.placa, material)
		end
		if mestre then
			-- Aba erguida ao lado do pescoço e uma pedra acesa em cada ombro.
			peca(grupo, braco, "Aba", v(0.16, 0.8, a.Z + 0.2), CFrame.new(-lado * a.X * 0.42, topo + 0.3, 0) * CFrame.Angles(0, 0, math.rad(lado * 16)), metal.placa, Enum.Material.Metal)
			peca(grupo, braco, "Pedra", v(0.26, 0.3, 0.26), CFrame.new(lado * (a.X / 2 + 0.2), topo - 0.02, 0), cor, Enum.Material.Neon)
		end
	end
	local pano = PANOS[classe or ""]
	if grau >= 4 and pano then
		-- Capa por cima da do traje, que guarda a cor escolhida pelo jogador. Faixas de alturas diferentes dão as dobras.
		local t = tronco.Size
		local costas = CFrame.new(0, t.Y / 2, t.Z / 2 + 0.38) * CFrame.Angles(math.rad(-11), 0, 0)
		local largura = t.X * 1.16 / #FAIXAS
		for n, altura in FAIXAS do
			local lado = n - (#FAIXAS + 1) / 2
			local pose = costas * CFrame.new(lado * largura, 0, 0) * CFrame.Angles(0, math.rad(-lado * 5), math.rad(lado * 1.6))
			local cor = if n % 2 == 0 then pano:Lerp(Color3.new(), 0.28) else pano
			reta(peca(grupo, tronco, "Capa", v(largura + 0.05, altura, 0.1), pose * CFrame.new(0, -altura / 2, n % 2 * 0.05), cor, Enum.Material.Fabric))
			reta(peca(grupo, tronco, "Barra", v(largura + 0.07, 0.12, 0.13), pose * CFrame.new(0, -altura + 0.12, n % 2 * 0.05), metal.friso, Enum.Material.Metal))
		end
		local selo = costas * CFrame.new(0, -1.15, 0.13) * CFrame.Angles(0, 0, math.rad(45))
		reta(peca(grupo, tronco, "Selo", v(0.66, 0.66, 0.06), selo, metal.friso, Enum.Material.Metal))
		reta(peca(grupo, tronco, "Luz do selo", v(0.4, 0.4, 0.1), selo, cor, Enum.Material.Neon))
		if not mestre then
			-- Gola de pele: tufos compridos, um por cima do outro, dos ombros às costas.
			for fileira = 0, 1 do
				for n = -6, 6 do
					local volta = math.rad(n * 19 + fileira * 9)
					local alto = 0.8 + (n * n % 3) * 0.09 - fileira * 0.1
					local tom = PELES[(n + fileira + 12) % #PELES + 1]
					peca(grupo, tronco, "Pele", v(0.42, alto, 0.34),
						CFrame.new(math.sin(volta) * t.X * 0.56, t.Y / 2 + 0.12 - fileira * 0.2, math.cos(volta) * (t.Z / 2 + 0.3) - 0.05)
						* CFrame.Angles(0, volta, 0) * CFrame.Angles(math.rad(-38 + fileira * 12), 0, math.rad(n % 3 * 7 - 7)), tom, Enum.Material.Fabric)
				end
			end
		end
	end
	grupo.Parent = personagem
	Insignias.ajustarTraje(personagem)
	if metal.couro then return end
	local faiscas = Instance.new("ParticleEmitter")
	faiscas.Texture, faiscas.Color = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(metal.friso, cor)
	faiscas.LightEmission, faiscas.LightInfluence, faiscas.Rate = 1, 0, if mestre then 12 elseif grau == 4 then 8 else 5
	faiscas.Lifetime, faiscas.Speed, faiscas.SpreadAngle = NumberRange.new(0.9, 1.6), NumberRange.new(0.8, 1.8), Vector2.new(40, 40)
	faiscas.Acceleration, faiscas.Size = v(0, 1.4, 0), NumberSequence.new(if mestre then 0.26 else 0.18, 0)
	faiscas.Transparency = NumberSequence.new(0.25, 1)
	local base = peca(grupo, tronco, "Centro", v(1.6, 1.8, 1.4), CFrame.new(0, -0.6, 0), cor, Enum.Material.SmoothPlastic)
	base.Transparency = 1
	faiscas.Parent = base
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = cor, if mestre then 10 else 7, if mestre then 0.9 else 0.5, base
end

return Insignias
