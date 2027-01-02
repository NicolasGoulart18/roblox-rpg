--!strict
-- Tela inicial: entrar no mapa, mudar a aparência e abrir as configurações.
-- Só apresentação. O servidor segura o corpo parado até o jogador pedir para entrar.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
playerGui:SetAttribute("MenuAberto", true) -- lido pelo clima, pela aparência e pela escolha de classe

local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local GOTICA, LETRA = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold), Font.fromEnum(Enum.Font.Merriweather)
local LOGO, PLACAS = "rbxassetid://105431929918700", "rbxassetid://133035490541813"
-- As placas vêm numa imagem só, de 1000 por 920. Cada fatia é uma placa com a corrente de cima.
local FATIAS = { viga = { 0, 154 }, principal = { 154, 408 }, primeira = { 408, 570 }, segunda = { 570, 738 }, terceira = { 738, 920 } }

local function tela(nome: string, recuo: Enum.ScreenInsets, ordem: number): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name, g.ScreenInsets, g.DisplayOrder, g.ResetOnSpawn = nome, recuo, ordem, false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = playerGui
	return g
end
local function quadro(pai: Instance, nome: string, cor: Color3): Frame
	local f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BorderSizePixel, f.Parent = nome, cor, 0, pai
	return f
end

-- A tela de carregamento (ReplicatedFirst) cobre a montagem. Sem ela, a cortina cobre.
local carregando = if game:GetService("ReplicatedFirst"):FindFirstChild("Carregamento") then playerGui:WaitForChild("Carregamento", 2) else nil
local frente = tela("MenuCortina", Enum.ScreenInsets.None, 57)
local cortina = quadro(frente, "Cortina", rgb(8, 6, 5))
cortina.Size = UDim2.fromScale(1, 1)
local function etapa(n: number) playerGui:SetAttribute("Carga", n) end

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Cena = require(script.Parent:WaitForChild("CenaDoMenu"))
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Musica = require(script.Parent:WaitForChild("Musica"))
local Objetivo = require(script.Parent:WaitForChild("Objetivo"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))
-- Guarda o brilho normal do mapa antes de a noite chegar.
require(script.Parent:WaitForChild("Brilhos"))

if not game:IsLoaded() then game.Loaded:Wait() end
etapa(1)
while not jogador:GetAttribute("PerfilPronto") do jogador:GetAttributeChangedSignal("PerfilPronto"):Wait() end
etapa(2)
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Menu") :: RemoteEvent
local voltou = jogador:GetAttribute("ArmaInicial") ~= nil
local criado = voltou and jogador:GetAttribute("Raca") ~= nil

-- CENA. Imagens e mapa chegam juntos, atrás do carregamento, com limite de espera.
local imagens = false
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync({ LOGO, PLACAS }) end)
	local outras: { any } = { Catalogo.versoDaCarta, Catalogo.armario, Catalogo.itensDaLoja, ReplicatedStorage:FindFirstChild("Loja do Mercador") }
	for _, r in Catalogo.racas do table.insert(outras, r.carta) end
	pcall(function() ContentProvider:PreloadAsync(outras) end)
	imagens = true
end)
Cena.esperarMapa(8)
etapa(3)
do
	local limite = os.clock() + 6
	local function vestido(): boolean
		local corpo = jogador.Character
		return corpo ~= nil and corpo:FindFirstChild("Traje da costa") ~= nil and jogador:HasAppearanceLoaded()
	end
	while os.clock() < limite and not (imagens and vestido()) do task.wait(0.1) end
	etapa(4)
end
local toqueAntes, escondidos = GuiService.TouchControlsEnabled, {}
GuiService.TouchControlsEnabled, ProximityPromptService.Enabled = false, false
for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
	if StarterGui:GetCoreGuiEnabled(tipo) then
		table.insert(escondidos, tipo)
		StarterGui:SetCoreGuiEnabled(tipo, false)
	end
