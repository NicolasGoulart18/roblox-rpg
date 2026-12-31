--!strict
-- Primeira entrada: duas cartas em 3D, espada ou arco. Só apresentação e pedido.
-- O servidor aceita uma única escolha e entrega a arma.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local tela = Instance.new("ScreenGui")
tela.Name = "EscolhaDeArma"
tela.ResetOnSpawn = false
tela.ScreenInsets = Enum.ScreenInsets.None
tela.DisplayOrder = 50
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local cortina = Instance.new("Frame")
cortina.Name = "Cortina"
cortina.Size = UDim2.fromScale(1, 1)
cortina.BackgroundColor3 = rgb(8, 6, 5)
cortina.BorderSizePixel = 0
cortina.ZIndex = 20
cortina.Parent = tela
tela.Parent = playerGui

local function concluir()
	playerGui:SetAttribute("EscolhaConcluida", true)
	tela:Destroy()
end

local rede = ReplicatedStorage:WaitForChild("Vigilia")
local equipamento = rede:WaitForChild("Equipamento") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
while jogador:GetAttribute("Nivel") == nil do jogador.AttributeChanged:Wait() end
if jogador:GetAttribute("ArmaInicial") then
	concluir()
	return
end

local LARGURA, ALTURA = 4.2, 6.2
local ORIGEM = cf(0, 3000, 0)
local bronze, ouro, tinta = rgb(104, 84, 62), rgb(206, 168, 98), rgb(58, 34, 20)
local metal, pano, couro = Enum.Material.Metal, Enum.Material.Fabric, Enum.Material.Leather

local OPCOES = {
	{
		id = "Espada", nome = "Espada enferrujada", frase = "Gasta, mas firme de perto.\nVem com um escudo velho.", botao = "Lutar com a espada",
		fundo = rgb(92, 26, 28), lacre = rgb(150, 28, 26), dano = 2, alcance = 1, defesa = 3,
	},
	{
		id = "Arco", nome = "Arco de madeira", frase = "Simples e leve.\nAcerta de longe.", botao = "Lutar com o arco",
		fundo = rgb(26, 62, 44), lacre = rgb(34, 98, 62), dano = 2, alcance = 4, defesa = 1,
	},
}

local cena = Instance.new("Folder")
cena.Name = "Sala das cartas"

