--!strict
-- Apresentação da luta: marcas no chão, impactos, números, sons e recompensas.
-- Nada aqui decide dano ou crédito. Tudo parte de eventos já resolvidos no servidor.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local Efeitos = {}
local jogador = Players.LocalPlayer
local pasta = Instance.new("Folder")
pasta.Name = "Efeitos de combate"
pasta.Parent = workspace

export type Dados = { alvo: Model?, autor: Model?, dano: number, forte: boolean, critico: boolean }
export type Setor = { alcance: number, angulo: number, forte: boolean, cor: Color3?, largura: number? }

local aco = Color3.fromRGB(255, 240, 208)
local ambar = Color3.fromRGB(255, 178, 74)
local brasa = Color3.fromRGB(255, 74, 38)
local ouro = Color3.fromRGB(255, 208, 96)
local jade = Color3.fromRGB(120, 231, 187)

-- Sons. Pro Sound Effects e APM Music (Tchim e Sininhos) pela Creator Store e três sons nativos do Roblox.
-- Campos: arquivo, volume, velocidade, início e fim do trecho em segundos.
local sons: { [string]: { any } } = {
	Corte = { "rbxassetid://9114159981", 0.8, 2.3, 0.17, 1.3 },
	CortePesado = { "rbxassetid://9114156391", 0.9, 1.6, 0.22, 1.4 },
	Acerto = { "rbxassetid://9120271740", 1.1, 1.25, 0.03, 0.35 },
	AcertoForte = { "rbxassetid://9113525643", 1.2, 1.1, 0.09, 0.8 },
	Lamina = { "rbxassetid://9119747120", 0.5, 1.2, 0, 0.68 },
	Bloqueio = { "rbxassetid://9119747120", 1, 1, 0, 0.68 },
	Aparo = { "rbxassetid://9119747163", 1, 1.12, 0.02, 0.75 },
	Quebra = { "rbxassetid://9113224751", 1, 1, 0.1, 1.1 },
	Alerta = { "rbxassetid://9116460378", 0.65, 0.8, 0.03, 0.6 },
	Corda = { "rbxassetid://9120951616", 0.25, 1.7, 0, 0.4 },
	Flecha = { "rbxassetid://9113160396", 0.9, 1.5, 0, 0.6 },
	Cravar = { "rbxassetid://9113160396", 0.9, 1.3, 0.6, 1.2 },
	Rosnado = { "rbxassetid://9120790837", 0.7, 1, 0, 2.2 },
	Mordida = { "rbxassetid://9120791326", 0.9, 1, 0, 0.9 },
	Ganido = { "rbxassetid://9120791340", 0.6, 1.1, 0, 1 },
	Gosma = { "rbxassetid://9113660936", 0.7, 0.75, 0.05, 0.6 },
	Tchim = { "rbxassetid://1839997929", 0.9, 1.5, 0.08, 2.6 },
	Sininhos = { "rbxassetid://1839901334", 0.3, 1.25, 0, 3 },
	Raio = { "rbxassetid://9116276051", 0.55, 1.15, 0, 1.1 },
	Energia = { "rbxassetid://1839901334", 0.16, 1.9, 0, 1.2 },
	Feitico = { "rbxassetid://9113160396", 0.9, 0.85, 0, 0.6 },
	Estalo = { "rbxassetid://9116276051", 0.35, 2.1, 0, 0.7 },
	Chama = { "rbxassetid://9114428748", 0.9, 1.5, 0.6, 2.6 },
	Explosao = { "rbxassetid://9114428748", 1.3, 0.8, 1.6, 4 },
	Recompensa = { "rbxasset://sounds/electronicpingshort.wav", 0.35, 1.25, 0, 0.6 },
}
-- Estes seguem a barra "Botões e avisos". Os outros são golpes e efeitos.
local AVISOS: { [string]: boolean } = { Recompensa = true, Tchim = true, Sininhos = true, Alerta = true }
local moldes: { [string]: AudioPlayer } = {}
for nome, som in sons do
	local molde = Instance.new("AudioPlayer")
	molde.Name = nome
	molde.Asset = som[1]
	molde.Volume = som[2]
	molde.Parent = pasta
	moldes[nome] = molde
end
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync(pasta:GetChildren()) end)
end)

local function ponto(posicao: Vector3, vida: number): Part
	local p = Instance.new("Part")
	p.Name = "Ponto"
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.Position = 1, Vector3.new(0.1, 0.1, 0.1), posicao
	p.Parent = pasta
	Debris:AddItem(p, vida)
	return p
end

