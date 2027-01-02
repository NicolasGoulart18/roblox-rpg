-- Tela Evoluir: atributos, árvore de habilidades e raça em madeira e pergaminho.
-- Cada compra envia só o pedido. O que aparece na tela vem da resposta do servidor.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Glifos = require(script.Parent:WaitForChild("GlifosDaArvore"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))
local criarRaca = require(script.Parent:WaitForChild("TelaDaRaca"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Evolucao")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local cores = Pecas.cores
local quadro, traco, escrever, losango = Pecas.quadro, Pecas.traco, Pecas.escrever, Pecas.losango
local MEIO = Vector2.new(0.5, 0.5)
local ABERTA = "EvolucaoAberta" -- atributo lido pelas outras telas
-- "Aparencia" e depois "Raca" enquanto o jogador novo monta o personagem, antes de o mapa aparecer.
local CRIACAO = "Criacao"
local GOTICA, LETRA = Enum.Font.GrenzeGotisch, Enum.Font.Merriweather
local DESTAQUE = rgb(255, 222, 150)
local VERDE = rgb(38, 98, 48)
local NOITE = rgb(30, 21, 16)
local APAGADO = rgb(146, 122, 96)
local RAMOS = { rgb(214, 104, 70), rgb(104, 158, 206), rgb(118, 178, 104) }
local ICONES = { "Vida", "Dano", "Defesa", "Crítico", "Fôlego", "gem-pendant", "Velocidade" }

local gui = Instance.new("ScreenGui")
gui.Name = "Evolucao"
gui.DisplayOrder = 9
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function redondo(alvo, raio)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = raio or UDim.new(1, 0)
	canto.Parent = alvo
end

local function texto(pai, nome, conteudo, tamanho, cor, fonte, alinhado)
	local t = escrever(pai, nome, conteudo, fonte or LETRA, cor)
	t.TextSize = tamanho
	t.TextXAlignment = alinhado or Enum.TextXAlignment.Left
	return t
end

local function desenhar(pai, nome, cor, lado)
	if Glifos.tem(nome) then return Glifos.desenhar(pai, nome, cor, lado) end
	return Pecas.desenharGlifo(pai, nome, cor, 0, lado)
end

local function pintar(selo, cor)
	for _, t in selo:GetChildren() do
		if t:IsA("Frame") then t.BackgroundColor3 = cor end
	end
end

local function numero(nome) return tonumber(jogador:GetAttribute(nome)) or 0 end
local function tem(id) return jogador:GetAttribute("Hab_" .. id) == true end
local function plural(n) return if n == 1 then "1 ponto" else n .. " pontos" end

-- "Vida máxima", "100" e "108": o que o jogador tem agora e o que terá com o ganho.
local function comparar(efeito, ganho)
	local e = Catalogo.efeitos[efeito]
	local agora = (e.base or 0) + numero(e.atributo or efeito)
	local depois = agora + ganho
	if e.teto then agora, depois = math.min(e.teto, agora), math.min(e.teto, depois) end
	local function formar(v)
		local n = string.gsub(tostring(math.round(v * 100) / 100), "%.", ",")
		return (e.sinal or "") .. n .. (e.sufixo or "")
	end
	return e.nome, formar(agora), formar(depois), depois > agora
end

-- LIVRO
local sombra = quadro(gui, "Fundo", rgb(12, 8, 6))
-- Passa das bordas para cobrir também a faixa do topo.
sombra.Position, sombra.Size = px(-120, -120), dim(1, 240, 1, 240)
sombra.BackgroundTransparency, sombra.Visible, sombra.Active = 0.22, false, true
local livro, folha = Pecas.painel(sombra, "Livro")
livro.AnchorPoint, livro.Position = MEIO, dim(0.5, 0, 0.5, 6)
local fita = Pecas.fita(livro, "Evolução", 220)
local function titularFita(nome) fita.Pano.Nome.Text = nome end

local abas = {}
local function novaAba(nome, titulo, x, largura)
	local b = Pecas.botaoMadeira(folha, nome, titulo)
	b.Position, b.Size, b.TextSize = px(x, 16), px(largura, 44), 22
	abas[nome] = b
	return b
end
local abaAtributos = novaAba("Stats", "Atributos", 18, 160)
local abaArvore = novaAba("Habilidades", "Habilidades", 186, 176)
local abaRaca = novaAba("Raca", "Raça", 370, 110)
local fechar = Pecas.botaoVinho(folha, "Fechar", "×")
fechar.AnchorPoint, fechar.Position, fechar.Size, fechar.TextSize = Vector2.new(1, 0), dim(1, -18, 0, 16), px(44, 44), 32
local nivel = texto(folha, "Nivel", "", 32, cores.vinho, GOTICA, Enum.TextXAlignment.Right)
nivel.AnchorPoint, nivel.Position, nivel.Size = Vector2.new(1, 0), dim(1, -74, 0, 16), px(110, 44)
local saldo = quadro(folha, "Saldo", cores.vinho)
saldo.AnchorPoint, saldo.Size = Vector2.new(1, 0), px(176, 36)
Pecas.sombrear(saldo, rgb(190, 170, 164))
local contornoSaldo = traco(saldo, cores.ouro, 1.5)
local textoSaldo = texto(saldo, "Pontos", "", 16, cores.creme, LETRA, Enum.TextXAlignment.Center)
textoSaldo.Size = UDim2.fromScale(1, 1)
local escalaSaldo = Instance.new("UIScale")
escalaSaldo.Parent = saldo

local function rolagem(pai, nome)
	local r = Instance.new("ScrollingFrame")
	r.Name, r.BackgroundTransparency, r.BorderSizePixel = nome, 1, 0
	r.ScrollBarThickness, r.ScrollBarImageColor3 = 7, cores.bronze
	r.ElasticBehavior = Enum.ElasticBehavior.Never
	r.Active = true
	r.Parent = pai
	return r
end

-- ATRIBUTOS
local pagina = rolagem(folha, "Atributos")
pagina.ScrollingDirection = Enum.ScrollingDirection.Y
local rodape = texto(folha, "PorNivel", string.format("Até o nível %d, cada nível dá %d de atributo e %d de habilidade. Depois, um ou outro.",
	Catalogo.porNivel.rapido, Catalogo.porNivel.atributos, Catalogo.porNivel.habilidades), 16, cores.tintaFraca, LETRA, Enum.TextXAlignment.Center)
rodape.TextWrapped = true
local linhas = {}
for n, a in Catalogo.atributos do
	local linha = quadro(pagina, a[1], rgb(226, 204, 162))
	linha.BackgroundTransparency = 0.35
	traco(linha, rgb(150, 104, 52), 1.5)
	local selo = quadro(linha, "Medalha", cores.vinho)
	selo.AnchorPoint, selo.Position, selo.Size = MEIO, dim(0, 42, 0.5, 0), px(54, 54)
	redondo(selo)
	Pecas.sombrear(selo, rgb(180, 150, 140))
	traco(selo, cores.ouro, 2)
	desenhar(selo, ICONES[n], cores.creme, 0.6)
	local nome = texto(linha, "Nome", a[1], 34, cores.tinta, GOTICA)
	nome.AnchorPoint, nome.Position, nome.Size = Vector2.new(0, 1), dim(0, 84, 0.5, 2), dim(1, -220, 0, 36)
	local efeito = texto(linha, "Efeito", "", 17, cores.tinta)
	efeito.Position, efeito.Size, efeito.RichText = dim(0, 84, 0.5, 6), dim(1, -220, 0.5, -8), true
	efeito.TextWrapped, efeito.TextYAlignment = true, Enum.TextYAlignment.Top
	local valor = texto(linha, "Pontos", "0", 42, cores.vinho, GOTICA, Enum.TextXAlignment.Center)
	valor.AnchorPoint, valor.Position, valor.Size = Vector2.new(1, 0.5), dim(1, -76, 0.5, 0), px(56, 50)
	local somar = Pecas.botaoVinho(linha, "Somar", "+")
	somar.AnchorPoint, somar.Position, somar.Size, somar.TextSize = Vector2.new(1, 0.5), dim(1, -14, 0.5, 0), px(56, 56), 34
	somar.Activated:Connect(function()
		if somar.Interactable then pedido:FireServer("Atributo", a[1]) end
	end)
	linhas[n] = { base = linha, nome = nome, efeito = efeito, valor = valor, somar = somar, selo = selo }
end

-- ÁRVORE
local PASSO_X, PASSO_Y = 114, 74
local LARGURA, ALTURA = 9 * PASSO_X + 190, 8 * PASSO_Y + 146
local quadroArvore = quadro(folha, "Quadro", NOITE)
traco(quadroArvore, rgb(38, 22, 14), 3)
Pecas.envelhecer(quadroArvore, rgb(6, 4, 3), 0.7, 30)
local mapa = rolagem(quadroArvore, "Arvore")
mapa.Size, mapa.ZIndex = UDim2.fromScale(1, 1), 2
local arvore = quadro(mapa, "Ramos", NOITE)
arvore.BackgroundTransparency, arvore.Size = 1, px(LARGURA, ALTURA)
local escala = Instance.new("UIScale")
escala.Parent = arvore

local function lugar(coluna, linha, ramo)
	-- Um leve desalinho, para parecer desenhada à mão.
	local solto = if coluna == 0 then 0 else math.sin(coluna * 2.3 + linha * 1.7) * 7
	return Vector2.new(72 + coluna * PASSO_X + solto * 0.8, 44 + linha * PASSO_Y + ((ramo or 2) - 1) * 14 + solto)
end

for r, nome in Catalogo.ramos do
	local faixa = quadro(arvore, "Faixa", RAMOS[r])
	faixa.Position, faixa.Size = px(20, 10 + (r - 1) * (3 * PASSO_Y + 14)), px(LARGURA - 34, 3 * PASSO_Y + 4)
	local some = Instance.new("UIGradient")
	some.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.97), NumberSequenceKeypoint.new(0.5, 0.92), NumberSequenceKeypoint.new(1, 0.8),
	})
	some.Parent = faixa
	local letreiro = texto(arvore, "NomeDoRamo", nome, 42, RAMOS[r], GOTICA)
	letreiro.ZIndex = 4
	letreiro.Position, letreiro.Size = px(28, ({ 16, 3 * PASSO_Y + 30, 6 * PASSO_Y + 148 })[r]), px(190, 44)
