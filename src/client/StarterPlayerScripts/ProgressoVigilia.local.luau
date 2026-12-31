--!strict
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local gui = Instance.new("ScreenGui")
gui.Name = "ProgressoVigilia"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local carvao = Color3.fromRGB(17, 31, 39)
local bronze = Color3.fromRGB(182, 141, 78)
local pergaminho = Color3.fromRGB(248, 233, 204)
local cinza = Color3.fromRGB(196, 196, 174)
local ouro = Color3.fromRGB(233, 190, 113)
local verde = Color3.fromRGB(178, 59, 56)
local azul = Color3.fromRGB(114, 211, 224)

local function relevo(painel: GuiObject)
	local luz = Instance.new("UIGradient")
	luz.Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromRGB(160, 183, 185))
	luz.Rotation = 90
	luz.Parent = painel
end

local function contorno(painel: GuiObject)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 7)
	canto.Parent = painel
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linha.Color = bronze
	linha.Transparency = 0.22
	linha.Parent = painel
	relevo(painel)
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
retrato.Size = UDim2.fromOffset(43, 54)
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
	relevo(cheio)
	contorno(faixa)
	local valor = texto("Valor", faixa, UDim2.new(1, -8, 1, 0), UDim2.fromOffset(4, 0), 12, pergaminho, true)
	valor.ZIndex = cheio.ZIndex + 1
	valor.TextStrokeTransparency = 0.65
	return cheio, valor
end

local barraVida, textoVida = medidor("Vida", 28, verde)
local barraXP, textoXP = medidor("Experiencia", 50, Color3.fromRGB(51, 121, 167))
local moedasVisiveis = texto("Moedas", missao, UDim2.new(0.47, 0, 0, 18), UDim2.fromOffset(9, 72), 12, ouro, true)
local diamantesVisiveis = texto("Diamantes", missao, UDim2.new(0.50, -9, 0, 18), UDim2.new(0.50, 0, 0, 72), 12, azul, true)
moedasVisiveis.TextTruncate = Enum.TextTruncate.AtEnd
diamantesVisiveis.TextTruncate = Enum.TextTruncate.AtEnd

local titulo = texto("Titulo", missao, UDim2.new(1, -18, 0, 20), UDim2.fromOffset(9, 92), 15, pergaminho, true)
titulo.Font = Enum.Font.Antique
titulo.TextSize = 19
titulo.TextColor3 = ouro
titulo.Text = "A ronda do cais"
local objetivo = texto("Objetivo", missao, UDim2.new(1, -18, 0, 39), UDim2.fromOffset(9, 113), 13, cinza, false)
objetivo.TextWrapped = true
objetivo.TextYAlignment = Enum.TextYAlignment.Top

local abrir = botao("AbrirInventario", gui, UDim2.fromOffset(120, 44), UDim2.new(1, -12, 0, 58))
abrir.AnchorPoint = Vector2.new(1, 0)
local larguraBotao = Instance.new("UISizeConstraint")
larguraBotao.MaxSize = Vector2.new(120, 44)
larguraBotao.Parent = abrir

local conversar = botao("Conversar", gui, UDim2.fromOffset(178, 44), UDim2.fromScale(0.5, 0.73))
conversar.AnchorPoint = Vector2.new(0.5, 0.5)
conversar.Visible = false

local function atualizarRotulos()
	conversar.Position = if gui.AbsoluteSize.Y < 360 then UDim2.new(0.5, 0, 1, -31) else UDim2.fromScale(0.5, 0.73)
	abrir.Size = UDim2.fromOffset(math.clamp(gui.AbsoluteSize.X * 0.33 - 28, 60, 120), 44)
	abrir.Position = if gui.AbsoluteSize.X >= 900 then UDim2.new(0.5, 124, 0, 58) else UDim2.new(1, -12, 0, 58)
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	abrir.Text = if teclado and abrir.AbsoluteSize.X >= 110 then "Inventário [B]" else "Inventário"
	conversar.Text = if teclado then "Falar com o vigia [E]" else "Falar com o vigia"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(atualizarRotulos)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
abrir:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
atualizarRotulos()

local conversa: ProximityPrompt? = nil
ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Name == "Falar com a vigia" then
		conversa = prompt
		conversar.Visible = true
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

local function sincronizarPainel()
	gui.Enabled = playerGui:GetAttribute("EvolucaoAberta") ~= true and playerGui:GetAttribute("MochilaVigiliaAberta") ~= true and playerGui:GetAttribute("EscolhaConcluida") == true
end
playerGui:GetAttributeChangedSignal("EvolucaoAberta"):Connect(sincronizarPainel)
playerGui:GetAttributeChangedSignal("EscolhaConcluida"):Connect(sincronizarPainel)
playerGui:GetAttributeChangedSignal("MochilaVigiliaAberta"):Connect(sincronizarPainel)
sincronizarPainel()

abrir.Activated:Connect(function() playerGui:SetAttribute("MochilaVigiliaAberta", true) end)

local objetivos = {
	Disponivel = "Fale com o vigia junto ao cais.",
	EmCurso = "Derrote o saqueador a oeste. Siga as pedras depois do vigia.",
	ParaEntregar = "Volte ao vigia e receba sua recompensa.",
	Concluida = string.format("Vença o saqueador de novo para ganhar +%d XP por vitória.", catalogo.xpPatrulha),
}

local function apresentar()
	local xp = jogador:GetAttribute("XP") or 0
	local nivel = jogador:GetAttribute("Nivel") or 1
	local moedas = jogador:GetAttribute("Moedas") or 0
	local diamantes = jogador:GetAttribute("Diamantes") or 0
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
end

for _, atributo in { "XP", "Nivel", "XPInicioNivel", "XPProximoNivel", "Moedas", "Diamantes", "MissaoVigilia" } do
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
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
