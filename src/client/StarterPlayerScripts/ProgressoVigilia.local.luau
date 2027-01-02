--!strict
-- Painel do jogador: nível, vida, fôlego, experiência, bolsa e a missão em curso.
-- Só mostra o que o servidor publica.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Objetivo = require(script.Parent:WaitForChild("Objetivo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local losango = Pecas.losango
local C = Hud.cores
local RONDA, CARGA, CHEFE = Catalogo.missoes.vigilia, Catalogo.missoes.carga, Catalogo.missoes.chefe
local JADE = Color3.fromRGB(150, 226, 184)

local gui = Instance.new("ScreenGui")
gui.Name = "ProgressoVigilia"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ESTADO DO JOGADOR: medalhão com anel de experiência, duas barras finas e a bolsa.
local estado = Pecas.quadro(gui, "Estado", C.fundo)
estado.BackgroundTransparency = 1
local medalha = Pecas.quadro(estado, "Medalhao", C.fundo)
medalha.BackgroundTransparency = 0.2
Hud.cantos(medalha, UDim.new(0.5, 0))
local aro = Instance.new("UIStroke")
aro.Color, aro.Thickness, aro.Transparency, aro.Parent = rgb(10, 8, 8), 4, 0.35, medalha
local encherXP = Hud.anel(medalha, C.ouro, 4)
local nivel = Hud.texto(medalha, "Nivel", "1", Enum.Font.GrenzeGotisch, 34, C.creme)
nivel.Size, nivel.Position, nivel.ZIndex = UDim2.fromScale(1, 1), px(0, -1), 5

type Medidor = { trilho: Frame, cheio: Frame, perda: Frame, valor: TextLabel }
local function medidor(nome: string, cor: Color3): Medidor
	local trilho, cheio, perda = Hud.barra(estado, nome, cor)
	local valor = Hud.texto(trilho, "Valor", "", Enum.Font.GothamBold, 11, C.creme)
	valor.Size, valor.ZIndex = UDim2.fromScale(1, 1), 3
	return { trilho = trilho, cheio = cheio, perda = perda, valor = valor }
end
local vida = medidor("Vida", C.vida)
local folego = medidor("Fôlego", C.folego)
folego.valor.Visible = false

local function encher(m: Medidor, atual: number, maximo: number)
	local tamanho = UDim2.fromScale(if maximo > 0 then math.clamp(atual / maximo, 0, 1) else 0, 1)
	TweenService:Create(m.cheio, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Size = tamanho }):Play()
	-- A faixa clara espera um pouco e desce: mostra quanto se perdeu.
	TweenService:Create(m.perda, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = tamanho }):Play()
	m.valor.Text = string.format("%d / %d", math.ceil(atual), math.ceil(maximo))
end

local iconeMoeda = Pecas.quadro(estado, "Moeda", C.fundo)
iconeMoeda.BackgroundTransparency = 1
Pecas.desenharGlifo(iconeMoeda, "Moeda", rgb(236, 188, 88), 0, 1)
local moedas = Hud.texto(estado, "Moedas", "0", Enum.Font.GothamBold, 13, rgb(246, 214, 146))
local iconeDiamante = losango(estado, UDim2.new(), 9, rgb(96, 188, 206))
iconeDiamante.Name = "Diamante"
Pecas.traco(iconeDiamante, rgb(206, 240, 246), 1)
local diamantes = Hud.texto(estado, "Diamantes", "0", Enum.Font.GothamBold, 13, rgb(176, 228, 238))
-- Quanto falta para o nível, em número. Os diamantes só aparecem para quem tiver algum.
local experiencia = Hud.texto(estado, "Experiencia", "", Enum.Font.GothamBold, 13, JADE)
experiencia.TextXAlignment = Enum.TextXAlignment.Left
moedas.TextXAlignment, diamantes.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left