function Efeitos.som(nome: string, posicao: Vector3, tom: number?, forca: number?)
	local som, molde = sons[nome], moldes[nome]
	if not som or not molde then return end
	local origem = ponto(posicao, 2)
	local tocador = molde:Clone()
	local variacao = (tom or 1) * (0.94 + math.random() * 0.12)
	tocador.PlaybackSpeed = som[3] * variacao
	tocador.TimePosition = som[4]
	tocador.Volume = som[2] * (forca or 1) * Ajustes.som(if AVISOS[nome] then "avisos" else "efeitos")
	tocador.Parent = origem
	local emissor = Instance.new("AudioEmitter")
	emissor:SetDistanceAttenuation({ [12] = 1, [40] = 0.35, [90] = 0 })
	emissor.Parent = origem
	local fio = Instance.new("Wire")
	fio.SourceInstance, fio.TargetInstance = tocador, emissor
	fio.Parent = origem
	tocador:Play()
	task.delay((som[5] - som[4]) / tocador.PlaybackSpeed, function()
		if tocador.Parent then
			TweenService:Create(tocador, TweenInfo.new(0.08), { Volume = 0 }):Play()
		end
	end)
end

type Jorro = {
	textura: string, cor: Color3, quantos: number, tamanho: NumberSequence, vida: NumberRange, velocidade: NumberRange,
	abertura: number, luz: number, queda: number?, opacidade: number?, risco: boolean?,
}
local function soltar(posicao: Vector3, direcao: Vector3, j: Jorro)
	local base = ponto(posicao, j.vida.Max + 0.3)
	base.CFrame = CFrame.lookAlong(posicao, if direcao.Magnitude > 0.01 then direcao else Vector3.yAxis)
	local e = Instance.new("ParticleEmitter")
	e.Texture = j.textura
	e.Color = ColorSequence.new(j.cor)
	e.Size = j.tamanho
	e.Lifetime = j.vida
	e.Speed = j.velocidade
	e.EmissionDirection = Enum.NormalId.Front
	e.SpreadAngle = Vector2.new(j.abertura, j.abertura)
	e.Rotation = NumberRange.new(0, 360)
	e.LightEmission = j.luz
	e.LightInfluence = 1 - j.luz
	e.Acceleration = Vector3.new(0, -(j.queda or 0), 0)
	e.Transparency = NumberSequence.new(1 - (j.opacidade or 1), 1)
	e.Drag = 3
	if j.risco then
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.Rotation = NumberRange.new(0)
		e.Squash = NumberSequence.new(1.6)
	end
	e.Enabled = false
	e.Parent = base
	e:Emit(j.quantos)
end

local FAISCA = "rbxasset://textures/particles/sparkles_main.dds"
local FUMACA = "rbxasset://textures/particles/smoke_main.dds"
local function encolher(t: number): NumberSequence return NumberSequence.new(t, 0) end

local function faiscas(posicao: Vector3, direcao: Vector3, cor: Color3, quantos: number, forca: number)
	soltar(posicao, direcao, {
		textura = FAISCA, cor = cor, quantos = quantos, tamanho = encolher(0.34 * forca), vida = NumberRange.new(0.16, 0.42),
		velocidade = NumberRange.new(9 * forca, 23 * forca), abertura = 62, luz = 0.9, queda = 34, risco = true,
	})
	soltar(posicao, Vector3.yAxis, {
		textura = FAISCA, cor = cor, quantos = 1, tamanho = encolher(2.7 * forca), vida = NumberRange.new(0.1, 0.1),
		velocidade = NumberRange.new(0), abertura = 0, luz = 1,
	})
end

function Efeitos.poeira(posicao: Vector3, quantos: number, forca: number)
	local filtro = RaycastParams.new()
	filtro.FilterDescendantsInstances = { pasta }
	local cor = Color3.fromRGB(171, 148, 116)
	local chao = workspace:Raycast(posicao, Vector3.new(0, -7, 0), filtro)
	if chao then
		posicao = chao.Position + Vector3.new(0, 0.25, 0)
		if chao.Instance == workspace.Terrain and chao.Material ~= Enum.Material.Water then
			cor = workspace.Terrain:GetMaterialColor(chao.Material):Lerp(Color3.fromRGB(190, 172, 142), 0.45)
		end
	end
	soltar(posicao, Vector3.yAxis, {
		textura = FUMACA, cor = cor, quantos = quantos, tamanho = NumberSequence.new(0.7 * forca, 2.1 * forca),
		vida = NumberRange.new(0.35, 0.7), velocidade = NumberRange.new(2 * forca, 6 * forca), abertura = 80, luz = 0, opacidade = 0.42,
	})
end

local function clarear(modelo: Model?, cor: Color3, forca: number)
	if not modelo or not modelo.Parent then return end
	local brilho = Instance.new("Highlight")
	brilho.Adornee = modelo
	brilho.FillColor, brilho.OutlineTransparency = cor, 1
	brilho.FillTransparency = 1 - forca * Ajustes.clarao()
	brilho.DepthMode = Enum.HighlightDepthMode.Occluded
	brilho.Parent = pasta
	TweenService:Create(brilho, TweenInfo.new(0.16), { FillTransparency = 1 }):Play()
	Debris:AddItem(brilho, 0.2)
