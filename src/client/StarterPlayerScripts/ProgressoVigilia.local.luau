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

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever, quadro, losango = Pecas.cores, Pecas.escrever, Pecas.quadro, Pecas.losango
local RONDA, CARGA, CHEFE = Catalogo.missoes.vigilia, Catalogo.missoes.carga, Catalogo.missoes.chefe

local gui = Instance.new("ScreenGui")
gui.Name = "ProgressoVigilia"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ESTADO DO JOGADOR
local estado, folhaEstado = Pecas.moldura(gui, "Estado", cores.couro)
local medalha = losango(folhaEstado, UDim2.new(), 40, cores.vinho)
medalha.Name = "Medalhao"
Pecas.sombrear(medalha, rgb(180, 160, 160))
Pecas.traco(medalha, cores.ouro, 2)
local friso = quadro(medalha, "Friso", cores.vinho)
friso.BackgroundTransparency, friso.Position, friso.Size = 1, px(3, 3), UDim2.new(1, -6, 1, -6)
Pecas.traco(friso, cores.ouro, 1).Transparency = 0.55
local nivel = escrever(folhaEstado, "Nivel", "1", Enum.Font.GrenzeGotisch, cores.creme)
nivel.TextXAlignment, nivel.ZIndex = Enum.TextXAlignment.Center, 3

type Medidor = { trilho: Frame, cheio: Frame, nome: TextLabel, valor: TextLabel }
local function medidor(nome: string, cor: Color3): Medidor
	local trilho, cheio = Pecas.barra(folhaEstado, nome, cor)
	local rotulo = escrever(trilho, "Rotulo", nome, Enum.Font.Garamond, cores.creme)
	local valor = escrever(trilho, "Valor", "", Enum.Font.Merriweather, cores.creme)
	valor.TextXAlignment = Enum.TextXAlignment.Right
	for _, t in { rotulo, valor } do
		t.Position, t.Size, t.ZIndex = px(7, 0), UDim2.new(1, -14, 1, -1), 3
		t.TextStrokeColor3, t.TextStrokeTransparency = rgb(24, 12, 8), 0.45
	end
	return { trilho = trilho, cheio = cheio, nome = rotulo, valor = valor }
end
local vida = medidor("Vida", rgb(158, 40, 32))
local folego = medidor("Fôlego", rgb(58, 122, 80))
local xp = medidor("Experiência", rgb(186, 134, 48))

local function encher(m: Medidor, atual: number, maximo: number)
	local parte = if maximo > 0 then math.clamp(atual / maximo, 0, 1) else 0
	TweenService:Create(m.cheio, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(parte, 1) }):Play()
	m.valor.Text = string.format("%d / %d", math.ceil(atual), math.ceil(maximo))
end

local iconeMoeda = quadro(folhaEstado, "Moeda", cores.couro)
iconeMoeda.BackgroundTransparency = 1
Pecas.desenharGlifo(iconeMoeda, "Moeda", rgb(226, 176, 78), 0, 1)
local moedas = escrever(folhaEstado, "Moedas", "0", Enum.Font.Merriweather, rgb(240, 206, 138))
local iconeDiamante = losango(folhaEstado, UDim2.new(), 9, rgb(96, 188, 206))
iconeDiamante.Name = "Diamante"
Pecas.traco(iconeDiamante, rgb(206, 240, 246), 1)
local diamantes = escrever(folhaEstado, "Diamantes", "0", Enum.Font.Merriweather, rgb(170, 222, 232))

-- MISSÃO
local missao, folhaMissao = Pecas.moldura(gui, "Missao", cores.papel)
local titulo = escrever(folhaMissao, "Titulo", RONDA.titulo, Enum.Font.GrenzeGotisch, cores.vinho)
local objetivo = escrever(folhaMissao, "Objetivo", "", Enum.Font.Garamond, cores.tinta)
objetivo.TextWrapped, objetivo.TextYAlignment = true, Enum.TextYAlignment.Top
objetivo.LineHeight = 0.92
-- Um losango por inimigo. Cada vitória pinta o seu.
local marcas: { Frame } = {}
for n = 1, math.max(RONDA.alvo, CARGA.alvo, CHEFE.alvo) do
	local m = losango(folhaMissao, UDim2.new(), 11, cores.papel)
	m.Name = "Marca" .. n
	Pecas.traco(m, cores.vinho, 1.5)
	marcas[n] = m
end

-- BOTÕES
local inventario = Pecas.botaoMadeira(gui, "AbrirInventario", "Inventário")
local evoluir = Pecas.botaoMadeira(gui, "AbrirEvolucao", "Evoluir")
local conversar = Pecas.botaoVinho(gui, "Conversar", "Falar com o vigia")
conversar.AnchorPoint, conversar.Visible = Vector2.new(0.5, 0.5), false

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
	inventario.Text = if teclado then Pecas.comTecla("Inventário", "B", 14) else "Inventário"
	evoluir.Text = if pontos > 0 then "Evoluir +" .. pontos elseif teclado then Pecas.comTecla("Evoluir", "T", 14) else "Evoluir"
	evoluir.BackgroundColor3 = if pontos > 0 then cores.vinho else cores.madeira
	local chamada = if convite then textoDoConvite(convite) or "" else "Falar com o vigia"
	conversar.Text = if teclado then Pecas.comTecla(chamada, "E", 16) else chamada