-- MISSÃO: só texto, encostado à direita, sob a bússola.
local missao = Pecas.quadro(gui, "Missao", C.fundo)
-- Um véu escuro que some para a esquerda, para ler o texto sobre as folhas.
missao.BackgroundTransparency, missao.AutomaticSize = 0.3, Enum.AutomaticSize.Y
local veu = Instance.new("UIGradient")
veu.Transparency, veu.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.25), NumberSequenceKeypoint.new(1, 0) }), missao
local titulo = Hud.texto(missao, "Titulo", RONDA.titulo, Enum.Font.GrenzeGotisch, 23, C.ouro)
local objetivo = Hud.texto(missao, "Objetivo", "", Enum.Font.Merriweather, 14, C.creme)
titulo.TextXAlignment, objetivo.TextXAlignment = Enum.TextXAlignment.Right, Enum.TextXAlignment.Right
objetivo.TextWrapped, objetivo.TextYAlignment = true, Enum.TextYAlignment.Top
-- O texto cresce para baixo e empurra as marcas.
objetivo.AutomaticSize = Enum.AutomaticSize.Y
local coluna = Instance.new("UIListLayout")
coluna.SortOrder, coluna.Padding, coluna.Parent = Enum.SortOrder.LayoutOrder, UDim.new(0, 4), missao
titulo.LayoutOrder, objetivo.LayoutOrder = 1, 2
-- Um losango por inimigo. Cada vitória pinta o seu.
local marcador = Pecas.quadro(missao, "Marcas", C.fundo)
marcador.BackgroundTransparency, marcador.LayoutOrder = 1, 3
-- O caminho até o nível pedido e, por último, o que se ganha com isso.
local caminho, caminhoCheio = Pecas.barra(missao, "CaminhoDoNivel", JADE)
caminho.LayoutOrder, caminho.Visible = 4, false
local depois = Hud.texto(missao, "Depois", "", Enum.Font.Merriweather, 13, JADE)
depois.TextXAlignment, depois.TextYAlignment = Enum.TextXAlignment.Right, Enum.TextYAlignment.Top
depois.TextWrapped, depois.AutomaticSize, depois.LayoutOrder = true, Enum.AutomaticSize.Y, 5
-- Objetivo novo: o texto acende e volta à cor normal.
local function piscar()
	for texto, cor in { [titulo] = C.ouro, [objetivo] = C.creme, [depois] = JADE } :: { [TextLabel]: Color3 } do
		texto.TextColor3, texto.TextTransparency = rgb(255, 255, 255), 0.7
		TweenService:Create(texto, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = cor, TextTransparency = 0 }):Play()
	end
end
-- Sempre à vista: quanto falta para a próxima evolução da classe.
local classe = Hud.texto(missao, "Classe", "", Enum.Font.GrenzeGotisch, 18, rgb(255, 196, 96))
classe.TextXAlignment, classe.LayoutOrder = Enum.TextXAlignment.Right, 6
local rumo, rumoCheio = Pecas.barra(missao, "CaminhoDaClasse", rgb(232, 146, 60))
rumo.LayoutOrder = 7
local marcas: { Frame } = {}
local maiorAlvo = math.max(RONDA.alvo, CARGA.alvo, CHEFE.alvo)
for _, p in Catalogo.pedidos do maiorAlvo = math.max(maiorAlvo, p.alvo) end
for n = 1, maiorAlvo do
	local m = losango(marcador, UDim2.new(), 9, C.fundo)
	m.Name = "Marca" .. n
	Pecas.traco(m, C.ouro, 1.3)
	marcas[n] = m
end

-- BOTÕES
local inventario = Hud.botao(gui, "AbrirInventario")
local evoluir = Hud.botao(gui, "AbrirEvolucao")
local ajustes = Hud.botao(gui, "AbrirAjustes")
local loja = Hud.botao(gui, "AbrirLoja")
Hud.trocarIcone(inventario, "bolsa", 0.52);
Hud.trocarIcone(evoluir, "arvore", 0.5)
Hud.trocarIcone(ajustes, "engrenagem", 0.52)
Hud.trocarIcone(loja, "loja", 0.54)
for nome, b in { ["Inventário"] = inventario, Evoluir = evoluir, Ajustes = ajustes, Loja = loja } do
	-- O nome sai embaixo, porque em cima ficam as barras.
	local legenda = b:FindFirstChild("Legenda") :: TextLabel
	legenda.Text, legenda.AnchorPoint, legenda.Position = nome, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, 10)
