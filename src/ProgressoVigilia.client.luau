--!strict
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local equipamento = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Equipamento") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "ProgressoVigilia"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local carvao = Color3.fromRGB(31, 35, 32)
local bronze = Color3.fromRGB(160, 123, 72)
local pergaminho = Color3.fromRGB(248, 233, 204)
local cinza = Color3.fromRGB(196, 196, 174)
local ouro = Color3.fromRGB(237, 183, 104)
local verde = Color3.fromRGB(68, 112, 71)
local azul = Color3.fromRGB(100, 159, 168)

local function contorno(painel: GuiObject)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 7)
	canto.Parent = painel
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linha.Color = bronze
	linha.Transparency = 0.22
	linha.Parent = painel
end

local function texto(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2, fonte: number, cor: Color3, negrito: boolean): TextLabel
	local linha = Instance.new("TextLabel")
	linha.Name = nome
	linha.Size = tamanho
	linha.Position = posicao
	linha.BackgroundTransparency = 1
	linha.Font = if negrito then Enum.Font.GothamBold else Enum.Font.GothamMedium
	linha.TextSize = fonte
	linha.TextColor3 = cor
	linha.TextXAlignment = Enum.TextXAlignment.Left
	linha.Text = ""
	linha.Parent = pai
	return linha
end