end

local function flutuar(posicao: Vector3, texto: string, cor: Color3, tamanho: number, tempo: number)
	local base = ponto(posicao + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5), tempo + 0.1)
	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromOffset(280, 60)
	placa.AlwaysOnTop = true
	placa.MaxDistance = 90
	placa.Parent = base
	local rotulo = Instance.new("TextLabel")
	rotulo.Size = UDim2.fromScale(1, 1)
	rotulo.BackgroundTransparency = 1
	rotulo.Font = Enum.Font.GothamBlack
	rotulo.Text = texto
	rotulo.TextColor3 = cor
	rotulo.TextSize = tamanho * 1.5
	rotulo.Parent = placa
	local contorno = Instance.new("UIStroke")
	contorno.Color = Color3.fromRGB(34, 20, 14)
	contorno.Thickness = 2.2
	contorno.Parent = rotulo
	TweenService:Create(rotulo, TweenInfo.new(0.13, Enum.EasingStyle.Back), { TextSize = tamanho }):Play()
	TweenService:Create(placa, TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = Vector3.new(0, 2.1, 0),
	}):Play()
	local sumir = TweenInfo.new(tempo * 0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, tempo * 0.6)
	TweenService:Create(rotulo, sumir, { TextTransparency = 1 }):Play()
	TweenService:Create(contorno, sumir, { Transparency = 1 }):Play()
end
Efeitos.flutuar = flutuar

-- Tremor só de posição, curto e proporcional ao golpe.
local tremor = 0
function Efeitos.tremer(forca: number)
	tremor = math.max(tremor, forca * Ajustes.tremor())
end
RunService:BindToRenderStep("TremorDaLuta", Enum.RenderPriority.Camera.Value + 2, function(dt)
	if tremor < 0.01 then return end
	local camera = workspace.CurrentCamera
	local t = os.clock() * 52
	camera.CFrame *= CFrame.new(math.noise(t, 1) * tremor, math.noise(t, 9) * tremor, 0)
	tremor *= math.exp(-13 * dt)
end)

-- Número de vida tirada. O jogador pode preferir a luta sem eles.
local function numerar(posicao: Vector3, texto: string, cor: Color3, tamanho: number, tempo: number)
	if Ajustes.ler("numeros") == "sim" then flutuar(posicao, texto, cor, tamanho, tempo) end
end

-- Respingo do slime. Gotas que saem do corpo e caem.
function Efeitos.gosma(posicao: Vector3, quantos: number, forca: number)
	soltar(posicao, Vector3.yAxis, {
		textura = FUMACA, cor = Color3.fromRGB(96, 158, 74), quantos = quantos, luz = 0,
		tamanho = NumberSequence.new(0.42 * forca, 0.12), vida = NumberRange.new(0.4, 0.8),
		velocidade = NumberRange.new(7 * forca, 15 * forca), abertura = 72, queda = 42, opacidade = 0.95,
	})
end

-- Marca no chão. O preenchimento chega à borda no instante do contato.
type Marca = { base: Part, inicio: number, contato: number, setor: Setor, centro: Vector3, bordas: { Vector3 }, inicios: { Vector3 }, pontas: { Attachment }, feixes: { Beam } }
local marcas: { [Model]: Marca } = {}