end
local teclaInventario, teclaEvoluir = Hud.tecla(inventario, "B"), Hud.tecla(evoluir, "T")
local pontosNovos = Hud.texto(evoluir, "Pontos", "", Enum.Font.GothamBold, 11, rgb(255, 255, 255))
pontosNovos.BackgroundColor3, pontosNovos.BackgroundTransparency, pontosNovos.ZIndex = rgb(190, 40, 34), 0, 8
pontosNovos.AnchorPoint, pontosNovos.Position, pontosNovos.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.88, 0.12), px(20, 18)
Hud.cantos(pontosNovos, UDim.new(0.5, 0))

local conversar = Instance.new("TextButton")
conversar.Name, conversar.Text, conversar.AutoButtonColor, conversar.BorderSizePixel = "Conversar", "", false, 0
conversar.BackgroundColor3, conversar.BackgroundTransparency = C.fundo, 0.18
conversar.AnchorPoint, conversar.Visible = Vector2.new(0.5, 0.5), false
Hud.cantos(conversar, UDim.new(0.5, 0))
Hud.metal(conversar, 1.6)
local teclaUsar = Hud.tecla(conversar, "E")
teclaUsar.Position, teclaUsar.Size, teclaUsar.TextSize = UDim2.new(0, 25, 0.5, 0), px(26, 24), 14
local chamadaUsar = Hud.texto(conversar, "Chamada", "", Enum.Font.Merriweather, 17, C.creme)
chamadaUsar.TextScaled = true
local limiteDoTexto = Instance.new("UITextSizeConstraint")
limiteDoTexto.MaxTextSize, limiteDoTexto.MinTextSize, limiteDoTexto.Parent = 17, 10, chamadaUsar
conversar.Parent = gui

-- O botão do centro serve para falar, recolher a carga e abrir o baú.
local CONVITES: { [string]: string } = { ["Falar com a vigia"] = "Falar com o vigia", ["Pegar a carga"] = "Pegar a carga", ["Abrir o baú"] = "Abrir o baú" }
local convite: ProximityPrompt? = nil
-- Os pontos de uso do mapa trazem o próprio texto no prompt.
local function textoDoConvite(prompt: ProximityPrompt): string?
	return CONVITES[prompt.Name] or (if prompt:HasTag("UsoVigilia") or prompt.Name == "Conversar" or prompt.Name == "Abrir o baú escondido" then prompt.ActionText else nil)
end

local function rotular()
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	local pontos = (jogador:GetAttribute("PontosAtributo") or 0) + (jogador:GetAttribute("PontosHabilidade") or 0)
	teclaInventario.Visible, teclaEvoluir.Visible, teclaUsar.Visible = teclado, teclado, teclado
	pontosNovos.Text, pontosNovos.Visible = tostring(pontos), pontos > 0
	evoluir.BackgroundColor3 = if pontos > 0 then C.vinho else C.fundo
	chamadaUsar.Text = if convite then textoDoConvite(convite) or "" else "Falar com o vigia"
	local margem = if teclado then 46 else 18
	chamadaUsar.Position, chamadaUsar.Size = px(margem, 0), UDim2.new(1, -margem - 18, 1, 0)
end

local function por(o: GuiObject, x: number, y: number, l: number, a: number)
	o.Position, o.Size = px(x, y), px(l, a)
end