local function peca(pai: Instance, nome: string, tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, tamanho, ORIGEM * pose, cor, material
	if forma then p.Shape = forma end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Parent = pai
	return p
end

-- SONS
local saida = Instance.new("AudioDeviceOutput")
saida.Parent = cena
local sons = {
	-- arquivo, volume, velocidade, início e fim em segundos
	Papel = { "rbxassetid://9118835414", 0.8, 1.35, 0.1, 0.9 },
	Toque = { "rbxassetid://9118835414", 0.25, 1.9, 0.1, 0.4 },
	Fogo = { "rbxassetid://9114156391", 0.8, 0.55, 0.1, 1.3 },
	Aco = { "rbxassetid://9119747120", 0.5, 0.85, 0, 0.68 },
}
local tocadores: { [string]: AudioPlayer } = {}
for nome, dados in sons do
	local t = Instance.new("AudioPlayer")
	t.Name, t.Asset, t.Volume, t.PlaybackSpeed = nome, dados[1] :: string, dados[2] :: number, dados[3] :: number
	t.Parent = cena
	local fio = Instance.new("Wire")
	fio.SourceInstance, fio.TargetInstance, fio.Parent = t, saida, t
	tocadores[nome] = t
end
local function som(nome: string)
	local t, dados = tocadores[nome], sons[nome]
	t.Volume = dados[2] :: number
	t.TimePosition = dados[4] :: number
	t:Play()
	task.delay(((dados[5] :: number) - (dados[4] :: number)) / (dados[3] :: number), function()
		if t.Parent then TweenService:Create(t, TweenInfo.new(0.1), { Volume = 0 }):Play() end
	end)
end

-- SALA: parede de pedra, viga e velas
do
	local pedra = rgb(30, 29, 31)
	peca(cena, "Fundo", v(70, 44, 1), cf(0, 0, -7), rgb(14, 13, 14), Enum.Material.Slate)
	local sorte = Random.new(7)
	for linha = -5, 5 do
		for coluna = -7, 7 do
			local largura = 3.5 + sorte:NextNumber(-0.25, 0.25)
			peca(cena, "Pedra", v(largura, 1.85, 0.7 + sorte:NextNumber(0, 0.35)), cf(coluna * 3.7 + (linha % 2) * 1.85, linha * 1.98, -6.4)
				* giro(0, 0, sorte:NextNumber(-0.6, 0.6)), pedra:Lerp(rgb(46, 43, 42), sorte:NextNumber(0, 0.6)), Enum.Material.Slate)
		end
	end
	peca(cena, "Teto", v(70, 1, 50), cf(0, 22, 12), pedra, Enum.Material.Slate)
	peca(cena, "Mesa", v(60, 0.6, 5), cf(0, -5.3, -4), rgb(46, 33, 25), Enum.Material.WoodPlanks)
	peca(cena, "Beira da mesa", v(60, 0.35, 0.3), cf(0, -5.25, -1.4), rgb(34, 24, 18), Enum.Material.Wood)
	for _, x in { -11.5, -8.4, -0.45, 0.6, 8.2, 11.8 } do
		local alta = 1.1 + sorte:NextNumber(0, 1.3)
		local z = -4.6 + sorte:NextNumber(-0.6, 0.6)
		peca(cena, "Castiçal", v(0.22, 1.1, 1.1), cf(x, -4.9, z) * giro(0, 0, 90), bronze, metal, Enum.PartType.Cylinder)
		peca(cena, "Vela", v(alta, 0.5, 0.5), cf(x, -4.8 + alta / 2, z) * giro(0, 0, 90), rgb(222, 203, 164), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local chama = peca(cena, "Chama", v(0.2, 0.42, 0.2), cf(x, -4.55 + alta, z), rgb(255, 178, 84), Enum.Material.Neon, Enum.PartType.Ball)
		chama.CastShadow = false
		local luz = Instance.new("PointLight")
		luz.Color, luz.Brightness, luz.Range, luz.Parent = rgb(255, 170, 100), 1.3, 11, chama
		local fogo = Instance.new("ParticleEmitter")
		fogo.Texture = "rbxasset://textures/particles/fire_main.dds"
		fogo.Color = ColorSequence.new(rgb(255, 214, 140), rgb(255, 120, 40))
		fogo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.34), NumberSequenceKeypoint.new(0.3, 0.42), NumberSequenceKeypoint.new(1, 0) })
		fogo.Transparency, fogo.LightEmission = NumberSequence.new(0.15, 0.9), 0.9
		fogo.Lifetime, fogo.Speed, fogo.Rate = NumberRange.new(0.35, 0.5), NumberRange.new(1.2, 1.7), 26
		fogo.SpreadAngle, fogo.LockedToPart, fogo.Parent = Vector2.new(4, 4), true, chama
	end
	local foco = peca(cena, "Luz das cartas", v(0.2, 0.2, 0.2), CFrame.lookAt(v(0, 5, 13), v(0, 0, 0)), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	foco.Transparency = 1
	local luz = Instance.new("SpotLight")
	luz.Face, luz.Angle, luz.Range, luz.Brightness, luz.Color = Enum.NormalId.Front, 75, 40, 1.7, rgb(255, 240, 222)
	luz.Shadows = true
	luz.Parent = foco
end

-- CARTAS
type Carta = {
	dados: typeof(OPCOES[1]), modelo: Model, base: Part, arma: Model, centro: Vector3,
	x: number, atraso: number, angulo: number, avanco: number, sobe: number, brilho: SpotLight,
	botao: TextButton, virou: boolean, partes: { { parte: BasePart, pose: CFrame, tamanho: Vector3, cor: Color3 } }, queima: number?, pose: CFrame, sombra: number,
}

local function escrever(pai: Instance, conteudo: string, fonte: Enum.Font, tamanho: number, y: number, altura: number, x: number?, largura: number?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x or 0, y), UDim2.fromOffset(largura or 504, altura)
	t.Font, t.TextSize, t.TextColor3, t.Text = fonte, tamanho, tinta, conteudo
	t.TextWrapped = true
	t.Parent = pai
	return t
end

local function mostrador(nome: string, tamanho: number): (Model, Vector3)
	local m = (vitrine:WaitForChild(nome) :: Model):Clone()
	m:PivotTo(CFrame.identity)
	m:ScaleTo(tamanho)
	for _, item in m:GetDescendants() do
		if item:IsA("Beam") then item.Width0, item.Width1 = 0.03, 0.03
		elseif item:IsA("BasePart") then item.CastShadow = false end
	end
	local caixa = m:GetBoundingBox()
	return m, m:GetPivot():PointToObjectSpace(caixa.Position)
end

local function criarCarta(dados: typeof(OPCOES[1]), indice: number): Carta
	local modelo = Instance.new("Model")
	modelo.Name = "Carta " .. dados.nome
	local base = peca(modelo, "Pergaminho", v(LARGURA, ALTURA, 0.12), cf(), rgb(216, 198, 162), Enum.Material.Cardboard)
	modelo.PrimaryPart = base
	peca(modelo, "Verso", v(LARGURA, ALTURA, 0.08), cf(0, 0, -0.1), rgb(66, 28, 24), couro)

	-- Moldura forjada, filete de ouro e cantoneiras
	for _, lado in { -1, 1 } do
		peca(modelo, "Moldura", v(LARGURA + 0.36, 0.2, 0.34), cf(0, lado * (ALTURA / 2 + 0.02), 0), bronze, metal)
		peca(modelo, "Moldura", v(0.2, ALTURA + 0.2, 0.34), cf(lado * (LARGURA / 2 + 0.02), 0, 0), bronze, metal)
		for _, face in { 0.075, -0.155 } do
			peca(modelo, "Filete", v(LARGURA - 0.42, 0.045, 0.05), cf(0, lado * (ALTURA / 2 - 0.23), face), ouro, metal)
			peca(modelo, "Filete", v(0.045, ALTURA - 0.42, 0.05), cf(lado * (LARGURA / 2 - 0.23), 0, face), ouro, metal)
		end
		for _, cima in { -1, 1 } do
			local canto = cf(lado * LARGURA / 2, cima * ALTURA / 2, 0)
			peca(modelo, "Cantoneira", v(0.62, 0.62, 0.42), canto * giro(0, 0, 45), bronze, metal)
			peca(modelo, "Cravo", v(0.3, 0.3, 0.52), canto * giro(0, 0, 45), ouro, metal)
		end
	end

	-- Verso: rosa dos ventos da Vigília
	peca(modelo, "Rosa", v(1.7, 1.7, 0.06), cf(0, 0, -0.17) * giro(0, 0, 45), ouro, metal)
	peca(modelo, "Rosa", v(1.5, 1.5, 0.06), cf(0, 0, -0.19) * giro(0, 0, 45), rgb(66, 28, 24), couro)
	for n = 0, 3 do
		peca(modelo, "Agulha", v(0.36, 0.36, 0.06), cf(0, 0, -0.21) * giro(0, 0, n * 90) * cf(0, 1.62, 0) * giro(0, 0, 45), ouro, metal)
		peca(modelo, "Agulha", v(0.1, 1.3, 0.06), cf(0, 0, -0.22) * giro(0, 0, n * 90) * cf(0, 0.65, 0), ouro, metal)
	end

	-- Nicho da arma
	peca(modelo, "Nicho", v(3.36, 2.95, 0.05), cf(0, 1.2, 0.07), dados.fundo, pano)
	for _, lado in { -1, 1 } do
		peca(modelo, "Friso", v(3.46, 0.07, 0.1), cf(0, 1.2 + lado * 1.475, 0.09), bronze, metal)
		peca(modelo, "Friso", v(0.07, 2.95, 0.1), cf(lado * 1.7, 1.2, 0.09), bronze, metal)
	end

	-- Lacre de cera
	peca(modelo, "Lacre", v(0.2, 0.86, 0.86), cf(0, -ALTURA / 2 + 0.02, 0.2) * giro(0, 90, 0), dados.lacre, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).Reflectance = 0.06
	peca(modelo, "Lacre", v(0.24, 0.62, 0.62), cf(0, -ALTURA / 2 + 0.02, 0.21) * giro(0, 90, 0), dados.lacre:Lerp(Color3.new(), 0.22), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	peca(modelo, "Sinete", v(0.24, 0.24, 0.06), cf(0, -ALTURA / 2 + 0.02, 0.34) * giro(0, 0, 45), dados.lacre:Lerp(Color3.new(1, 1, 1), 0.15), Enum.Material.SmoothPlastic)

	local folha = Instance.new("SurfaceGui")
	folha.Face = Enum.NormalId.Back
	folha.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	folha.PixelsPerStud = 120
	folha.LightInfluence, folha.ClipsDescendants = 0.75, true
	folha.Parent = base
	escrever(folha, dados.nome, Enum.Font.GrenzeGotisch, 60, 398, 70)
	escrever(folha, dados.frase, Enum.Font.Garamond, 36, 462, 92)
	for n, linha in { { "Dano", dados.dano }, { "Alcance", dados.alcance }, { "Defesa", dados.defesa } } do
		local y = 554 + (n - 1) * 36
		escrever(folha, linha[1] :: string, Enum.Font.Garamond, 38, y, 34, 74, 160).TextXAlignment = Enum.TextXAlignment.Left
		for ponto = 1, 5 do
			local losango = Instance.new("Frame")
			losango.AnchorPoint = Vector2.new(0.5, 0.5)
			losango.Position, losango.Size, losango.Rotation = UDim2.fromOffset(244 + ponto * 35, y + 18), UDim2.fromOffset(18, 18), 45
			losango.BackgroundColor3 = dados.lacre
			losango.BackgroundTransparency = if ponto <= linha[2] :: number then 0 else 1
			losango.BorderSizePixel = 0
			local risco = Instance.new("UIStroke")
			risco.Color, risco.Thickness, risco.Parent = tinta, 2, losango
			losango.Parent = folha
		end
	end

	local arma, centro = mostrador(dados.id, if dados.id == "Espada" then 0.56 else 0.47)
	arma.Parent = cena
	-- Luz própria: acende na carta em destaque e baixa na outra.
	local x = if indice == 1 then -2.75 else 2.75
	local foco = peca(cena, "Foco da carta", v(0.2, 0.2, 0.2), CFrame.lookAt(v(x, 1.5, 9), v(x, 0, 0)), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	foco.Transparency = 1
	local brilho = Instance.new("SpotLight")
	brilho.Face, brilho.Angle, brilho.Range = Enum.NormalId.Front, 52, 16
	brilho.Color, brilho.Brightness, brilho.Parent = rgb(255, 232, 200), 0, foco

	-- Peça de trás do nicho: escudo com a espada, flecha com o arco
	if dados.id == "Espada" then
		local escudo, meio = mostrador("Escudo", 0.62)
		escudo:PivotTo(ORIGEM * cf(0, 1.2, 0.32) * giro(0, 180, 0) * cf(-meio))
		escudo.Parent = modelo
	else
		for _, lado in { -1, 1 } do
			local flecha = (ReplicatedStorage:WaitForChild("Flecha da Vigília") :: Model):Clone()
			flecha:PivotTo(CFrame.identity)
			flecha:ScaleTo(0.78)
			for _, item in flecha:GetDescendants() do
				if item:IsA("BasePart") then item.Anchored = true end
			end
			local caixa = flecha:GetBoundingBox()
			local haste = CFrame.lookAt(Vector3.zero, Vector3.yAxis, Vector3.zAxis)
			local encaixe = (flecha:GetAttribute("Origem") :: CFrame).Rotation
			flecha:PivotTo(ORIGEM * cf(0, 1.2, 0.18 + lado * 0.04) * giro(0, 0, lado * 32) * haste * encaixe:Inverse()
				* cf(-flecha:GetPivot():PointToObjectSpace(caixa.Position)))
			flecha.Parent = modelo
		end
	end

	local partes = {}
	for _, item in modelo:GetDescendants() do
		if item:IsA("BasePart") then
			item.CanCollide, item.CanQuery, item.CanTouch, item.Anchored = false, false, false, true
			-- Sem sombra própria, a luz suave não escurece a carta que se aproxima.
			item.CastShadow = false
			table.insert(partes, { parte = item, pose = ORIGEM:ToObjectSpace(item.CFrame), tamanho = item.Size, cor = item.Color })
		end
	end
	modelo.Parent = cena

	local botao = Instance.new("TextButton")
	botao.Name = "Carta" .. dados.id
	botao.Text, botao.BackgroundTransparency = "", 1
	botao.SelectionOrder = indice
	botao.Interactable = false
	-- O destaque é a própria carta que sobe.
	local vazio = Instance.new("Frame")
	vazio.BackgroundTransparency = 1
	botao.SelectionImageObject = vazio
	botao.Parent = tela
	return {
		dados = dados, modelo = modelo, base = base, arma = arma, centro = centro, x = x,
		atraso = (indice - 1) * 0.3, angulo = 180, avanco = 0, sobe = 0, brilho = brilho, botao = botao, virou = false, partes = partes, pose = ORIGEM, sombra = 0,
	}
end

local cartas = { criarCarta(OPCOES[1], 1), criarCarta(OPCOES[2], 2) }

-- TEXTOS DA TELA
local function letreiro(nome: string, conteudo: string, fonte: Enum.Font, y: number, altura: number, maximo: number): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.Font = nome, conteudo, fonte
	t.AnchorPoint, t.Position, t.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, y), UDim2.fromScale(0.94, altura)
	t.BackgroundTransparency, t.TextColor3, t.TextTransparency = 1, rgb(243, 214, 158), 1
	t.TextScaled = true
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize, limite.Parent = maximo, t
	local sombra = Instance.new("UIStroke")
	sombra.Color, sombra.Thickness, sombra.Transparency, sombra.Parent = rgb(20, 10, 6), 2, 1, t
	t.Parent = tela
	return t
end
local titulo = letreiro("Titulo", "Escolha sua arma", Enum.Font.GrenzeGotisch, 0.075, 0.115, 84)
local nota = letreiro("Nota", "É só o começo. Armas melhores virão depois", Enum.Font.Garamond, 0.93, 0.062, 30)

local confirmar = Instance.new("TextButton")
confirmar.Name = "Confirmar"
confirmar.AnchorPoint, confirmar.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.925)
confirmar.Size = UDim2.fromOffset(330, 54)
confirmar.BackgroundColor3, confirmar.TextColor3 = rgb(96, 34, 26), rgb(250, 226, 178)
confirmar.Font, confirmar.TextSize = Enum.Font.GrenzeGotisch, 34
confirmar.AutoButtonColor, confirmar.Visible = true, false
do
	local raio = Instance.new("UICorner")
	raio.CornerRadius, raio.Parent = UDim.new(0, 4), confirmar
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode, linha.Color, linha.Thickness, linha.Parent = Enum.ApplyStrokeMode.Border, ouro, 2.5, confirmar
	local luz = Instance.new("UIGradient")
	luz.Color, luz.Rotation, luz.Parent = ColorSequence.new(rgb(255, 255, 255), rgb(205, 190, 184)), 90, confirmar
end
confirmar.Parent = tela

local function mostrarTexto(t: TextLabel, visivel: boolean, tempo: number)
	TweenService:Create(t, TweenInfo.new(tempo), { TextTransparency = if visivel then 0 else 1 }):Play()
	local s = t:FindFirstChildOfClass("UIStroke")
	if s then TweenService:Create(s, TweenInfo.new(tempo), { Transparency = if visivel then 0.35 else 1 }):Play() end
end

-- ESTADO
local fase: "Entrada" | "Escolha" | "Envio" | "Final" = "Entrada"
local destaque: Carta?, escolhida: Carta? = nil, nil
local inicio = math.huge
local CAMPO = 40

local function selecionar(carta: Carta)
	if fase ~= "Escolha" or escolhida == carta then return end
	escolhida = carta
	som("Papel")
	nota.Visible = false
	confirmar.Text = carta.dados.botao
	confirmar.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = confirmar end
end

for _, carta in cartas do
	local function focar()
		if destaque ~= carta and fase == "Escolha" then som("Toque") end
		destaque = carta
	end
	local function soltar()
		if destaque == carta then destaque = nil end
	end
	carta.botao.MouseEnter:Connect(focar)
	carta.botao.MouseLeave:Connect(soltar)
	carta.botao.SelectionGained:Connect(focar)
	carta.botao.SelectionLost:Connect(soltar)
	carta.botao.Activated:Connect(function() selecionar(carta) end)
end

-- Fogo que sobe pela carta recusada. As peças abaixo da linha somem.
local brasas: { Part } = {}
local function queimar(carta: Carta, u: number)
	local linha = -ALTURA / 2 - 0.5 + (ALTURA + 1) * u
	-- Encolher o pergaminho desloca o pivô do modelo. A pose guardada segura a carta no lugar.
	local centro = carta.pose
	for _, item in carta.partes do
		local meia = item.tamanho.Y / 2
		local y = item.pose.Y
		if item.parte:IsA("MeshPart") then
			item.parte.Transparency = suave((u - 0.3) / 0.35)
		elseif item.pose.Z < -0.12 then
			item.parte.Transparency = 1 -- enfeites do verso
		elseif item.tamanho.Y > 1.5 and math.abs(item.pose.UpVector.Y) > 0.99 then
			local topo, baixo = y + meia, math.max(y - meia, linha)
			if topo - baixo < 0.05 then
				item.parte.Transparency = 1
				local folha = item.parte:FindFirstChildOfClass("SurfaceGui")
				if folha then folha.Enabled = false end
			else
				item.parte.Size = v(item.tamanho.X, topo - baixo, item.tamanho.Z)
				item.parte.CFrame = centro * cf(item.pose.X, (topo + baixo) / 2, item.pose.Z) * item.pose.Rotation
			end
		elseif y < linha then
			item.parte.Transparency = 1
		end
	end
	for n, brasa in brasas do
		local x = (n - (#brasas + 1) / 2) * (LARGURA + 0.3) / #brasas
		local onda = math.noise(n * 0.7, u * 9) * 0.35
		brasa.CFrame = centro * cf(x, math.clamp(linha + onda, -ALTURA / 2, ALTURA / 2), 0.08)
		brasa.Transparency = if u > 0.94 or u < 0.05 then 1 else 0
	end
	for _, item in carta.arma:GetDescendants() do
		if item:IsA("BasePart") and item.Name ~= "Eixo da pega" then
			item.Transparency = suave((u - 0.3) / 0.35)
		elseif item:IsA("Beam") then
			item.Enabled = u < 0.4
		end
	end
end

local function acender(carta: Carta)
	som("Fogo")
	for n = 1, 16 do
		local brasa = peca(cena, "Brasa", v(LARGURA / 15, 0.13 + math.random() * 0.16, 0.24), cf(), rgb(255, 116, 32), Enum.Material.Neon)
		brasa.CastShadow = false
		if n % 2 == 0 then
			local fogo = Instance.new("ParticleEmitter")
			fogo.Texture = "rbxasset://textures/particles/fire_main.dds"
			fogo.Color = ColorSequence.new(rgb(255, 190, 92), rgb(214, 62, 18))
			fogo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 0) })
			fogo.Transparency = NumberSequence.new(0.2, 1)
			fogo.Lifetime, fogo.Speed, fogo.Rate = NumberRange.new(0.35, 0.65), NumberRange.new(1.4, 3), 34
			fogo.Rotation, fogo.LightEmission, fogo.EmissionDirection = NumberRange.new(0, 360), 0.85, Enum.NormalId.Top
			fogo.SpreadAngle = Vector2.new(18, 18)
			fogo.Parent = brasa
			local cinza = Instance.new("ParticleEmitter")
			cinza.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			cinza.Color = ColorSequence.new(rgb(255, 150, 60))
			cinza.Size, cinza.Transparency = NumberSequence.new(0.12, 0), NumberSequence.new(0, 1)
			cinza.Lifetime, cinza.Speed, cinza.Rate = NumberRange.new(0.8, 1.5), NumberRange.new(2, 5), 9
			cinza.SpreadAngle, cinza.LightEmission = Vector2.new(40, 40), 1
			cinza.Parent = brasa
		end
		table.insert(brasas, brasa)
	end
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = rgb(255, 130, 50), 3, 9, brasas[8]
end