end

local nos, porNome, elos = {}, {}, {}
local escolhido = Catalogo.habilidades[1]
local atualizar, tocar

local function medalha(id, posicao, lado, ponta)
	local botao = Instance.new("TextButton")
	botao.Name, botao.Text, botao.AutoButtonColor, botao.BorderSizePixel = id, "", false, 0
	botao.AnchorPoint, botao.Position, botao.Size, botao.ZIndex = MEIO, px(posicao.X, posicao.Y), px(lado, lado), 3
	botao.BackgroundTransparency = 1
	botao.Parent = arvore
	local fundo = quadro(botao, "Corpo", cores.couro)
	fundo.AnchorPoint, fundo.Position = MEIO, UDim2.fromScale(0.5, 0.5)
	fundo.Size, fundo.Rotation = UDim2.fromScale(if ponta then 0.78 else 1, if ponta then 0.78 else 1), if ponta then 45 else 0
	redondo(fundo, if ponta then UDim.new(0, 6) else nil)
	Pecas.sombrear(fundo, rgb(170, 150, 140))
	local aro = traco(fundo, cores.bronze, 2)
	local halo = quadro(botao, "Halo", cores.couro)
	halo.BackgroundTransparency, halo.AnchorPoint, halo.Position = 1, MEIO, UDim2.fromScale(0.5, 0.5)
	halo.Size, halo.Rotation = fundo.Size + px(12, 12), fundo.Rotation
	redondo(halo, if ponta then UDim.new(0, 9) else nil)
	local brilho = traco(halo, DESTAQUE, 2)
	brilho.Transparency = 1
	return { botao = botao, corpo = fundo, aro = aro, brilho = brilho, posicao = posicao, lado = lado }
