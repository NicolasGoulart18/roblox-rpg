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

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local losango = Pecas.losango
local C = Hud.cores
local RONDA, CARGA, CHEFE = Catalogo.missoes.vigilia, Catalogo.missoes.carga, Catalogo.missoes.chefe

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
moedas.TextXAlignment, diamantes.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left

-- MISSÃO: só texto, encostado à direita, sob a bússola.
local missao = Pecas.quadro(gui, "Missao", C.fundo)
missao.BackgroundTransparency = 1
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
local marcas: { Frame } = {}
for n = 1, math.max(RONDA.alvo, CARGA.alvo, CHEFE.alvo) do
	local m = losango(marcador, UDim2.new(), 9, C.fundo)
	m.Name = "Marca" .. n
	Pecas.traco(m, C.ouro, 1.3)
	marcas[n] = m
end

-- BOTÕES
local inventario = Hud.botao(gui, "AbrirInventario")
local evoluir = Hud.botao(gui, "AbrirEvolucao")
Hud.trocarIcone(inventario, "bolsa", 0.52);
Hud.trocarIcone(evoluir, "arvore", 0.5)
for nome, b in { ["Inventário"] = inventario, Evoluir = evoluir } do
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
	iconeDiamante.Position, iconeDiamante.Size = px(xBarra + lado + 68, yBolsa + lado / 2), px(lado * 0.58, lado * 0.58)
	por(diamantes, xBarra + lado + 79, yBolsa, 54, lado)
	moedas.TextSize, diamantes.TextSize = if compacto then 11 else 13, if compacto then 11 else 13

	local lBotao = if toque or compacto then 44 else 42
	local yBotao = y + gema + (if compacto then 10 else 16)
	por(inventario, x, yBotao, lBotao, lBotao)
	por(evoluir, x + lBotao + 12, yBotao, lBotao, lBotao)

	-- A bússola ocupa o canto direito. Com a tela deitada e baixa, o texto vai para o lado dela.
	local bussola = if compacto then 64 else 88
	local aoLado = compacto and tam.X >= 560
	local largura = if aoLado then 210 elseif compacto then math.min(170, tam.X - 200) else 270
	local direita = tam.X - (if compacto then 12 else 20) - (if aoLado then bussola + 14 else 0)
	local cabeca = if compacto then 20 else 26
	por(missao, direita - largura, if aoLado then y else y + bussola + (if compacto then 24 else 30), largura, cabeca + 62)
	titulo.Size, objetivo.Size, marcador.Size = px(largura, cabeca), px(largura, 0), px(largura, 16)
	titulo.TextSize, objetivo.TextSize = if compacto then 19 else 25, if compacto then 12 else 14
	for n, m in marcas do m.Position = UDim2.new(1, -6 - (#marcas - n) * 18, 0.5, 0) end

	local vaoLivre = if aoLado then math.clamp(tam.X - 259 - 150, 140, 190) else 190
	conversar.Size = if compacto then px(vaoLivre, 42) else px(230, 46)
	-- No celular em pé, fica acima dos botões de luta. Deitado, entre o direcional e eles.
	conversar.Position = if tam.X < 560 then UDim2.new(0.5, 0, 1, -262) elseif tam.Y < 480 then UDim2.new(0, math.min(tam.X / 2 + 55, tam.X - 259) - vaoLivre / 2, 1, -30) else UDim2.fromScale(0.5, if toque then 0.6 else 0.76)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)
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

local function sincronizar()
	gui.Enabled = playerGui:GetAttribute("EscolhaConcluida") == true and playerGui:GetAttribute("EvolucaoAberta") ~= true
		and playerGui:GetAttribute("MochilaVigiliaAberta") ~= true and playerGui:GetAttribute("ConversaAberta") ~= true
		and playerGui:GetAttribute("AparenciaAberta") ~= true
end
for _, nome in { "EvolucaoAberta", "EscolhaConcluida", "MochilaVigiliaAberta", "ConversaAberta", "AparenciaAberta" } do
	playerGui:GetAttributeChangedSignal(nome):Connect(sincronizar)
end
sincronizar()

-- DADOS
local function numero(nome: string, padrao: number): number
	local n = jogador:GetAttribute(nome)
	return if typeof(n) == "number" then n else padrao
end

local OBJETIVOS: { [string]: string } = {
	Disponivel = "Fale com o vigia junto ao cais.",
	EmCurso = "Siga as pedras a oeste e vença os bandidos.",
	ParaEntregar = "Volte ao vigia e receba sua recompensa.",
}
local OBJETIVOS_CARGA: { [string]: string } = {
	Disponivel = "O vigia tem um serviço novo para você.",
	EmCurso = "Vença os guardas do acampamento, além das ruínas.",
	ParaRecolher = "Pegue o caixote da vila, perto da carroça.",
	ParaEntregar = "Leve a carga de volta ao vigia.",
}
local OBJETIVOS_CHEFE: { [string]: string } = {
	Disponivel = "O vigia quer falar sobre o chefe dos bandidos.",
	EmCurso = "Vença o chefe na ruína de pedra, a oeste do acampamento.",
	ParaEntregar = "Conte ao vigia que o chefe caiu.",
	Concluida = string.format("O chefe volta em %d segundos. Cada vitória vale um baú.", Catalogo.inimigos.chefe.retorno),
}
local function treino(nivelPedido: number): string
	return string.format("Chegue ao nível %d e fale com o vigia. Bandido vale %d de XP; guarda, %d.",
		nivelPedido, Catalogo.inimigos.bandido.xp, Catalogo.inimigos.guarda.xp)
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
local function apresentar()
	nivel.Text = tostring(numero("Nivel", 1))
	moedas.Text, diamantes.Text = tostring(numero("Moedas", 0)), tostring(numero("Diamantes", 0))
	local inicio, proximo = numero("XPInicioNivel", 0), numero("XPProximoNivel", 0)
	if proximo > inicio then
		encherXP((numero("XP", 0) - inicio) / (proximo - inicio))
	else
		encherXP(1)
	end
	local fase = jogador:GetAttribute("MissaoVigilia")
	local ficha, vencidos = RONDA, numero("BandidosVencidos", 0)
	local textos = OBJETIVOS
	if fase == "Concluida" then
		ficha, vencidos, textos = CARGA, numero("GuardasVencidos", 0), OBJETIVOS_CARGA
		fase = jogador:GetAttribute("MissaoCarga")
		if fase == "Concluida" then
			ficha, textos = CHEFE, OBJETIVOS_CHEFE
			fase = jogador:GetAttribute("MissaoChefe")
			vencidos = if fase == "ParaEntregar" then 1 else 0
		end
	end
	local treinando = ficha ~= RONDA and fase == "Disponivel" and numero("Nivel", 1) < ficha.nivel
	local baus = numero("BausDoChefe", 0)
	local emCurso = fase ~= nil and fase ~= "Disponivel" and fase ~= "Concluida"
	objetivo.Text = if baus > 0 then "Abra o baú do chefe, ao lado do trono." elseif treinando then treino(ficha.nivel) else textos[if typeof(fase) == "string" then fase else "Disponivel"] or ""
	titulo.Text = if emCurso then ficha.titulo elseif treinando or fase == "Concluida" then "Patrulha da costa" else "Uma conversa no cais"
	-- As marcas encostam na direita, qualquer que seja a quantidade.
	for n, m in marcas do
		local vez = n - (#marcas - ficha.alvo)
		m.Visible = emCurso and vez >= 1
		m.BackgroundColor3 = if vez <= vencidos then rgb(206, 52, 42) else C.fundo
	end
	for _, modelo in CollectionService:GetTagged("CargaDaVila") do mostrarCarga(modelo) end
	rotular()
end
for _, nome in { "XP", "Nivel", "XPInicioNivel", "XPProximoNivel", "Moedas", "Diamantes", "MissaoVigilia", "BandidosVencidos", "MissaoCarga", "MissaoChefe", "BausDoChefe", "GuardasVencidos", "PontosAtributo", "PontosHabilidade" } do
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