local function atualizar(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then return end
	local vista = camera.ViewportSize
	local aspecto = vista.X / math.max(1, vista.Y)
	-- A câmera recua até caberem a altura das cartas com os textos e a largura das duas.
	local altura = math.max(9.5, 12.4 / aspecto)
	local distancia = altura / 2 / math.tan(math.rad(CAMPO / 2))
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CAMPO
	camera.CFrame = ORIGEM * cf(0, 0, distancia)

	local agora = os.clock()
	local t = agora - inicio
	local suavizar = 1 - math.exp(-dt * 10)
	local rato = UserInputService:GetMouseLocation()
	for _, carta in cartas do
		local s = t - 0.35 - carta.atraso
		local chegada = 1 - (1 - math.clamp(s / 0.8, 0, 1)) ^ 3
		local virada = suave((s - 0.95) / 0.75)
		if virada > 0 and not carta.virou then
			carta.virou = true
			som("Papel")
		end
		local alvoAvanco, alvoSobe = 0, 0
		if escolhida == carta then
			alvoAvanco, alvoSobe = 1.1, 0.08
		elseif destaque == carta and fase == "Escolha" then
			alvoAvanco, alvoSobe = 0.7, 0.12
		elseif escolhida then
			alvoAvanco = -0.9
		end
		carta.avanco += (alvoAvanco - carta.avanco) * suavizar
		carta.sobe += (alvoSobe - carta.sobe) * suavizar
		-- A carta não escolhida perde cor para a outra se destacar.
		local alvoSombra = if escolhida and escolhida ~= carta then 0.55 else 0
		if math.abs(alvoSombra - carta.sombra) > 0.004 then
			carta.sombra += (alvoSombra - carta.sombra) * suavizar
			for _, item in carta.partes do item.parte.Color = item.cor:Lerp(Color3.new(), carta.sombra) end
		end
		carta.brilho.Brightness = math.clamp(1 + carta.avanco * 1.7, 0, 3) * virada
		local inclina = CFrame.identity
		if destaque == carta and fase == "Escolha" and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			local b = carta.botao
			local px = math.clamp((rato.X - b.AbsolutePosition.X) / math.max(1, b.AbsoluteSize.X) - 0.5, -0.5, 0.5)
			inclina = giro(0, px * 14, 0)
		end
		local balanco = math.sin(agora * 1.3 + carta.x) * 0.05
		local pose = ORIGEM * cf(carta.x, -11 * (1 - chegada) + carta.sobe + balanco, carta.avanco + math.sin(virada * math.pi) * 1.6)
			* giro(0, 180 * (1 - virada) - carta.x * 1.6 * virada, 0) * inclina
		local queima = carta.queima
		if not queima then carta.pose = pose end
		if queima then
			queimar(carta, (agora - queima) / 1.5)
		else
			carta.modelo:PivotTo(pose)
		end
		carta.arma:PivotTo(carta.pose * cf(0, 1.2, 0.95)
			* (if carta.dados.id == "Espada" then giro(0, 0, -14) else CFrame.identity)
			* CFrame.Angles(0, agora * 0.9 + carta.x, 0) * cf(-carta.centro))

		-- O botão invisível acompanha a carta na tela, para mouse, toque e controle.
		local a = camera:WorldToViewportPoint((ORIGEM * cf(carta.x - LARGURA / 2, ALTURA / 2, 0)).Position)
		local b = camera:WorldToViewportPoint((ORIGEM * cf(carta.x + LARGURA / 2, -ALTURA / 2, 0)).Position)
		carta.botao.Position = UDim2.fromOffset(a.X, a.Y)
		carta.botao.Size = UDim2.fromOffset(b.X - a.X, b.Y - a.Y)
	end
	local largura = math.min(330, vista.X * 0.8)
	local alto = math.clamp(vista.Y * 0.085, 38, 58)
	confirmar.Size, confirmar.TextSize = UDim2.fromOffset(largura, alto), alto * 0.66
end

-- LUZ local da sala, devolvida ao fim
local LUZ = {
	Ambient = rgb(44, 42, 44), OutdoorAmbient = rgb(44, 42, 44), Brightness = 0, ExposureCompensation = 0.1,
	EnvironmentDiffuseScale = 0.1, EnvironmentSpecularScale = 0.35,
}
local antes: { [string]: any } = {}
for nome in LUZ do antes[nome] = (Lighting :: any)[nome] end
local campoAntes = workspace.CurrentCamera.FieldOfView
local toqueAntes = GuiService.TouchControlsEnabled

local function cair(transparencia: number, tempo: number)
	local t = TweenService:Create(cortina, TweenInfo.new(tempo, Enum.EasingStyle.Sine), { BackgroundTransparency = transparencia })
	t:Play()
	t.Completed:Wait()
end

local function voltarAoJogo()
	RunService:UnbindFromRenderStep("CartasDaVigilia")
	for nome, valor in antes do (Lighting :: any)[nome] = valor end
	GuiService.TouchControlsEnabled = toqueAntes
	GuiService.SelectedObject = nil
	cena:Destroy()
	for _, item in tela:GetChildren() do
		if item ~= cortina then item:Destroy() end
	end
	local camera = workspace.CurrentCamera
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	camera.FieldOfView = campoAntes
	if humanoide then camera.CameraSubject = humanoide end
	if raiz and raiz:IsA("BasePart") then
		local alvo = raiz.Position + v(0, 1.5, 0)
		camera.CFrame = CFrame.lookAt(alvo - raiz.CFrame.LookVector * 12 + v(0, 2, 0), alvo)
		camera.Focus = cf(alvo)
	end
	camera.CameraType = Enum.CameraType.Custom
end

confirmar.Activated:Connect(function()
	local carta = escolhida
	if fase ~= "Escolha" or not carta then return end
	fase = "Envio"
	confirmar.Interactable = false
	equipamento:FireServer("Escolher", carta.dados.id)
	local limite = os.clock() + 4
	while not jogador:GetAttribute("ArmaInicial") and os.clock() < limite do task.wait() end
	if not jogador:GetAttribute("ArmaInicial") then
		fase = "Escolha"
		confirmar.Interactable = true
		confirmar.Text = "Tentar de novo"
		return
	end
	fase = "Final"
	confirmar.Visible = false
	mostrarTexto(titulo, false, 0.4)
	som("Aco")
	for _, outra in cartas do
		if outra ~= carta then
			acender(outra)
			outra.queima = os.clock()
		end
	end
	task.wait(1.9)
	cair(0, 0.45)
	voltarAoJogo()
	task.wait(0.15)
	playerGui:SetAttribute("EscolhaConcluida", true)
	cair(1, 0.7)
	tela:Destroy()
end)

cena.Parent = workspace
for nome, valor in LUZ do (Lighting :: any)[nome] = valor end
GuiService.TouchControlsEnabled = false
RunService:BindToRenderStep("CartasDaVigilia", Enum.RenderPriority.Camera.Value + 10, atualizar)
pcall(function() ContentProvider:PreloadAsync({ vitrine, cena }) end)
inicio = os.clock()
cair(1, 0.6)
mostrarTexto(titulo, true, 0.8)
task.wait(1.9)
fase = "Escolha"
mostrarTexto(nota, true, 0.6)
for _, carta in cartas do carta.botao.Interactable = true end
if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = cartas[1].botao end
