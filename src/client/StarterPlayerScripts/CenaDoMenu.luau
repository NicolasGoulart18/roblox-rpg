--!strict
-- A noite da tela inicial: o farol aceso, a lua, a fogueira e o personagem do jogador com a arma dele.
-- Tudo existe só neste cliente e some quando ele entra no mapa.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Terrain = workspace.Terrain
local Boneco = require(script.Parent:WaitForChild("Boneco")) :: any

local jogador = Players.LocalPlayer
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local OLHO, LAMPIAO = v(331.5, 63.9, 157), v(353, 109, 20)
local FACHO = "rbxassetid://116808618333383"
local HEROI, GIRO = Vector2.new(336.8, 142.5), 190

-- Pose de descanso, em graus, somada a cada junta.
local POSE: { [string]: Vector3 } = {
	RightShoulder = v(30, 0, 12), RightElbow = v(16, 0, 0), LeftShoulder = v(6, 0, -10), LeftElbow = v(18, 0, 0),
	RightHip = v(6, 0, 9), LeftHip = v(-6, 0, -9), Neck = v(3, 16, 0), Waist = v(0, -8, 0),
}
local function giro(a: Vector3): CFrame
	return CFrame.Angles(math.rad(a.X), math.rad(a.Y), math.rad(a.Z))
end

local Cena = {}

local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Include
filtro.FilterDescendantsInstances = { Terrain }
local function chao(x: number, z: number): number?
	local toque = workspace:Raycast(v(x, 90, z), v(0, -120, 0), filtro)
	return toque and toque.Position.Y
end

-- O pedaço do mapa que a câmera vê chega aos poucos. Espera o morro, o farol e as árvores.
function Cena.esperarMapa(limite: number)
	local ate = os.clock() + limite
	while os.clock() < ate do
		local ilha = workspace:FindFirstChild("Ponta da Vigília")
		local ponta = ilha and ilha:FindFirstChild("Ponta do farol")
		local farol = ponta and ponta:FindFirstChild("Farol")
		if farol and farol:FindFirstChild("Fuste") and farol:FindFirstChild("Telhado") and chao(HEROI.X, HEROI.Y) and chao(343.5, 140.5) and chao(351, 136) then return end
		task.wait(0.15)
	end
end

local LUZ: { [string]: any } = {
	GeographicLatitude = -48, ClockTime = 20.6, Brightness = 3, ExposureCompensation = 0.7, EnvironmentDiffuseScale = 0.5,
	Ambient = rgb(52, 58, 92), OutdoorAmbient = rgb(88, 102, 156), ColorShift_Top = rgb(120, 150, 220),
}
local EFEITOS: { { any } } = {
	{ "Sky", { MoonAngularSize = 20, StarCount = 5000 } },
	{ "Atmosphere", { Density = 0.36, Haze = 2, Glare = 0.4, Offset = 0.1, Color = rgb(130, 145, 190), Decay = rgb(70, 80, 130) } },
	{ "BloomEffect", { Intensity = 0.7, Size = 30, Threshold = 1.3 } },
	{ "DepthOfFieldEffect", { NearIntensity = 0, FarIntensity = 0 } },
}
-- Devolve a função que põe a luz do mapa de volta.
local function anoitecer(): () -> ()
	local antes: { { any } } = {}
	local function trocar(alvo: any, valores: { [string]: any })
		for nome, valor in valores do
			table.insert(antes, { alvo, nome, alvo[nome] })
			alvo[nome] = valor
		end
	end
	trocar(Lighting, LUZ)
	for _, e in EFEITOS do
		local alvo = Lighting:FindFirstChildOfClass(e[1])
		if alvo then trocar(alvo, e[2]) end
	end
	local tom = Lighting:FindFirstChild("Tom da Vigília")
	if tom then trocar(tom, { Contrast = 0.16, Saturation = 0.14, Brightness = 0, TintColor = rgb(255, 248, 240) }) end
	local nuvens = Terrain:FindFirstChildOfClass("Clouds")
	if nuvens then trocar(nuvens, { Cover = 0.5, Density = 0.35, Color = rgb(120, 130, 170) }) end
	return function()
		for _, a in antes do a[1][a[2]] = a[3] end
	end
end

