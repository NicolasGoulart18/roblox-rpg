--!strict
-- O livro de configurações. Abre na tela inicial e no jogo, pelo atributo AjustesAbertos.
-- Em tela grande é um livro aberto sobre a mesa, com a prévia na página direita. Em tela pequena, uma folha só.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Regras = require(ReplicatedStorage:WaitForChild("AjustesDoJogo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Musica = require(script.Parent:WaitForChild("Musica"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local ABERTA = "AjustesAbertos" -- atributo lido pelas outras telas
local GOTICA = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold)
local LETRA = Font.new("rbxasset://fonts/families/Merriweather.json")
local FORTE = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local vinho, tinta, tintaFraca, creme, ouro = rgb(90, 23, 18), rgb(51, 25, 12), rgb(107, 69, 38), rgb(255, 226, 164), rgb(192, 138, 62)

-- Imagens próprias, feitas no Blender. A mesa vem em quatro pedaços de 960 por 600.
local MESA = { "133036657138255", "80348342135996", "140595931889229", "80767425448814" }
local FOLHA = "rbxassetid://78772762810785"

type Linha = { id: string, nome: string, nota: string?, nomes: { string }?, mouse: boolean? }
type Aba = { nome: string, fita: string, foto: string, titulo: string, texto: string, linhas: { Linha } }
local ABAS: { Aba } = {
	{
		nome = "Som", fita = "130988886349570", foto = "133372934544894", titulo = "Ouça enquanto ajusta",
		texto = "Ao mexer em cada barra, o jogo toca um exemplo.",
		linhas = {
			{ id = "volume", nome = "Volume geral" }, { id = "musica", nome = "Música" }, { id = "efeitos", nome = "Golpes e efeitos" },
			{ id = "ambiente", nome = "Mar, chuva e vento" }, { id = "avisos", nome = "Botões e avisos" },
		},
	},
	{
		nome = "Combate", fita = "118455074319044", foto = "87385139967144", titulo = "Veja como fica",
		texto = "O quadro mostra um golpe com o tremor, o clarão e os números que você escolheu.",
		linhas = {
			{ id = "tremor", nome = "Tremor da tela", nomes = { "Cheio", "Leve", "Sem" } },
			{ id = "claroes", nome = "Clarões", nota = "Leves cansam menos a vista", nomes = { "Cheios", "Leves" } },
			{ id = "numeros", nome = "Números de dano", nomes = { "Mostrar", "Esconder" } },
			{ id = "camera", nome = "Câmera", nota = "Velocidade com o mouse", mouse = true },
		},
	},
	{
		nome = "Interface", fita = "101753097592959", foto = "105629929578017", titulo = "Veja como fica",
		texto = "Os botões crescem e encolhem aqui, antes de você voltar à luta.",
		linhas = {
			{ id = "botoes", nome = "Tamanho dos botões" },
			{ id = "nomes", nome = "Nomes nos botões", nomes = { "No começo", "Sempre" } },
			{ id = "festa", nome = "Festa de conquista", nomes = { "Grande", "Pequena" } },
			{ id = "graficos", nome = "Gráficos", nota = "Leve ajuda aparelhos mais simples", nomes = { "Completo", "Leve" } },
			{ id = "nome", nome = "Meu nome na cabeça", nomes = { "Mostrar", "Esconder" } },
		},
	},
}

local function tela(nome: string, recuo: Enum.ScreenInsets, ordem: number): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name, g.ScreenInsets, g.DisplayOrder, g.ResetOnSpawn, g.Enabled = nome, recuo, ordem, false, false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = playerGui
	return g
end
local fundo, gui = tela("AjustesMesa", Enum.ScreenInsets.None, 54), tela("Ajustes", Enum.ScreenInsets.CoreUISafeInsets, 55)
local som = Sala.sonoplastia(gui)

local function quadro(pai: Instance, nome: string, cor: Color3?): Frame
	local f = Instance.new("Frame")
	f.Name, f.BorderSizePixel = nome, 0
	if cor then f.BackgroundColor3 = cor else f.BackgroundTransparency = 1 end
	f.Parent = pai
	return f
end
local function imagem(pai: Instance, nome: string, arquivo: string, x: number, y: number, w: number, h: number): ImageLabel
	local i = Instance.new("ImageLabel")
	i.Name, i.BackgroundTransparency, i.Image, i.Position, i.Size, i.Parent = nome, 1, arquivo, px(x, y), px(w, h), pai
	return i
end
local function vestirTexto(t: any, conteudo: string, fonte: Font, tamanho: number, cor: Color3)
	t.Text, t.FontFace, t.TextSize, t.TextColor3 = conteudo, fonte, tamanho, cor
end
local function texto(pai: Instance, conteudo: string, fonte: Font, tamanho: number, cor: Color3, x: number, y: number, w: number, h: number, lado: Enum.TextXAlignment?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.BackgroundTransparency, t.Position, t.Size = conteudo, 1, px(x, y), px(w, h)
	t.TextXAlignment, t.TextWrapped = lado or Enum.TextXAlignment.Left, true
	vestirTexto(t, conteudo, fonte, tamanho, cor)
	t.Parent = pai
	return t
end
local function degrade(alvo: Instance, de: Color3, ate: Color3, rotacao: number?)
	local g = Instance.new("UIGradient")
	g.Color, g.Rotation, g.Parent = ColorSequence.new(de, ate), rotacao or 90, alvo
end
local function borda(alvo: Instance, cor: Color3, grossura: number): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode, s.Color, s.Thickness, s.Parent = Enum.ApplyStrokeMode.Border, cor, grossura, alvo
	return s
end
local function botao(pai: Instance, conteudo: string, tamanho: number, aoUsar: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.BackgroundColor3, b.BorderSizePixel = conteudo, rgb(92, 50, 26), 0
	vestirTexto(b, conteudo, GOTICA, tamanho, creme)
	Hud.cantos(b, UDim.new(0, 5))
	borda(b, rgb(176, 122, 52), 2)
	degrade(b, rgb(255, 255, 255), rgb(150, 138, 128))
	b.Activated:Connect(aoUsar)
	b.Parent = pai
	return b
end
-- Risco com um losango no meio, debaixo dos títulos.
local function ornamento(pai: Instance, x: number, y: number, w: number)
	for _, lado in { 0, 1 } do
		local r = quadro(pai, "Risco", rgb(122, 74, 34))
		r.Position, r.Size = px(x + lado * w * 0.56, y), px(w * 0.44, 2)
		local fade = Instance.new("UIGradient")
		fade.Transparency = if lado == 0 then NumberSequence.new(1, 0) else NumberSequence.new(0, 1)
		fade.Parent = r
	end
	local l = quadro(pai, "Losango", rgb(142, 42, 32))
	l.AnchorPoint, l.Position, l.Size, l.Rotation = MEIO, px(x + w / 2, y + 1), px(13, 13), 45
	borda(l, rgb(122, 74, 34), 2)
end

-- EXEMPLOS DE SOM
local chuva = Instance.new("AudioPlayer")
chuva.Name, chuva.Asset, chuva.Volume = "Exemplo de chuva", "rbxassetid://9120018695", 0
do
	local saida, fio = Instance.new("AudioDeviceOutput"), Instance.new("Wire")
	fio.SourceInstance, fio.TargetInstance, fio.Parent = chuva, saida, saida
	chuva.Parent, saida.Parent = saida, gui
end
local exemploApos, vezDaChuva = 0, 0
local function exemplo(id: string)
	if os.clock() < exemploApos then return end
	exemploApos = os.clock() + 0.32
	local camera = workspace.CurrentCamera
	local perto = camera.CFrame * Vector3.new(0, 0, -4)
	if id == "musica" then Musica.amostra()
	elseif id == "volume" or id == "efeitos" then Efeitos.som("Lamina", perto)
	elseif id == "avisos" then Efeitos.som("Tchim", perto, 1, 0.8)
	elseif id == "ambiente" then
		vezDaChuva += 1
		local minha = vezDaChuva
		if not chuva.IsPlaying then chuva:Play() end
		TweenService:Create(chuva, TweenInfo.new(0.15), { Volume = 0.75 * Ajustes.som("ambiente") }):Play()
		task.delay(1.6, function()
			if vezDaChuva ~= minha then return end
			TweenService:Create(chuva, TweenInfo.new(0.5), { Volume = 0 }):Play()
			task.wait(0.5)
			if vezDaChuva == minha then chuva:Stop() end
		end)
	end
end

-- CONTROLES
type Medidas = { letra: number, nota: number, valor: number, barra: number, opcao: number, alto: number, folga: number }
local refazer: { (string) -> () } = {} -- cada controle na tela acompanha o valor guardado
local arrastando: { mover: (number) -> (), toque: InputObject?, rolo: ScrollingFrame? }? = nil
local primeiro: GuiObject? = nil

local function barra(pai: Frame, l: Linha, m: Medidas, rolo: ScrollingFrame?)
	local regra = Regras.regra(l.id) :: any
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.BackgroundTransparency, b.AutoButtonColor = l.id, "", 1, false
	b.AnchorPoint, b.Size = Vector2.new(1, 0.5), px(m.barra, math.max(40, m.alto))
	b.Parent = pai
	local trilho = quadro(b, "Trilho", rgb(58, 33, 18))
	trilho.AnchorPoint, trilho.Position, trilho.Size = MEIO, UDim2.fromScale(0.5, 0.5), dim(1, 0, 0, 14)
	Hud.cantos(trilho, UDim.new(0.5, 0))
	borda(trilho, rgb(30, 15, 8), 1)
	local cheio = quadro(trilho, "Cheio", rgb(206, 78, 56))
	cheio.Position = px(3, 3)
	Hud.cantos(cheio, UDim.new(0.5, 0))
	degrade(cheio, rgb(255, 255, 255), rgb(140, 90, 90))
	local pino = quadro(trilho, "Pino", rgb(226, 170, 86))
	pino.AnchorPoint, pino.Size, pino.Rotation, pino.ZIndex = MEIO, px(23, 23), 45, 3
	Hud.cantos(pino, UDim.new(0, 5))
	borda(pino, rgb(75, 42, 16), 2)
	degrade(pino, rgb(255, 255, 255), rgb(150, 120, 90), 0)
	local valor = texto(pai, "", GOTICA, m.valor, vinho, 0, 0, 52, 30, Enum.TextXAlignment.Right)
	valor.Name, valor.AnchorPoint = "Valor", Vector2.new(1, 0.5)
	b.Position, valor.Position = dim(1, -66, 0.5, 0), dim(1, 0, 0.5, 0)
	local function mostrar(id: string)
		if id ~= l.id then return end
		local n = Ajustes.ler(l.id) :: number
		local parte = (n - regra.min) / (regra.max - regra.min)
		cheio.Size, pino.Position = dim(parte, -6, 1, -6), UDim2.fromScale(parte, 0.5)
		valor.Text = tostring(n)
	end
	table.insert(refazer, mostrar)
	mostrar(l.id)
	local function mover(x: number)
		local parte = math.clamp((x - trilho.AbsolutePosition.X) / math.max(1, trilho.AbsoluteSize.X), 0, 1)
		local antes = Ajustes.ler(l.id)
		Ajustes.mudar(l.id, regra.min + parte * (regra.max - regra.min))
		if Ajustes.ler(l.id) ~= antes then exemplo(l.id) end
	end
	b.InputBegan:Connect(function(entrada)
		local toque = entrada.UserInputType == Enum.UserInputType.Touch
		if not toque and entrada.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		arrastando = { mover = mover, toque = if toque then entrada else nil, rolo = rolo }
		if rolo then rolo.ScrollingEnabled = false end
		mover(entrada.Position.X)
	end)
	-- No controle, esquerda e direita mudam o valor da barra escolhida.
	b.NextSelectionLeft, b.NextSelectionRight = b, b
	b:SetAttribute("Passo", regra.passo)
	if not primeiro then primeiro = b end
end

local function opcoes(pai: Frame, l: Linha, m: Medidas)
	local regra = Regras.regra(l.id) :: any
	local fila = quadro(pai, l.id)
	fila.AnchorPoint, fila.Position, fila.Size = Vector2.new(1, 0.5), dim(1, 0, 0.5, 0), dim(1, 0, 0, m.alto)
	local lista = Instance.new("UIListLayout")
	lista.FillDirection, lista.Padding, lista.SortOrder = Enum.FillDirection.Horizontal, UDim.new(0, m.folga), Enum.SortOrder.LayoutOrder
	lista.HorizontalAlignment, lista.Parent = Enum.HorizontalAlignment.Right, fila
	local botoes: { [string]: { botao: TextButton, borda: UIStroke } } = {}
	for n, id in regra.opcoes do
		local b = Instance.new("TextButton")
		b.Name, b.LayoutOrder, b.BorderSizePixel, b.AutoButtonColor = id, n, 0, false
		b.AutomaticSize, b.Size, b.BackgroundColor3 = Enum.AutomaticSize.X, px(0, m.alto), rgb(138, 42, 28)
		vestirTexto(b, (l.nomes :: { string })[n], LETRA, m.opcao, tintaFraca)
		local margem = Instance.new("UIPadding")
		margem.PaddingLeft, margem.PaddingRight, margem.Parent = UDim.new(0, 13), UDim.new(0, 13), b
		Hud.cantos(b, UDim.new(0, 4))
		local contorno = borda(b, ouro, 2)
		b.Activated:Connect(function()
			if Ajustes.ler(l.id) == id then return end
			som("Toque")
			Ajustes.mudar(l.id, id)
		end)
		b.Parent = fila
		botoes[id] = { botao = b, borda = contorno }
		if not primeiro and n == 1 then primeiro = b end
	end
	local function mostrar(id: string)
		if id ~= l.id then return end
		for valor, b in botoes do
			local sim = valor == Ajustes.ler(l.id)
			b.botao.BackgroundTransparency, b.borda.Transparency = if sim then 0 else 1, if sim then 0 else 1
			b.botao.TextColor3, b.botao.FontFace = if sim then rgb(255, 230, 180) else tintaFraca, if sim then FORTE else LETRA
		end
	end
	table.insert(refazer, mostrar)
	mostrar(l.id)
end

local function linha(pai: Instance, l: Linha, m: Medidas, x: number, y: number, w: number, h: number, empilha: boolean, rolo: ScrollingFrame?)
	local f = quadro(pai, l.nome)
	f.Position, f.Size = px(x, y), px(w, h)
	local alvo = f
	local altoDoTexto = if empilha then h * 0.46 else h
	local nome = texto(f, l.nome, FORTE, m.letra, tinta, 0, if l.nota then altoDoTexto / 2 - m.letra else altoDoTexto / 2 - m.letra * 0.7, w * (if empilha then 1 else 0.6), m.letra * 1.4)
	nome.TextWrapped = false
	if l.nota then texto(f, l.nota, LETRA, m.nota, tintaFraca, 0, altoDoTexto / 2 + m.letra * 0.32, w * (if empilha then 1 else 0.6), m.nota * 1.5).TextWrapped = false end
	if empilha then
		alvo = quadro(f, "Controle")
		alvo.Position, alvo.Size = px(0, h * 0.44), px(w, h * 0.5)
	end
	if l.nomes then opcoes(alvo, l, m) else barra(alvo, l, m, rolo) end
	-- Pontilhado que separa as linhas.
	local risco = quadro(f, "Risco", rgb(90, 50, 20))
	risco.Position, risco.Size, risco.BackgroundTransparency = dim(0, 0, 1, -2), dim(1, 0, 0, 2), 0.72
end

local function visiveis(aba: Aba): { Linha }
	local lista: { Linha } = {}
	for _, l in aba.linhas do
		-- A velocidade da câmera só vale para o mouse.
		if not l.mouse or UserInputService.MouseEnabled then table.insert(lista, l) end
	end
	return lista
end

-- ESTADO
local atual = 1
local restaurar: (() -> ())? = nil
local quadroVivo: ((string?) -> ())? = nil
local montar: () -> ()
local function fechar()
	playerGui:SetAttribute(ABERTA, false)
end
local function padrao()
	som("Papel")
	for _, l in ABAS[atual].linhas do
		local regra = Regras.regra(l.id)
		if regra then Ajustes.mudar(l.id, regra.padrao) end
	end
end
local function trocarAba(n: number)
	if atual == n then return end
	atual = n
	som("Papel")
	montar()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = primeiro end
end

-- PRÉVIA: a figura da página direita, que reage às escolhas
local function previa(pai: Frame, aba: Aba): (string?) -> ()
	local foto = imagem(pai, "Quadro", "rbxassetid://" .. aba.foto, 1064, 192, 600, 440)
	local dentro = quadro(foto, "Dentro")
	dentro.Position, dentro.Size, dentro.ClipsDescendants = px(29, 25), px(542, 382), true
	local calmo = GuiService.ReducedMotionEnabled
	if aba.nome == "Combate" then
		local clarao = quadro(dentro, "Clarao", rgb(255, 236, 200))
		clarao.Size, clarao.BackgroundTransparency, clarao.ZIndex = UDim2.fromScale(1, 1), 1, 2
		local numeros: { TextLabel } = {}
		for n, d in { { "48!", 330, 60, 74, rgb(255, 211, 90) }, { "21", 150, 104, 46, rgb(255, 241, 207) }, { "19", 440, 150, 44, rgb(255, 241, 207) } } :: { { any } } do
			local t = texto(dentro, d[1], GOTICA, d[4], d[5], d[2] - 80, d[3] - 40, 160, 80, Enum.TextXAlignment.Center)
			t.ZIndex, t.Rotation = 3, if n == 1 then -7 else 0
			local s = Instance.new("UIStroke")
			s.Color, s.Thickness, s.Parent = rgb(74, 18, 6), if n == 1 then 3 else 2, t
			numeros[n] = t
		end
		local function golpe(id: string?)
			local mostra = Ajustes.ler("numeros") == "sim"
			for _, t in numeros do t.Visible = mostra end
			if calmo or not foto.Parent then return end
			if not id or id == "numeros" then
				for n, t in numeros do
					t.Size = px(160, 80)
					local y = t.Position.Y.Offset
					t.Position = px(t.Position.X.Offset, y + 26)
					TweenService:Create(t, TweenInfo.new(0.35 + n * 0.05, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = px(t.Position.X.Offset, y) }):Play()
				end
			end
			if not id or id == "claroes" then
				clarao.BackgroundTransparency = 1 - 0.55 * Ajustes.clarao()
				TweenService:Create(clarao, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
			end
			if not id or id == "tremor" then
				local forca, inicio = 13 * Ajustes.tremor(), os.clock()
				task.spawn(function()
					while foto.Parent and os.clock() - inicio < 0.45 do
						local resta = forca * (1 - (os.clock() - inicio) / 0.45)
						foto.Position = px(1064 + math.noise(os.clock() * 30, 1) * resta * 2, 192 + math.noise(os.clock() * 30, 7) * resta * 2)
						RunService.PreRender:Wait()
					end
					if foto.Parent then foto.Position = px(1064, 192) end
				end)
			end
		end
		task.spawn(function()
			task.wait(0.5)
			while foto.Parent do
				if fundo.Enabled then golpe() end
				task.wait(3.2)
			end
		end)
		return golpe
	elseif aba.nome == "Interface" then
		local fila = quadro(dentro, "Botoes")
		fila.AnchorPoint, fila.Position, fila.Size = Vector2.new(0.5, 1), dim(0.5, 0, 1, -22), px(400, 50)
		local escala = Instance.new("UIScale")
		escala.Parent = fila
		local botoes: { TextButton } = {}
		for n, d in { { "escudo", "Defender" }, { "esquiva", "Esquivar" }, { "espada", "Atacar" }, { "pesado", "Pesado" }, { "rolar", "Rolar" }, { "investida", "Investida", true } } :: { { any } } do
			local b = Hud.botao(fila, d[2], if d[3] then Hud.cores.vinho else nil)
			b.Interactable, b.Selectable = false, false
			b.AnchorPoint, b.Position, b.Size = MEIO, px(33 + (n - 1) * 67, 25), if d[3] then px(54, 54) else px(46, 46)
			Hud.trocarIcone(b, d[1], 0.56)
			local legenda = b:FindFirstChild("Legenda") :: TextLabel
			legenda.Text, legenda.TextSize = d[2], 14
			botoes[n] = b
		end
		local vez = 0
		local function mostrar(id: string?)
			local cheia = Ajustes.botoes() * 1.06
			if id == "botoes" and not calmo then
				TweenService:Create(escala, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = cheia }):Play()
			else
				escala.Scale = cheia
			end
			if not id or id == "nomes" then
				vez += 1
				local minha = vez
				for _, b in botoes do b:SetAttribute("Ensinar", true) end
				if Ajustes.ler("nomes") ~= "sempre" then
					task.delay(2.2, function()
						if vez ~= minha then return end
						for _, b in botoes do b:SetAttribute("Ensinar", nil) end
					end)
				end
			elseif id == "festa" then
				local grande = Ajustes.ler("festa") == "grande"
				Pecas.faiscar(dentro, UDim2.fromScale(0.5, 0.4), rgb(255, 214, 130), if grande then 20 else 7, if grande then 190 else 70)
			end
		end
		mostrar()
		return mostrar
	end
	return function() end
end

-- LIVRO: medidas do desenho original, de 1920 por 845, ampliadas de uma vez
local mesa = quadro(fundo, "Tampo", rgb(16, 10, 7))
mesa.Size, mesa.Active = UDim2.fromScale(1, 1), true
local livro = quadro(mesa, "Livro")
livro.AnchorPoint, livro.Position, livro.Size = MEIO, UDim2.fromScale(0.5, 0.5), px(1920, 845)
local escalaDoLivro = Instance.new("UIScale")
escalaDoLivro.Parent = livro
for n, id in MESA do
	imagem(livro, "Mesa", "rbxassetid://" .. id, (n - 1) % 2 * 960, math.floor((n - 1) / 2) * 600 - 178, 960, 600)
end
local fitas: { ImageLabel } = {}
for n, aba in ABAS do
	local f = imagem(livro, "Fitas", "rbxassetid://" .. aba.fita, 148, 122, 236, 380)
	f.ImageRectSize, f.ZIndex = Vector2.new(236, 380), 2
	fitas[n] = f
end
local paginas = quadro(livro, "Paginas")
paginas.Size, paginas.ZIndex = UDim2.fromScale(1, 1), 3

-- FOLHA: para telas pequenas
local capa = quadro(gui, "Capa", rgb(58, 33, 20))
borda(capa, rgb(28, 16, 10), 2)
Hud.cantos(capa, UDim.new(0, 6))

local function montarLivro(aba: Aba)
	for n, f in fitas do f.Visible = n == atual end
	for n, outra in ABAS do
		local sim = n == atual
		local b = Instance.new("TextButton")
		b.Name, b.BackgroundTransparency, b.AnchorPoint, b.ZIndex = outra.nome, 1, MEIO, 4
		b.Position, b.Size = px(if sim then 282 else 300, 186 + (n - 1) * 120), px(200, 92)
		vestirTexto(b, outra.nome, GOTICA, if sim then 47 else 40, if sim then creme else rgb(243, 207, 146))
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Transparency, s.Parent = rgb(36, 14, 6), 2, 0.2, b
		b.Activated:Connect(function() trocarAba(n) end)
		b.Parent = paginas
	end
	texto(paginas, aba.nome, GOTICA, 72, vinho, 428, 84, 572, 66, Enum.TextXAlignment.Center)
	ornamento(paginas, 428, 164, 572)
	local m: Medidas = { letra = 27, nota = 18, valor = 31, barra = 264, opcao = 22, alto = 42, folga = 8 }
	for n, l in visiveis(aba) do linha(paginas, l, m, 428, 180 + (n - 1) * 88, 572, 88, false) end
	local voltar = botao(paginas, "Voltar", 32, fechar)
	voltar.Position, voltar.Size = px(428, 700), px(120, 58)
	local limpar = botao(paginas, "Voltar ao padrão", 32, padrao)
	limpar.Position, limpar.Size = px(780, 700), px(220, 58)
	texto(paginas, aba.titulo, GOTICA, 57, vinho, 1084, 90, 560, 60, Enum.TextXAlignment.Center)
	ornamento(paginas, 1084, 164, 560)
	quadroVivo = previa(paginas, aba)
	texto(paginas, aba.texto, LETRA, 25, rgb(71, 38, 15), 1104, 628, 520, 80, Enum.TextXAlignment.Center)
end

local function montarFolha(aba: Aba, w: number, h: number)
	local emPe = w < h
	capa.AnchorPoint, capa.Position = MEIO, UDim2.fromScale(0.5, 0.5)
	local cw, ch = math.min(w - 12, 900), math.min(h - 8, 760)
	capa.Size = px(cw, ch)
	local lado = if emPe then 0 else 118
	local topo = if emPe then 54 else 8
	local pe = if emPe then 58 else 8
	for n, outra in ABAS do
		local sim = n == atual
		local b = botao(capa, outra.nome, 22, function() trocarAba(n) end)
		b.BackgroundColor3 = if sim then rgb(138, 42, 28) else rgb(92, 50, 26)
		if emPe then
			b.Position, b.Size = dim((n - 1) / 3, 6, 0, 6), dim(1 / 3, -12, 0, 42)
		else
			b.Position, b.Size = px(8, 8 + (n - 1) * 50), px(104, 44)
		end
	end
	local voltar = botao(capa, "Voltar", 22, fechar)
	if emPe then
		voltar.Position, voltar.Size = dim(0, 6, 1, -50), dim(0.5, -12, 0, 44)
	else
		voltar.Position, voltar.Size = dim(0, 8, 1, -52), px(104, 44)
	end
	local papel = imagem(capa, "Papel", FOLHA, lado + 8, topo, cw - lado - 16, ch - topo - pe)
	borda(papel, rgb(120, 76, 36), 2)
	local rolo = Instance.new("ScrollingFrame")
	rolo.Name, rolo.BackgroundTransparency, rolo.BorderSizePixel = "Linhas", 1, 0
	rolo.Position, rolo.Size = px(14, 6), dim(1, -24, 1, -12)
	rolo.ScrollBarThickness, rolo.ScrollBarImageColor3, rolo.ScrollingDirection = 5, rgb(122, 74, 34), Enum.ScrollingDirection.Y
	rolo.Parent = papel
	local util = cw - lado - 16 - 24 - 12
	local empilha = util < 470
	local m: Medidas = { letra = 20, nota = 14, valor = 24, barra = if empilha then util - 80 else math.min(280, util * 0.4), opcao = 17, alto = if empilha then 38 else 40, folga = 6 }
	local altura = if empilha then 92 elseif h < 420 then 52 else 60
	local lista = visiveis(aba)
	for n, l in lista do linha(rolo, l, m, 2, (n - 1) * altura, util, altura, empilha, rolo) end
	local limpar = botao(if emPe then capa else rolo :: Instance, "Voltar ao padrão", if emPe then 20 else 21, padrao)
	if emPe then
		limpar.Position, limpar.Size = dim(0.5, 6, 1, -50), dim(0.5, -12, 0, 44)
	else
		limpar.Position, limpar.Size = px(util - 170, #lista * altura + 10), px(170, 42)
	end
	rolo.CanvasSize = px(0, #lista * altura + (if emPe then 6 else 62))
	quadroVivo = nil
end

montar = function()
	refazer, arrastando, primeiro = {}, nil, nil
	paginas:ClearAllChildren()
	for _, d in capa:GetChildren() do
		if d:IsA("GuiObject") then d:Destroy() end
	end
	local vista = workspace.CurrentCamera.ViewportSize
	local s = math.min(vista.X / 1620, vista.Y / 845)
	-- Em telas muito largas, a mesa ainda alcança as bordas.
	if vista.X / s > 1920 then s = math.min(vista.X / 1920, vista.Y / 790) end
	local grande = s >= 0.7
	escalaDoLivro.Scale = s
	livro.Visible, capa.Visible = grande, not grande
	mesa.BackgroundTransparency = if grande then 0 else 0.25
	if grande then montarLivro(ABAS[atual]) else montarFolha(ABAS[atual], gui.AbsoluteSize.X, gui.AbsoluteSize.Y) end
end

-- ARRASTAR
UserInputService.InputChanged:Connect(function(entrada)
	local a = arrastando
	if a and (entrada == a.toque or (not a.toque and entrada.UserInputType == Enum.UserInputType.MouseMovement)) then a.mover(entrada.Position.X) end
end)
UserInputService.InputEnded:Connect(function(entrada)
	local a = arrastando
	if a and (entrada == a.toque or (not a.toque and entrada.UserInputType == Enum.UserInputType.MouseButton1)) then
		arrastando = nil
		if a.rolo then a.rolo.ScrollingEnabled = true end
	end
end)

-- CONTROLE: B volta, os botões de cima trocam de aba e o direcional muda a barra escolhida
local contexto = Instance.new("InputContext")
contexto.Name, contexto.Enabled = "TelaDeAjustes", false
local function acao(nome: string, tecla: Enum.KeyCode, aoUsar: () -> ())
	local a, l = Instance.new("InputAction"), Instance.new("InputBinding")
	a.Name, l.KeyCode, l.Parent = nome, tecla, a
	a.Pressed:Connect(aoUsar)
	a.Parent = contexto
end
local function passo(sinal: number)
	local b = GuiService.SelectedObject
	local quanto = b and b:GetAttribute("Passo")
	if not b or typeof(quanto) ~= "number" then return end
	Ajustes.mudar(b.Name, (Ajustes.ler(b.Name) :: number) + sinal * quanto)
	exemplo(b.Name)
end
acao("Voltar", Enum.KeyCode.ButtonB, fechar)
acao("Aba anterior", Enum.KeyCode.ButtonL1, function() trocarAba((atual - 2) % #ABAS + 1) end)
acao("Aba seguinte", Enum.KeyCode.ButtonR1, function() trocarAba(atual % #ABAS + 1) end)
acao("Menos", Enum.KeyCode.DPadLeft, function() passo(-1) end)
acao("Mais", Enum.KeyCode.DPadRight, function() passo(1) end)
contexto.Parent = script

Ajustes.aoMudar(function(id)
	if not restaurar then return end
	for _, mostrar in refazer do mostrar(id) end
	if quadroVivo then quadroVivo(id) end
end)

-- ABRIR E FECHAR
local function abrir()
	if restaurar then return end
	local noMenu = playerGui:GetAttribute("MenuAberto") == true
	local corpo = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
	local livre = noMenu or (playerGui:GetAttribute("EscolhaConcluida") and corpo and corpo.Health > 0
		and not playerGui:GetAttribute("EvolucaoAberta") and not playerGui:GetAttribute("MochilaVigiliaAberta")
		and not playerGui:GetAttribute("ConversaAberta"))
	if not livre or playerGui:GetAttribute("AparenciaAberta") then
		fechar()
		return
	end
	local ligacoes: { RBXScriptConnection } = {}
	local toque, convites = GuiService.TouchControlsEnabled, ProximityPromptService.Enabled
	local escondidos: { Enum.CoreGuiType } = {}
	for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
		if StarterGui:GetCoreGuiEnabled(tipo) then
			table.insert(escondidos, tipo)
			StarterGui:SetCoreGuiEnabled(tipo, false)
		end
	end
	GuiService.TouchControlsEnabled, ProximityPromptService.Enabled = false, false
	if not noMenu and corpo then
		-- Apanhar ou morrer devolve o jogador à luta.
		local vida = corpo.Health
		table.insert(ligacoes, corpo.HealthChanged:Connect(function(agora)
			if agora < vida - 0.1 then fechar() end
			vida = agora
		end))
		table.insert(ligacoes, jogador.CharacterRemoving:Connect(fechar))
		-- Ele não anda às cegas enquanto lê.
		table.insert(ligacoes, RunService.PreRender:Connect(function() jogador:Move(Vector3.zero) end))
	end
	table.insert(ligacoes, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() montar() end))
	restaurar = function()
		for _, l in ligacoes do l:Disconnect() end
		fundo.Enabled, gui.Enabled, contexto.Enabled = false, false, false
		arrastando, quadroVivo = nil, nil
		paginas:ClearAllChildren()
		GuiService.TouchControlsEnabled, ProximityPromptService.Enabled, GuiService.SelectedObject = toque, convites, nil
		for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
	end
	atual = 1
	fundo.Enabled, gui.Enabled, contexto.Enabled = true, true, true
	montar()
	som("Papel")
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = primeiro end
end
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	if playerGui:GetAttribute(ABERTA) == true then
		abrir()
	elseif restaurar then
		local volta = restaurar
		restaurar = nil
		volta()
		som("Toque")
	end
end)

-- As imagens chegam antes de o livro abrir pela primeira vez.
local antecipar: { string } = { FOLHA }
for _, id in MESA do table.insert(antecipar, "rbxassetid://" .. id) end
for _, aba in ABAS do
	table.insert(antecipar, "rbxassetid://" .. aba.fita)
	table.insert(antecipar, "rbxassetid://" .. aba.foto)
end
pcall(function() ContentProvider:PreloadAsync(antecipar) end)