local function arrumar()
	local tam = gui.AbsoluteSize
	if tam.X < 10 or tam.Y < 10 then return end
	local compacto = tam.X < 620 or tam.Y < 480
	local toque = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local x, y = if compacto then 12 else 20, if compacto then 8 else 12
	local gema = if compacto then 44 else 58
	local lVida = if compacto then 132 else 210
	por(estado, x, y, gema + 12 + lVida, gema + 6)
	por(medalha, 0, 0, gema, gema)
	nivel.TextSize = if compacto then 27 else 36
	local xBarra = gema + (if compacto then 10 else 13)
	local aVida, aFolego = if compacto then 12 else 16, if compacto then 5 else 7
	por(vida.trilho, xBarra, 3, lVida, aVida)
	por(folego.trilho, xBarra, 3 + aVida + 4, lVida * 0.78, aFolego)
	vida.valor.TextSize = if compacto then 9 else 11
	local yBolsa = 3 + aVida + aFolego + (if compacto then 9 else 12)
	local lado = if compacto then 12 else 15
	por(iconeMoeda, xBarra, yBolsa, lado, lado)
	por(moedas, xBarra + lado + 5, yBolsa, 54, lado)
	por(experiencia, xBarra + lado + 56, yBolsa, 96, lado)
	iconeDiamante.Position, iconeDiamante.Size = px(xBarra + lado + 158, yBolsa + lado / 2), px(lado * 0.58, lado * 0.58)
	por(diamantes, xBarra + lado + 169, yBolsa, 54, lado)
	moedas.TextSize, diamantes.TextSize, experiencia.TextSize = if compacto then 11 else 13, if compacto then 11 else 13, if compacto then 11 else 13

	local lBotao = math.round((if toque or compacto then 44 else 42) * Ajustes.botoes())
	local yBotao = y + gema + (if compacto then 10 else 16)
	por(inventario, x, yBotao, lBotao, lBotao)
	por(evoluir, x + lBotao + 12, yBotao, lBotao, lBotao)
	por(loja, x + (lBotao + 12) * 2, yBotao, lBotao, lBotao)
	por(ajustes, x + (lBotao + 12) * 3, yBotao, lBotao, lBotao)

	-- A bússola ocupa o canto direito. Com a tela deitada e baixa, o texto vai para o lado dela.
	local bussola = if compacto then 64 else 88
	local aoLado = compacto and tam.X >= 560
	local largura = if aoLado then 210 elseif compacto then math.min(170, tam.X - 200) else 270
	local direita = tam.X - (if compacto then 12 else 20) - (if aoLado then bussola + 14 else 0)
	local cabeca = if compacto then 20 else 26
	por(missao, direita - largura, if aoLado then y else y + bussola + (if compacto then 24 else 30), largura, 0)
	titulo.Size, objetivo.Size, marcador.Size = px(largura, cabeca), px(largura, 0), px(largura, 16)
	depois.Size, depois.TextSize, caminho.Size = px(largura, 0), if compacto then 11 else 13, px(largura, if compacto then 5 else 7)
	classe.Size, classe.TextSize, rumo.Size = px(largura, if compacto then 18 else 24), if compacto then 15 else 19, px(largura, if compacto then 5 else 8)
	titulo.TextSize, objetivo.TextSize = if compacto then 19 else 25, if compacto then 12 else 14
	for n, m in marcas do m.Position = UDim2.new(1, -6 - (#marcas - n) * 18, 0.5, 0) end

	local vaoLivre = if aoLado then math.clamp(tam.X - 259 - 150, 140, 190) else 190
	conversar.Size = if compacto then px(vaoLivre, 42) else px(230, 46)
	-- No celular em pé, fica acima dos botões de luta. Deitado, entre o direcional e eles.
	conversar.Position = if tam.X < 560 then UDim2.new(0.5, 0, 1, -262) elseif tam.Y < 480 then UDim2.new(0, math.min(tam.X / 2 + 55, tam.X - 259) - vaoLivre / 2, 1, -30) else UDim2.fromScale(0.5, if toque then 0.6 else 0.76)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)
-- Na tela baixa, a festa da conquista ocupa a mesma faixa do painel da missão.
local function darLugar()
	missao.Visible = not (playerGui:GetAttribute("FestaAberta") and gui.AbsoluteSize.Y < 480)
end
playerGui:GetAttributeChangedSignal("FestaAberta"):Connect(darLugar)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(darLugar)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rotular)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(arrumar)

