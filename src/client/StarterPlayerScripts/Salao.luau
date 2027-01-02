--!strict
-- Salão de pedra com pedestal, acima do mapa. Serve à raça, à festa da classe e à loja.
-- Só apresentação, neste cliente. Um uso por vez.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Boneco = require(script.Parent:WaitForChild("Boneco")) :: any

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local Salao = {}
-- Alto o bastante para não tocar no mapa e perto o bastante para as luzes acenderem na hora.
local CENTRO = cf(0, 260, 480)
local TOPO = 1.5 -- altura do pedestal
local CORPO = 6.3 -- altura de um personagem com orelhas ou chifres
local FACHO = "rbxassetid://116808618333383"
Salao.PES = (CENTRO * cf(0, TOPO, 0)).Position

export type Pose = { [string]: Vector3 }
-- Giro de cada junta, em graus, a partir do corpo parado.
Salao.poses = {
	repouso = {
		RightShoulder = v(4, 0, 7), LeftShoulder = v(-3, 0, -7), RightElbow = v(14, 0, 0), LeftElbow = v(12, 0, 0),
		RightHip = v(3, 0, 5), LeftHip = v(-3, 0, -5), Neck = v(2, 8, 0), Waist = v(0, -5, 0),
	},
	orgulho = {
		RightShoulder = v(-14, 0, 24), LeftShoulder = v(-14, 0, -24), RightElbow = v(34, 0, 0), LeftElbow = v(34, 0, 0),
		RightHip = v(3, 0, 9), LeftHip = v(-3, 0, -9), Neck = v(11, 0, 0), Waist = v(7, 0, 0),
	},
	armado = {
		RightShoulder = v(22, 0, 14), LeftShoulder = v(10, 0, -16), RightElbow = v(34, 0, 0), LeftElbow = v(40, 0, 0),
		RightHip = v(8, 0, 9), LeftHip = v(-9, 0, -9), RightKnee = v(-6, 0, 0), Neck = v(3, 14, 0), Waist = v(0, -12, 0),
	},
	vitoria = {
		RightShoulder = v(162, 0, 14), LeftShoulder = v(-10, 0, -26), RightElbow = v(10, 0, 0), LeftElbow = v(46, 0, 0), RightWrist = v(-72, 0, 0),
		RightHip = v(8, 0, 11), LeftHip = v(-9, 0, -11), RightKnee = v(-6, 0, 0), Neck = v(17, 0, 0), Waist = v(6, 0, 0),
	},
} :: { [string]: Pose }

local pedra, escura, bronze, ouro = rgb(74, 69, 66), rgb(44, 41, 41), rgb(112, 84, 52), rgb(214, 168, 88)
local madeira, vinho = rgb(58, 37, 25), rgb(112, 22, 24)
local metal, lousa = Enum.Material.Metal, Enum.Material.Slate