local function botao(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Name = nome
	b.Size = tamanho
	b.Position = posicao
	b.BackgroundColor3 = carvao
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = pergaminho
	b.TextSize = 14
	b.Parent = pai
	contorno(b)
	return b
end

local missao = Instance.new("Frame")
missao.Name = "Missao"
missao.Position = UDim2.fromOffset(12, 52)
missao.Size = UDim2.new(0.67, 0, 0, 155)
missao.BackgroundColor3 = carvao
missao.BackgroundTransparency = 0.13
missao.Parent = gui
contorno(missao)
local tamanhoMaximo = Instance.new("UISizeConstraint")
tamanhoMaximo.MaxSize = Vector2.new(300, 155)
tamanhoMaximo.Parent = missao

local retrato = Instance.new("ImageLabel")
retrato.Name = "Retrato"
retrato.Size = UDim2.fromOffset(38, 38)
retrato.Position = UDim2.fromOffset(9, 9)
retrato.BackgroundColor3 = Color3.fromRGB(53, 55, 44)
retrato.ScaleType = Enum.ScaleType.Fit
retrato.Parent = missao
contorno(retrato)

if jogador.UserId > 0 then
	task.spawn(function()
		local ok, imagem = pcall(function()
			return Players:GetUserThumbnailAsync(jogador.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and typeof(imagem) == "string" then retrato.Image = imagem end
	end)
end

local nivelVisivel = texto("Nivel", missao, UDim2.new(1, -67, 0, 18), UDim2.fromOffset(57, 6), 13, pergaminho, true)

local function medidor(nome: string, deslocamento: number, cor: Color3): (Frame, TextLabel)
	local faixa = Instance.new("Frame")
	faixa.Name = nome
	faixa.Position = UDim2.fromOffset(57, deslocamento)
	faixa.Size = UDim2.new(1, -67, 0, 17)
	faixa.BackgroundColor3 = Color3.fromRGB(23, 26, 23)
	faixa.BorderSizePixel = 0
	faixa.ClipsDescendants = true
	faixa.Parent = missao

	local cheio = Instance.new("Frame")
	cheio.Name = "Preenchimento"
	cheio.Size = UDim2.fromScale(0, 1)
	cheio.BackgroundColor3 = cor
	cheio.BorderSizePixel = 0
	cheio.Parent = faixa
	local valor = texto("Valor", faixa, UDim2.new(1, -8, 1, 0), UDim2.fromOffset(4, 0), 12, pergaminho, true)
	valor.ZIndex = cheio.ZIndex + 1
	valor.TextStrokeTransparency = 0.65
	return cheio, valor
end

local barraVida, textoVida = medidor("Vida", 28, verde)
local barraXP, textoXP = medidor("Experiencia", 50, Color3.fromRGB(127, 91, 41))
local moedasVisiveis = texto("Moedas", missao, UDim2.new(0.47, 0, 0, 18), UDim2.fromOffset(9, 72), 12, ouro, true)
local diamantesVisiveis = texto("Diamantes", missao, UDim2.new(0.50, -9, 0, 18), UDim2.new(0.50, 0, 0, 72), 12, azul, true)
moedasVisiveis.TextTruncate = Enum.TextTruncate.AtEnd
diamantesVisiveis.TextTruncate = Enum.TextTruncate.AtEnd

local titulo = texto("Titulo", missao, UDim2.new(1, -18, 0, 20), UDim2.fromOffset(9, 92), 15, pergaminho, true)
titulo.Text = "A ronda do cais"
local objetivo = texto("Objetivo", missao, UDim2.new(1, -18, 0, 39), UDim2.fromOffset(9, 113), 13, cinza, false)
objetivo.TextWrapped = true
objetivo.TextYAlignment = Enum.TextYAlignment.Top

local abrir = botao("AbrirMochila", gui, UDim2.fromOffset(105, 44), UDim2.new(1, -12, 0, 58))
abrir.AnchorPoint = Vector2.new(1, 0)
local larguraMochila = Instance.new("UISizeConstraint")
larguraMochila.MaxSize = Vector2.new(105, 44)
larguraMochila.Parent = abrir

local conversar = botao("Conversar", gui, UDim2.fromOffset(178, 44), UDim2.fromScale(0.5, 0.73))
conversar.AnchorPoint = Vector2.new(0.5, 0.5)
conversar.Visible = false

local function atualizarRotulos()
	abrir.Size = UDim2.fromOffset(math.clamp(gui.AbsoluteSize.X * 0.33 - 28, 60, 105), 44)
	abrir.Position = if gui.AbsoluteSize.X >= 900 then UDim2.new(0.5, 109, 0, 58) else UDim2.new(1, -12, 0, 58)
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	abrir.Text = if teclado and abrir.AbsoluteSize.X >= 88 then "Mochila [B]" else "Mochila"
	conversar.Text = if teclado then "Falar com a vigia [E]" else "Falar com a vigia"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(atualizarRotulos)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
abrir:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
atualizarRotulos()

local conversa: ProximityPrompt? = nil
ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Name == "Falar com a vigia" then
		conversa = prompt
		conversar.Visible = playerGui:GetAttribute("MochilaVigiliaAberta") ~= true
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == conversa then
		conversa = nil
		conversar.Visible = false
	end
end)
conversar.Activated:Connect(function()
	local prompt = conversa
	if prompt then
		prompt:InputHoldBegin()
		task.defer(function() prompt:InputHoldEnd() end)
	end
end)

local fundoMochila = Instance.new("Frame")
fundoMochila.Name = "FundoMochila"
fundoMochila.Size = UDim2.fromScale(1, 1)
fundoMochila.BackgroundColor3 = Color3.fromRGB(12, 15, 13)
fundoMochila.BackgroundTransparency = 0.30
fundoMochila.BorderSizePixel = 0
fundoMochila.Active = true
fundoMochila.Visible = false
fundoMochila.Parent = gui

local inventario = Instance.new("Frame")
inventario.Name = "Mochila"
inventario.AnchorPoint = Vector2.new(0.5, 0.5)
inventario.Position = UDim2.fromScale(0.5, 0.51)
inventario.Size = UDim2.new(0.90, 0, 1, -20)
inventario.BackgroundColor3 = carvao
inventario.Active = true
inventario.Visible = false
inventario.Parent = fundoMochila
contorno(inventario)
local dimensoes = Instance.new("UISizeConstraint")
dimensoes.MaxSize = Vector2.new(370, 231)
dimensoes.Parent = inventario

local cabecalho = texto("Titulo", inventario, UDim2.new(1, -90, 0, 28), UDim2.fromOffset(15, 9), 19, pergaminho, true)
cabecalho.Text = "Mochila"
local fechar = botao("Fechar", inventario, UDim2.fromOffset(68, 44), UDim2.new(1, -79, 0, 7))
fechar.Text = "Fechar"
fechar.TextSize = 12
local conteudo = Instance.new("ScrollingFrame")
conteudo.Name = "Conteudo"
conteudo.Position = UDim2.fromOffset(15, 56)
conteudo.Size = UDim2.new(1, -30, 1, -117)
conteudo.BackgroundTransparency = 1
conteudo.BorderSizePixel = 0
conteudo.CanvasSize = UDim2.fromOffset(0, 0)
conteudo.AutomaticCanvasSize = Enum.AutomaticSize.Y
conteudo.ScrollingDirection = Enum.ScrollingDirection.Y
conteudo.ScrollBarThickness = 4
conteudo.ScrollBarImageColor3 = bronze
conteudo.Parent = inventario

local defesa = texto("Defesa", conteudo, UDim2.new(1, -8, 0, 19), UDim2.fromOffset(0, 0), 14, ouro, true)
local item = texto("NomeDaPeca", conteudo, UDim2.new(1, -8, 0, 23), UDim2.fromOffset(0, 24), 16, pergaminho, true)
local comparacao = texto("Comparacao", conteudo, UDim2.new(1, -8, 0, 0), UDim2.fromOffset(0, 51), 13, cinza, false)
comparacao.AutomaticSize = Enum.AutomaticSize.Y
comparacao.TextWrapped = true
comparacao.TextYAlignment = Enum.TextYAlignment.Top
local equipar = botao("EquiparBotas", inventario, UDim2.fromOffset(120, 44), UDim2.new(1, -133, 1, -55))
equipar.BackgroundColor3 = Color3.fromRGB(93, 66, 39)

local function exibirMochila(visivel: boolean)
	if playerGui:GetAttribute("EvolucaoAberta") then return end
	playerGui:SetAttribute("MochilaVigiliaAberta", visivel)
	if visivel then conteudo.CanvasPosition = Vector2.zero end
	fundoMochila.Visible = visivel
	inventario.Visible = visivel
	missao.Visible = not visivel
	abrir.Visible = not visivel
	conversar.Visible = conversa ~= nil and not visivel
end
local function sincronizarPainel()
	gui.Enabled = playerGui:GetAttribute("EvolucaoAberta") ~= true
end
playerGui:GetAttributeChangedSignal("EvolucaoAberta"):Connect(sincronizarPainel)
sincronizarPainel()

abrir.Activated:Connect(function() exibirMochila(not inventario.Visible) end)
fechar.Activated:Connect(function() exibirMochila(false) end)
equipar.Activated:Connect(function()
	if jogador:GetAttribute("BotasDisponiveis") == true then
		local acao = if jogador:GetAttribute("BotasEquipadas") == true then "Retirar" else "Equipar"
		equipamento:FireServer(acao, "botas_couro")
	end
end)

local contexto = Instance.new("InputContext")
contexto.Name = "InventarioDaVigilia"
local atalho = Instance.new("InputAction")
atalho.Name = "Mochila"
local tecla = Instance.new("InputBinding")
tecla.KeyCode = Enum.KeyCode.B
tecla.Parent = atalho
atalho.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then exibirMochila(not inventario.Visible) end
end)
atalho.Parent = contexto
contexto.Parent = script

local objetivos = {
	Disponivel = "Fale com a vigia junto ao cais.",
	EmCurso = "Derrote o saqueador a oeste. Siga as pedras depois da vigia.",
	ParaEntregar = "Volte à vigia e receba sua recompensa.",
	Concluida = string.format("Vença o saqueador de novo para ganhar +%d XP por vitória.", catalogo.xpPatrulha),
}

local function apresentar()
	local xp = jogador:GetAttribute("XP") or 0
	local nivel = jogador:GetAttribute("Nivel") or 1
	local moedas = jogador:GetAttribute("Moedas") or 0
	local diamantes = jogador:GetAttribute("Diamantes") or 0
	local pontos = jogador:GetAttribute("Defesa") or 0
	nivelVisivel.Text = string.format("Nível %d", nivel)
	moedasVisiveis.Text = string.format("Moedas %d", moedas)
	diamantesVisiveis.Text = string.format("Diamantes %d", diamantes)
	local inicio = jogador:GetAttribute("XPInicioNivel")
	local proximo = jogador:GetAttribute("XPProximoNivel")
	if typeof(inicio) == "number" and typeof(proximo) == "number" and proximo > inicio then
		local faixa = proximo - inicio
		local ganho = math.clamp(xp - inicio, 0, faixa)
		barraXP.Size = UDim2.fromScale(ganho / faixa, 1)
		textoXP.Text = string.format("XP %d / %d", ganho, faixa)
	else
		barraXP.Size = UDim2.fromScale(0, 1)
		textoXP.Text = string.format("%d XP total", xp)
	end
	local estado = jogador:GetAttribute("MissaoVigilia")
	titulo.Text = if estado == "Concluida" then "Patrulha da costa" else "A ronda do cais"
	objetivo.Text = objetivos[if typeof(estado) == "string" then estado else "Disponivel"] or ""

	local temBotas = jogador:GetAttribute("BotasDisponiveis") == true
	local equipadas = jogador:GetAttribute("BotasEquipadas") == true
	local bonus = jogador:GetAttribute("DefesaBotas") or 0
	defesa.Text = string.format("Defesa   %d", pontos)
	item.Text = if temBotas then "Botas de couro" else "Botas · espaço vazio"
	if not temBotas then
		comparacao.Text = "Conclua a ronda para receber sua primeira peça."
	elseif equipadas then
		comparacao.Text = string.format("Equipadas  ·  +%d Defesa", bonus)
	else
		comparacao.Text = string.format("Ao equipar  ·  %d → %d Defesa", pontos, pontos + bonus)
	end
	equipar.Text = if equipadas then "Retirar" else "Equipar"
	equipar.Visible = temBotas
end

for _, atributo in { "XP", "Nivel", "XPInicioNivel", "XPProximoNivel", "Moedas", "Diamantes", "Defesa", "BotasDisponiveis", "BotasEquipadas", "DefesaBotas", "MissaoVigilia" } do
	jogador:GetAttributeChangedSignal(atributo):Connect(apresentar)
end

local conexoesVida: { RBXScriptConnection } = {}

local function acompanharVida(personagem: Model)
	for _, conexao in conexoesVida do conexao:Disconnect() end
	table.clear(conexoesVida)
	barraVida.Size = UDim2.fromScale(0, 1)
	textoVida.Text = "Vida …"
	local humanoide = personagem:WaitForChild("Humanoid", 5)
	if jogador.Character ~= personagem or not humanoide or not humanoide:IsA("Humanoid") then return end

	local function atualizarVida()
		local maxima = math.max(humanoide.MaxHealth, 0)
		local atual = math.clamp(humanoide.Health, 0, maxima)
		barraVida.Size = UDim2.fromScale(if maxima > 0 then atual / maxima else 0, 1)
		textoVida.Text = string.format("Vida %d / %d", math.ceil(atual), math.ceil(maxima))
	end

	table.insert(conexoesVida, humanoide.HealthChanged:Connect(atualizarVida))
	table.insert(conexoesVida, humanoide:GetPropertyChangedSignal("MaxHealth"):Connect(atualizarVida))
	atualizarVida()
end

textoVida.Text = "Vida …"
jogador.CharacterAdded:Connect(acompanharVida)
local personagem = jogador.Character
if personagem then task.spawn(acompanharVida, personagem) end
apresentar()
gui.Parent = playerGui