-- O convite aparece perto do vigia ou da carga.
ProximityPromptService.PromptShown:Connect(function(prompt)
	if textoDoConvite(prompt) then
		convite = prompt
		rotular()
		conversar.Visible = true
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == convite then
		convite = nil
		conversar.Visible = false
	end
end)
conversar.Activated:Connect(function()
	local prompt = convite
	if prompt then
		prompt:InputHoldBegin()
		task.defer(function() prompt:InputHoldEnd() end)
	end
end)
inventario.Activated:Connect(function() playerGui:SetAttribute("MochilaVigiliaAberta", true) end)
evoluir.Activated:Connect(function() playerGui:SetAttribute("EvolucaoAberta", true) end)
loja.Activated:Connect(function() playerGui:SetAttribute("LojaAberta", true) end)
ajustes.Activated:Connect(function() playerGui:SetAttribute("AjustesAbertos", true) end)
Ajustes.aoMudar(function(id) if id == "botoes" then arrumar() end end)

local function sincronizar()
	gui.Enabled = playerGui:GetAttribute("EscolhaConcluida") == true and playerGui:GetAttribute("EvolucaoAberta") ~= true
		and playerGui:GetAttribute("MochilaVigiliaAberta") ~= true and playerGui:GetAttribute("ConversaAberta") ~= true
		and playerGui:GetAttribute("AparenciaAberta") ~= true and playerGui:GetAttribute("AjustesAbertos") ~= true
		and playerGui:GetAttribute("LojaAberta") ~= true
end
for _, nome in { "EvolucaoAberta", "EscolhaConcluida", "MochilaVigiliaAberta", "ConversaAberta", "AparenciaAberta", "AjustesAbertos", "LojaAberta" } do
	playerGui:GetAttributeChangedSignal(nome):Connect(sincronizar)
end
sincronizar()

-- DADOS
local function numero(nome: string, padrao: number): number
	local n = jogador:GetAttribute(nome)
	return if typeof(n) == "number" then n else padrao
end

-- A carga só chama a atenção de quem já pode levá-la, e some para quem a levou.
local function mostrarCarga(modelo: Instance)
	local fase = jogador:GetAttribute("MissaoCarga")
	local levada = fase == "ParaEntregar" or fase == "Concluida"
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = if levada then 1 else 0
			if d.Name == "Colisor" then d.CanCollide = not levada end
		elseif d:IsA("ProximityPrompt") then
			d.Enabled = fase == "ParaRecolher"
		end
	end
	local brilho = modelo:FindFirstChild("Brilho") :: Highlight?
	if not brilho then
		local novo = Instance.new("Highlight")
		novo.Name, novo.FillColor, novo.FillTransparency, novo.OutlineColor = "Brilho", rgb(255, 196, 96), 0.72, rgb(255, 222, 150)
		novo.Parent = modelo
		brilho = novo
	end
	(brilho :: Highlight).Enabled = fase == "ParaRecolher"
end
CollectionService:GetInstanceAddedSignal("CargaDaVila"):Connect(function(modelo) task.defer(mostrarCarga, modelo) end)

-- Moedas e experiência sobem contando até o valor novo. O que veio do progresso salvo aparece direto.
-- Durante a festa da missão, esperam as fichas chegarem.
local mostrado = { Moedas = 0, XP = 0 }
local rolando, chegou = false, false
local pulso = Instance.new("UIScale")
pulso.Parent = moedas
local function escreverSaldos()
	local inicio, proximo = numero("XPInicioNivel", 0), numero("XPProximoNivel", 0)
	local faixa, xp = math.max(1, proximo - inicio), math.round(mostrado.XP)
	-- Enquanto a conta sobe, o medalhão mostra o nível daquele ponto, e não o final.
	local atras = math.max(0, math.ceil((inicio - xp) / faixa))
	local ganho = xp - inicio + atras * faixa
	moedas.Text, nivel.Text = tostring(math.round(mostrado.Moedas)), tostring(math.max(1, numero("Nivel", 1) - atras))
	experiencia.Text = string.format("%d / %d XP", ganho, faixa)
	encherXP(ganho / faixa)