end
-- Se a cena falhar, o menu segue sem ela. Ninguém fica preso atrás da cortina.
local montou, desmontar = pcall(Cena.montar)
if not montou then
	warn("A cena da tela inicial não montou: " .. tostring(desmontar))
	desmontar = function() end
end

-- SOMBRAS DA BORDA, para os textos lerem bem
local fundo = tela("MenuFundo", Enum.ScreenInsets.None, 4)
local function sombrear(rotacao: number, posicao: UDim2, tamanho: UDim2, forca: number)
	local f = quadro(fundo, "Sombra", rgb(7, 6, 15))
	f.Position, f.Size = posicao, tamanho
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = rotacao, NumberSequence.new(1 - forca, 1), f
end
sombrear(0, UDim2.new(), UDim2.fromScale(0.46, 1), 0.72)
sombrear(180, UDim2.fromScale(0.86, 0), UDim2.fromScale(0.14, 1), 0.45)
sombrear(270, UDim2.fromScale(0, 0.74), UDim2.fromScale(1, 0.26), 0.7)

local gui = tela("MenuInicial", Enum.ScreenInsets.CoreUISafeInsets, 5)
local som = Sala.sonoplastia(gui)
local logo = Instance.new("ImageLabel")
logo.Name, logo.BackgroundTransparency, logo.Image, logo.Parent = "Logo", 1, LOGO, gui
if carregando then logo.ImageTransparency = 1 end -- o nome chega deslizando da tela de carregamento

