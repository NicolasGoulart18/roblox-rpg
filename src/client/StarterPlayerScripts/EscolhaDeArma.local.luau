--!strict
-- Primeira entrada: três cartas em 3D, uma por classe. Só apresentação e pedido.
-- O servidor aceita uma única escolha e entrega a arma da classe.
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))
local festaDaClasse = require(script.Parent:WaitForChild("FestaDaClasse"))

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

-- Aparência e raça vêm antes do mapa. Elas abrem por cima desta tela, uma depois da outra.
local function criarPersonagem()
	if jogador:GetAttribute("Raca") or (tonumber(jogador:GetAttribute("Giros")) or 0) < 1 then return end
	-- A prévia copia o corpo: espera ele chegar vestido.
	local limite = os.clock() + 8
	while os.clock() < limite and not (jogador.Character and jogador.Character:FindFirstChild("Traje da costa") and jogador:HasAppearanceLoaded()) do
		task.wait(0.1)
	end
	tela.DisplayOrder = 5
	-- Ninguém anda às cegas, nem quem renascer no meio.
	local function prender(corpo: Model?, preso: boolean)
		local raiz = corpo and corpo:WaitForChild("HumanoidRootPart", 5)
		if raiz and raiz:IsA("BasePart") then raiz.Anchored = preso end
	end
	-- O servidor solta o corpo ao sair do menu. Espera isso chegar, para não soltar depois de prender.
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	local soltar = os.clock() + 2
	while raiz and raiz:IsA("BasePart") and raiz.Anchored and os.clock() < soltar do task.wait() end
	prender(jogador.Character, true)
	local renasceu = jogador.CharacterAdded:Connect(function(corpo) prender(corpo, playerGui:GetAttribute("Criacao") ~= nil) end)
	-- O salão da raça aparece atrás desta tela: a cortina sai enquanto ele está aberto.
	local salao = playerGui:GetAttributeChangedSignal("SalaoAberto"):Connect(function()
		cortina.BackgroundTransparency = if playerGui:GetAttribute("SalaoAberto") then 1 else 0
	end)
	playerGui:SetAttribute("Criacao", "Aparencia")
	while playerGui:GetAttribute("Criacao") do playerGui:GetAttributeChangedSignal("Criacao"):Wait() end
	renasceu:Disconnect()
	salao:Disconnect()
	prender(jogador.Character, false)
	tela.DisplayOrder = 50
end

-- Quem volta ao jogo vai direto para o mapa. A cortina espera o chão ser desenhado.
local function concluir()
	if not game:IsLoaded() then game.Loaded:Wait() end
	criarPersonagem()
	cortina.BackgroundTransparency = 0
	task.wait(1.2)
	playerGui:SetAttribute("EscolhaConcluida", true)
	local t = TweenService:Create(cortina, TweenInfo.new(0.7, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 })
	t:Play()
	t.Completed:Wait()
	tela:Destroy()
end

local rede = ReplicatedStorage:WaitForChild("Vigilia")
local equipamento = rede:WaitForChild("Equipamento") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
while not jogador:GetAttribute("PerfilPronto") do jogador:GetAttributeChangedSignal("PerfilPronto"):Wait() end
-- A tela inicial vem antes e tem a cortina dela. Ao sair, esta volta a cobrir o mapa.
tela.Enabled = false
while not playerGui:GetAttribute("SaiuDoMenu") do playerGui:GetAttributeChangedSignal("SaiuDoMenu"):Wait() end
tela.Enabled = true
if jogador:GetAttribute("ArmaInicial") then
	concluir()
	return
end

local LARGURA, ALTURA = 4.2, 6.2
local ORIGEM = Sala.ORIGEM
local bronze, ouro, tinta = rgb(104, 84, 62), rgb(206, 168, 98), rgb(58, 34, 20)
local metal, pano, couro = Enum.Material.Metal, Enum.Material.Fabric, Enum.Material.Leather
local peca = Sala.peca

local OPCOES = {
	{
		id = "Espada", classe = "guerreiro", nome = "Guerreiro", frase = "Espada e escudo. +10 de vida.\nEspecial: Investida", botao = "Ser guerreiro",
		fundo = rgb(92, 26, 28), lacre = rgb(150, 28, 26), dano = 2, alcance = 1, defesa = 3,
	},
	{
		id = "Arco", classe = "arqueiro", nome = "Arqueiro", frase = "Arco. +5% de dano com arco.\nEspecial: Chuva de flechas", botao = "Ser arqueiro",
		fundo = rgb(26, 62, 44), lacre = rgb(34, 98, 62), dano = 2, alcance = 4, defesa = 1,
	},
	{
		id = "Cajado", classe = "mago", nome = "Mago", frase = "Cajado. +2 de fôlego por segundo.\nEspecial: Bola de fogo", botao = "Ser mago",
		fundo = rgb(34, 36, 82), lacre = rgb(62, 66, 156), dano = 3, alcance = 3, defesa = 1,
	},
}

