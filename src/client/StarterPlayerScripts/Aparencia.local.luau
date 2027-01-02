-- Tela de aparência: cabelo, cor do cabelo, rosto, barba, pele e roupa, com prévia ao vivo.
-- Abre na primeira entrada e no espelho da estalagem. Só "Pronto" envia a escolha; o servidor confere.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Aparencia = require(ReplicatedStorage:WaitForChild("Aparencia"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Boneco = require(script.Parent:WaitForChild("Boneco"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Aparencia")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local cores, quadro, traco, escrever = Pecas.cores, Pecas.quadro, Pecas.traco, Pecas.escrever
local GOTICA, LETRA = Enum.Font.GrenzeGotisch, Enum.Font.Merriweather
local MEIO = Vector2.new(0.5, 0.5)
local ABERTA = "AparenciaAberta" -- atributo lido pelas outras telas
local CRIACAO = "Criacao" -- em que tela da criação o jogador novo está
local DOURADO = { claro = rgb(255, 244, 214), cor = rgb(255, 214, 130), fundo = rgb(150, 90, 30) }
local LINHAS = {
	{ campo = "cabelo", titulo = "Cabelo" },
	{ campo = "corCabelo", titulo = "Cor do cabelo", tons = true },
	{ campo = "rosto", titulo = "Rosto" },
	{ campo = "barba", titulo = "Barba" },
	{ campo = "pele", titulo = "Pele", tons = true, corpo = true },
	{ campo = "roupa", titulo = "Cor da roupa", tons = true, corpo = true },
}
local BOLA, VAO = 38, 4

local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "Aparencia", 9, false
gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
local sombra = quadro(gui, "Fundo", rgb(12, 8, 6))
sombra.Position, sombra.Size = px(-120, -120), dim(1, 240, 1, 240)
sombra.BackgroundTransparency, sombra.Visible, sombra.Active = 0.22, false, true
local livro, folha = Pecas.painel(sombra, "Livro")
livro.AnchorPoint, livro.Position = MEIO, dim(0.5, 0, 0.5, 6)
Pecas.fita(livro, "Aparência", 220)

-- PRÉVIA
local palco = quadro(folha, "Palco", rgb(30, 21, 16))
palco.ClipsDescendants, palco.Active = true, true
traco(palco, rgb(38, 22, 14), 3)
Pecas.envelhecer(palco, rgb(6, 4, 3), 0.7, 30)
local halo = Instance.new("ImageLabel")
halo.Name, halo.BackgroundTransparency, halo.Image = "Halo", 1, "rbxasset://textures/glow.png"
halo.AnchorPoint, halo.Position, halo.ImageColor3, halo.ImageTransparency, halo.ZIndex = MEIO, UDim2.fromScale(0.5, 0.55), rgb(214, 170, 110), 0.55, 2
halo.Parent = palco
local vista = Instance.new("ViewportFrame")
vista.Name, vista.BackgroundTransparency, vista.ZIndex, vista.Size = "Avatar", 1, 3, UDim2.fromScale(1, 1)
vista.Ambient, vista.LightColor, vista.LightDirection = rgb(150, 138, 126), rgb(255, 236, 208), Vector3.new(0.5, -0.6, 1)
vista.Parent = palco
local mundo = Instance.new("WorldModel")
mundo.Parent = vista
local camera = Instance.new("Camera")
camera.FieldOfView, camera.Parent = 30, vista
vista.CurrentCamera = camera
local dica = escrever(palco, "Dica", "Arraste para girar", LETRA, rgb(206, 186, 154))
dica.AnchorPoint, dica.Position, dica.Size, dica.ZIndex = Vector2.new(0.5, 1), dim(0.5, 0, 1, -8), px(220, 20), 5
dica.TextSize, dica.TextXAlignment = 15, Enum.TextXAlignment.Center

-- LISTA
local rolo = Instance.new("ScrollingFrame")
rolo.Name, rolo.BackgroundTransparency, rolo.BorderSizePixel = "Opcoes", 1, 0
rolo.ScrollBarThickness, rolo.ScrollBarImageColor3, rolo.ScrollingDirection = 5, cores.bronze, Enum.ScrollingDirection.Y
rolo.Parent = folha
local sortear = Pecas.botaoMadeira(folha, "Sortear", "Sortear")
local pronto = Pecas.botaoVinho(folha, "Pronto", "Pronto")
local fechar = Pecas.botaoVinho(folha, "Fechar", "×")
fechar.AnchorPoint, fechar.Position, fechar.Size, fechar.TextSize = Vector2.new(1, 0), dim(1, -18, 0, 16), px(44, 44), 32

local escolha = Catalogo.aparenciaInicial()
local boneco, tocar = nil, nil
local perto, noCorpo, virada, pego = 1, false, 0.45, nil
local saindo = false

local function raca() return jogador:GetAttribute("Raca") end
-- Por que uma linha não muda nada agora. Sem motivo, a linha vale.
local function motivo(campo)
	if campo == "barba" and raca() == "anao" then return "o anão já tem a dele" end
	if campo == "pele" and raca() == "orc" then return "o orc tem pele verde" end
	if campo == "corCabelo" and (escolha.cabelo == "avatar" or escolha.cabelo == "careca")
		and (escolha.barba == "nenhuma" or raca() == "anao") then return "escolha um cabelo ou barba" end
	return nil
end

local function atualizar()
	for _, l in LINHAS do
		local o = Catalogo.opcaoAparencia(l.campo, escolha[l.campo])
		local por = motivo(l.campo)
		l.rotulo.Text = if por then string.format("%s · <i>%s</i>", l.titulo, por) elseif l.tons then string.format("%s · <b>%s</b>", l.titulo, o.nome) else l.titulo
		if l.nome then l.nome.Text = o.nome end
		for id, b in l.bolas or {} do
			local sim = id == escolha[l.campo]
			b.contorno.Color, b.contorno.Thickness = if sim then cores.vinho else rgb(96, 66, 42), if sim then 4 else 1.5
			b.botao.BackgroundTransparency = if por then 0.6 else 0
		end
	end
end

local function vestir()
	if boneco then Aparencia.vestir(boneco, escolha, raca()) end
end

local function mudar(linha, id)
	if saindo then return end
	escolha[linha.campo] = id
	noCorpo = linha.corpo == true
	if tocar then tocar("Toque") end
	vestir()
	atualizar()
end

local function arredondar(alvo, raio)
	local canto = Instance.new("UICorner")
	canto.CornerRadius, canto.Parent = raio, alvo
end

for _, l in LINHAS do
	local lista = Catalogo.aparencia[l.campo]
	l.caixa = quadro(rolo, l.campo, rgb(0, 0, 0))
	l.caixa.BackgroundTransparency = 1
	l.rotulo = escrever(l.caixa, "Rotulo", l.titulo, LETRA, cores.tinta)
	l.rotulo.Size, l.rotulo.TextSize, l.rotulo.RichText = dim(1, 0, 0, 20), 16, true
	l.rotulo.TextTruncate = Enum.TextTruncate.AtEnd
	if l.tons then
		l.bolas = {}
		for n, o in lista do
			local b = Instance.new("TextButton")
			b.Name, b.Text, b.BorderSizePixel, b.AutoButtonColor = o.id, if o.cor then "" else "Meu", 0, true
			b.Font, b.TextSize, b.TextColor3, b.BackgroundColor3 = LETRA, 13, cores.creme, o.cor or cores.couro
			arredondar(b, UDim.new(1, 0))
			b.Parent = l.caixa
			l.bolas[o.id] = { botao = b, contorno = traco(b, cores.ouro, 1.5), ordem = n }
			b.Activated:Connect(function() mudar(l, o.id) end)
		end
	else
		local function passo(nome, sinal, lado)
			local b = Pecas.botaoMadeira(l.caixa, nome, sinal)
			b.AnchorPoint, b.Position, b.Size, b.TextSize = Vector2.new(lado, 0), dim(lado, 0, 0, 23), px(48, 44), 30
			b.Activated:Connect(function()
				local aqui = 1
				for n, o in lista do
					if o.id == escolha[l.campo] then aqui = n end
				end
				mudar(l, lista[(aqui - 1 + (if lado == 0 then -1 else 1)) % #lista + 1].id)
			end)
			return b
		end
		l.antes, l.depois = passo("Anterior", "‹", 0), passo("Proximo", "›", 1)
		local faixa = quadro(l.caixa, "Faixa", rgb(226, 204, 162))
		faixa.Position, faixa.Size, faixa.BackgroundTransparency = px(54, 23), dim(1, -108, 0, 44), 0.25
		traco(faixa, rgb(150, 104, 52), 1)
		l.nome = escrever(faixa, "Nome", "", GOTICA, cores.vinho)
		l.nome.Size, l.nome.TextSize, l.nome.TextXAlignment = UDim2.fromScale(1, 1), 26, Enum.TextXAlignment.Center
	end
end

local function ajustar()
	local tela = gui.AbsoluteSize
	local w, h = math.clamp(tela.X - 20, 300, 980), math.clamp(tela.Y - 40, 260, 650)
	livro.Size = px(w, h)
	w, h = w - 16, h - 16 -- a folha fica dentro da moldura
	local lado = w >= 560
	local lw = if lado then math.clamp(w * 0.44, 270, 400) else w - 32
	local topo = if lado then 20 else math.floor(h * 0.36) + 30
	local pw, ph = if lado then w - lw - 50 else w - 32, if lado then h - 36 else topo - 42
	palco.Position, palco.Size = px(16, 18), px(pw, ph)
	halo.Size = px(ph * 1.2, ph * 1.2)
	dica.Visible = ph > 240
	local baixa = lado and h < 420 -- celular deitado: a lista começa no topo, ao lado do ×
	local x, botao = if lado then pw + 34 else 16, if h < 420 then 44 else 52
	if lado then topo = if baixa then 20 else 66 end
	local lista = if baixa then lw - 50 else lw
	rolo.Position, rolo.Size = px(x, topo), px(lista, h - topo - botao - (if baixa then 22 else 30))
	local pe = h - botao - (if baixa then 14 else 18)
	sortear.Position, sortear.Size, sortear.TextSize = px(x, pe), px(lw * 0.42 - 5, botao), 24
	pronto.Position, pronto.Size, pronto.TextSize = px(x + lw * 0.42 + 5, pe), px(lw * 0.58 - 5, botao), 28
	local util, y = lista - 16, 4
	local cabem = math.floor((util + VAO) / (BOLA + VAO))
	for _, l in LINHAS do
		local alto = 72
		if l.bolas then
			local total = #Catalogo.aparencia[l.campo]
			for _, b in l.bolas do
				b.botao.Size = px(BOLA, BOLA)
				b.botao.Position = px(3 + (b.ordem - 1) % cabem * (BOLA + VAO), 25 + math.floor((b.ordem - 1) / cabem) * (BOLA + VAO))
			end
			alto = 27 + math.ceil(total / cabem) * (BOLA + VAO)
		end
		l.caixa.Position, l.caixa.Size = px(4, y), px(util, alto)
		y += alto + 6
	end
	rolo.CanvasSize = px(0, y)
end

-- GIRAR A PRÉVIA
palco.InputBegan:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.UserInputType == Enum.UserInputType.Touch then
		pego = { x = entrada.Position.X, virada = virada, toque = if entrada.UserInputType == Enum.UserInputType.Touch then entrada else nil }
	end
end)
UserInputService.InputChanged:Connect(function(entrada)
	if pego and (entrada == pego.toque or (not pego.toque and entrada.UserInputType == Enum.UserInputType.MouseMovement)) then
		virada = pego.virada - (entrada.Position.X - pego.x) * 0.012
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if pego and (entrada == pego.toque or entrada.UserInputType == Enum.UserInputType.MouseButton1) then pego = nil end
end)
RunService.PreRender:Connect(function(dt)
	if not sombra.Visible or not boneco or vista.AbsoluteSize.Y < 1 then return end
	local meta = if noCorpo then 0 else 1
	perto = if GuiService.ReducedMotionEnabled then meta else perto + (meta - perto) * (1 - math.exp(-dt * 7))
	local cabeca = boneco:FindFirstChild("Head")
	local alvo = Vector3.new(0, 0.1, 0):Lerp((if cabeca then cabeca.Position else Vector3.new(0, 1.6, 0)) - Vector3.new(0, 0.25, 0), perto)
	local estreita = math.max(1, 0.62 * vista.AbsoluteSize.Y / math.max(1, vista.AbsoluteSize.X))
	local longe = (13.5 + (7.4 - 13.5) * perto) * estreita
	local angulo = virada + (if GuiService.ReducedMotionEnabled or pego then 0 else math.sin(os.clock() * 0.6) * 0.12)
	camera.CFrame = CFrame.lookAt(alvo + Vector3.new(math.sin(angulo) * longe, longe * 0.06, -math.cos(angulo) * longe), alvo)
end)

-- ABRIR E FECHAR
local restaurar
local saida = Instance.new("InputContext")
saida.Name, saida.Enabled = "FecharAparencia", false

local function fecharTela()
	if not restaurar then return end
	restaurar()
	restaurar = nil
	playerGui:SetAttribute(ABERTA, false)
	if playerGui:GetAttribute(CRIACAO) == "Aparencia" then playerGui:SetAttribute(CRIACAO, "Raca") end
end

local function livre(): Humanoid?
	local corpo = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
	if not corpo or corpo.Health <= 0 or not (playerGui:GetAttribute("EscolhaConcluida") or playerGui:GetAttribute(CRIACAO) == "Aparencia" or playerGui:GetAttribute("MenuAberto")) or playerGui:GetAttribute("EvolucaoAberta")
		or playerGui:GetAttribute("MochilaVigiliaAberta") or playerGui:GetAttribute("ConversaAberta") or playerGui:GetAttribute("AjustesAbertos") or playerGui:GetAttribute("LojaAberta") then return nil end
	return corpo
end

local function abrirTela()
	if restaurar then return end
	local corpo = livre()
	if not corpo then
		playerGui:SetAttribute(ABERTA, false)
		return
	end
	for _, campo in Catalogo.camposAparencia do escolha[campo] = jogador:GetAttribute("Ap_" .. campo) or escolha[campo] end
	boneco = Boneco.copiar(mundo)
	-- O elmo esconderia o cabelo. Ele continua no personagem.
	local elmo = boneco and boneco:FindFirstChild("Capacete da Vigília")
	if elmo then elmo:Destroy() end
	local toque, escondidos, vida = GuiService.TouchControlsEnabled, {}, corpo.Health
	for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
		if StarterGui:GetCoreGuiEnabled(tipo) then
			table.insert(escondidos, tipo)
			StarterGui:SetCoreGuiEnabled(tipo, false)
		end
	end
	GuiService.TouchControlsEnabled = false
	local convites = ProximityPromptService.Enabled
	ProximityPromptService.Enabled = false
	-- Apanhar ou morrer devolve o jogador à luta, sem trocar nada.
	local dano = corpo.HealthChanged:Connect(function(agora)
		if agora < vida - 0.1 then fecharTela() end
		vida = agora
	end)
	local troca = jogador.CharacterRemoving:Connect(fecharTela)
	restaurar = function()
		dano:Disconnect()
		troca:Disconnect()
		sombra.Visible, saida.Enabled, pego = false, false, nil
		if boneco then boneco:Destroy() end
		boneco = nil
		GuiService.TouchControlsEnabled, GuiService.SelectedObject = toque, nil
		ProximityPromptService.Enabled = convites
		for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
	end
	saindo, perto, noCorpo, virada = false, 0, false, 0.45
	rolo.CanvasPosition = Vector2.zero
	ajustar()
	vestir()
	atualizar()
	sombra.Visible, saida.Enabled = true, true
	playerGui:SetAttribute(ABERTA, true)
	tocar("Papel")
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = LINHAS[1].depois end
end

sortear.Activated:Connect(function()
	if saindo then return end
	for _, l in LINHAS do
		local lista = Catalogo.aparencia[l.campo]
		escolha[l.campo] = lista[math.random(#lista)].id
	end
	noCorpo = true
	tocar("Papel")
	vestir()
	atualizar()
	Pecas.faiscar(palco, UDim2.fromScale(0.5, 0.5), rgb(214, 170, 110), 8, 90)
end)

pronto.Activated:Connect(function()
	if saindo or not restaurar then return end
	saindo = true
	pedido:FireServer(table.clone(escolha))
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	-- Na criação a câmera está na sala, longe do corpo.
	local ouvido = if playerGui:GetAttribute(CRIACAO) or playerGui:GetAttribute("MenuAberto") then workspace.CurrentCamera.CFrame * Vector3.new(0, 0, -4) elseif raiz then raiz.Position else nil
	if ouvido then Efeitos.som("Tchim", ouvido, 1.15, 0.8) end
	Pecas.faiscar(palco, UDim2.fromScale(0.5, 0.45), rgb(255, 214, 130), 18, 150)
	task.wait(0.55)
	fecharTela()
	if raiz and raiz.Parent and not GuiService.ReducedMotionEnabled then Brilhos.centelhas(raiz.Position, DOURADO, 30, 0.8, 2) end
end)

fechar.Activated:Connect(fecharTela)
local voltar = Instance.new("InputAction")
voltar.Name = "Voltar"
local botaoB = Instance.new("InputBinding")
botaoB.KeyCode, botaoB.Parent = Enum.KeyCode.ButtonB, voltar
voltar.Pressed:Connect(fecharTela)
voltar.Parent, saida.Parent = saida, script

-- O espelho da estalagem pede a abertura por este atributo.
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	local quer = playerGui:GetAttribute(ABERTA) == true
	if quer and not restaurar then abrirTela() elseif not quer then fecharTela() end
end)
-- Primeira entrada: logo depois da classe, antes de o mapa aparecer. Com o corpo ainda chegando, tenta de novo.
local function aoCriar()
	while playerGui:GetAttribute(CRIACAO) == "Aparencia" and not restaurar do
		abrirTela()
		if not restaurar then task.wait(0.3) end
	end
end
playerGui:GetAttributeChangedSignal(CRIACAO):Connect(aoCriar)
task.defer(aoCriar)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
tocar = Sala.sonoplastia(gui)
gui.Parent = playerGui
ajustar()

-- Malhas e rostos demoram alguns segundos na primeira vez. Chegam antes de a tela abrir.
local moldes = ReplicatedStorage:WaitForChild("Aparência da Vigília")
local antecipar = moldes:GetChildren()
for _, desenho in moldes:GetAttributes() do table.insert(antecipar, desenho) end
ContentProvider:PreloadAsync(antecipar)