local function escrever(pai: Instance, nome: string, conteudo: string, fonte: Font, cor: Color3, contorno: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.FontFace, t.TextColor3, t.BackgroundTransparency = nome, conteudo, fonte, cor, 1
	if contorno then
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Transparency, s.Parent = contorno, 1.5, 0.15, t
	end
	t.Parent = pai
	return t
end

-- PLACAS
local placas = Instance.new("Frame")
placas.Name, placas.BackgroundTransparency, placas.Parent = "Placas", 1, gui
type Placa = { botao: ImageButton, texto: TextLabel, letra: number, aumento: UIScale }
local feitas: { Placa } = {}
local function fatia(nome: string, classe: string): GuiObject
	local de, ate = FATIAS[nome][1], FATIAS[nome][2]
	local i = Instance.new(classe) :: any
	i.Name, i.BackgroundTransparency, i.Image = nome, 1, PLACAS
	i.ImageRectOffset, i.ImageRectSize = Vector2.new(0, de), Vector2.new(1000, ate - de)
	i.Position, i.Size = UDim2.fromScale(0, de / 920), UDim2.fromScale(1, (ate - de) / 920)
	i.ImageColor3 = rgb(226, 226, 226)
	i.Parent = placas
	return i
end
local saindo = false
local function placa(nome: string, conteudo: string, centro: number, letra: number, cor: Color3, aoUsar: () -> ()): TextLabel
	local b = fatia(nome, "ImageButton") :: ImageButton
	b.AutoButtonColor = false
	local faixa = FATIAS[nome]
	local t = escrever(b, "Texto", conteudo, GOTICA, cor, rgb(40, 16, 7))
	t.AnchorPoint, t.Position, t.Size = MEIO, UDim2.fromScale(0.5, (centro - faixa[1]) / (faixa[2] - faixa[1])), UDim2.fromScale(0.7, 0.4)
	local aumento = Instance.new("UIScale")
	aumento.Parent = t
	local vazio = Instance.new("Frame")
	vazio.BackgroundTransparency = 1
	b.SelectionImageObject = vazio
	local function destacar(sim: boolean)
		if saindo then return end
		local tempo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(b, tempo, { ImageColor3 = if sim then rgb(255, 255, 255) else rgb(226, 226, 226) }):Play()
		TweenService:Create(aumento, tempo, { Scale = if sim then 1.07 else 1 }):Play()
		if sim then som("Toque") end
	end
	b.MouseEnter:Connect(function() destacar(true) end)
	b.MouseLeave:Connect(function() destacar(false) end)
	b.SelectionGained:Connect(function() destacar(true) end)
	b.SelectionLost:Connect(function() destacar(false) end)
	b.Activated:Connect(function()
		if not saindo and gui.Enabled then aoUsar() end
	end)
	table.insert(feitas, { botao = b, texto = t, letra = letra, aumento = aumento })
	return t
end

local sair: () -> ()
local creme, dourado = rgb(243, 207, 146), rgb(255, 226, 164)
fatia("viga", "ImageLabel")
placa("principal", if voltou then "Continuar" else "Jogar", 238, 102, dourado, function() sair() end)
local onde = escrever(feitas[1].botao, "Onde", if voltou then "Ilha da Vigília · onde você parou" else "Escolha sua classe e entre na ilha", LETRA, rgb(242, 207, 160))
onde.AnchorPoint, onde.Position, onde.Size = MEIO, UDim2.fromScale(0.5, (318 - 154) / 254), UDim2.fromScale(0.74, 0.16)
local function abrir(atributo: string)
	som("Papel")
	playerGui:SetAttribute(atributo, true)
end
if criado then
	placa("primeira", "Personagem", 490, 63, creme, function() abrir("AparenciaAberta") end)
	placa("segunda", "Loja", 652, 63, creme, function() abrir("LojaAberta") end)
	placa("terceira", "Configurações", 816, 60, creme, function() abrir("AjustesAbertos") end)
else
	placa("primeira", "Loja", 490, 63, creme, function() abrir("LojaAberta") end)
	placa("segunda", "Configurações", 652, 63, creme, function() abrir("AjustesAbertos") end)
end
local ALTURA = (if criado then 920 else 738) / 1000 -- das placas à mostra, para cada pixel de largura

-- CARTÃO: quem ele é e quanto falta para a próxima evolução
local cartao: Frame? = nil
local aumentoDoCartao = Instance.new("UIScale")
if criado then
	local c = quadro(gui, "Cartao", rgb(24, 13, 8))
	c.Size, c.BackgroundTransparency, c.AnchorPoint = px(416, 124), 0.12, Vector2.new(1, 1)
	Hud.cantos(c, UDim.new(0, 12))
	Hud.metal(c, 2, rgb(170, 124, 66))
	aumentoDoCartao.Parent = c
	cartao = c
	local roda = quadro(c, "Nivel", rgb(64, 22, 18))
	roda.AnchorPoint, roda.Position, roda.Size = Vector2.new(0, 0.5), dim(0, 20, 0.5, 0), px(78, 78)
	Hud.cantos(roda, UDim.new(0.5, 0))
	local trilho = Hud.metal(roda, 6, rgb(70, 46, 28))
	trilho.Name = "Trilho"
	local nivel = escrever(roda, "Numero", "", GOTICA, dourado)
	nivel.Size, nivel.TextSize, nivel.ZIndex = UDim2.fromScale(1, 1), 36, 5
	local encher = Hud.anel(roda, rgb(255, 207, 116), 6)
	local function linha(nome: string, y: number, tamanho: number, fonte: Font, cor: Color3): TextLabel
		local t = escrever(c, nome, "", fonte, cor)
		t.Position, t.Size, t.TextSize, t.TextXAlignment = px(118, y), dim(1, -134, 0, tamanho + 6), tamanho, Enum.TextXAlignment.Left
		t.TextTruncate = Enum.TextTruncate.AtEnd
		return t
	end
	local grau = linha("Grau", 12, 32, GOTICA, dourado)
	local quem = linha("Quem", 48, 16, LETRA, rgb(222, 196, 152))
	local trilhoDoCaminho = quadro(c, "Caminho", rgb(18, 10, 6))
	trilhoDoCaminho.Position, trilhoDoCaminho.Size = px(118, 76), dim(1, -138, 0, 9)
	Hud.cantos(trilhoDoCaminho, UDim.new(0, 5))
	local cheio = quadro(trilhoDoCaminho, "Cheio", rgb(240, 180, 96))
	cheio.Size = UDim2.fromScale(0, 1)
	Hud.cantos(cheio, UDim.new(0, 5))
	local falta = linha("Falta", 91, 15, LETRA, rgb(232, 201, 143))
	local function contar()
		local id, raca = jogador:GetAttribute("Classe"), jogador:GetAttribute("Raca")
		local n = tonumber(jogador:GetAttribute("Nivel")) or 1
		local de, ate, xp = tonumber(jogador:GetAttribute("XPInicioNivel")) or 0, tonumber(jogador:GetAttribute("XPProximoNivel")) or 0, tonumber(jogador:GetAttribute("XP")) or 0
		nivel.Text, grau.Text = tostring(n), Catalogo.nomeDoGrau(id, tonumber(jogador:GetAttribute("Grau")) or 1)
		if n >= 100 then nivel.TextSize = 30 end
		local classe, povo = Catalogo.classe(id), Catalogo.raca(raca)
		quem.Text = (if classe then classe.nome else "") .. (if povo then " · " .. povo.nome else "")
		encher(if ate > de then (xp - de) / (ate - de) else 1)
		local proxima = Objetivo.evolucao()
		if not proxima then
			cheio.Size, falta.Text = UDim2.fromScale(1, 1), "Última evolução alcançada"
		elseif proxima.pronta then
			cheio.Size, falta.Text = UDim2.fromScale(1, 1), "Prova aberta: " .. proxima.nome
		else
			local niveis = math.max(1, proxima.alvo - proxima.nivel)
			cheio.Size = UDim2.fromScale(proxima.medida, 1)
			falta.Text = string.format(if niveis == 1 then "Falta %d nível para %s" else "Faltam %d níveis para %s", niveis, proxima.nome)
		end
	end
	contar()
	jogador:GetAttributeChangedSignal("Raca"):Connect(contar)
end

-- LUGAR DE CADA COISA
local descida = Instance.new("NumberValue") -- de 1 a 0, as placas descem penduradas
descida.Value = 1
local function arrumar()
	local tam = gui.AbsoluteSize
	local w, h = tam.X, tam.Y
	local lLogo, xLogo, yLogo, lPlacas, xPlacas, yPlacas
	if w < h * 0.85 then
		-- Em pé: o nome em cima, o personagem no meio e as placas embaixo.
		lLogo = math.min(w * 1.18, h * 0.52, 640)
		xLogo, yLogo = w / 2 - 0.4 * lLogo, -0.12 * lLogo
		lPlacas = math.min(w * 0.86, h * 0.46, 500)
		local pe = if cartao then 96 else 24
		xPlacas, yPlacas = (w - lPlacas) / 2, h - pe - lPlacas * ALTURA
	elseif h < 520 then
		lLogo = h * 0.74
		xLogo, yLogo = 4, -0.15 * lLogo
		lPlacas = math.min(h * (if criado then 0.72 else 0.86), w * 0.42)
		xPlacas, yPlacas = 14, h - 4 - lPlacas * ALTURA
	else
		local s = math.min(h / 790, w / 1300)
		lLogo, xLogo, yLogo = 718 * s, 24 * s, -96 * s
		lPlacas, xPlacas, yPlacas = (if criado then 432 else 500) * s, 48 * s, 374 * s + (h - 790 * s) * 0.3
	end
	logo.Position, logo.Size = px(xLogo, yLogo), px(lLogo, lLogo * 0.672)
	placas.Position, placas.Size = px(xPlacas, yPlacas - descida.Value * (yPlacas + lPlacas * 0.95)), px(lPlacas, lPlacas * 0.92)
	local s = lPlacas / 1000
	for _, p in feitas do
		p.texto.TextSize = p.letra * s * 1.25
		local contorno = p.texto:FindFirstChildOfClass("UIStroke")
		if contorno then contorno.Thickness = math.max(1, 3.4 * s) end
	end
	onde.TextSize = math.max(10, 35 * s)
	if cartao then
		-- No celular deitado ele sobe para o céu, longe do personagem e da fogueira.
		local emPe, baixa = w < h * 0.85, h < 520
		aumentoDoCartao.Scale = if emPe then 0.74 elseif baixa then 0.6 else math.clamp(h / 790, 0.8, 1.4)
		cartao.AnchorPoint = Vector2.new(if emPe then 0.5 else 1, if baixa and not emPe then 0 else 1)
		cartao.Position = if emPe then dim(0.5, 0, 1, -6) elseif baixa then dim(1, -12, 0, 6) else dim(1, -46, 1, -30)
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)
descida.Changed:Connect(arrumar)
arrumar()