local function erguer(pasta: Instance): (Part, { Instance }, SpotLight)
	local function peca(nome: string, tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, tamanho, CENTRO * pose, cor, material
		if forma then p.Shape = forma end
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Parent = pasta
		return p
	end
	local sorte = Random.new(5)
	local deitado = giro(0, 0, 90)
	-- Chão de lajes e tapete
	peca("Chão", v(110, 1, 100), cf(0, -0.56, 24), escura, lousa)
	for x = -7, 7 do
		for z = -3, 4 do
			peca("Laje", v(5.9, 0.3, 4.9), cf(x * 6 + (z % 2) * 3, -0.16 + sorte:NextNumber(-0.03, 0.03), z * 5),
				escura:Lerp(pedra, sorte:NextNumber(0.1, 0.7)), lousa)
		end
	end
	peca("Tapete", v(7, 0.1, 34), cf(0, 0.05, 15), vinho, Enum.Material.Fabric)
	for _, lado in { -1, 1 } do peca("Barra do tapete", v(0.4, 0.12, 34), cf(lado * 3.1, 0.06, 15), ouro, Enum.Material.Fabric) end
	-- Parede de blocos, colunas e vigas
	peca("Parede", v(120, 50, 1), cf(0, 20, -16.75), rgb(56, 51, 49), lousa)
	for linha = 0, 11 do
		for coluna = -9, 9 do
			local x, y = coluna * 4.1 + (linha % 2) * 2.05, 1.1 + linha * 2.05
			if (v(x, y, 0) - v(0, 12.5, 0)).Magnitude > 7.3 then
				peca("Bloco", v(4 + sorte:NextNumber(-0.25, 0.05), 1.96, 1 + sorte:NextNumber(0, 0.55)), cf(x, y, -16.3) * giro(0, 0, sorte:NextNumber(-0.5, 0.5)),
					pedra:Lerp(rgb(96, 84, 72), sorte:NextNumber(0, 0.5)):Lerp(escura, sorte:NextNumber(0, 0.55)), lousa)
			end
		end
	end
	for _, x in { -29, -18, -8.6, 8.6, 18, 29 } do
		peca("Coluna", v(1.7, 30, 1.7), cf(x, 15, -14.6), madeira, Enum.Material.Wood)
		peca("Pé da coluna", v(2.4, 1.6, 2.4), cf(x, 0.8, -14.6), escura, lousa)
		for _, y in { 3.4, 21 } do peca("Cinta", v(1.9, 0.5, 1.9), cf(x, y, -14.6), bronze, metal) end
	end
	peca("Viga", v(70, 2, 2), cf(0, 23.5, -14.6), madeira, Enum.Material.Wood)
	peca("Teto", v(110, 1, 100), cf(0, 34, 24), rgb(20, 16, 15), Enum.Material.Wood)
	-- Janela redonda com a noite atrás: uma rosa dos ventos de ferro
	local meio = cf(0, 12.5, -15.9)
	local vidro = peca("Vidro", v(0.3, 11.4, 11.4), meio * giro(0, 90, 0), rgb(54, 76, 114), Enum.Material.Neon, Enum.PartType.Cylinder)
	vidro.CastShadow = false
	for n = 0, 35 do
		local a = math.rad(n * 10)
		peca("Aro", v(1.2, 1.05, 1.3), meio * cf(math.cos(a) * 6.1, math.sin(a) * 6.1, 0.35) * giro(0, 0, n * 10 + 90), escura:Lerp(pedra, 0.7 + n % 2 * 0.3), lousa)
		peca("Filete", v(0.72, 0.16, 0.2), meio * cf(math.cos(a) * 3.1, math.sin(a) * 3.1, 0.3) * giro(0, 0, n * 10 + 90), ouro, metal)
	end
	for n = 0, 7 do
		local volta = meio * giro(0, 0, n * 45)
		peca("Grade", v(if n % 2 == 0 then 0.3 else 0.18, 5.7, 0.25), volta * cf(0, 2.85, 0.3), rgb(34, 30, 30), metal)
		if n % 2 == 0 then peca("Ponta", v(0.72, 0.72, 0.28), volta * cf(0, 3.1, 0.38) * giro(0, 0, 45), ouro, metal) end
	end
	peca("Miolo", v(1.3, 1.3, 0.3), meio * cf(0, 0, 0.42) * giro(0, 0, 45), ouro, metal)
	-- Estandartes
	for _, x in { -13.3, 13.3 } do
		peca("Haste", v(6.2, 0.34, 0.34), cf(x, 19.2, -14.3), bronze, metal)
		peca("Pano", v(5, 11.6, 0.16), cf(x, 13.3, -14.4), vinho, Enum.Material.Fabric)
		peca("Ponta do pano", v(3.54, 3.54, 0.15), cf(x, 7.5, -14.41) * giro(0, 0, 45), vinho, Enum.Material.Fabric)
		for _, lado in { -1, 1 } do peca("Fita", v(0.22, 11.6, 0.2), cf(x + lado * 2.25, 13.3, -14.38), ouro, Enum.Material.Fabric) end
		for n = 0, 3 do
			peca("Estrela", v(0.5, 2, 0.1), cf(x, 14, -14.24) * giro(0, 0, n * 90) * cf(0, 1, 0), ouro, Enum.Material.Fabric)
			peca("Estrela", v(0.3, 1.3, 0.1), cf(x, 14, -14.25) * giro(0, 0, 45 + n * 90) * cf(0, 0.65, 0), ouro, Enum.Material.Fabric)
		end
		peca("Estrela", v(1, 1, 0.12), cf(x, 14, -14.22) * giro(0, 0, 45), ouro, Enum.Material.Fabric)
	end
	-- Pedestal com um filete de luz, que toma a cor da raridade
	local anel: { Instance } = {}
	peca("Degrau", v(0.7, 12.4, 12.4), cf(0, 0.35, 0) * deitado, escura:Lerp(pedra, 0.5), lousa, Enum.PartType.Cylinder)
	local filete = peca("Luz do pedestal", v(0.12, 10.6, 10.6), cf(0, 0.76, 0) * deitado, ouro, Enum.Material.Neon, Enum.PartType.Cylinder)
	table.insert(anel, filete)
	peca("Pedestal", v(0.8, 10.2, 10.2), cf(0, 1.06, 0) * deitado, pedra, lousa, Enum.PartType.Cylinder)
	peca("Tampo", v(0.1, 9.2, 9.2), cf(0, TOPO - 0.05, 0) * deitado, rgb(92, 84, 78), lousa, Enum.PartType.Cylinder)
	for n = 0, 7 do
		peca("Agulha", v(if n % 2 == 0 then 0.5 else 0.26, 0.06, if n % 2 == 0 then 3.6 else 2.4), cf(0, TOPO - 0.01, 0) * giro(0, n * 45, 0) * cf(0, 0, 2), bronze, metal)
	end
	-- Castiçais altos
	for n, onde in { v(-7.6, 0, -3.5), v(-10.2, 0, -7.5), v(7.6, 0, -3.5), v(10.2, 0, -7.5), v(-21, 0, -9), v(21, 0, -9) } do
		local alto = if n % 2 == 1 then 4.4 else 6.2
		peca("Haste", v(alto, 0.34, 0.34), cf(onde.X, alto / 2, onde.Z) * deitado, rgb(36, 32, 32), metal, Enum.PartType.Cylinder)
		peca("Base", v(0.3, 1.9, 1.9), cf(onde.X, 0.16, onde.Z) * deitado, rgb(36, 32, 32), metal, Enum.PartType.Cylinder)
		peca("Prato", v(0.2, 1.5, 1.5), cf(onde.X, alto, onde.Z) * deitado, bronze, metal, Enum.PartType.Cylinder)
		peca("Vela", v(1.2, 0.72, 0.72), cf(onde.X, alto + 0.65, onde.Z) * deitado, rgb(196, 160, 112), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local chama = peca("Chama", v(0.24, 0.5, 0.24), cf(onde.X, alto + 1.5, onde.Z), rgb(255, 186, 96), Enum.Material.Neon, Enum.PartType.Ball)
		chama.CastShadow = false
		local fogo = Instance.new("ParticleEmitter")
		fogo.Texture = "rbxasset://textures/particles/fire_main.dds"
		fogo.Color = ColorSequence.new(rgb(255, 214, 140), rgb(255, 120, 40))
		fogo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.3, 0.68), NumberSequenceKeypoint.new(1, 0) })
		fogo.Transparency, fogo.LightEmission = NumberSequence.new(0.15, 0.9), 0.9
		fogo.Lifetime, fogo.Speed, fogo.Rate = NumberRange.new(0.4, 0.6), NumberRange.new(1.4, 2.1), 24
		fogo.SpreadAngle, fogo.Parent = Vector2.new(4, 4), chama
		if n <= 4 then
			local luz = Instance.new("PointLight")
			luz.Color, luz.Brightness, luz.Range, luz.Parent = rgb(255, 164, 92), 1, 17, chama
		end
	end
	-- Luz da janela, luz da frente e o foco de cima
	local function ponto(nome: string, pose: CFrame): Part
		local p = peca(nome, Vector3.one * 0.2, pose, rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		p.Transparency, p.CastShadow = 1, false
		return p
	end
	local lua = Instance.new("PointLight")
	lua.Color, lua.Brightness, lua.Range, lua.Parent = rgb(150, 175, 240), 2, 24, ponto("Lua", cf(0, 11, -11))
	local frente = Instance.new("SpotLight")
	frente.Face, frente.Angle, frente.Range, frente.Brightness, frente.Color = Enum.NormalId.Front, 52, 44, 0.55, rgb(255, 232, 206)
	frente.Parent = ponto("Frente", CFrame.lookAt(v(-7, 11, 17), v(0, 4, 0)))
	local alto = ponto("Foco", CFrame.lookAt(v(0, 21, 3), v(0, 1, 0)))
	local foco = Instance.new("SpotLight")
	foco.Face, foco.Angle, foco.Range, foco.Brightness, foco.Color, foco.Shadows = Enum.NormalId.Front, 46, 34, 1.1, rgb(255, 224, 176), true
	foco.Parent = alto
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	b.Position, a.Parent, b.Parent = v(0, 0, -20), alto, alto
	local facho = Instance.new("Beam")
	facho.Attachment0, facho.Attachment1, facho.FaceCamera, facho.Segments = a, b, true, 12
	facho.Width0, facho.Width1, facho.Texture, facho.TextureMode, facho.TextureLength, facho.TextureSpeed = 2.5, 13, FACHO, Enum.TextureMode.Stretch, 1, 0
	facho.LightEmission, facho.LightInfluence, facho.Color = 1, 0, ColorSequence.new(rgb(255, 220, 170))
	facho.Transparency, facho.Parent = NumberSequence.new(0.78, 0.94), alto
	table.insert(anel, facho)
	-- Poeira que brilha na luz
	local ar = ponto("Ar", cf(0, 8, 2))
	ar.Size = v(26, 14, 14)
	local poeira = Instance.new("ParticleEmitter")
	poeira.Texture, poeira.Rate, poeira.Lifetime, poeira.Speed = "rbxasset://textures/particles/sparkles_main.dds", 9, NumberRange.new(5, 9), NumberRange.new(0.1, 0.5)
	poeira.Size, poeira.Color, poeira.LightEmission = NumberSequence.new(0.07), ColorSequence.new(rgb(255, 224, 170)), 1
	poeira.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.4), NumberSequenceKeypoint.new(1, 1) })
	poeira.SpreadAngle, poeira.Parent = Vector2.new(180, 180), ar
	return filete, anel, foco