local cena = Instance.new("Folder")
cena.Name = "Sala das cartas"

local som = Sala.sonoplastia(cena)

Sala.montar(cena)

-- CARTAS
type Carta = {
	dados: typeof(OPCOES[1]), modelo: Model, base: Part, arma: Model, centro: Vector3,
	x: number, y: number, foco: Part, brasas: { Part }, atraso: number, angulo: number, avanco: number, sobe: number, brilho: SpotLight,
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

	local pecas = Catalogo.iniciais[dados.id]
	local arma, centro = mostrador(pecas.arma, if dados.id == "Espada" then 0.56 elseif dados.id == "Cajado" then 0.42 else 0.47)
	arma.Parent = cena
	-- Luz própria: acende na carta em destaque e baixa na outra.
	local foco = peca(cena, "Foco da carta", v(0.2, 0.2, 0.2), cf(), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	foco.Transparency = 1
	local brilho = Instance.new("SpotLight")
	brilho.Face, brilho.Angle, brilho.Range = Enum.NormalId.Front, 52, 16
	brilho.Color, brilho.Brightness, brilho.Parent = rgb(255, 232, 200), 0, foco

	-- Peça de trás do nicho: escudo com a espada, círculo de runas com o cajado, flechas com o arco
	if dados.id == "Espada" then
		local escudo, meio = mostrador(pecas.escudo, 0.62)
		escudo:PivotTo(ORIGEM * cf(0, 1.2, 0.32) * giro(0, 180, 0) * cf(-meio))
		escudo.Parent = modelo
	elseif dados.id == "Cajado" then
		local meio = cf(0, 1.2, 0.16)
		for n = 0, 35 do
			local volta = meio * giro(0, 0, n * 10)
			peca(modelo, "Runa", v(0.245, 0.05, 0.04), volta * cf(0, 1.3, 0), ouro, metal)
			peca(modelo, "Runa", v(0.19, 0.035, 0.04), volta * cf(0, 1.04, 0), ouro, metal)
			if n % 3 == 0 then peca(modelo, "Runa", v(0.11, 0.11, 0.04), volta * cf(0, 1.17, 0) * giro(0, 0, 45), rgb(126, 156, 255), Enum.Material.Neon) end
			-- Dois triângulos cruzados dentro do anel.
			if n % 6 == 0 then peca(modelo, "Runa", v(1.78, 0.035, 0.04), volta * cf(0, 0.51, 0), ouro, metal) end
		end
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
		dados = dados, modelo = modelo, base = base, arma = arma, centro = centro, x = 0, y = 0, foco = foco, brasas = {},
		atraso = (indice - 1) * 0.22, angulo = 180, avanco = 0, sobe = 0, brilho = brilho, botao = botao, virou = false, partes = partes, pose = ORIGEM, sombra = 0,
	}
end

local cartas = {}
for n, opcao in OPCOES do cartas[n] = criarCarta(opcao, n) end
-- Deitado, as três lado a lado. Em pé, duas em cima e uma embaixo, para não ficarem miúdas.
local LADO_A_LADO = { v(-4.85, 0, 0), v(0, 0, 0), v(4.85, 0, 0) }
local EM_PE = { v(-2.45, 4.35, 0), v(2.45, 4.35, 0), v(0, -2.5, 0) }
local emPe: boolean? = nil
local function dispor(agora: boolean)
	if agora == emPe then return end
	emPe = agora
	for n, carta in cartas do
		local p = (if agora then EM_PE else LADO_A_LADO)[n]
		carta.x, carta.y = p.X, p.Y
		carta.foco.CFrame = ORIGEM * CFrame.lookAt(v(p.X, p.Y + 1.5, 9), p)
	end
end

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
local titulo = letreiro("Titulo", "Escolha sua classe", Enum.Font.GrenzeGotisch, 0.075, 0.115, 84)
-- Em pé, o texto da carta fica miúdo. A escolhida ganha a descrição em letra grande.
local descricao = letreiro("Descricao", "", Enum.Font.Garamond, 0.79, 0.085, 26)
local nota = letreiro("Nota", "Dá para trocar depois, no santuário", Enum.Font.Garamond, 0.93, 0.062, 30)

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
	descricao.Text = carta.dados.frase
	mostrarTexto(descricao, true, 0.2)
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
	for n, brasa in carta.brasas do
		local x = (n - (#carta.brasas + 1) / 2) * (LARGURA + 0.3) / #carta.brasas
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
		table.insert(carta.brasas, brasa)
	end
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = rgb(255, 130, 50), 3, 9, carta.brasas[8]
end

local function atualizar(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then return end
	local vista = camera.ViewportSize
	local aspecto = vista.X / math.max(1, vista.Y)
	dispor(aspecto < 1)
	-- A câmera recua até caberem a altura das cartas com os textos e a largura delas.
	local altura = if aspecto < 1 then math.max(21.5, 10.6 / aspecto) else math.max(9.5, 15.6 / aspecto)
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
		local pose = ORIGEM * cf(carta.x, carta.y - (if emPe then 20 else 11) * (1 - chegada) + carta.sobe + balanco, carta.avanco + math.sin(virada * math.pi) * 1.6)
			* giro(0, 180 * (1 - virada) - carta.x * 1.6 * virada, 0) * inclina
		local queima = carta.queima
		if not queima then carta.pose = pose end
		if queima then
			queimar(carta, (agora - queima) / 1.5)
		else
			carta.modelo:PivotTo(pose)
		end
		carta.arma:PivotTo(carta.pose * cf(0, 1.2, 0.95)
			* (if carta.dados.id == "Espada" then giro(0, 0, -14) elseif carta.dados.id == "Cajado" then giro(0, 0, -20) else CFrame.identity)
			* CFrame.Angles(0, agora * 0.9 + carta.x, 0) * cf(-carta.centro))

		-- O botão invisível acompanha a carta na tela, para mouse, toque e controle.
		local a = camera:WorldToViewportPoint((ORIGEM * cf(carta.x - LARGURA / 2, carta.y + ALTURA / 2, 0)).Position)
		local b = camera:WorldToViewportPoint((ORIGEM * cf(carta.x + LARGURA / 2, carta.y - ALTURA / 2, 0)).Position)
		carta.botao.Position = UDim2.fromOffset(a.X, a.Y)
		carta.botao.Size = UDim2.fromOffset(b.X - a.X, b.Y - a.Y)
	end
	local largura = math.min(330, vista.X * 0.8)
	descricao.Visible = vista.Y > vista.X
	local alto = math.clamp(vista.Y * 0.085, 38, 58)
	confirmar.Size, confirmar.TextSize = UDim2.fromOffset(largura, alto), alto * 0.66
end

local apagar: () -> ()
local campoAntes = workspace.CurrentCamera.FieldOfView
local toqueAntes = GuiService.TouchControlsEnabled

local function cair(transparencia: number, tempo: number)
	local t = TweenService:Create(cortina, TweenInfo.new(tempo, Enum.EasingStyle.Sine), { BackgroundTransparency = transparencia })
	t:Play()
	t.Completed:Wait()
end

-- As cartas saem e a sala fica, como fundo da aparência e da raça.
local function guardarCartas()
	RunService:UnbindFromRenderStep("CartasDaVigilia")
	GuiService.SelectedObject = nil
	for _, carta in cartas do
		carta.modelo:Destroy()
		carta.arma:Destroy()
	end
	for _, item in tela:GetChildren() do
		if item ~= cortina then item:Destroy() end
	end
end

local assentar: Tween? = nil -- a luz da sala, que ainda pode estar baixando
local function voltarAoJogo()
	apagar()
	GuiService.TouchControlsEnabled = toqueAntes
	cena:Destroy()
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
	equipamento:FireServer("Escolher", carta.dados.classe)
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
	mostrarTexto(descricao, false, 0.3)
	som("Aco")
	for _, outra in cartas do
		if outra ~= carta then
			acender(outra)
			outra.queima = os.clock()
		end
	end
	task.wait(1.4)
	festaDaClasse(carta.dados.classe, function()
		-- A luz do salão é dele: a da sala para de mudar.
		if assentar then assentar:Cancel() end
		guardarCartas()
	end)
	cortina.BackgroundTransparency = 0
	cair(1, 0.3)
	criarPersonagem()
	cair(0, 0.35)
	voltarAoJogo()
	-- A câmera volta ao mapa com a tela ainda preta, para o chão ser desenhado antes de aparecer.
	task.wait(1.2)
	playerGui:SetAttribute("EscolhaConcluida", true)
	cair(1, 0.7)
	tela:Destroy()
end)

cena.Parent = workspace
-- As velas e os focos levam segundos para clarear uma sala nova, ainda mais com o mapa carregando.
-- Até lá, uma luz de fundo forte mostra as cartas. Ela baixa devagar, sem voltar ao escuro.
local apagarSala = Sala.iluminar()
Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ExposureCompensation = rgb(255, 226, 196), rgb(255, 226, 196), 0.7
apagar = function()
	if assentar then assentar:Cancel() end
	apagarSala()
end
GuiService.TouchControlsEnabled = false
RunService:BindToRenderStep("CartasDaVigilia", Enum.RenderPriority.Camera.Value + 10, atualizar)
pcall(function() ContentProvider:PreloadAsync({ vitrine, cena }) end)
inicio = os.clock()
assentar = TweenService:Create(Lighting, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 3),
	{ Ambient = rgb(104, 94, 84), OutdoorAmbient = rgb(104, 94, 84), ExposureCompensation = 0.1 })
if assentar then assentar:Play() end
cair(1, 0.35)
mostrarTexto(titulo, true, 0.8)
task.wait(1.9)
fase = "Escolha"
mostrarTexto(nota, true, 0.6)
for _, carta in cartas do carta.botao.Interactable = true end
if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = cartas[1].botao end