-- As outras telas abrem por cima. O menu some e volta quando elas fecham.
local function focar()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = feitas[1].botao end
end
local function conferir()
	if saindo then return end
	local livre = not playerGui:GetAttribute("AparenciaAberta") and not playerGui:GetAttribute("AjustesAbertos") and not playerGui:GetAttribute("LojaAberta")
	local antes = gui.Enabled
	gui.Enabled = livre
	if livre and not antes then focar() end
end
local a = playerGui:GetAttributeChangedSignal("AparenciaAberta"):Connect(conferir)
local b = playerGui:GetAttributeChangedSignal("AjustesAbertos"):Connect(conferir)
local c = playerGui:GetAttributeChangedSignal("LojaAberta"):Connect(conferir)

sair = function()
	if saindo then return end
	saindo = true
	a:Disconnect()
	b:Disconnect()
	c:Disconnect()
	GuiService.SelectedObject = nil
	som("Aco")
	Musica.parar()
	TweenService:Create(placas, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Position = placas.Position - px(0, placas.Position.Y.Offset + placas.AbsoluteSize.Y + 80) }):Play()
	local fecha = TweenService:Create(cortina, TweenInfo.new(0.55, Enum.EasingStyle.Sine), { BackgroundTransparency = 0 })
	fecha:Play()
	fecha.Completed:Wait()
	pedido:FireServer("Jogar")
	desmontar()
	playerGui:SetAttribute("MenuAberto", nil)
	GuiService.TouchControlsEnabled, ProximityPromptService.Enabled = toqueAntes, true
	for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
	-- A câmera volta para trás do personagem ainda no escuro, e o chão do cais é desenhado.
	local camera = workspace.CurrentCamera
	local corpo = jogador.Character
	local humanoide = corpo and corpo:FindFirstChildOfClass("Humanoid")
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart")
	if humanoide then camera.CameraSubject = humanoide end
	if raiz and raiz:IsA("BasePart") then
		local alvo = raiz.Position + Vector3.new(0, 1.5, 0)
		camera.CFrame = CFrame.lookAt(alvo - raiz.CFrame.LookVector * 12 + Vector3.new(0, 2, 0), alvo)
		camera.Focus = CFrame.new(alvo)
	end
	camera.CameraType = Enum.CameraType.Custom
	playerGui:SetAttribute("SaiuDoMenu", true)
	task.wait(0.2)
	gui:Destroy()
	fundo:Destroy()
	frente:Destroy()
end

-- ABRIR
for _ = 1, 20 do RunService.PreRender:Wait() end
etapa(5)
if carregando then
	cortina.BackgroundTransparency = 1
	local limite = os.clock() + 8
	while carregando.Parent and not playerGui:GetAttribute("CargaPronta") and os.clock() < limite do task.wait() end
else
	TweenService:Create(cortina, TweenInfo.new(1.1, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
end
Musica.tocar()
task.wait(0.45)
if GuiService.ReducedMotionEnabled then
	descida.Value = 0
else
	TweenService:Create(descida, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Value = 0 }):Play()
end
task.wait(0.9)
logo.ImageTransparency = 0
focar()