end
local function rolar()
	if not chegou then
		chegou = jogador:GetAttribute("PerfilPronto") == true
		mostrado.Moedas, mostrado.XP = numero("Moedas", 0), numero("XP", 0)
		escreverSaldos()
		return
	end
	if rolando then return end
	rolando = true
	task.spawn(function()
		while true do
			while not gui.Enabled or playerGui:GetAttribute("SaldoPreso") == true do task.wait(0.1) end
			local faltaMoedas, faltaXP = numero("Moedas", 0) - mostrado.Moedas, numero("XP", 0) - mostrado.XP
			if faltaMoedas == 0 and faltaXP == 0 then break end
			if faltaMoedas > 0 then pulso.Scale = 1.25 end
			local deMoedas, deXP, inicio = mostrado.Moedas, mostrado.XP, os.clock()
			repeat
				local t = math.min(1, (os.clock() - inicio) / 0.6)
				mostrado.Moedas, mostrado.XP = deMoedas + faltaMoedas * t, deXP + faltaXP * t
				pulso.Scale = math.max(1, 1.25 - 0.25 * t) -- volta ao tamanho junto com a conta
				escreverSaldos()
				task.wait()
			until t >= 1
		end
		rolando = false
		escreverSaldos()
	end)
end
local function apresentar()
	diamantes.Text = tostring(numero("Diamantes", 0))
	diamantes.Visible, iconeDiamante.Visible = numero("Diamantes", 0) > 0, numero("Diamantes", 0) > 0
	rolar()
	local f = Objetivo.ler()
	if objetivo.Text ~= "" and f.titulo .. f.texto ~= titulo.Text .. objetivo.Text then piscar() end
	titulo.Text, objetivo.Text, depois.Text = f.titulo, f.texto, f.depois
	caminho.Visible, marcador.Visible = f.medida ~= nil, f.emCurso
	if f.medida then TweenService:Create(caminhoCheio, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(f.medida, 1) }):Play() end
	local evolucao = Objetivo.evolucao()
	classe.Visible, rumo.Visible = evolucao ~= nil, evolucao ~= nil
	if evolucao then
		classe.Text = if evolucao.pronta then evolucao.nome .. ": prova aberta!" else string.format("%s: nível %d de %d", evolucao.nome, evolucao.nivel, evolucao.alvo)
		classe.TextColor3 = if evolucao.pronta then rgb(255, 236, 170) else rgb(255, 196, 96)
		TweenService:Create(rumoCheio, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(evolucao.medida, 1) }):Play()
	end
	-- As marcas encostam na direita, qualquer que seja a quantidade.
	for n, m in marcas do
		local vez = n - (#marcas - f.alvo)
		m.Visible = f.emCurso and vez >= 1
		m.BackgroundColor3 = if vez <= f.vencidos then rgb(206, 52, 42) else C.fundo
	end
	for _, modelo in CollectionService:GetTagged("CargaDaVila") do mostrarCarga(modelo) end
	rotular()
end
for _, nome in Objetivo.atributos do jogador:GetAttributeChangedSignal(nome):Connect(apresentar) end
for _, nome in { "XPInicioNivel", "XPProximoNivel", "Moedas", "Diamantes", "PerfilPronto", "PontosAtributo", "PontosHabilidade" } do
	jogador:GetAttributeChangedSignal(nome):Connect(apresentar)
end

local function respirar()
	encher(folego, numero("Folego", 100), 100 + numero("FolegoExtra", 0))
end
jogador:GetAttributeChangedSignal("Folego"):Connect(respirar)
jogador:GetAttributeChangedSignal("FolegoExtra"):Connect(respirar)

local conexoesVida: { RBXScriptConnection } = {}
local function acompanharVida(personagem: Model)
	for _, conexao in conexoesVida do conexao:Disconnect() end
	table.clear(conexoesVida)
	local humanoide = personagem:WaitForChild("Humanoid", 5)
	if jogador.Character ~= personagem or not humanoide or not humanoide:IsA("Humanoid") then return end
	local function atualizar() encher(vida, math.max(humanoide.Health, 0), humanoide.MaxHealth) end
	table.insert(conexoesVida, humanoide.HealthChanged:Connect(atualizar))
	table.insert(conexoesVida, humanoide:GetPropertyChangedSignal("MaxHealth"):Connect(atualizar))
	atualizar()
end
jogador.CharacterAdded:Connect(acompanharVida)
if jogador.Character then task.spawn(acompanharVida, jogador.Character) end

gui.Parent = playerGui
arrumar()
apresentar()
respirar()
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