function Efeitos.marcar(modelo: Model, origem: CFrame, inicio: number, contato: number, setor: Setor)
	Efeitos.cancelar(modelo)
	local frente = Vector3.new(origem.LookVector.X, 0, origem.LookVector.Z).Unit
	local filtro = RaycastParams.new()
	local ignorar: { Instance } = { pasta }
	for _, p in Players:GetPlayers() do
		if p.Character then table.insert(ignorar, p.Character) end
	end
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do table.insert(ignorar, inimigo) end
	filtro.FilterDescendantsInstances = ignorar
	filtro.RespectCanCollide = true
	local function noChao(p: Vector3): Vector3
		local chao = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -11, 0), filtro)
		return Vector3.new(p.X, if chao then chao.Position.Y + 0.16 else p.Y - 3, p.Z)
	end
	local base = Instance.new("Part")
	base.Name = "Marca de golpe"
	base.Anchored, base.CanCollide, base.CanTouch, base.CanQuery = true, false, false, false
	base.Transparency, base.Size = 1, Vector3.new(0.1, 0.1, 0.1)
	local centro = noChao(origem.Position)
	base.Position = centro
	base.Parent = pasta
	local cor = setor.cor or (if setor.forte then brasa else ambar)
	local function feixe(a: Vector3, b: Vector3, larguraA: number, larguraB: number, opacidade: number): (Beam, Attachment)
		local um, dois = Instance.new("Attachment"), Instance.new("Attachment")
		um.Parent, dois.Parent = base, base
		local direcao = (b - a).Unit
		local giro = CFrame.fromMatrix(Vector3.zero, direcao, direcao:Cross(Vector3.yAxis).Unit)
		um.WorldCFrame, dois.WorldCFrame = giro + a, giro + b
		local f = Instance.new("Beam")
		f.Attachment0, f.Attachment1 = um, dois
		f.Width0, f.Width1 = larguraA, larguraB
		f.Segments, f.FaceCamera, f.LightInfluence, f.LightEmission = 1, false, 0, 0.35
		f.ZOffset = 0.4
		f.Color = ColorSequence.new(cor)
		f.Transparency = NumberSequence.new(1 - opacidade)
		f.Parent = base
		return f, dois
	end
	local marca: Marca = {
		base = base, inicio = inicio, contato = contato, setor = setor, centro = centro, bordas = {}, inicios = {}, pontas = {}, feixes = {},
	}
	local meia = math.rad(setor.angulo)
	local volta = setor.angulo >= 180
	local fatias = if volta then 20 else 8
	local passo = meia * 2 / fatias
	local largura = 2 * setor.alcance * math.tan(passo / 2)
	local anterior: Vector3? = nil
	-- A flecha marca uma faixa reta, da mesma largura que o servidor testa, em trechos que seguem o chão.
	local faixa = setor.largura
	if faixa then
		local TRECHOS = 6
		local lado = frente:Cross(Vector3.yAxis) * faixa
		local function em(n: number, desvio: Vector3): Vector3
			return noChao(origem.Position + frente * setor.alcance * n / TRECHOS + desvio)
		end
		for n = 1, TRECHOS do
			local a, b = em(n - 1, Vector3.zero), em(n, Vector3.zero)
			feixe(a, b, faixa * 2, faixa * 2, 0.2)
			feixe(em(n - 1, lado), em(n, lado), 0.15, 0.15, 0.9)
			feixe(em(n - 1, -lado), em(n, -lado), 0.15, 0.15, 0.9)
			local cheio, ponta = feixe(a, a + (b - a) * 0.02, faixa * 2, faixa * 2, 0.5)
			table.insert(marca.bordas, b)
			table.insert(marca.inicios, a)
			table.insert(marca.pontas, ponta)
			table.insert(marca.feixes, cheio)
		end
	end
	for i = 0, if faixa then -1 else fatias do
		local lado = noChao(centro + CFrame.Angles(0, -meia + passo * i, 0) * frente * setor.alcance)
		if anterior then
			feixe(anterior, lado, 0.15, 0.15, 0.9)
			local meio = noChao(centro + CFrame.Angles(0, -meia + passo * (i - 0.5), 0) * frente * setor.alcance * math.cos(passo / 2))
			feixe(centro, meio, 0, largura, 0.2)
			local cheio, ponta = feixe(centro, centro + (meio - centro) * 0.02, 0, 0, 0.5)
			table.insert(marca.bordas, meio)
			table.insert(marca.pontas, ponta)
			table.insert(marca.feixes, cheio)
		end
		if not volta and (i == 0 or i == fatias) then feixe(centro, lado, 0.15, 0.15, 0.9) end
		anterior = lado
	end
	marcas[modelo] = marca
	if setor.forte then Efeitos.som("Alerta", origem.Position) end
end