end

local function por(o: GuiObject, x: number, y: number, l: number, a: number)
	o.Position, o.Size = px(x, y), px(l, a)
end

local function arrumar()
	local tam = gui.AbsoluteSize
	if tam.X < 10 or tam.Y < 10 then return end
	local compacto = tam.X < 620 or tam.Y < 480
	local x, largura = if compacto then 8 else 14, if compacto then 236 else 318
	local gema = if compacto then 30 else 42
	local meia = gema * 0.71
	local a1, a2, a3 = if compacto then 15 else 21, if compacto then 12 else 17, if compacto then 11 else 16
	local vao = if compacto then 3 else 5
	local barras = a1 + a2 + a3 + vao * 2
	local xBarra = meia * 2 + (if compacto then 16 else 22)
	local lBarra = largura - 10 - xBarra - (if compacto then 7 else 10)
	local cimo = if compacto then 6 else 9
	local bolsa = if compacto then 14 else 20
	local alturaEstado = 10 + cimo * 2 + barras + vao + bolsa
	por(estado, x, 4, largura, alturaEstado)
	local meioX, meioY = meia + (if compacto then 8 else 11), cimo + (barras + vao + bolsa) / 2
	medalha.Position, medalha.Size = px(meioX, meioY), px(gema, gema)
	por(nivel, meioX - meia, meioY - 20, meia * 2, 38)
	nivel.TextSize = if compacto then 26 else 38
	local y = cimo
	for _, dados in { { vida, a1 }, { folego, a2 }, { xp, a3 } } do
		local m, alto = dados[1] :: Medidor, dados[2] :: number
		por(m.trilho, xBarra, y, lBarra, alto)
		m.nome.TextSize, m.valor.TextSize = math.round(alto * 0.95), math.round(alto * 0.62)
		y += alto + vao
	end
	local lado = if compacto then 11 else 15
	por(iconeMoeda, xBarra, y + (bolsa - lado) / 2, lado, lado)
	por(moedas, xBarra + lado + 5, y, lBarra / 2 - lado - 5, bolsa)
	iconeDiamante.Position, iconeDiamante.Size = px(xBarra + lBarra / 2 + 6, y + bolsa / 2), px(lado * 0.62, lado * 0.62)
	por(diamantes, xBarra + lBarra / 2 + 17, y, lBarra / 2 - 17, bolsa)
	moedas.TextSize, diamantes.TextSize = if compacto then 11 else 14, if compacto then 11 else 14

	local alturaBotao = if compacto then 40 else 38
	local topoBotao = 4 + alturaEstado + (if compacto then 6 else 9)
	local lInventario = math.floor(largura * 0.55)
	por(inventario, x, topoBotao, lInventario - 3, alturaBotao)
	por(evoluir, x + lInventario + 3, topoBotao, largura - lInventario - 3, alturaBotao)
	inventario.TextSize, evoluir.TextSize = if compacto then 19 else 23, if compacto then 19 else 23

	local topoMissao = topoBotao + alturaBotao + (if compacto then 6 else 9)
	local cabeca, linhas = if compacto then 20 else 28, if compacto then 32 else 42
	-- Celular deitado: a missão vai para o canto direito e deixa o direcional livre.
	local aoLado = compacto and tam.X >= 560
	if aoLado then topoMissao = 4 end
	por(missao, if aoLado then tam.X - largura - 8 else x, topoMissao, largura, 10 + cabeca + linhas + (if compacto then 8 else 14))
	local dentro = largura - 10 - 24
	por(titulo, 12, if compacto then 2 else 5, dentro, cabeca)
	por(objetivo, 12, cabeca + (if compacto then 4 else 8), dentro, linhas)
	titulo.TextSize, objetivo.TextSize = if compacto then 21 else 28, if compacto then 16 else 21
	for n, m in marcas do
		m.Position = px(largura - 10 - 16 - (#marcas - n) * (if compacto then 18 else 22), (if compacto then 3 else 6) + cabeca / 2)
		m.Size = if compacto then px(9, 9) else px(11, 11)
	end

	local vaoLivre = if aoLado then math.clamp(tam.X - 259 - 150, 140, 190) else 190
	conversar.Size = if compacto then px(vaoLivre, 44) else px(236, 48)
	conversar.TextSize = if compacto then 22 else 26
	-- No celular em pé, fica acima dos botões de luta. Deitado, entre o direcional e eles.
	conversar.Position = if tam.X < 560 then UDim2.new(0.5, 0, 1, -262) elseif tam.Y < 480 then UDim2.new(0, math.min(tam.X / 2 + 55, tam.X - 259) - vaoLivre / 2, 1, -30) else UDim2.fromScale(0.5, if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 0.6 else 0.76)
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
		encher(xp, math.clamp(numero("XP", 0) - inicio, 0, proximo - inicio), proximo - inicio)
	else
		xp.cheio.Size, xp.valor.Text = UDim2.fromScale(1, 1), "Máximo"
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
		m.BackgroundColor3 = if vez <= vencidos then rgb(166, 34, 30) else cores.papel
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
