--!strict
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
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
missao.Size = UDim2.new(0.64, 0, 0, 91)
missao.BackgroundColor3 = carvao
missao.BackgroundTransparency = 0.13
missao.Parent = gui
contorno(missao)
local tamanhoMaximo = Instance.new("UISizeConstraint")
tamanhoMaximo.MaxSize = Vector2.new(if UserInputService.TouchEnabled then 248 else 300, 91)
tamanhoMaximo.Parent = missao

local progresso = texto("Valores", missao, UDim2.new(1, -18, 0, 17), UDim2.fromOffset(9, 5), 12, ouro, true)
local titulo = texto("Titulo", missao, UDim2.new(1, -18, 0, 20), UDim2.fromOffset(9, 23), 15, pergaminho, true)
titulo.Text = "A ronda do cais"
local objetivo = texto("Objetivo", missao, UDim2.new(1, -18, 0, 42), UDim2.fromOffset(9, 45), 13, cinza, false)
objetivo.TextWrapped = true
objetivo.TextYAlignment = Enum.TextYAlignment.Top

local abrir = botao("AbrirMochila", gui, UDim2.fromOffset(105, 43), UDim2.new(1, -12, 0, 74))
abrir.AnchorPoint = Vector2.new(1, 0)
abrir.Text = if UserInputService.TouchEnabled then "Mochila" else "Mochila [B]"

local conversar = botao("Conversar", gui, UDim2.fromOffset(158, 43), UDim2.fromScale(0.5, 0.71))
conversar.AnchorPoint = Vector2.new(0.5, 0.5)
conversar.Text = if UserInputService.TouchEnabled then "Falar com a vigia" else "Falar com a vigia [E]"
conversar.Visible = false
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

local inventario = Instance.new("Frame")
inventario.Name = "Mochila"
inventario.AnchorPoint = Vector2.new(0.5, 0.5)
inventario.Position = UDim2.fromScale(0.5, 0.51)
inventario.Size = UDim2.fromScale(0.90, 0.73)
inventario.BackgroundColor3 = carvao
inventario.Active = true
inventario.Visible = false
inventario.Parent = gui
contorno(inventario)
local dimensoes = Instance.new("UISizeConstraint")
dimensoes.MaxSize = Vector2.new(370, 231)
dimensoes.Parent = inventario

local cabecalho = texto("Titulo", inventario, UDim2.new(1, -90, 0, 28), UDim2.fromOffset(15, 9), 19, pergaminho, true)
cabecalho.Text = "Mochila"
local fechar = botao("Fechar", inventario, UDim2.fromOffset(53, 39), UDim2.new(1, -64, 0, 7))
fechar.Text = "Fechar"
fechar.TextSize = 12
local defesa = texto("Defesa", inventario, UDim2.new(1, -24, 0, 19), UDim2.fromOffset(15, 43), 14, ouro, true)
local item = texto("NomeDaPeca", inventario, UDim2.new(1, -26, 0, 23), UDim2.fromOffset(15, 70), 16, pergaminho, true)
local comparacao = texto("Comparacao", inventario, UDim2.new(1, -26, 0, 27), UDim2.fromOffset(15, 98), 13, cinza, false)
comparacao.TextWrapped = true
comparacao.TextYAlignment = Enum.TextYAlignment.Top
local equipar = botao("EquiparBotas", inventario, UDim2.fromOffset(120, 43), UDim2.new(1, -133, 1, -54))
equipar.BackgroundColor3 = Color3.fromRGB(93, 66, 39)

local function exibirMochila(visivel: boolean)
	playerGui:SetAttribute("MochilaVigiliaAberta", visivel)
	inventario.Visible = visivel
	missao.Visible = not visivel
	conversar.Visible = conversa ~= nil and not visivel
end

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
	Concluida = "Ronda concluída. As botas estão na mochila.",
}

local function apresentar()
	local xp = jogador:GetAttribute("XP") or 0
	local nivel = jogador:GetAttribute("Nivel") or 1
	local moedas = jogador:GetAttribute("Moedas") or 0
	local pontos = jogador:GetAttribute("Defesa") or 0
	progresso.Text = string.format("Nível %d   ·   %d XP   ·   %d moedas", nivel, xp, moedas)
	local estado = jogador:GetAttribute("MissaoVigilia")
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

for _, atributo in { "XP", "Nivel", "Moedas", "Defesa", "BotasDisponiveis", "BotasEquipadas", "DefesaBotas", "MissaoVigilia" } do
	jogador:GetAttributeChangedSignal(atributo):Connect(apresentar)
end
apresentar()
gui.Parent = playerGui