-- CHÃO QUEBRADO. Peças só da tela, sem colisão, que afundam e somem depois.
local function pedra(tamanho: Vector3, cor: Color3, material: Enum.Material, vida: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CastShadow = tamanho.Y > 0.3
	p.Size, p.Color, p.Material = tamanho, cor, material
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	Debris:AddItem(p, vida)
	return p
end
local function sorteio(a: number, b: number): number
	return a + (b - a) * math.random()
end
local function tomDePedra(): Color3
	return Color3.fromRGB(122, 112, 98):Lerp(Color3.fromRGB(92, 74, 58), math.random())
end
local function abalar(posicao: Vector3, forca: number, alcance: number)
	local camera = workspace.CurrentCamera
	if camera then Efeitos.tremer(forca * math.clamp(1 - (camera.CFrame.Position - posicao).Magnitude / alcance, 0, 1)) end
end
local function altura(posicao: Vector3): number
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = { workspace.Terrain }
	local chao = workspace:Raycast(posicao + Vector3.new(0, 2, 0), Vector3.new(0, -14, 0), filtro)
	return if chao then chao.Position.Y else posicao.Y - 4
end

-- Rachadura em ziguezague que corre pelo chão a partir de um ponto.
local function rachadura(inicio: Vector3, angulo: number, trechos: number, largura: number, vida: number)
	local p = inicio
	for i = 1, trechos do
		angulo += sorteio(-0.5, 0.5)
		local comprimento = sorteio(1.5, 2.7)
		local rumo = Vector3.new(math.sin(angulo), 0, math.cos(angulo))
		local fim = p + rumo * comprimento
		local risco = pedra(Vector3.new(largura * (1 - (i - 1) / trechos) + 0.08, 0.05, comprimento + 0.25), Color3.fromRGB(26, 20, 17), Enum.Material.Slate, vida + 0.8)
		risco.CFrame = CFrame.lookAlong((p + fim) / 2, rumo)
		task.delay(i * 0.022, function() risco.Parent = pasta end)
		task.delay(vida, function() TweenService:Create(risco, TweenInfo.new(0.7), { Transparency = 1 }):Play() end)
		p = fim
	end
end

-- Laje que salta do chão, inclinada para fora, e depois afunda.
local function levantarLaje(posicao: Vector3, angulo: number, tamanho: Vector3, inclinacao: number, espera: number, vida: number)
	local laje = pedra(tamanho, tomDePedra(), Enum.Material.Slate, vida + 1.2)
	local certo = CFrame.new(posicao) * CFrame.Angles(0, angulo, 0) * CFrame.Angles(math.rad(inclinacao), sorteio(-0.3, 0.3), math.rad(sorteio(-12, 12)))
	laje.CFrame = CFrame.new(posicao - Vector3.new(0, tamanho.Z + 0.5, 0)) * CFrame.Angles(0, angulo, 0)
	task.delay(espera, function()
		laje.Parent = pasta
		TweenService:Create(laje, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = certo }):Play()
	end)
	task.delay(vida, function()
		TweenService:Create(laje, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			CFrame = certo - Vector3.new(0, tamanho.Z + 0.8, 0),
		}):Play()
	end)
end

-- Pedaços que voam, caem e param no chão.
local function estilhacos(centro: Vector3, quantos: number, forca: number)
	local voando = {}
	for _ = 1, quantos do
		local lado = sorteio(0.3, 0.95)
		local p = pedra(Vector3.new(lado, lado * 0.8, lado * 1.1), tomDePedra(), Enum.Material.Slate, 3.2)
		p.CFrame = CFrame.new(centro)
		p.Parent = pasta
		local angulo = sorteio(0, 2 * math.pi)
		local plano = sorteio(6, 17) * forca
		table.insert(voando, {
			p = p, chao = centro.Y + lado * 0.3, v = Vector3.new(math.sin(angulo) * plano, sorteio(18, 36) * forca, math.cos(angulo) * plano),
			giro = Vector3.new(sorteio(-9, 9), sorteio(-9, 9), sorteio(-9, 9)),
		})
	end
	local inicio, ligacao = os.clock(), nil :: RBXScriptConnection?
	ligacao = RunService.PreRender:Connect(function()
		local t = os.clock() - inicio
		local ativo = false
		for _, e in voando do
			local pos = centro + e.v * t - Vector3.new(0, 45 * t * t, 0)
			if pos.Y > e.chao or t < 0.1 then
				ativo = true
				e.p.CFrame = CFrame.new(pos) * CFrame.Angles(e.giro.X * t, e.giro.Y * t, e.giro.Z * t)
			end
		end
		if not ativo or t > 2.5 then
			if ligacao then ligacao:Disconnect() end
			for _, e in voando do TweenService:Create(e.p, TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 1.2), { Transparency = 1 }):Play() end
		end
	end)
end

-- Especial do chefe: cratera no punho, rachaduras em todas as direções e lajes erguidas em anéis.
function Efeitos.quebrarChao(corpo: Vector3, frente: Vector3)
	local rumo = Vector3.new(frente.X, 0, frente.Z).Unit
	local punho = corpo + rumo * 3
	local chao = Vector3.new(punho.X, altura(punho) + 0.2, punho.Z)
	local VIDA = 3.8
	local cratera = pedra(Vector3.new(0.06, 6.5, 6.5), Color3.fromRGB(34, 26, 21), Enum.Material.Slate, VIDA + 0.8)
	cratera.Shape = Enum.PartType.Cylinder
	cratera.CFrame = CFrame.new(chao) * CFrame.Angles(0, 0, math.pi / 2)
	cratera.Parent = pasta
	task.delay(VIDA, function() TweenService:Create(cratera, TweenInfo.new(0.7), { Transparency = 1 }):Play() end)
	for i = 1, 11 do
		rachadura(chao + Vector3.new(0, 0.03, 0), i * 2 * math.pi / 11 + sorteio(-0.2, 0.2), if i % 2 == 0 then 6 else 4, 0.75, VIDA)
	end
	for _, anel in { { 3.6, 9, 1 }, { 7, 12, 0.85 }, { 10.8, 14, 0.62 } } do
		local raio, quantas, escala = anel[1], anel[2], anel[3]
		for i = 1, quantas do
			if math.random() < 0.18 then continue end
			local angulo = (i + sorteio(-0.3, 0.3)) * 2 * math.pi / quantas
			local fora = Vector3.new(math.sin(angulo), 0, math.cos(angulo))
			local p = chao + fora * (raio + sorteio(-0.6, 0.6))
			-- Não nasce por dentro das pernas do chefe.
			if (Vector3.new(p.X - corpo.X, 0, p.Z - corpo.Z)).Magnitude < 2.6 then continue end
			levantarLaje(p, angulo, Vector3.new(sorteio(2, 3.2), sorteio(0.5, 0.8), sorteio(2, 3)) * escala, sorteio(-52, -28), raio * 0.014, VIDA + sorteio(-0.5, 0.4))
			if i % 3 == 0 then task.delay(raio * 0.014, Efeitos.poeira, p + Vector3.new(0, 1, 0), 4, 1.7) end
		end
	end
	estilhacos(chao, 20, 1)
	Efeitos.poeira(chao + Vector3.new(0, 1, 0), 22, 2.6)
	Efeitos.som("Quebra", chao, 0.5)
	Efeitos.som("AcertoForte", chao, 0.5)
	abalar(chao, 1.5, 70)