function Cena.montar(): () -> ()
	local pasta = Instance.new("Folder")
	pasta.Name = "Cena da tela inicial"
	local function ponto(nome: string, onde: Vector3): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position, p.Transparency = nome, Vector3.one, onde, 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = pasta
		return p
	end
	local function luz(onde: Vector3, brilho: number, alcance: number, cor: Color3): PointLight
		local l = Instance.new("PointLight")
		l.Brightness, l.Range, l.Color, l.Parent = brilho, alcance, cor, ponto("Luz", onde)
		return l
	end

	-- FOGUEIRA E ESTANDARTE
	local moldes = ReplicatedStorage:WaitForChild("Cena do menu", 5) :: Instance
	local function trazer(nome: string, x: number, z: number, volta: number, escala: number, desce: number): Model
		local m = (moldes:WaitForChild(nome, 5) :: Model):Clone()
		m:ScaleTo(escala)
		local caixa, tamanho = m:GetBoundingBox()
		local resto = caixa:ToObjectSpace(m:GetPivot())
		m:PivotTo(cf(x, (chao(x, z) or 59) + tamanho.Y / 2 - desce, z) * CFrame.Angles(0, math.rad(volta), 0) * resto)
		m.Parent = pasta
		return m
	end
	local fogueira = trazer("Fogueira", 343.5, 140.5, 70, 0.72, 0.3)
	trazer("Estandarte", 351, 136, -165, 1, 0.4)
	local chama: PointLight? = nil
	for _, d in fogueira:GetDescendants() do
		if d:IsA("PointLight") then
			d.Brightness, d.Range, d.Color = 1, 26, rgb(255, 164, 92)
			chama = d
		end
	end
	local brasas = ponto("Brasas", fogueira:GetBoundingBox().Position - v(0, 1, 0))
	brasas.Size = v(4, 1, 4)
	local faisca = Instance.new("ParticleEmitter")
	faisca.Rate, faisca.Lifetime, faisca.Speed, faisca.SpreadAngle = 26, NumberRange.new(2, 5), NumberRange.new(2, 6), Vector2.new(35, 35)
	faisca.Size, faisca.Transparency = NumberSequence.new(0.09, 0.02), NumberSequence.new(0, 1)
	faisca.Color, faisca.LightEmission, faisca.Brightness = ColorSequence.new(rgb(255, 170, 70)), 1, 6
	faisca.Acceleration, faisca.EmissionDirection, faisca.Parent = v(-1.2, 0.6, 0), Enum.NormalId.Top, brasas

	local fogo = Instance.new("Fire")
	fogo.Size, fogo.Heat, fogo.Parent = 5, 10, brasas

	-- LUZES: recorte frio atrás do personagem e a fogueira no rosto
	luz(v(339, 66, 136), 1, 14, rgb(140, 170, 255))
	luz(v(332.5, 64, 149), 0.08, 16, rgb(255, 190, 130))

	-- FAROL ACESO
	luz(LAMPIAO, 1.2, 20, rgb(255, 190, 100))
	local vidro = ponto("Lampião", LAMPIAO)
	vidro.Shape, vidro.Size, vidro.Material, vidro.Color, vidro.Transparency = Enum.PartType.Ball, Vector3.one * 4, Enum.Material.Neon, rgb(255, 190, 100), 0
	local fachos: { { fim: Attachment, rumo: Vector3 } } = {}
	for _, rumo in { v(150, 18, 40), v(-150, -6, -40) } do
		local base = ponto("Facho", LAMPIAO)
		local inicio, fim = Instance.new("Attachment"), Instance.new("Attachment")
		fim.Position, inicio.Parent, fim.Parent = rumo, base, base
		-- O desenho some nas duas bordas. Um facho largo e fraco com um fino e forte por dentro.
		for n = 1, 2 do
			local faixa = Instance.new("Beam")
			faixa.Attachment0, faixa.Attachment1, faixa.FaceCamera, faixa.Segments = inicio, fim, true, 20
			faixa.Width0, faixa.Width1 = 6 / n, 56 / n
			faixa.Texture, faixa.TextureMode, faixa.TextureLength = FACHO, Enum.TextureMode.Stretch, 1
			faixa.TextureSpeed = 0
			faixa.LightEmission, faixa.LightInfluence, faixa.Color = 1, 0, ColorSequence.new(rgb(255, 205, 130))
			faixa.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.45, 0.72), NumberSequenceKeypoint.new(1, 1) })
			faixa.Parent = base
		end
		table.insert(fachos, { fim = fim, rumo = rumo })
	end

	-- PERSONAGEM: cópia com as juntas, presa só pela raiz, apoiada na arma
	local heroi: Model? = nil
	local respiros: { { junta: Attachment, base: CFrame, eixo: Vector3 } } = {}
	local vestirApos = 0
	local apoiar: (() -> ())? = nil
	local ligacoes: { RBXScriptConnection } = {}
	local function vestir()
		vestirApos, apoiar = math.huge, nil
		local original = jogador.Character
		if not original then return end
		local podia = original.Archivable
		original.Archivable = true
		local novo = original:Clone()
		original.Archivable = podia
		novo.Name = "Personagem na cena"
		table.clear(respiros)
		for _, d in novo:GetDescendants() do
			if d:IsA("SurfaceAppearance") and d.Parent and d.Parent.Name == "Head" then d.Color = rgb(150, 150, 150) end
			if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Highlight") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = d.Name == "HumanoidRootPart", false, false, false
				-- A luz forte da cena estoura a pele. Aqui ela escurece um pouco.
				if d.Name == "Head" or d.Name:find("Arm$") or d.Name:find("Hand$") then d.Color = d.Color:Lerp(Color3.new(), 0.42) end
				d.LocalTransparencyModifier = 0
			end
		end
		for _, nome in { "Espada de guarda", "Escudo da costa" } do
			local peca = novo:FindFirstChild(nome)
			if peca then peca:Destroy() end
		end
		local humanoide, raiz = novo:FindFirstChildOfClass("Humanoid"), novo:FindFirstChild("HumanoidRootPart")
		if not humanoide or not raiz or not raiz:IsA("BasePart") then novo:Destroy() return end
		humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoide.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoide.EvaluateStateMachine = false
		local perna = if humanoide.RigType == Enum.HumanoidRigType.R6 then 2 else 0
		novo:PivotTo(cf(HEROI.X, (chao(HEROI.X, HEROI.Y) or 59) + humanoide.HipHeight + raiz.Size.Y / 2 + perna, HEROI.Y) * CFrame.Angles(0, math.rad(GIRO), 0)
			* raiz.CFrame:ToObjectSpace(novo:GetPivot()))
		for _, d in novo:GetDescendants() do
			local pose = POSE[d.Name]
			if pose and d:IsA("AnimationConstraint") and d.Attachment0 then
				d.Attachment0.CFrame *= giro(pose)
				if d.Name == "Waist" or d.Name == "Neck" then
					table.insert(respiros, { junta = d.Attachment0, base = d.Attachment0.CFrame, eixo = if d.Name == "Waist" then v(1.3, 0, 0) else v(-0.9, 1.6, 0) })
				end
			end
		end
		if heroi then heroi:Destroy() end
		heroi = novo
		novo.Parent = pasta
		-- A arma dele, fincada na frente, sob a mão.
		local mao = novo:FindFirstChild("RightHand")
		local rede = ReplicatedStorage:FindFirstChild("Vigilia")
		local vitrine = rede and rede:FindFirstChild("Vitrine")
		local item = jogador:GetAttribute("ArmaItem")
		local molde = vitrine and typeof(item) == "string" and vitrine:FindFirstChild(item)
		if not mao or not mao:IsA("BasePart") or not molde or not molde:IsA("Model") then return end
		do
			local arma = molde:Clone()
			for _, d in arma:GetDescendants() do
				if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false end
			end
			local tipo = jogador:GetAttribute("Arma")
			local dePe = tipo == "Cajado" or tipo == "Arco"
			local rumo = raiz.CFrame.Rotation * CFrame.Angles(math.rad(if dePe then -4 else 186), if tipo == "Arco" then math.rad(90) else 0, 0)
			-- O corpo leva um instante para assentar na pose. A arma segue a mão até lá.
			local ate = os.clock() + 1.5
			apoiar = function()
				arma:PivotTo(cf(mao.Position + raiz.CFrame.LookVector * 0.25) * rumo)
				if os.clock() > ate then apoiar = nil end
			end
			arma.Parent = novo
		end
	end
	local function revestir()
		vestirApos = os.clock() + 0.4
	end
	local function acompanhar(corpo: Model)
		table.insert(ligacoes, corpo.DescendantAdded:Connect(revestir))
		revestir()
	end
	table.insert(ligacoes, jogador.CharacterAdded:Connect(acompanhar))
	table.insert(ligacoes, jogador.AttributeChanged:Connect(function(nome)
		if nome:sub(1, 3) == "Ap_" or nome == "Raca" or nome == "ArmaItem" then revestir() end
	end))
	if jogador.Character then acompanhar(jogador.Character) end
	vestir()

	-- CÂMERA
	local camera = workspace.CurrentCamera
	local campo = camera.FieldOfView
	local calmo = GuiService.ReducedMotionEnabled
	RunService:BindToRenderStep("CenaDoMenu", Enum.RenderPriority.Camera.Value + 10, function()
		local agora = os.clock()
		if agora >= vestirApos then vestir() end
		camera = workspace.CurrentCamera
		local vista = camera.ViewportSize
		-- Em pé, a câmera abre e vira para o personagem, que senão fica fora do quadro.
		local emPe = math.clamp((1.35 - vista.X / math.max(1, vista.Y)) / 0.7, 0, 1)
		local balanco = if calmo then Vector3.zero else v(math.sin(agora * 0.23) * 0.16, math.sin(agora * 0.31) * 0.07, 0)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 42 + 16 * emPe
		camera.CFrame = CFrame.lookAt(OLHO + balanco, v(335.6 + 10 * emPe, 66.9 - 8 * emPe, 110))
		if chama then chama.Brightness = (1 + 0.12 * math.sin(agora * 9) + 0.08 * math.sin(agora * 23)) end
		if apoiar then apoiar() end
		if calmo then return end
		for _, r in respiros do r.junta.CFrame = r.base * giro(r.eixo * math.sin(agora * 1.25)) end
		for n, f in fachos do f.fim.Position = CFrame.Angles(0, math.sin(agora * 0.16 + n) * 0.07, 0) * f.rumo end
	end)
	pasta.Parent = workspace
	local clarear = anoitecer()

	return function()
		RunService:UnbindFromRenderStep("CenaDoMenu")
		for _, l in ligacoes do l:Disconnect() end
		clarear()
		pasta:Destroy()
		workspace.CurrentCamera.FieldOfView = campo
	end
end

return Cena