end

local inicio = medalha(Catalogo.INICIO, lugar(0, 4), 64, true)
inicio.botao.Interactable, inicio.botao.Selectable = false, false
inicio.corpo.BackgroundColor3, inicio.aro.Color, inicio.aro.Thickness = cores.vinho, DESTAQUE, 3
porNome[Catalogo.INICIO] = inicio
for n, h in Catalogo.habilidades do
	local o = medalha(h.id, lugar(h.coluna, h.linha, h.ramo), if h.custo == 3 then 72 elseif h.custo == 2 then 56 else 48, h.custo == 3)
	o.dados = h
	local nome = texto(arvore, "Nome", h.nome, 16, cores.creme, LETRA, Enum.TextXAlignment.Center)
	nome.AnchorPoint, nome.Size, nome.ZIndex = Vector2.new(0.5, 0), px(170, 20), 4
	nome.Position = px(o.posicao.X, o.posicao.Y + o.lado / 2 + (if h.custo == 3 then 6 else 3))
	nome.TextStrokeColor3, nome.TextStrokeTransparency = NOITE, 0.2
	o.nome = nome
	o.botao.Activated:Connect(function(entrada)
		-- No controle, apertar de novo o nó já escolhido aprende, sem ir até o botão.
		if escolhido == h and entrada and entrada.KeyCode == Enum.KeyCode.ButtonA and o.pulsa then
			pedido:FireServer("Habilidade", h.id)
			return
		end
		escolhido = h
		if tocar then tocar("Toque") end
		atualizar()
	end)
	nos[n], porNome[h.id] = o, o
