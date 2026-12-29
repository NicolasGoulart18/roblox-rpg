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
	local emJogo = playerGui:GetAttribute("MochilaVigiliaAberta") ~= true and playerGui:GetAttribute("EvolucaoAberta") ~= true
	contexto.Enabled = emJogo
	acoes.Visible = emJogo
end
playerGui:GetAttributeChangedSignal("EvolucaoAberta"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("MochilaVigiliaAberta"):Connect(atualizarControles)
atualizarControles()

local function atualizarFolego()
	local pontos = jogador:GetAttribute("Folego")
	local total = if typeof(pontos) == "number" then pontos else 100
	local maximo = 100 + (jogador:GetAttribute("FolegoExtra") or 0)
	valor.Text = string.format("Fôlego   %d / %d", total, maximo)
	preenchimento.Size = UDim2.fromScale(math.min(1, total / maximo), 1)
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

-- Poses locais em eixos anatômicos. O servidor envia apenas a decisão e os
-- marcos temporais. Nenhum Transform do cliente participa do cálculo de dano.
type Pose = { [string]: CFrame }
type Canal = { nome: string, inicio: number, contato: number, duracao: number }
type Junta = Motor6D | AnimationConstraint
type Osso = { junta: Junta, eixo: CFrame, original: CFrame? }
type Rig = { ossos: { [string]: Osso }, acao: Canal?, impacto: Canal?, rastro: Trail? }
local ativos: { [Model]: Rig } = {}
local run = game:GetService("RunService")
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Corpo, ombro armado, contrapeso, punho, passada direita e esquerda.
local function pose(tronco: CFrame, direita: CFrame, esquerda: CFrame, espada: CFrame, d: number, e: number): Pose
	return {
		Root = tronco, Neck = CFrame.identity:Lerp(tronco.Rotation:Inverse(), 0.6),
		RightShoulder = direita, LeftShoulder = esquerda,
		RightHip = giro(d, 0, 6), LeftHip = giro(e, 0, -6), Punho = espada,
	}
end

local alto = pose(giro(8,-39,-9), giro(137,0,34), giro(41,0,-23), giro(-42,0,-10), -18,16)
local baixo = pose(giro(-12,37,9), giro(26,0,-26), giro(-21,0,-29), giro(-42,0,28), 19,-9)
local centro = pose(CFrame.new(0,-0.22,-0.24)*giro(-11,17,0), giro(75,0,-14), giro(-19,0,-18), giro(-84,0,15), 28,-18)
local erguido = pose(giro(13,-18,0), giro(149,0,8), giro(103,0,19), giro(-35,0,8), -20,21)
local fim = pose(CFrame.new(0,-0.36,-0.22)*giro(-29,14,0), giro(48,0,-15), giro(-40,0,-20), giro(-71,0,9), 37,-16)
local guarda = pose(CFrame.new(0,-0.16,0)*giro(-8,18,1), giro(54,0,-18), giro(59,0,20), giro(10,0,48), 16,-14)
local desvio = pose(CFrame.new(0,-0.61,0)*giro(-37,-26,-20), giro(-26,0,58), giro(81,0,-22), giro(-10,0,-40), -27,52)
local joelho = pose(CFrame.new(0,-0.88,0)*giro(-21,19,11), giro(6,0,26), giro(48,0,-16), giro(-28,0,18), -51,37)
local caido = pose(CFrame.new(0,-2.34,0.48)*giro(84,0,8), giro(15,0,65), giro(2,0,-48), giro(-12,0,-59), 0,0)
local cortes: { [string]: { Pose } } = {
	Talho = { alto, centro, baixo },
	["Revés"] = { baixo, centro, alto },
	Martelo = { erguido, centro, fim },
	Emboscada = { erguido, centro, fim },
}

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t*t*(3-2*t)
end

local function amostra(acao: Canal, t: number): (Pose, Pose, number, number)
	local nome, contato = acao.nome, acao.contato
	local corte = cortes[nome]
	if corte then
		local inicio = contato - (if nome == "Emboscada" or nome == "Martelo" then 0.16 else 0.095)
		if t < inicio then
			return corte[1], corte[1], 0, suave(t / math.min(inicio, 0.3))
		elseif t < contato then
			return corte[1], corte[2], (t-inicio)/(contato-inicio), 1
		else
			return corte[2], corte[3], suave((t-contato)/0.13), suave((acao.duracao-t)/(acao.duracao-contato-0.13))
		end
	elseif nome == "Queda" then
		return joelho, caido, suave((t-0.22)/(contato-0.22)), suave(t/0.22)
	end
	local base = if nome == "Guarda" then guarda else desvio
	return base, base, 0, suave(t/0.11)*suave((acao.duracao-t)/(acao.duracao-contato))
end

local function lerRig(modelo: Model): Rig
	local ossos: { [string]: Osso } = {}
	for _, junta in modelo:GetDescendants() do
		if junta:IsA("Motor6D") or junta:IsA("AnimationConstraint") then
			local chave = string.gsub(junta.Name, " ", "")
			if chave == "RootJoint" then chave = "Root" end
			if junta.Name == "Empunhadura da espada" then chave = "Punho" end
			if alto[chave] then
				ossos[chave] = { junta = junta, eixo = if chave == "Punho" then CFrame.identity else junta.C0.Rotation }
			end
		end
	end
	local arma = modelo:FindFirstChild("Espada de guarda")
	local base = arma and arma:FindFirstChild("Base", true)
	local ponta = arma and arma:FindFirstChild("Ponta", true)
	local rastro: Trail? = nil
	if base and base:IsA("Attachment") and ponta and ponta:IsA("Attachment") then
		local fita = Instance.new("Trail")
		fita.Enabled = false
		fita.Attachment0 = base
		fita.Attachment1 = ponta
		fita.Lifetime = 0.095
		fita.Transparency = NumberSequence.new(0.69, 1)
		fita.Color = ColorSequence.new(Color3.fromRGB(236,188,95), Color3.fromRGB(255,234,180))
		fita.Parent = arma
		rastro = fita
	end
	return { ossos = ossos, rastro = rastro }
end

local function receberPose(modelo: Model?, nome: string, inicio: number, contato: number, duracao: number)
	if not modelo or not modelo:IsDescendantOf(workspace) then return end
	local rig = ativos[modelo] or lerRig(modelo)
	ativos[modelo] = rig
	if rig.acao and rig.acao.nome == "Queda" then return end
	local canal = { nome = nome, inicio = inicio, contato = contato, duracao = duracao }
	if nome == "Recuo" or nome == "Aparo" then
		rig.impacto = canal
	else
		rig.acao = canal
		if nome == "Queda" then rig.impacto = nil end
	end
end

-- Restaura antes de Animate para não acumular deslocamentos em NPCs parados.
run.PreAnimation:Connect(function()
	for _, rig in ativos do
		for _, osso in rig.ossos do
			if osso.original and osso.junta.Parent then osso.junta.Transform = osso.original end
			osso.original = nil
		end
	end
end)

run.PreSimulation:Connect(function()
	if not next(ativos) then return end
	local agora = workspace:GetServerTimeNow()
	for modelo, rig in ativos do
		local acao, impacto = rig.acao, rig.impacto
		local t = if acao then agora - acao.inicio else 0
		if acao and t >= acao.duracao and acao.nome ~= "Queda" then acao = nil end
		if impacto and agora >= impacto.inicio + impacto.duracao then impacto = nil end
		if not modelo:IsDescendantOf(workspace) or (not acao and not impacto) then
			if rig.rastro then rig.rastro:Destroy() end
			ativos[modelo] = nil
			continue
		end
		if rig.rastro then
			rig.rastro.Enabled = acao ~= nil and cortes[acao.nome] ~= nil and math.abs(t-acao.contato) < 0.13
		end
		local a, b, alfa, peso = alto, alto, 0, 0
		if acao then a, b, alfa, peso = amostra(acao, t) end
		local recuo = 0
		if impacto then
			local dt = agora - impacto.inicio
			recuo = suave(dt/impacto.contato)*suave((impacto.duracao-dt)/(impacto.duracao-impacto.contato))
			if impacto.nome == "Aparo" then recuo *= 0.46 end
		end
		for chave, osso in rig.ossos do
			local junta = osso.junta
			if not junta.Parent then continue end
			local deslocamento = a[chave]:Lerp(b[chave], alfa)
			local base = junta.Transform
			osso.original = base
			local eixo = osso.eixo
			local alvo = base:Lerp(eixo:Inverse()*deslocamento*eixo, peso)
			if recuo > 0 and (chave == "Root" or chave == "Neck") then
				local forca = if chave == "Root" then recuo else -0.7*recuo
				alvo = eixo:Inverse()*giro(24*forca, -17*forca, 8*forca)*eixo*alvo
			end
			junta.Transform = alvo
		end
	end
end)

local revisao = 0
controle.OnClientEvent:Connect(function(mensagem: string, tipo: any, posicao: any, inicio: number, contato: number, duracao: number)
	if mensagem == "Pose" then
		receberPose(tipo, posicao, inicio, contato, duracao)
		return
	end
	if typeof(tipo) == "string" and typeof(posicao) == "Vector3" then
		mostrarImpacto(tipo, posicao)
	end
	revisao += 1
	local atual = revisao
	aviso.Text = mensagem
	task.delay(1.6, function()
		if atual == revisao then aviso.Text = "" end
	end)
end)
jogador:GetAttributeChangedSignal("FolegoExtra"):Connect(atualizarFolego)
jogador:GetAttributeChangedSignal("Folego"):Connect(atualizarFolego)
atualizarFolego()
gui.Parent = playerGui