end

-- Machado cravado: uma fenda reta à frente, com lajes dos dois lados.
function Efeitos.fenda(posicao: Vector3, frente: Vector3)
	local rumo = Vector3.new(frente.X, 0, frente.Z).Unit
	local chao = Vector3.new(posicao.X, altura(posicao) + 0.2, posicao.Z)
	local angulo = math.atan2(rumo.X, rumo.Z)
	rachadura(chao, angulo, 3, 0.7, 2.2)
	rachadura(chao, angulo + 0.6, 2, 0.4, 2.2)
	rachadura(chao, angulo - 0.6, 2, 0.4, 2.2)
	for i = 1, 3 do
		for _, lado in { -1, 1 } do
			local p = chao + rumo * (i * 1.7 - 0.6) + rumo:Cross(Vector3.yAxis) * lado * 0.9
			levantarLaje(p, angulo - lado * math.pi / 2, Vector3.new(1.6, 0.45, 1.3), sorteio(-42, -24), i * 0.03, 2.2)
		end
	end
	estilhacos(chao + rumo, 8, 0.7)
	Efeitos.poeira(chao + Vector3.new(0, 1, 0), 12, 1.6)
	Efeitos.som("AcertoForte", chao, 0.7)
	abalar(chao, 0.7, 50)
end

-- Rugido de entrada: anel de poeira, tom grave e tremor longo.
function Efeitos.rugido(posicao: Vector3)
	Efeitos.som("Alerta", posicao, 0.5)
	for i = 0, 5 do
		task.delay(i * 0.13, abalar, posicao, 0.35, 70)
	end
	for i = 1, 8 do
		Efeitos.poeira(posicao + CFrame.Angles(0, i * math.pi / 4, 0).LookVector * 3, 3, 1.4)
	end
end

function Efeitos.passo(posicao: Vector3)
	Efeitos.poeira(posicao, 4, 0.9)
	abalar(posicao, 0.13, 45)
end

function Efeitos.cancelar(modelo: Model)
	local marca = marcas[modelo]
	if marca then
		marca.base:Destroy()
		marcas[modelo] = nil
	end
end

