--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local controle = rede:WaitForChild("Combate") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "Vigilia"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 3

local escuro = Color3.fromRGB(30, 34, 32)
local borda = Color3.fromRGB(162, 121, 66)
local texto = Color3.fromRGB(248, 235, 207)
local dourado = Color3.fromRGB(228, 174, 88)

local function acabamento(objeto: GuiObject)
	local raio = Instance.new("UICorner")
	raio.CornerRadius = UDim.new(0, 6)
	raio.Parent = objeto
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linha.Color = borda
	linha.Transparency = 0.28
	linha.Parent = objeto
end

local function rotulo(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2, altura: number): TextLabel
	local linha = Instance.new("TextLabel")
	linha.Name = nome
	linha.Size = tamanho
	linha.Position = posicao
	linha.BackgroundTransparency = 1
	linha.Font = Enum.Font.GothamMedium
	linha.TextColor3 = texto
	linha.TextSize = altura
	linha.Text = ""
	linha.Parent = pai
	return linha
end

local painel = Instance.new("Frame")
painel.Name = "Folego"
painel.Position = UDim2.fromOffset(12, 9)
painel.Size = UDim2.fromOffset(170, 36)
painel.BackgroundColor3 = escuro
painel.BackgroundTransparency = 0.12
painel.Parent = gui
acabamento(painel)

local barra = Instance.new("Frame")
barra.Name = "Medidor"
barra.Size = UDim2.new(1, -18, 0, 4)
barra.Position = UDim2.new(0, 9, 1, -9)
barra.BackgroundColor3 = Color3.fromRGB(72, 69, 56)
barra.BorderSizePixel = 0
barra.Parent = painel
local preenchimento = Instance.new("Frame")
preenchimento.BackgroundColor3 = dourado
preenchimento.BorderSizePixel = 0
preenchimento.Parent = barra
local valor = rotulo("Valor", painel, UDim2.new(1, -18, 0, 19), UDim2.fromOffset(9, 3), 13)
valor.TextXAlignment = Enum.TextXAlignment.Left

local aviso = rotulo("Resposta", gui, UDim2.new(0.9, 0, 0, 30), UDim2.new(0.5, 0, 0.65, 0), 16)
aviso.AnchorPoint = Vector2.new(0.5, 0.5)
aviso.TextStrokeTransparency = 0.25
aviso.TextColor3 = texto

local acoes = Instance.new("Frame")
acoes.Name = "Acoes"
acoes.AnchorPoint = Vector2.new(1, 1)
acoes.Position = UDim2.new(1, -13, 1, -100)
acoes.Size = UDim2.fromOffset(228, 44)
acoes.BackgroundTransparency = 1
acoes.Parent = gui

local contexto = Instance.new("InputContext")
contexto.Name = "ControlesDaVigilia"
for indice, acao in {
	{ "Defender", Enum.KeyCode.F, Enum.KeyCode.ButtonL1 },
	{ "Esquivar", Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
	{ "Atacar", Enum.KeyCode.R, Enum.KeyCode.ButtonR1 },
} do
	local nome = acao[1] :: string
	local tecla = acao[2] :: Enum.KeyCode
	local botao = Instance.new("TextButton")
	botao.Name = nome
	botao.Position = UDim2.fromOffset((indice - 1) * 77, 0)
	botao.Size = UDim2.fromOffset(74, 44)
	botao.BackgroundColor3 = escuro
	botao.BackgroundTransparency = 0.10
	botao.Font = Enum.Font.GothamBold
	botao.TextColor3 = texto
	botao.TextSize = 13
	botao.Text = if UserInputService.TouchEnabled then nome else nome .. "\n[" .. tecla.Name .. "]"
	botao.Parent = acoes
	acabamento(botao)

	local entrada = Instance.new("InputAction")
	entrada.Name = nome
	for _, codigo in { tecla, acao[3] :: Enum.KeyCode } do
		local atalho = Instance.new("InputBinding")
		atalho.KeyCode = codigo
		atalho.Parent = entrada
	end
	local function pedir()
		if not UserInputService:GetFocusedTextBox() then
			controle:FireServer(nome)
		end
	end
	entrada.Pressed:Connect(pedir)
	botao.Activated:Connect(pedir)
	entrada.Parent = contexto
end
contexto.Parent = script

local function atualizarControles()
	local emJogo = playerGui:GetAttribute("MochilaVigiliaAberta") ~= true
	contexto.Enabled = emJogo
	acoes.Visible = emJogo
end
playerGui:GetAttributeChangedSignal("MochilaVigiliaAberta"):Connect(atualizarControles)
atualizarControles()

local function atualizarFolego()
	local pontos = jogador:GetAttribute("Folego")
	local total = if typeof(pontos) == "number" then pontos else 100
	valor.Text = string.format("Fôlego   %d / 100", total)
	preenchimento.Size = UDim2.fromScale(total / 100, 1)
end

local coresImpacto: { [string]: Color3 } = {
	Acerto = Color3.fromRGB(255, 234, 184),
	Bloqueio = Color3.fromRGB(249, 184, 85),
	Ferida = Color3.fromRGB(231, 112, 82),
}

local function mostrarImpacto(tipo: string, posicao: Vector3)
	local cor = coresImpacto[tipo]
	if not cor then return end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local origem = posicao + Vector3.new(0, 0.65, 0)
	for indice = 1, 5 do
		local angulo = indice * math.pi * 2 / 5
		local direcao = camera.CFrame.RightVector * math.cos(angulo) + camera.CFrame.UpVector * math.sin(angulo)
		local faisca = Instance.new("Part")
		faisca.Name = "Faísca de combate"
		faisca.Anchored = true
		faisca.CanCollide = false
		faisca.CanTouch = false
		faisca.CanQuery = false
		faisca.CastShadow = false
		faisca.Color = cor
		faisca.Material = Enum.Material.Neon
		faisca.Size = Vector3.new(0.07, 0.07, 0.42)
		faisca.CFrame = CFrame.lookAlong(origem + direcao * 0.28, direcao)
		faisca.Parent = camera
		local dispersao = TweenService:Create(faisca, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 1,
			CFrame = faisca.CFrame + direcao * 0.65,
		})
		dispersao.Completed:Once(function() faisca:Destroy() end)
		dispersao:Play()
	end
end

local revisao = 0
controle.OnClientEvent:Connect(function(mensagem: string, tipo: string?, posicao: Vector3?)
	if tipo and posicao then
		mostrarImpacto(tipo, posicao)
	end
	revisao += 1
	local atual = revisao
	aviso.Text = mensagem
	task.delay(1.6, function()
		if atual == revisao then aviso.Text = "" end
	end)
end)
jogador:GetAttributeChangedSignal("Folego"):Connect(atualizarFolego)
atualizarFolego()
gui.Parent = playerGui