end

local LUZ: { [string]: any } = {
	Ambient = rgb(70, 60, 58), OutdoorAmbient = rgb(70, 60, 58), Brightness = 0, ExposureCompensation = -0.15,
	EnvironmentDiffuseScale = 0.1, EnvironmentSpecularScale = 0.3,
}
local CHEGADA: { [string]: any } = { Ambient = rgb(150, 138, 138), OutdoorAmbient = rgb(150, 138, 138) }

local EFEITOS: { { any } } = {
	{ "BloomEffect", { Intensity = 0.35, Size = 24, Threshold = 1.9 } },
	{ "Atmosphere", { Density = 0.2, Haze = 0, Glare = 0 } },
	{ "ColorCorrectionEffect", { Contrast = 0.12, Saturation = -0.05, Brightness = 0, TintColor = rgb(255, 244, 230) } },
}

-- Onde o personagem fica na tela: fração da largura, da altura e quanto da altura ele ocupa.
export type Quadro = { x: number, y: number, alto: number }
export type Palco = {
	pasta: Folder,
	quadro: Quadro, -- destino da câmera; ela desliza até lá
	pose: Pose,
	virada: number, rodopio: number, sobe: number, tremor: number,
	balanca: boolean,
	corpo: Model?,
	vestir: (comArma: boolean, preparar: ((Model) -> ())?) -> (),
	expor: (molde: Model?, altura: number, volta: number) -> (),
	sombra: (cor: Color3?) -> (),
	tom: (cor: Color3?) -> (),
	pular: () -> (),
	fechar: () -> (),
}
local atual: Palco? = nil