RunService.PreRender:Connect(function()
	local agora = workspace:GetServerTimeNow()
	for modelo, marca in marcas do
		local t = (agora - marca.inicio) / marca.contato
		if t > 1.08 or not modelo.Parent then
			Efeitos.cancelar(modelo)
			continue
		end
		local fase = math.clamp(t, 0.02, 1)
		local largura = 2 * marca.setor.alcance * math.tan(math.rad(marca.setor.angulo) / #marca.bordas) * fase
		for i, ponta in marca.pontas do
			if marca.setor.largura then
				-- Cada trecho enche depois do anterior, na direção do tiro.
				ponta.WorldPosition = marca.inicios[i]:Lerp(marca.bordas[i], math.clamp(fase * #marca.pontas - i + 1, 0.01, 1))
			else
				ponta.WorldPosition = marca.centro:Lerp(marca.bordas[i], fase)
				marca.feixes[i].Width1 = largura
			end
			if t >= 1 then marca.feixes[i].Color = ColorSequence.new(aco) end
		end
	end
end)

function Efeitos.impacto(tipo: string, posicao: Vector3, dados: Dados)
	local eu = jogador.Character
	local meu = eu ~= nil and (dados.alvo == eu or dados.autor == eu)
	local alto = posicao + Vector3.new(0, 0.6, 0)
	local camera = workspace.CurrentCamera
	local direcao = if camera then -camera.CFrame.LookVector + Vector3.new(0, 0.5, 0) else Vector3.yAxis
	local forca = if dados.forte or dados.critico then 1.4 else 1
	if tipo == "Acerto" then
		faiscas(alto, direcao, aco, if dados.forte then 20 else 12, forca)
		clarear(dados.alvo, Color3.new(1, 1, 1), 0.65)
		Efeitos.som(if dados.forte then "AcertoForte" else "Acerto", alto)
		Efeitos.som("Lamina", alto, if dados.forte then 0.85 else 1.1)
		if dados.forte then Efeitos.poeira(posicao, 7, 1) end
		numerar(alto + Vector3.new(0, 1.3, 0), Catalogo.numero(dados.dano) .. (if dados.critico then "!" else ""),
			if dados.critico then ouro else Color3.fromRGB(255, 246, 226), if dados.critico then 40 elseif dados.forte then 34 else 27, 0.85)
	elseif tipo == "Aparo" then
		faiscas(alto, direcao, ouro, 34, 1.8)
		clarear(dados.alvo, ouro, 0.5)
		Efeitos.som("Aparo", alto)
		flutuar(alto + Vector3.new(0, 1.8, 0), "APARO!", ouro, 34, 1)
	elseif tipo == "Bloqueio" then
		faiscas(alto, direcao, ambar, 15, 1)
		Efeitos.som("Bloqueio", alto)
		flutuar(alto + Vector3.new(0, 1.3, 0), "Bloqueou" .. (if dados.dano > 0 then "  −" .. dados.dano else ""), ambar, 21, 0.9)
	elseif tipo == "Esquiva" then
		flutuar(alto + Vector3.new(0, 1.5, 0), "Esquivou!", jade, 25, 0.9)
	elseif tipo == "Ferida" or tipo == "Quebra" then
		faiscas(alto, direcao, brasa, if dados.forte then 18 else 10, forca)
		clarear(dados.alvo, brasa, 0.6)
		Efeitos.som(if tipo == "Quebra" then "Quebra" elseif dados.forte then "AcertoForte" else "Acerto", alto, 0.86)
		if dados.forte then Efeitos.poeira(posicao, 9, 1.2) end
		numerar(alto + Vector3.new(0, 1.3, 0), "−" .. dados.dano, brasa, if dados.forte then 34 else 27, 0.9)
	elseif tipo == "Derrota" then
		Efeitos.poeira(posicao, 14, 1.5)
		task.delay(0.45, Efeitos.som, "AcertoForte", posicao, 0.75)
	end
	if meu then
		Efeitos.tremer(if tipo == "Aparo" or tipo == "Quebra" then 0.55 elseif tipo == "Esquiva" then 0
			elseif dados.forte or dados.critico then 0.5 elseif tipo == "Ferida" then 0.42 else 0.2)
	end
end

-- Centelhas que voam do inimigo até o jogador depois do crédito no servidor.
function Efeitos.recompensa(posicao: Vector3, ganho: { xp: number, moedas: number })
	if ganho.xp <= 0 and ganho.moedas <= 0 then return end
	for i = 1, 9 do
		local moeda = ganho.moedas > 0 and i % 2 == 0
		local bola = ponto(posicao, 1.8)
		bola.Shape = Enum.PartType.Ball
		bola.Size = Vector3.one * (if moeda then 0.34 else 0.25)
		bola.Material, bola.Transparency = Enum.Material.Neon, 0
		bola.Color = if moeda then ouro else jade
		local salto = posicao + Vector3.new(math.random() * 5 - 2.5, 2.4 + math.random() * 1.6, math.random() * 5 - 2.5)
		task.spawn(function()
			local inicio = os.clock() + i * 0.035
			while bola.Parent do
				local t = os.clock() - inicio
				local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
				if t > 1 or not raiz or not raiz:IsA("BasePart") then break end
				local subida = math.clamp(t / 0.4, 0, 1)
				local p = posicao:Lerp(salto, 1 - (1 - subida) ^ 2)
				if t > 0.4 then p = salto:Lerp(raiz.Position, ((t - 0.4) / 0.6) ^ 2) end
				bola.Position = p
				RunService.PreRender:Wait()
			end
			bola:Destroy()
		end)
	end
	task.delay(1.05, function()
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if not raiz or not raiz:IsA("BasePart") then return end
		Efeitos.som("Recompensa", raiz.Position)
		local partes = {}
		if ganho.xp > 0 then table.insert(partes, "+" .. ganho.xp .. " XP") end
		if ganho.moedas > 0 then table.insert(partes, "+" .. ganho.moedas .. " moedas") end
		flutuar(raiz.Position + Vector3.new(0, 3, 0), table.concat(partes, "   "), ouro, 26, 1.6)
	end)
end

-- Nome e vida acima do inimigo. A faixa clara mostra o que acabou de ser tirado.
local function barra(instancia: Instance)
	if not instancia:IsA("Model") or not instancia:IsDescendantOf(workspace) then return end
	local humanoide = instancia:WaitForChild("Humanoid", 5)
	local cabeca = instancia:WaitForChild("Head", 5)
	if not humanoide or not humanoide:IsA("Humanoid") or not cabeca or not cabeca:IsA("BasePart") then return end
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local placa = Instance.new("BillboardGui")
	placa.Name = "Vida do inimigo"
	placa.Adornee = cabeca
	-- O chefe é maior e tem capacete alto: a placa sobe, cresce e aparece de mais longe.
	local ehChefe = instancia.Name == "Chefe"
	local largura = if ehChefe then 230 else 118
	placa.Size = UDim2.fromOffset(if ehChefe then 300 else 180, 34)
	placa.StudsOffset = Vector3.new(0, if ehChefe then 3.6 else 1.75, 0)
	placa.MaxDistance = if ehChefe then 80 else 48
	placa.Parent = pasta
	local nome = Instance.new("TextLabel")
	nome.Size = UDim2.new(1, 0, 0, 17)
	nome.BackgroundTransparency = 1
	nome.Font = Enum.Font.Merriweather
	nome.TextSize = if ehChefe then 20 else 17
	nome.TextStrokeTransparency = 0.1
	nome.Parent = placa
	-- A cor avisa a diferença de nível: claro, âmbar para mais forte e vermelho para forte demais.
	local nivel = tonumber(instancia:GetAttribute("Nivel")) or 1
	nome.Text = string.format("%s • Nível %d", humanoide.DisplayName, nivel)
	local function comparar()
		local diferenca = nivel - (tonumber(jogador:GetAttribute("Nivel")) or 1)
		nome.TextColor3 = if instancia:GetAttribute("Temido") then Color3.fromRGB(255, 190, 40) elseif diferenca >= 3 then Color3.fromRGB(255, 132, 112)
			elseif diferenca > 0 then Color3.fromRGB(255, 196, 92)
			else Color3.fromRGB(253, 238, 210)
	end
	-- O temido tem nome em ouro vivo, aparece de mais longe e chega com um aviso grave.
	if instancia:GetAttribute("Temido") then
		placa.MaxDistance = 90
		Efeitos.som("Alerta", cabeca.Position, 0.6)
	end
	comparar()
	local escuta = jogador:GetAttributeChangedSignal("Nivel"):Connect(comparar)
	placa.Destroying:Once(function() escuta:Disconnect() end)
	local function faixa(cor: Color3, pai: GuiObject): Frame
		local f = Instance.new("Frame")
		f.BackgroundColor3, f.BorderSizePixel = cor, 0
		f.Size = UDim2.fromScale(1, 1)
		f.Parent = pai
		return f
	end
	local fundo = faixa(Color3.fromRGB(28, 20, 18), nome)
	fundo.Position, fundo.Size = UDim2.new(0.5, -largura / 2, 0, if ehChefe then 21 else 19), UDim2.fromOffset(largura, if ehChefe then 11 else 8)
	local traco = Instance.new("UIStroke")
	traco.Color, traco.Transparency = Color3.fromRGB(196, 150, 88), 0.25
	traco.Parent = fundo
	local perda = faixa(aco, fundo)
	local vida = faixa(Color3.fromRGB(196, 52, 40), fundo)
	local function atualizar()
		local parte = UDim2.fromScale(math.clamp(humanoide.Health / math.max(1, humanoide.MaxHealth), 0, 1), 1)
		vida.Size = parte
		TweenService:Create(perda, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.22), { Size = parte }):Play()
		if humanoide.Health <= 0 then Debris:AddItem(placa, 0.6) end
	end
	local mudou = humanoide.HealthChanged:Connect(atualizar)
	atualizar()
	local sumiu = instancia.Destroying:Once(function() placa:Destroy() end)
	-- O dono da casa deixa de ser inimigo quando a briga acaba.
	local saida: RBXScriptConnection
	saida = CollectionService:GetInstanceRemovedSignal("InimigoVigilia"):Connect(function(quem)
		if quem == instancia then placa:Destroy() end
	end)
	local mudouDeLugar = instancia.AncestryChanged:Connect(function()
		if not instancia:IsDescendantOf(workspace) then placa:Destroy() end
	end)
	placa.Destroying:Once(function()
		for _, c in { mudou, sumiu, saida, mudouDeLugar } do c:Disconnect() end
	end)
	-- O guardião da prova se levanta da pedra.
	if instancia.Name == "Guardião" then
		Efeitos.poeira(cabeca.Position - Vector3.new(0, 3, 0), 20, 2.2)
		Efeitos.som("Quebra", cabeca.Position, 0.7)
	end
end
CollectionService:GetInstanceAddedSignal("InimigoVigilia"):Connect(function(i) task.spawn(barra, i) end)
for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do task.spawn(barra, inimigo) end

return Efeitos