end
for n, par in Catalogo.ligacoes do
	local a, b = porNome[par[1]].posicao, porNome[par[2]].posicao
	local elo = quadro(arvore, "Elo", APAGADO)
	elo.AnchorPoint, elo.Position = MEIO, px((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	elo.Rotation, elo.Size, elo.ZIndex = math.deg(math.atan2(b.Y - a.Y, b.X - a.X)), px((b - a).Magnitude, 3), 2
	elos[n] = { linha = elo, de = par[1], para = par[2], tamanho = (b - a).Magnitude }
end

-- Os desenhos somam milhares de traços. Entram aos poucos, na primeira vez que a árvore abre.
local desenhada = false
local function desenharArvore()
	if desenhada then return end
	desenhada = true
	desenhar(inicio.botao, "crown", cores.creme, 0.42).ZIndex = 3
	task.spawn(function()
		for n, o in nos do
			o.glifo = desenhar(o.botao, o.dados.icone, o.tom or APAGADO, if o.dados.custo == 3 then 0.42 else 0.6)
			o.glifo.ZIndex = 3
			if n % 4 == 0 then task.wait() end
		end
	end)
end

local menos = Pecas.botaoMadeira(quadroArvore, "Reduzir", "−")
local mais = Pecas.botaoMadeira(quadroArvore, "Ampliar", "+")
for n, b in { menos, mais } do
	b.AnchorPoint, b.Position, b.Size, b.TextSize, b.ZIndex = Vector2.new(0, 1), dim(0, 14 + (n - 1) * 50, 1, -14), px(44, 44), 28, 6
end

-- Refazer a árvore: um toque pergunta, o segundo confirma.
local refazer = Pecas.botaoMadeira(quadroArvore, "Redefinir", "Redefinir")
refazer.TextSize, refazer.ZIndex = 18, 6
local querRefazer = false

-- FICHA DO NÓ
local ficha = quadro(folha, "Detalhe", rgb(226, 204, 162))
ficha.BackgroundTransparency = 0.25
traco(ficha, rgb(150, 104, 52), 1.5)
local medalhao = quadro(ficha, "Medalhao", cores.vinho)
medalhao.AnchorPoint, medalhao.Size = Vector2.new(0.5, 0), px(84, 84)
redondo(medalhao)
Pecas.sombrear(medalhao, rgb(180, 150, 140))
local aroMedalhao = traco(medalhao, cores.ouro, 3)
local desenhado = nil
local friso = quadro(ficha, "Friso", rgb(150, 104, 52))
local titulo = texto(ficha, "Nome", "", 28, cores.vinho, GOTICA)
titulo.TextWrapped = true
local ramo = texto(ficha, "Ramo", "", 15, cores.tintaFraca)
local descricao = texto(ficha, "Descricao", "", 17, cores.tinta)
descricao.TextWrapped, descricao.TextYAlignment = true, Enum.TextYAlignment.Top
local mudanca = texto(ficha, "Mudanca", "", 17, cores.tinta)
mudanca.TextWrapped, mudanca.RichText, mudanca.TextYAlignment = true, true, Enum.TextYAlignment.Top
local requisito = texto(ficha, "Requisito", "", 15, cores.tintaFraca)
requisito.TextWrapped, requisito.TextYAlignment = true, Enum.TextYAlignment.Bottom
local aprender = Pecas.botaoVinho(ficha, "Aprender", "Aprender")
aprender.TextSize = 24

local function ligarBotao(b, ativo)
	b.Interactable, b.Selectable = ativo, ativo
	b.TextTransparency, b.BackgroundTransparency = if ativo then 0 else 0.35, if ativo then 0 else 0.45
end

-- FESTA DO PONTO GASTO
local function pular(alvo)
	local e = alvo:FindFirstChildOfClass("UIScale")
	if not e then
		e = Instance.new("UIScale")
		e.Parent = alvo
	end
	if GuiService.ReducedMotionEnabled then return end
	e.Scale = 1.35
	TweenService:Create(e, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local faiscar = Pecas.faiscar

-- Na criação do personagem a câmera está na sala, longe do corpo.
local function ouvido()
	if playerGui:GetAttribute(CRIACAO) then return workspace.CurrentCamera.CFrame * Vector3.new(0, 0, -4) end
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	return raiz and raiz.Position
end
local function tilintar(tom, forca)
	local onde = ouvido()
	if onde then Efeitos.som("Tchim", onde, tom, forca) end
end

local raca = criarRaca(folha, {
	faiscar = faiscar, tilintar = tilintar, pular = pular,
	tocar = function(nome) if tocar then tocar(nome) end end,
	sininhos = function()
		local onde = ouvido()
		if onde then Efeitos.som("Sininhos", onde, 1.1) end
	end,
	aoMudar = function() atualizar() end,
})

local aba, zoom, inteira = "Stats", nil, 1
local curta = false -- ficha baixa demais para mostrar a mudança e o requisito juntos

local function festejarHabilidade(o)
	local h = o.dados
	pular(o.botao)
	faiscar(arvore, px(o.posicao.X, o.posicao.Y), RAMOS[h.ramo], if h.custo == 3 then 22 else 12, 50 + h.custo * 24)
	tilintar(1.1 + h.coluna * 0.05, 0.55 + h.custo * 0.15)
	-- A luz corre pelas ligações que se acenderam.
	for _, e in elos do
		local outro = if e.de == h.id then e.para elseif e.para == h.id then e.de else nil
		if outro and (outro == Catalogo.INICIO or tem(outro)) and not GuiService.ReducedMotionEnabled then
			e.linha.Size = px(e.tamanho, 12)
			TweenService:Create(e.linha, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = px(e.tamanho, 5) }):Play()
		end
	end
end

local function festejarAtributo(n)
	local linha = linhas[n]
	pular(linha.valor)
	pular(linha.selo)
	faiscar(linha.base, dim(0, 42, 0.5, 0), cores.ouro, 8, 40)
	tilintar(1.25, 0.45)
end

-- ESTADO
local function mostrarFicha()
	local h = escolhido
	local pontos = numero("PontosHabilidade")
	local dela, aberta = tem(h.id), Catalogo.aberta(h.id, tem)
	titulo.Text = h.nome
	if desenhado ~= h.icone then
		desenhado = h.icone
		local antigo = medalhao:FindFirstChild("Selo")
		if antigo then antigo:Destroy() end
		desenhar(medalhao, h.icone, cores.creme, 0.58)
	end
	medalhao.BackgroundColor3 = if dela then RAMOS[h.ramo] else cores.vinho
	aroMedalhao.Color = if dela then DESTAQUE else cores.ouro
	ramo.Text = Catalogo.ramos[h.ramo] .. "  ·  custa " .. plural(h.custo)
	ramo.TextColor3 = RAMOS[h.ramo]:Lerp(cores.tinta, 0.55)
	descricao.Text = h.descricao
	local nome, agora, depois, muda = comparar(h.efeito, h.valor)
	if dela then
		mudanca.Text = string.format("%s\n<b>%s</b>", nome, agora)
		requisito.Text = ""
		aprender.Text = "Aprendida"
	else
		mudanca.Text = if muda then string.format('%s\n%s  <font color="#%s"><b>» %s</b></font>', nome, agora, VERDE:ToHex(), depois)
			else string.format("%s\n%s, já no máximo", nome, agora)
		aprender.Text = "Aprender"
		if not aberta then
			local portas = {}
			for _, par in Catalogo.ligacoes do
				local outro = if par[1] == h.id then par[2] elseif par[2] == h.id then par[1] else nil
				if outro then table.insert(portas, Catalogo.habilidade(outro).nome) end
			end
			requisito.Text = "Abre com: " .. table.concat(portas, ", ") .. "."
		elseif pontos < h.custo then
			requisito.Text = (if h.custo - pontos == 1 then "Falta " else "Faltam ") .. plural(h.custo - pontos) .. ". Suba de nível para ganhar mais."
		else
			requisito.Text = ""
		end
	end
	mudanca.Visible = not curta or requisito.Text == ""
	ligarBotao(aprender, not dela and aberta and pontos >= h.custo and muda)
end

atualizar = function()
	if not sombra.Visible then return end
	local ehArvore, ehRaca = aba == "Habilidades", aba == "Raca"
	local magra = livro.Size.X.Offset < 560
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	abaAtributos.Text = if teclado then Pecas.comTecla("Atributos", "T", 14)
		elseif magra and numero("PontosAtributo") > 0 then "Atributos " .. numero("PontosAtributo") else "Atributos"
	abaArvore.Text = if teclado then Pecas.comTecla("Habilidades", "H", 14)
		elseif magra and numero("PontosHabilidade") > 0 then "Habilidades " .. numero("PontosHabilidade") else "Habilidades"
	saldo.Visible = not magra
	for nome, b in abas do b.BackgroundColor3 = if nome == aba then cores.vinho else cores.madeira end
	local classe = Catalogo.classe(jogador:GetAttribute("Classe"))
	local grau = numero("Grau")
	nivel.Text = (if classe and livro.Size.X.Offset >= 900 then Catalogo.nomeDoGrau(classe.id, math.max(1, grau)) .. " · " else "") .. "Nível " .. math.max(1, numero("Nivel"))
	local criando = playerGui:GetAttribute(CRIACAO) ~= nil
	for _, b in abas do b.Visible = not criando end
	nivel.Visible = not criando and livro.Size.X.Offset >= 880
	fechar.Text = if not criando then "×" elseif jogador:GetAttribute("Raca") then "Entrar na vila" else "Pular"
	fechar.Size, fechar.TextSize = if criando then px(190, 44) else px(44, 44), if criando then 24 else 32
	titularFita(if criando then "Sua raça" else "Evolução")
	local pontos = numero(if ehRaca then "Giros" elseif ehArvore then "PontosHabilidade" else "PontosAtributo")
	textoSaldo.Text = if ehRaca then (if pontos == 1 then "1 giro" else pontos .. " giros")
		else plural(pontos) .. (if pontos == 0 then "" else " para usar")
	contornoSaldo.Color = if pontos > 0 then DESTAQUE else cores.bronze
	saldo.BackgroundColor3 = if pontos > 0 then cores.vinho else cores.madeira
	pagina.Visible, rodape.Visible = not ehArvore and not ehRaca, not ehArvore and not ehRaca
	quadroArvore.Visible, ficha.Visible = ehArvore, ehArvore
	refazer.Visible = false
	if ehRaca then
		raca.atualizar()
		return
	end
	if not ehArvore then
		for n, linha in linhas do
			local a = Catalogo.atributos[n]
			local tenho = numero("Stat" .. n)
			local nome, agora, depois, muda = comparar(a[3], a[4])
			local cheio = (a[5] ~= nil and tenho >= a[5]) or not muda
			linha.valor.Text = tostring(tenho)
			linha.efeito.Text = if cheio then string.format("%s: <b>%s</b>, no máximo", nome, agora)
				else string.format('%s: %s  <font color="#%s"><b>» %s</b></font>', nome, agora, VERDE:ToHex(), depois)
			linha.somar.Text, linha.somar.TextSize = if cheio then "Máx." else "+", if cheio then 18 else 34
			ligarBotao(linha.somar, pontos > 0 and not cheio)
		end
		return
	end
	desenharArvore()
	local resta, usou = numero("Redefinicoes"), false
	for _, h in Catalogo.habilidades do usou = usou or tem(h.id) end
	refazer.Text = if resta < 1 then "Redefinir: em breve" elseif querRefazer then "Devolver pontos?" else string.format("Redefinir (%d grátis)", resta)
	ligarBotao(refazer, resta > 0 and usou)
	-- Na tela pequena, o botão gasto só atrapalharia a árvore.
	refazer.Visible = ehArvore and (resta > 0 and usou or refazer.Parent == folha)
	for _, o in nos do
		local h, cor = o.dados, RAMOS[o.dados.ramo]
		local dela = tem(h.id)
		local aberta = dela or Catalogo.aberta(h.id, tem)
		o.pulsa = aberta and not dela and pontos >= h.custo
		o.corpo.BackgroundColor3 = if dela then cor elseif aberta then cor:Lerp(NOITE, 0.72) else cores.couro
		o.aro.Color = if dela then DESTAQUE elseif aberta then cor else APAGADO
		o.aro.Thickness = if dela then 3 else 2
		o.brilho.Color = if escolhido == h then cores.creme else cor
		o.brilho.Thickness = if escolhido == h then 3 else 2
		o.brilho.Transparency = if escolhido == h then 0 else 1
		o.nome.TextColor3 = if dela then DESTAQUE elseif aberta then cores.creme else rgb(196, 174, 144)
		local tom = if dela then rgb(255, 246, 222) elseif aberta then cor:Lerp(Color3.new(1, 1, 1), 0.35) else APAGADO
		if o.glifo and o.tom ~= tom then pintar(o.glifo, tom) end
		o.tom = tom
	end
	for _, e in elos do
		local a, b = e.de == Catalogo.INICIO or tem(e.de), tem(e.para)
		e.linha.BackgroundColor3 = if a and b then DESTAQUE elseif a or b then rgb(176, 134, 78) else rgb(104, 82, 62)
		e.linha.Size = px(e.tamanho, if a and b then 5 else 3)
	end
	mostrarFicha()
end

-- MEDIDAS
local function ajustar()
	local tam = gui.AbsoluteSize
	local largura, altura = math.min(1280, tam.X - 24), math.min(780, tam.Y - 34)
	livro.Size = px(largura, altura)
	local dentro = Vector2.new(largura - 16, altura - 16)
	local baixa, estreita = altura < 480, largura < 880
	local topo = if baixa then 8 else 20
	fita.Visible = not baixa
	for _, b in { abaAtributos, abaArvore, abaRaca, fechar, nivel } do b.Position = dim(b.Position.X.Scale, b.Position.X.Offset, 0, topo) end
	-- Com espaço, o nome da classe entra antes do nível.
	local comClasse = livro.Size.X.Offset >= 900
	nivel.Size = px(if comClasse then 200 else 110, 44)
	-- Celular em pé: as abas encolhem e o saldo vai para o nome delas.
	local magra = largura < 560
	local cabe = math.min(1, (dentro.X - 90) / 264) -- as três abas param antes do botão de fechar
	abaAtributos.Size, abaArvore.Size = px(if magra then 94 * cabe elseif estreita then 118 else 160, 44), px(if magra then 112 * cabe elseif estreita then 130 else 176, 44)
	abaArvore.Position = px(if magra then 20 + 94 * cabe elseif estreita then 142 else 186, topo)
	abaRaca.Position = px(if magra then 22 + 206 * cabe elseif estreita then 278 else 370, topo)
	abaRaca.Size = px(if magra then 58 * cabe elseif estreita then 84 else 110, 44)
	for _, b in abas do b.TextSize = if magra then 17 else 22 end
	saldo.Position = dim(1, if estreita then -70 elseif comClasse then -286 else -196, 0, topo + 4)
	saldo.Size = px(if estreita then math.max(90, dentro.X - 446) else 176, 36)
	if playerGui:GetAttribute(CRIACAO) then
		-- Sem as abas, o saldo fica ao lado do botão de entrar na vila.
		saldo.Position, saldo.Size = dim(1, -220, 0, topo + 4), px(120, 36)
	end
	textoSaldo.TextWrapped = estreita
	textoSaldo.TextSize = if estreita then 14 else 16
	local y = topo + 54
	local corpo = Vector2.new(dentro.X - 36, dentro.Y - y - (if baixa then 12 else 20))

	raca.ajustar(18, y, corpo.X, corpo.Y)
	-- Com espaço, fica ao lado do saldo. Senão, no canto de baixo da árvore, que rola.
	local folga = dentro.X >= 1180 and not playerGui:GetAttribute(CRIACAO)
	refazer.Parent = if folga then folha else quadroArvore
	refazer.AnchorPoint = if folga then Vector2.new(1, 0) else Vector2.one
	refazer.Position = if folga then dim(1, -474, 0, topo) else dim(1, -10, 1, -10)
	refazer.Size, refazer.TextSize = px(if folga then 190 else 140, 44), if folga then 18 else 16

	-- Duas colunas de atributos quando cabe.
	local pe = if baixa then 0 else 34
	rodape.Position, rodape.Size = px(18, y + corpo.Y - pe + 6), px(corpo.X, pe)
	rodape.TextTransparency = if baixa then 1 else 0
	pagina.Position, pagina.Size = px(18, y), px(corpo.X, corpo.Y - pe)
	local colunas = if corpo.X >= 760 then 2 else 1
	local filas = math.ceil(#linhas / colunas)
	local w = (corpo.X - 14 - (colunas - 1) * 14) / colunas
	local passo = math.clamp((corpo.Y - pe - 4) / filas, 92, 134)
	for n, linha in linhas do
		local coluna, fila = (n - 1) % colunas, (n - 1) // colunas
		linha.base.Position, linha.base.Size = px(3 + coluna * (w + 14), 3 + fila * passo),
			-- O último, sozinho na fila, ocupa a largura toda.
			px(if n == #linhas and coluna == 0 then corpo.X - 14 else w, passo - 10)
		-- Em pé, o número sobe para a linha do nome e o texto usa a largura toda.
		local aperta = w < 380
		local x = if aperta then 62 else 84
		local medida = if aperta then 42 else 54
		linha.selo.Position, linha.selo.Size = dim(0, if aperta then 32 else 42, 0.5, 0), px(medida, medida)
		linha.nome.TextSize, linha.efeito.TextSize = if aperta then 26 else 34, if aperta then 15 else 17
		linha.nome.Position, linha.nome.Size = if aperta then dim(0, x, 0, 34) else dim(0, x, 0.5, 2), dim(1, if aperta then -170 else -220, 0, if aperta then 30 else 36)
		linha.efeito.Position = if aperta then dim(0, x, 0, 36) else dim(0, x, 0.5, 6)
		linha.efeito.Size = if aperta then dim(1, -x - 74, 1, -38) else dim(1, -220, 0.5, -8)
		linha.valor.TextSize = if aperta then 30 else 42
		linha.valor.Position = if aperta then dim(1, -72, 0, 20) else dim(1, -76, 0.5, 0)
		linha.valor.Size = if aperta then px(36, 30) else px(56, 50)
		linha.somar.Position = dim(1, if aperta then -8 else -14, 0.5, 0)
	end
	pagina.CanvasSize = px(0, filas * passo)

	-- A ficha fica ao lado. Em tela em pé, vai para baixo.
	local lado = corpo.X >= 560
	local fw, fh = if lado then math.clamp(corpo.X * 0.24, 190, 280) else corpo.X, if lado then corpo.Y else 176
	quadroArvore.Position = px(18, y)
	quadroArvore.Size = if lado then px(corpo.X - fw - 14, corpo.Y) else px(corpo.X, corpo.Y - fh - 12)
	ficha.Position = if lado then px(18 + corpo.X - fw, y) else px(18, y + corpo.Y - fh)
	ficha.Size = px(fw, fh)
	local apertada = fh < 340
	curta = lado and fh < 250
	titulo.TextSize, descricao.TextSize, mudanca.TextSize = if apertada then 24 else 38, if apertada then 14 else 18, if apertada then 14 else 18
	requisito.TextSize, ramo.TextSize = if apertada then 13 else 15, if apertada then 13 else 15
	local m = if apertada then 10 else 18
	local grande = lado and fh >= 480
	medalhao.Visible, friso.Visible = grande, grande
	titulo.TextXAlignment = if grande then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
	ramo.TextXAlignment, descricao.TextXAlignment, mudanca.TextXAlignment = titulo.TextXAlignment, titulo.TextXAlignment, titulo.TextXAlignment
	requisito.TextXAlignment = titulo.TextXAlignment
	if lado then
		local botao = if apertada then 44 else 54
		local desce = if grande then 100 else 0
		medalhao.Position = dim(0.5, 0, 0, 22)
		titulo.Position, titulo.Size = px(m, m - 4 + desce), dim(1, -2 * m, 0, if apertada then 26 else 56)
		ramo.Position, ramo.Size = px(m, if apertada then 32 else 70 + desce), dim(1, -2 * m, 0, 18)
		descricao.Position, descricao.Size = px(m, if apertada then 54 else 100 + desce), dim(1, -2 * m, 0, if apertada then 54 else 74)
		friso.Position, friso.Size = dim(0.2, 0, 0, 180 + desce), dim(0.6, 0, 0, 1)
		mudanca.Position, mudanca.Size = px(m, if apertada then 110 else 190 + desce), dim(1, -2 * m, 0, if apertada then 38 else 52)
		requisito.Position, requisito.Size = dim(0, m, 1, -botao - m - (if apertada then 42 else 92)), dim(1, -2 * m, 0, if apertada then 38 else 82)
		aprender.AnchorPoint, aprender.Position, aprender.Size = Vector2.new(0, 1), dim(0, m, 1, -m), dim(1, -2 * m, 0, botao)
	else
		titulo.Position, titulo.Size = px(m, 4), dim(1, -2 * m, 0, 26)
		ramo.Position, ramo.Size = px(m, 30), dim(1, -2 * m, 0, 18)
		descricao.Position, descricao.Size = px(m, 50), dim(1, -2 * m, 0, 36)
		mudanca.Position, mudanca.Size = px(m, 88), dim(0.5, -m, 0, 38)
		requisito.Position, requisito.Size = px(m, 128), dim(1, -2 * m, 0, 40)
		aprender.AnchorPoint, aprender.Position, aprender.Size = Vector2.new(1, 1), dim(1, -m, 1, -44), px(130, 44)
	end

	local janela = Vector2.new(quadroArvore.Size.X.Offset, quadroArvore.Size.Y.Offset)
	inteira = math.min((janela.X - 4) / LARGURA, (janela.Y - 4) / ALTURA, 1.25)
	-- No toque, abre maior, para o dedo acertar o nó.
	local z = zoom or math.max(if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 1.17 else 0.62, inteira)
	escala.Scale = z
	arvore.Position = px(math.max(0, (janela.X - LARGURA * z) / 2), math.max(0, (janela.Y - ALTURA * z) / 2))
	mapa.CanvasSize = px(LARGURA * z, ALTURA * z)
end

local function ampliar(delta)
	local antes = escala.Scale
	local meio = mapa.AbsoluteWindowSize / 2
	local foco = mapa.CanvasPosition + meio
	zoom = math.clamp(antes + delta, math.min(0.62, inteira), 1.6)
	ajustar()
	mapa.CanvasPosition = foco * (escala.Scale / antes) - meio
end

local function centrar(o)
	mapa.CanvasPosition = o.posicao * escala.Scale - mapa.AbsoluteWindowSize / 2
end

local pego = nil -- onde o mouse segurou a árvore
-- Os nós que já podem ser aprendidos respiram.
RunService.PreRender:Connect(function()
	if not sombra.Visible or aba ~= "Habilidades" then return end
	if pego then mapa.CanvasPosition = pego.tela - (UserInputService:GetMouseLocation() - pego.mouse) end
	local t = if GuiService.ReducedMotionEnabled then 0.35 else 0.45 + 0.4 * math.sin(os.clock() * 3.2)
	for _, o in nos do
		if o.pulsa and escolhido ~= o.dados then o.brilho.Transparency = t end
	end
end)

-- ABRIR E FECHAR
local restaurar
local contexto = Instance.new("InputContext")
contexto.Name = "Evolucao"
local saida = Instance.new("InputContext")
saida.Name, saida.Enabled = "FecharEvolucao", false

local function mostrar(destino)
	local corpo = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
	if destino and (playerGui:GetAttribute("MochilaVigiliaAberta") or playerGui:GetAttribute("ConversaAberta") or playerGui:GetAttribute("AparenciaAberta") or playerGui:GetAttribute("AjustesAbertos")
		or not (playerGui:GetAttribute("EscolhaConcluida") or playerGui:GetAttribute(CRIACAO) == "Raca") or not corpo or corpo.Health <= 0) then
		playerGui:SetAttribute(ABERTA, sombra.Visible)
		return
	end
	aba = destino or aba
	querRefazer = false
	if not destino then
		if restaurar then
			restaurar()
			restaurar = nil
		end
		return
	end
	if not restaurar then
		local toque, escondidos, parte = GuiService.TouchControlsEnabled, {}, corpo.Health / corpo.MaxHealth
		for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
			if StarterGui:GetCoreGuiEnabled(tipo) then
				table.insert(escondidos, tipo)
				StarterGui:SetCoreGuiEnabled(tipo, false)
			end
		end
		GuiService.TouchControlsEnabled = false
		ProximityPromptService.Enabled = false
		-- Apanhar ou morrer devolve o jogador à luta.
		-- Compara a fração, um instante depois: raça e árvore mudam o teto sem ferir ninguém.
		local aberta = true
		local dano = corpo.HealthChanged:Connect(function()
			task.wait(0.1)
			if not aberta then return end
			local agora = corpo.Health / corpo.MaxHealth
			if agora < parte - 0.004 then mostrar(nil) end
			parte = agora
		end)
		local troca = jogador.CharacterRemoving:Connect(function() mostrar(nil) end)
		restaurar = function()
			aberta = false
			dano:Disconnect()
			troca:Disconnect()
			sombra.Visible, saida.Enabled = false, false
			raca.visivel(false)
			GuiService.TouchControlsEnabled = toque
			ProximityPromptService.Enabled = true
			GuiService.SelectedObject = nil
			for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
			playerGui:SetAttribute(ABERTA, false)
			if playerGui:GetAttribute(CRIACAO) == "Raca" then playerGui:SetAttribute(CRIACAO, nil) end
		end
		sombra.Visible, saida.Enabled = true, true
		playerGui:SetAttribute(ABERTA, true)
	end
	if tocar then tocar("Papel") end
	ajustar()
	raca.visivel(aba == "Raca")
	if aba == "Raca" then raca.mostrar() end
	atualizar()
	if aba == "Habilidades" then
		-- Abre já olhando para o nó escolhido, quando a árvore não cabe inteira.
		task.defer(function() centrar(porNome[escolhido.id]) end)
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = if aba == "Habilidades" then porNome[escolhido.id].botao elseif aba == "Raca" then raca.botao() else linhas[1].somar
	end
end

-- O botão "Evoluir" fica no painel do jogador e pede a abertura por este atributo.
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	local quer = playerGui:GetAttribute(ABERTA) == true
	if quer and not sombra.Visible then mostrar("Stats") elseif not quer and sombra.Visible then mostrar(nil) end
end)
fechar.Activated:Connect(function()
	if playerGui:GetAttribute(CRIACAO) and raca.girando then return end
	mostrar(nil)
end)
abaAtributos.Activated:Connect(function() mostrar("Stats") end)
abaArvore.Activated:Connect(function() mostrar("Habilidades") end)
abaRaca.Activated:Connect(function() mostrar("Raca") end)
refazer.Activated:Connect(function()
	if not refazer.Interactable then return end
	if querRefazer then pedido:FireServer("Redefinir") end
	querRefazer = not querRefazer
	atualizar()
end)
menos.Activated:Connect(function() ampliar(-0.15) end)
mais.Activated:Connect(function() ampliar(0.15) end)
aprender.Activated:Connect(function()
	querRefazer = false
	if aprender.Interactable then pedido:FireServer("Habilidade", escolhido.id) end
end)

-- Arrastar a árvore com o mouse. No toque, a rolagem já faz isso.
UserInputService.InputBegan:Connect(function(entrada)
	if entrada.UserInputType ~= Enum.UserInputType.MouseButton1 or not sombra.Visible or aba ~= "Habilidades" then return end
	local ponto = Vector2.new(entrada.Position.X, entrada.Position.Y)
	local dentro, tamanho = ponto - mapa.AbsolutePosition, mapa.AbsoluteWindowSize
	if dentro.X > 0 and dentro.Y > 0 and dentro.X < tamanho.X - 10 and dentro.Y < tamanho.Y - 10 then
		for _, alvo in playerGui:GetGuiObjectsAtPosition(ponto.X, ponto.Y) do
			if alvo:IsA("GuiButton") then return end
		end
		pego = { mouse = UserInputService:GetMouseLocation(), tela = mapa.CanvasPosition }
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 then pego = nil end
end)

for destino, tecla in { Stats = Enum.KeyCode.T, Habilidades = Enum.KeyCode.H } do
	local acao = Instance.new("InputAction")
	acao.Name = destino
	local ligacao = Instance.new("InputBinding")
	ligacao.KeyCode, ligacao.Parent = tecla, acao
	acao.Pressed:Connect(function()
		if UserInputService:GetFocusedTextBox() or playerGui:GetAttribute(CRIACAO) then return end
		if sombra.Visible and aba == destino then mostrar(nil) else mostrar(destino) end
	end)
	acao.Parent = contexto
end
local voltar = Instance.new("InputAction")
voltar.Name = "Voltar"
local botaoB = Instance.new("InputBinding")
botaoB.KeyCode, botaoB.Parent = Enum.KeyCode.ButtonB, voltar
voltar.Pressed:Connect(function() mostrar(nil) end)
voltar.Parent = saida
contexto.Parent, saida.Parent = script, script

local function aposEscolha() gui.Enabled = playerGui:GetAttribute("EscolhaConcluida") == true or playerGui:GetAttribute(CRIACAO) == "Raca" end
playerGui:GetAttributeChangedSignal("EscolhaConcluida"):Connect(aposEscolha)
-- Última parte da criação do personagem. Com o corpo ainda chegando, tenta de novo.
local function aoCriar()
	aposEscolha()
	ajustar()
	while playerGui:GetAttribute(CRIACAO) == "Raca" and not sombra.Visible do
		mostrar("Raca")
		if not sombra.Visible then task.wait(0.3) end
	end
end
playerGui:GetAttributeChangedSignal(CRIACAO):Connect(aoCriar)
task.defer(aoCriar)
aposEscolha()

-- Vários atributos mudam juntos a cada compra. A tela se refaz uma vez só.
local pendente, girosAntes = false, numero("Giros")
jogador.AttributeChanged:Connect(function(nome)
	if nome == "Giros" then
		if numero("Giros") < girosAntes then task.defer(raca.resultado) end
		girosAntes = numero("Giros")
	end
	if not sombra.Visible or nome == "Folego" then return end
	if nome == "Redefinicoes" and numero("Redefinicoes") < Catalogo.redefinicoes then
		tilintar(0.8, 0.7)
		pular(saldo)
	end
	local id = string.match(nome, "^Hab_(.+)$")
	if id and tem(id) and porNome[id] then task.delay(0.03, festejarHabilidade, porNome[id]) end
	local n = tonumber(string.match(nome, "^Stat(%d+)$"))
	if n and linhas[n] and numero(nome) > 0 then task.delay(0.03, festejarAtributo, n) end
	if pendente then return end
	pendente = true
	task.defer(function()
		pendente = false
		atualizar()
	end)
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	ajustar()
	atualizar()
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	zoom = nil
	ajustar()
	atualizar()
end)
gui.Parent = playerGui
tocar = Sala.sonoplastia(gui)
ajustar()