function Salao.abrir(quadro: Quadro): Palco
	if atual then atual.fechar() end
	local pasta = Instance.new("Folder")
	pasta.Name = "Salão"
	local filete, anel, foco = erguer(pasta)
	local posar: ((CFrame, Pose) -> ())? = nil
	local agora: Pose = {}
	local visto: Quadro = { x = quadro.x, y = quadro.y, alto = quadro.alto }
	local camera = workspace.CurrentCamera
	local antes = { campo = camera.FieldOfView, tipo = camera.CameraType, lugar = camera.CFrame }
	local calmo = GuiService.ReducedMotionEnabled
	local contorno: Highlight? = nil
	local p = {} :: Palco
	p.pasta, p.quadro, p.pose = pasta, quadro, Salao.poses.repouso
	p.virada, p.rodopio, p.sobe, p.tremor, p.balanca = 0, 0, 0, 0, true

	function p.vestir(comArma: boolean, preparar: ((Model) -> ())?)
		local velho = p.corpo
		local novo, mover = Boneco.articular(pasta, comArma, preparar)
		p.corpo, posar = novo, mover
		if velho then velho:Destroy() end
		if contorno then contorno.Adornee = novo end
	end
	-- Põe um objeto no lugar do personagem. Sem molde, o pedestal fica vazio.
	function p.expor(molde: Model?, altura: number, volta: number)
		if p.corpo then p.corpo:Destroy() end
		p.corpo, posar = nil, nil
		if not molde then return end
		local novo = molde:Clone()
		for _, d in novo:GetDescendants() do
			if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false end
		end
		novo:ScaleTo(altura / novo:GetExtentsSize().Y)
		local meio = novo:GetPivot():ToObjectSpace((novo:GetBoundingBox()))
		novo.Parent = pasta
		p.corpo = novo
		posar = function(chao: CFrame) novo:PivotTo(chao * cf(0, altura / 2, 0) * CFrame.Angles(0, volta, 0) * meio:Inverse()) end
	end
	-- Só o vulto, com a borda acesa. Sem cor, o personagem aparece.
	function p.sombra(cor: Color3?)
		if contorno and cor then
			contorno.OutlineColor = cor
			return
		end
		if contorno then contorno:Destroy() end
		contorno = nil
		if not cor then return end
		local h = Instance.new("Highlight")
		h.FillColor, h.FillTransparency, h.OutlineColor, h.OutlineTransparency = rgb(8, 6, 10), 0, cor, 0
		h.DepthMode, h.Adornee, h.Parent = Enum.HighlightDepthMode.Occluded, p.corpo, pasta
		contorno = h
	end
	function p.tom(cor: Color3?)
		local c = cor or ouro
		local t = TweenInfo.new(0.4)
		TweenService:Create(filete, t, { Color = c }):Play()
		TweenService:Create(foco, t, { Color = rgb(255, 232, 200):Lerp(c, if cor then 0.3 else 0) }):Play()
		for _, d in anel do
			if d:IsA("Beam") then d.Color = ColorSequence.new(rgb(255, 224, 180):Lerp(c, if cor then 0.65 else 0)) end
		end
	end
	function p.pular()
		for nome, a in p.pose do agora[nome] = a end
		visto.x, visto.y, visto.alto = p.quadro.x, p.quadro.y, p.quadro.alto
	end

	local luzAntes: { { any } } = {}
	local function trocar(alvo: any, valores: { [string]: any })
		for nome, valor in valores do
			table.insert(luzAntes, { alvo, nome, alvo[nome] })
			alvo[nome] = CHEGADA[nome] or valor
		end
	end
	trocar(Lighting, LUZ)
	for _, e in EFEITOS do
		local alvo = if e[1] == "ColorCorrectionEffect" then Lighting:FindFirstChild("Tom da Vigília") else Lighting:FindFirstChildOfClass(e[1])
		if alvo then trocar(alvo, e[2]) end
	end
	-- As luzes de uma sala nova levam um instante para acender. A claridade de fundo cobre isso e assenta.
	local assentar = TweenService:Create(Lighting, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 1.8), { Ambient = LUZ.Ambient, OutdoorAmbient = LUZ.OutdoorAmbient })
	assentar:Play()

	local inicio = os.clock()
	local function quadroAQuadro(dt: number)
		local t = os.clock() - inicio
		local segue = 1 - math.exp(-dt * 7)
		for nome in agora do
			if not p.pose[nome] then agora[nome] = (agora[nome] :: Vector3):Lerp(Vector3.zero, segue) end
		end
		for nome, a in p.pose do agora[nome] = (agora[nome] or Vector3.zero):Lerp(a, segue) end
		p.rodopio *= math.exp(-dt * 2.4)
		p.tremor *= math.exp(-dt * 5)
		if posar then
			local pose = table.clone(agora)
			if not calmo then
				local r = math.sin(t * 1.5)
				pose.Waist = (pose.Waist or Vector3.zero) + v(1.4 * r, 0, 0)
				pose.Neck = (pose.Neck or Vector3.zero) + v(-1.1 * r, 2 * math.sin(t * 0.6), 0)
				pose.RightShoulder = (pose.RightShoulder or Vector3.zero) + v(-1.2 * r, 0, 0.8 * r)
				pose.LeftShoulder = (pose.LeftShoulder or Vector3.zero) + v(-1.2 * r, 0, -0.8 * r)
			end
			local volta = p.virada + p.rodopio + (if p.balanca and not calmo then math.sin(t * 0.55) * 0.28 else 0)
			posar(CENTRO * cf(0, TOPO + p.sobe, 0) * CFrame.Angles(0, math.pi + volta, 0), pose)
		end
		local desliza = 1 - math.exp(-dt * 5)
		visto.x += (p.quadro.x - visto.x) * desliza
		visto.y += (p.quadro.y - visto.y) * desliza
		visto.alto += (p.quadro.alto - visto.alto) * desliza
		camera = workspace.CurrentCamera
		local vista = camera.ViewportSize
		local campo = if vista.X < vista.Y then 42 else 32 -- em pé a câmera abre mais, para não ir longe demais
		local metade = CORPO / visto.alto / 2
		local longe = metade / math.tan(math.rad(campo / 2))
		local largura = metade * vista.X / math.max(1, vista.Y)
		local peito = TOPO + CORPO / 2 - 0.15
		-- A câmera desce até o personagem ficar na altura pedida. Perto do chão ela para e passa a olhar para baixo.
		local olho = math.max(3, peito + (visto.y - 0.5) * 2 * metade)
		local inclina = math.atan2(peito - olho, longe) - math.atan((0.5 - visto.y) * 2 * math.tan(math.rad(campo / 2)))
		local alvo = v((0.5 - visto.x) * 2 * largura, olho, 0)
		local treme = if calmo then Vector3.zero else v(math.noise(t * 21, 0) * p.tremor, math.noise(0, t * 24) * p.tremor, 0)
		local balanco = if calmo then Vector3.zero else v(math.sin(t * 0.21) * 0.22, math.sin(t * 0.33) * 0.09, 0)
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, campo
		camera.CFrame = CENTRO * cf(alvo + balanco + treme + v(0, 0, longe)) * CFrame.Angles(inclina, 0, 0)
	end
	RunService:BindToRenderStep("Salao", Enum.RenderPriority.Camera.Value + 12, quadroAQuadro)

	function p.fechar()
		if atual ~= p then return end
		atual = nil
		RunService:UnbindFromRenderStep("Salao")
		assentar:Cancel()
		for _, a in luzAntes do a[1][a[2]] = a[3] end
		camera = workspace.CurrentCamera
		camera.FieldOfView, camera.CameraType, camera.CFrame = antes.campo, antes.tipo, antes.lugar
		pasta:Destroy()
		playerGui:SetAttribute("SalaoAberto", nil)
	end
	pasta.Parent = workspace
	atual = p
	playerGui:SetAttribute("SalaoAberto", true) -- lido pela escolha de classe, que tira a cortina da frente
	return p
end

return Salao
