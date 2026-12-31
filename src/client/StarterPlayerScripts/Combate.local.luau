--!strict
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local controle = rede:WaitForChild("Combate") :: RemoteEvent
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local gui = Instance.new("ScreenGui")
gui.Name = "Vigilia"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 3

local escuro = Color3.fromRGB(17, 31, 39)
local borda = Color3.fromRGB(233, 190, 113)
local texto = Color3.fromRGB(253, 238, 210)
local jade = Color3.fromRGB(89, 213, 167)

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
preenchimento.BackgroundColor3 = jade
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
acoes.Position = UDim2.new(1, -13, 1, -92)
acoes.Size = UDim2.fromOffset(338, 44)
acoes.BackgroundTransparency = 1
acoes.Parent = gui

-- Ao atacar, o próprio personagem vira para o inimigo mais perto e fecha a distância curta.
-- O servidor continua medindo alcance, ângulo e linha de visão no contato.
type Mira = { alvo: BasePart, ate: number, avancar: boolean }
local mira: Mira? = nil
local function mirar()
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local ocupado = jogador:GetAttribute("OcupadoAte")
	if not raiz or not raiz:IsA("BasePart") or (typeof(ocupado) == "number" and workspace:GetServerTimeNow() < ocupado) then return end
	local arco = jogador:GetAttribute("Arma") == "Arco"
	local perto: BasePart?, distancia = nil, if arco then 16 else 9
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do
		local corpo = inimigo:FindFirstChild("HumanoidRootPart")
		local vida = inimigo:FindFirstChildOfClass("Humanoid")
		if corpo and corpo:IsA("BasePart") and vida and vida.Health > 0 then
			local d = (corpo.Position - raiz.Position).Magnitude
			if d < distancia then perto, distancia = corpo, d end
		end
	end
	if perto then mira = { alvo = perto, ate = os.clock() + 0.24, avancar = not arco } end
end

local contexto = Instance.new("InputContext")
contexto.Name = "ControlesDaVigilia"
for indice, acao in {
	{ "Defender", Enum.KeyCode.F, Enum.KeyCode.ButtonL1 },
	{ "Esquivar", Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
	{ "Atacar", Enum.KeyCode.R, Enum.KeyCode.ButtonR1 },
	{ "Pesado", Enum.KeyCode.X, Enum.KeyCode.ButtonR2 },
	{ "Rolar", Enum.KeyCode.C, Enum.KeyCode.ButtonL2 },
} do
	local nome = acao[1] :: string
	local tecla = acao[2] :: Enum.KeyCode
	local botao = Instance.new("TextButton")
	botao.Name = nome
	botao.Position = UDim2.fromScale((indice - 1) / 5, 0)
	botao.Size = UDim2.new(0.2,-3,1,0)
	botao.BackgroundColor3 = escuro
	botao.BackgroundTransparency = 0.10
	botao.Font = Enum.Font.GothamBold
	botao.TextColor3 = texto
	botao.TextSize = 12
	local function rotuloAcao()
		local toque = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		local titulo = if nome == "Atacar" and jogador:GetAttribute("Arma") == "Arco" then "Atirar" else nome
		botao.Text = if toque then titulo else titulo .. "\n[" .. tecla.Name .. "]"
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rotuloAcao)
	jogador:GetAttributeChangedSignal("Arma"):Connect(rotuloAcao)
	rotuloAcao()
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
			if nome == "Atacar" or nome == "Pesado" then mirar() end
			controle:FireServer(nome)
		end
	end
	entrada.Pressed:Connect(pedir)
	if nome == "Atacar" then
		-- O clique do mouse também ataca, menos quando está sobre um botão.
		local clique = Instance.new("InputAction")
		clique.Name = "AtacarComMouse"
		local atalho = Instance.new("InputBinding")
		atalho.KeyCode = Enum.KeyCode.MouseLeftButton
		atalho.Parent = clique
		clique.Pressed:Connect(function()
			local posicao = UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset()
			for _, objeto in playerGui:GetGuiObjectsAtPosition(posicao.X, posicao.Y) do
				if objeto:IsA("GuiButton") and objeto.Visible then return end
			end
			pedir()
		end)
		clique.Parent = contexto
	end
	botao.Activated:Connect(pedir)
	entrada.Parent = contexto
end
contexto.Parent = script

local function posicionar()
	local largura = gui.AbsoluteSize.X
	acoes.Size = UDim2.fromOffset(math.min(338,math.max(254,largura-30)),44)
	acoes.Position = UDim2.new(1,-12,1,if largura < 560 then -158 else -92)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(posicionar)
posicionar()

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

-- Poses locais em eixos anatômicos. O servidor envia apenas a decisão e os
-- marcos temporais. Nenhum Transform do cliente participa do cálculo de dano.
type Pose = { [string]: CFrame }
type Canal = { nome: string, inicio: number, contato: number, duracao: number }
type Junta = Motor6D | AnimationConstraint
type Osso = { junta: Junta, eixo: CFrame, original: CFrame? }
type Rig = {
	ossos: { [string]: Osso }, acao: Canal?, impacto: Canal?, rastro: Trail?,
	perna: number?, parada: { fase: number, ate: number }?,
}
local ativos: { [Model]: Rig } = {}
local run = game:GetService("RunService")
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Corpo, ombro armado, contrapeso, punho, passada e flexão dos cotovelos.
-- O vetor ombro–punho não muda com a flexão. O ajuste fica em articular.
local function pose(tronco: CFrame, direita: CFrame, esquerda: CFrame, espada: CFrame, d: number, e: number, cd: number?, ce: number?): Pose
	return {
		Root = tronco, Neck = CFrame.identity:Lerp(tronco.Rotation:Inverse(), 0.6),
		RightShoulder = direita, LeftShoulder = esquerda,
		RightHip = giro(d, 0, 6), LeftHip = giro(e, 0, -6), Punho = espada,
		RightElbow = giro(cd or 32, 0, 0), LeftElbow = giro(ce or 32, 0, 0),
	}
end

local alto = pose(giro(8,-39,-9), giro(137,0,34), giro(41,0,-23), giro(-42,0,-10), -18,16,82,58)
local baixo = pose(giro(-12,37,9), giro(26,0,-26), giro(-21,0,-29), giro(-42,0,28), 19,-9,26,52)
local centro = pose(CFrame.new(0,-0.22,-0.24)*giro(-11,17,0), giro(75,0,-14), giro(-19,0,-18), giro(-84,0,15), 28,-18,12,48)
local erguido = pose(giro(13,-18,0), giro(149,0,8), giro(103,0,19), giro(-35,0,8), -20,21,86,64)
local fim = pose(CFrame.new(0,-0.36,-0.22)*giro(-29,14,0), giro(48,0,-15), giro(-40,0,-20), giro(-71,0,9), 37,-16,18,56)
local guarda = pose(CFrame.new(0,-0.16,0)*giro(-8,18,1), giro(54,0,-18), giro(59,0,20), giro(10,0,48), 16,-14,78,88)
local desvio = pose(CFrame.new(0,-0.61,0)*giro(-37,-26,-20), giro(-26,0,58), giro(81,0,-22), giro(-10,0,-40), -27,52,46,62)
local levantar = pose(giro(18,-25,-16),giro(158,0,27),giro(122,0,-16),giro(-25,0,8),-21,24,98,92)
local estocada = pose(CFrame.new(0,-0.22,-0.5)*giro(-10,24,0),giro(91,0,-11),giro(-32,0,-28),giro(-106,0,12),30,-24,6,72)
local puxar = pose(giro(0,37,0),giro(87,0,-21),giro(67,0,42),giro(-87,-12,21),12,-10,8,104)
local soltar = pose(giro(1,38,0),giro(84,0,-23),giro(8,0,-42),giro(-84,-10,23),10,-8,8,26)
local tonto = pose(CFrame.new(0,-0.2,0.1)*giro(17,14,9), giro(-9,0,30), giro(24,0,-36), giro(-54,0,24), 14,-20, 34,46)
local esmagar = pose(CFrame.new(0,-0.75,-0.5)*giro(-46,6,0), giro(52,0,-10), giro(46,0,8), giro(-74,0,6), 52,-30, 10,14)
local cortes: { [string]: { Pose } } = {
	Talho = { alto, centro, baixo },
	["Revés"] = { baixo, centro, alto },
	Martelo = { erguido, centro, fim },
	Emboscada = { erguido, centro, fim },
	Esmagar = { levantar, centro, esmagar },
	Pesado = { levantar, centro, esmagar },
	Riposta = { guarda, estocada, baixo },
	Disparo = { puxar, puxar, soltar },
}

-- Quaternius, Universal Animation Library Standard (CC0), UAL1_Standard.glb.
-- https://quaternius.com/packs/universalanimationlibrary.html
-- Amostras em graus relativas à A_TPose: tronco XYZ, braços XZ e quadris X.
-- Cotovelos consolidados no vetor ombro–punho para os dois tipos de rig.
local amostras: { [string]: { {number} } } = {
	Sword_Idle = {
		{-39, -40, 8, 23, 32, 50, -46, 65, 79},
		{-39, -40, 8, 19, 31, 49, -47, 60, 73},
		{-39, -40, 8, 23, 32, 48, -48, 62, 75},
		{-39, -40, 8, 19, 31, 49, -47, 60, 73},
		{-39, -40, 8, 23, 32, 50, -46, 65, 79},
	},
	Sword_Attack = {
		{-41, -40, 8, 24, 32, 50, -46, 64, 77},
		{-40, -46, 11, 23, 54, 45, -48, 59, 67},
		{-33, -62, 17, 100, 79, 52, -64, 46, 36},
		{-32, -71, 27, -148, 74, 67, -82, 33, 12},
		{-42, -6, 10, -81, 54, -42, -80, 101, 56},
		{-133, 52, -100, 121, 57, 46, -63, -138, 66},
		{-156, 48, -114, 103, 46, 5, -69, -120, 74},
		{-151, 49, -114, 103, 46, 14, -72, -122, 67},
		{-138, 53, -106, 103, 46, 40, -68, -128, 59},
		{-102, 58, -75, 168, 61, 56, -46, 145, 42},
		{-52, 45, -33, 145, 67, 65, -29, 63, 37},
		{-30, 12, -16, 48, 51, 71, -25, 60, 71},
		{-29, -13, -6, 33, 42, 70, -31, 64, 76},
		{-37, -37, 4, 27, 39, 56, -42, 67, 74},
		{-41, -43, 7, 25, 37, 51, -45, 65, 75},
		{-41, -42, 8, 24, 34, 50, -46, 65, 76},
		{-41, -40, 8, 24, 32, 50, -46, 64, 77},
	},
	Walk_Loop = {
		{-16, 7, 3, 42, 14, 12, -12, -4, 43},
		{-19, 7, 2, 40, 14, 13, -12, 16, 44},
		{-20, 2, 0, 25, 12, 22, -13, 51, 24},
		{-17, -3, -3, 15, 13, 33, -13, 64, 17},
		{-16, -6, -4, 11, 13, 43, -14, 43, 7},
		{-19, -7, -3, 12, 13, 40, -13, 47, 14},
		{-20, -3, 0, 20, 13, 25, -12, 31, 51},
		{-17, 2, 2, 31, 13, 16, -12, 16, 64},
		{-16, 7, 3, 42, 14, 12, -12, -4, 43},
	},
	Death01 = {
		{-14, -13, 0, 14, 14, 12, -14, 10, 33},
		{-19, -23, 0, 29, 28, 25, -18, 45, 62},
		{-34, -24, 0, 46, 39, 40, -21, 72, 88},
		{-41, -28, 0, 70, 22, 50, -29, 89, 100},
		{-23, -20, -4, 88, 2, 71, -13, 116, 110},
		{32, -4, -12, 117, -9, 74, -55, 106, 68},
		{75, -1, -14, 171, 42, -171, -41, 68, 35},
		{66, -1, -16, -174, 40, -132, -36, 62, 25},
		{67, -1, -16, -166, 40, -133, -36, 41, 23},
		{68, -1, -16, -167, 39, -133, -35, 39, 20},
		{69, -1, -16, -167, 39, -133, -35, 39, 20},
		{69, -1, -16, -167, 39, -133, -35, 39, 20},
		{69, -1, -16, -167, 39, -133, -35, 39, 20},
	},
	Roll = {
		{-48, -9, -1, 29, 29, 25, -20, 94, 135},
		{-64, -10, -1, 146, 7, 127, -12, 29, 39},
		{-78, -10, 0, 133, 7, 166, -10, 30, 33},
		{-102, -9, 5, 102, 13, 170, -13, 36, 23},
		{-144, -3, 8, 100, 13, 156, -18, 64, 54},
		{155, 3, 9, 102, 12, 167, -30, 109, 115},
		{112, 3, 4, 102, 12, 145, -39, 168, 179},
		{72, 2, -5, 102, 12, 134, -44, 155, 167},
		{5, -4, -6, 92, 17, 130, -38, -155, -168},
		{-42, -10, -2, 55, 27, 113, -28, 169, 167},
		{-53, -11, -2, 34, 26, 80, -21, 93, 136},
		{-48, -12, -2, 22, 25, 54, -18, 64, 108},
		{-35, -12, -1, 11, 24, 22, -15, 43, 80},
		{-21, -13, 0, 10, 23, 13, -14, 24, 55},
		{-13, -13, 0, 13, 23, 13, -15, 10, 38},
		{-13, -13, 0, 15, 22, 13, -16, 6, 34},
		{-13, -13, 0, 17, 22, 12, -17, 4, 32},
	},
	Hit_Chest = {
		{12, -12, -7, 13, 16, 14, -17, -18, 11},
		{7, -12, -6, 22, 14, 24, -19, -14, 15},
		{2, -12, -5, 26, 13, 28, -20, -9, 20},
		{-9, -13, -2, 25, 13, 27, -20, 2, 30},
		{-16, -13, -1, 20, 14, 21, -18, 8, 36},
		{-17, -13, 0, 17, 15, 18, -18, 9, 36},
		{-18, -13, 0, 13, 16, 14, -17, 10, 37},
	},
}

local clipes: { [string]: {Pose} } = {}
for nome, quadros in amostras do
	local poses: {Pose} = {}
	for i, q in quadros do
		local t = (i-1)/(#quadros-1)
		local tronco = giro(q[1],q[2],q[3])
		local arma = giro(-14,0,8)
		if nome == "Roll" then
			tronco = CFrame.new(0,-1.15*math.sin(t*math.pi),0)*tronco
			arma = giro(-40,0,-55)
		elseif nome == "Death01" then
			tronco = CFrame.new(0,-2.28*math.min(1,t*2),t*0.48)*tronco
		elseif nome == "Sword_Attack" then
			tronco = giro(-10,q[2]*0.75,q[3]*0.12)
			arma = giro(-52,0,10)
		elseif nome == "Sword_Idle" then
			tronco = giro(q[1]*0.2,q[2]*0.38,q[3]*0.35)
		end
		local quadro = pose(tronco,giro(q[4],0,q[5]),giro(q[6],0,q[7]),arma,q[8],q[9])
		if nome == "Roll" then quadro.Neck = giro(-26,0,0) end
		if nome == "Death01" then quadro.Neck = giro(-8,0,0) end
		table.insert(poses,quadro)
	end
	clipes[nome] = poses
end

local function quadro(nome: string, fase: number): (Pose,Pose,number)
	local poses = clipes[nome]
	local pos = math.clamp(fase,0,1)*(#poses-1)
	local i = math.min(math.floor(pos)+1,#poses-1)
	return poses[i],poses[i+1],pos-(i-1)
end

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t*t*(3-2*t)
end

local function amostra(acao: Canal, t: number): (Pose, Pose, number, number)
	local nome, contato = acao.nome, acao.contato
	local corte = cortes[nome]
	if corte then
		local inicio = contato - (if nome == "Emboscada" or nome == "Martelo" or nome == "Pesado" or nome == "Esmagar" then 0.16 else 0.095)
		if t < inicio then
			return corte[1], corte[1], 0, suave(t / math.min(inicio, 0.3))
		elseif t < contato then
			-- A lâmina acelera até o contato e só depois perde força.
			return corte[1], corte[2], ((t-inicio)/(contato-inicio))^1.8, 1
		else
			return corte[2], corte[3], 1-(1-math.clamp((t-contato)/0.17,0,1))^2.4, suave((acao.duracao-t)/(acao.duracao-contato-0.13))
		end
	elseif nome == "Queda" then
		local a,b,alfa = quadro("Death01",t/(2*contato))
		return a,b,alfa,suave(t/0.10)
	elseif nome == "Rolamento" then
		local a,b,alfa = quadro("Roll",1-t/acao.duracao)
		return a,b,alfa,suave(t/0.08)*suave((acao.duracao-t)/0.08)
	end
	if nome == "Tonto" then
		return tonto, guarda, 0.12+0.12*math.sin(t*9), suave(t/contato)*suave((acao.duracao-t)/0.25)
	end
	local base = if nome == "Guarda" then guarda else desvio
	return base, base, 0, suave(t/0.11)*suave((acao.duracao-t)/(acao.duracao-contato))
end

local function anguloX(c: CFrame): number
	return (c:ToEulerAnglesXYZ())
end

-- R15: divide a torção entre quadril e cintura e dobra os cotovelos sem mudar
-- a trajetória do punho nem da lâmina. No R6 devolve a pose original.
local function articular(p: Pose, rig: Rig, solto: boolean): Pose
	local ossos = rig.ossos
	if not ossos.Waist or not ossos.RightElbow then return p end
	local d = table.clone(p)
	local torcao = p.Root.Rotation
	local quadril = if solto then CFrame.identity else CFrame.identity:Lerp(torcao, 0.35)
	d.Root = quadril + (if solto then Vector3.zero else p.Root.Position)
	d.Waist = quadril:Inverse() * torcao
	for _, lado in { "Right", "Left" } do
		local meio = anguloX(p[lado .. "Elbow"]) / 2
		d[lado .. "Shoulder"] = p[lado .. "Shoulder"] * CFrame.Angles(-meio, 0, 0)
		if lado == "Right" and ossos.Punho then
			local montagem = ossos.Punho.junta.C0.Rotation
			d.Punho = montagem:Inverse() * CFrame.Angles(-meio, 0, 0) * montagem * p.Punho
		end
	end
	return d
end

-- Mantém os pés no chão: a passada define onde cada pé apoia e o joelho dobra o necessário.
local function apoiar(d: Pose, original: Pose, rig: Rig)
	local perna = rig.perna
	if not perna or not rig.ossos.RightKnee then return end
	local inclinacao = anguloX(original.Root.Rotation)
	local limite = math.rad(40)
	local passos, maior = {}, 0
	for _, lado in { "Right", "Left" } do
		local s = perna * 0.95 * math.sin(math.clamp(inclinacao + anguloX(original[lado .. "Hip"]), -limite, limite))
		passos[lado] = s
		maior = math.max(maior, math.abs(s))
	end
	local util = perna * 0.985
	local altura = math.min(util + original.Root.Y, math.sqrt(util * util - maior * maior))
	d.Root = d.Root.Rotation + Vector3.new(0, altura - util, original.Root.Z)
	local base = anguloX(d.Root.Rotation)
	for lado, s in passos do
		local direcao = math.atan2(s, altura)
		local meio = math.acos(math.clamp(math.sqrt(s * s + altura * altura) / perna, 0, 1))
		d[lado .. "Hip"] = CFrame.Angles(direcao + meio - base, 0, math.rad(if lado == "Right" then 6 else -6))
		d[lado .. "Knee"] = CFrame.Angles(-2 * meio, 0, 0)
		d[lado .. "Ankle"] = CFrame.Angles(meio - direcao, 0, 0)
	end
end

-- Rolamento, esquiva e queda usam pernas recolhidas em vez de apoio.
local function recolher(d: Pose, original: Pose, dobra: number)
	for _, lado in { "Right", "Left" } do
		d[lado .. "Hip"] = original[lado .. "Hip"] * giro(dobra / 2, 0, 0)
		d[lado .. "Knee"] = giro(-dobra, 0, 0)
		d[lado .. "Ankle"] = giro(dobra * 0.2, 0, 0)
	end
end

-- Inimigos não têm o Animate do jogador. A passada é calculada aqui.
local function andar(d: Pose, agora: number, velocidade: number)
	local parado = velocidade < 1
	for indice, lado in { "Right", "Left" } do
		local fase = agora * math.max(5, velocidade * 0.85) + indice * math.pi
		local passada = if parado then 9 * (if indice == 1 then 1 else -0.6) else 30 * math.sin(fase)
		local joelho = if parado then 13 else 14 + 40 * math.max(0, math.cos(fase))
		d[lado .. "Hip"] = giro(passada + joelho / 2, 0, if indice == 1 then 5 else -5)
		d[lado .. "Knee"] = giro(-joelho, 0, 0)
		d[lado .. "Ankle"] = giro(joelho / 2 - passada, 0, 0)
	end
end

local ARTICULACOES = {
	Root = true, Neck = true, Waist = true, Punho = true, RightShoulder = true, LeftShoulder = true, RightElbow = true, LeftElbow = true,
	RightHip = true, LeftHip = true, RightKnee = true, LeftKnee = true, RightAnkle = true, LeftAnkle = true,
}
local PERNAS = { RightHip = true, LeftHip = true, RightKnee = true, LeftKnee = true, RightAnkle = true, LeftAnkle = true }

local function medirPerna(modelo: Model): number?
	local total = 0
	for parte, nomes in { RightUpperLeg = { "RightHipRigAttachment", "RightKneeRigAttachment" }, RightLowerLeg = { "RightKneeRigAttachment", "RightAnkleRigAttachment" } } do
		local osso = modelo:FindFirstChild(parte)
		local a, b = osso and osso:FindFirstChild(nomes[1]), osso and osso:FindFirstChild(nomes[2])
		if not a or not b or not a:IsA("Attachment") or not b:IsA("Attachment") then return nil end
		total += (a.Position - b.Position).Magnitude
	end
	return total
end

local function lerRig(modelo: Model): Rig
	local ossos: { [string]: Osso } = {}
	for _, junta in modelo:GetDescendants() do
		if junta:IsA("Motor6D") or junta:IsA("AnimationConstraint") then
			local chave = string.gsub(junta.Name, " ", "")
			if chave == "RootJoint" then chave = "Root" end
			if junta.Name == "Empunhadura da espada" then chave = "Punho" end
			if ARTICULACOES[chave] then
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
		fita.Lifetime = 0.17
		fita.MinLength = 0.02
		fita.LightEmission = 0.55
		fita.LightInfluence = 0.2
		fita.Transparency = NumberSequence.new(0.5, 1)
		fita.WidthScale = NumberSequence.new(1, 0.55)
		fita.Color = if modelo:HasTag("InimigoVigilia")
			then ColorSequence.new(Color3.fromRGB(255,142,74), Color3.fromRGB(190,52,30))
			else ColorSequence.new(Color3.fromRGB(255,250,236), Color3.fromRGB(150,205,224))
		fita.Parent = arma
		rastro = fita
	end
	return { ossos = ossos, rastro = rastro, perna = medirPerna(modelo) }
end

local function receberPose(modelo: Model?, nome: string, inicio: number, contato: number, duracao: number)
	if not modelo or not modelo:IsDescendantOf(workspace) then return end
	local rig = ativos[modelo] or lerRig(modelo)
	ativos[modelo] = rig
	if rig.acao and rig.acao.nome == "Queda" then return end
	local canal = { nome = nome, inicio = inicio, contato = contato, duracao = duracao }
	local raiz = modelo:FindFirstChild("HumanoidRootPart")
	if raiz and raiz:IsA("BasePart") then
		if cortes[nome] then
			local pesado = nome == "Pesado" or nome == "Martelo" or nome == "Esmagar"
			task.delay(math.max(0, inicio + contato - 0.13 - workspace:GetServerTimeNow()), function()
				if rig.acao == canal then
					Efeitos.som(if pesado then "CortePesado" else "Corte", raiz.Position, if nome == "Emboscada" then 0.88 else 1)
				end
			end)
			if nome == "Pesado" or nome == "Esmagar" then
				task.delay(math.max(0, inicio + contato + 0.06 - workspace:GetServerTimeNow()), function()
					if rig.acao == canal then Efeitos.poeira(raiz.Position + raiz.CFrame.LookVector * 3.4, 12, 1.3) end
				end)
			end
		elseif nome == "Esquiva" or nome == "Rolamento" then
			Efeitos.poeira(raiz.Position, if nome == "Rolamento" then 12 else 8, 1)
			Efeitos.som("Corte", raiz.Position, 0.7)
		end
	end
	if nome == "Recuo" or nome == "Aparo" then
		rig.impacto = canal
	else
		rig.parada = nil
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
	local agora = workspace:GetServerTimeNow()
	local foco = mira
	local eu = jogador.Character
	local meuCorpo = eu and eu:FindFirstChildOfClass("Humanoid")
	if foco and eu and meuCorpo then
		local minha = eu:FindFirstChild("HumanoidRootPart")
		local resta = foco.ate - os.clock()
		if resta <= 0 or meuCorpo.Health <= 0 or not foco.alvo:IsDescendantOf(workspace) or not minha or not minha:IsA("BasePart") then
			mira = nil
			meuCorpo.AutoRotate = true
		else
			local rumo = (foco.alvo.Position - minha.Position) * Vector3.new(1, 0, 1)
			if rumo.Magnitude > 0.5 then
				meuCorpo.AutoRotate = false
				minha.CFrame = minha.CFrame:Lerp(CFrame.lookAlong(minha.Position, rumo), 0.38)
				if foco.avancar and rumo.Magnitude > 4.5 and meuCorpo.FloorMaterial ~= Enum.Material.Air then
					local ritmo = math.min(24, (rumo.Magnitude - 4.2) / math.max(0.06, resta - 0.08))
					minha.AssemblyLinearVelocity = rumo.Unit * ritmo + Vector3.new(0, minha.AssemblyLinearVelocity.Y, 0)
				end
			end
		end
	end
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do
		if inimigo:IsA("Model") and inimigo:IsDescendantOf(workspace) and not ativos[inimigo] and inimigo:FindFirstChild("Espada de guarda") then
			ativos[inimigo] = lerRig(inimigo)
		end
	end
	for _, p in Players:GetPlayers() do
		local modelo = p.Character
		if modelo and modelo.Parent and not ativos[modelo] and modelo:FindFirstChild("Espada de guarda") then
			ativos[modelo] = lerRig(modelo)
		end
	end
	for modelo, rig in ativos do
		local acao, impacto = rig.acao, rig.impacto
		local raiz = modelo:FindFirstChild("HumanoidRootPart")
		local inimigo = modelo:HasTag("InimigoVigilia")
		local armado = (inimigo or Players:GetPlayerFromCharacter(modelo) ~= nil) and modelo:FindFirstChild("Espada de guarda")
		local punho = rig.ossos.Punho
		if armado and (not punho or not punho.junta:IsDescendantOf(armado)) then
			if rig.rastro then rig.rastro:Destroy() end
			rig = lerRig(modelo)
			rig.acao, rig.impacto = acao, impacto
			ativos[modelo] = rig
		end
		local t = if acao then agora - acao.inicio else 0
		local parada = rig.parada
		if parada and acao then
			-- Pausa curta no contato e retomada sem salto.
			t = if agora < parada.ate then parada.fase else parada.fase + (t - parada.fase) * suave((agora - parada.ate) / 0.16)
		end
		if acao and t >= acao.duracao and acao.nome ~= "Queda" then acao = nil end
		if impacto and agora >= impacto.inicio + impacto.duracao then impacto = nil end
		rig.acao, rig.impacto = acao, impacto
		if not modelo:IsDescendantOf(workspace) or (not armado and not acao and not impacto) then
			if rig.rastro then rig.rastro:Destroy() end
			ativos[modelo] = nil
			continue
		end
		if rig.rastro then
			rig.rastro.Enabled = acao ~= nil and cortes[acao.nome] ~= nil and t > acao.contato - 0.14 and t < acao.contato + 0.15
		end
		local a, b, alfa, peso = alto, alto, 0, 0
		if acao then a, b, alfa, peso = amostra(acao, t) end
		local velocidade = if raiz and raiz:IsA("BasePart") then (raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude else 0
		local andando = velocidade > 1
		local recolhido = acao ~= nil and (acao.nome == "Rolamento" or acao.nome == "Esquiva" or acao.nome == "Queda")
		-- Correndo, o golpe fica no tronco e as pernas seguem a corrida.
		local correndo = velocidade > 3 and not recolhido
		local apoioA, apoioB, passo = quadro(if andando then "Walk_Loop" else "Sword_Idle", agora*(if andando then 1.45 else 0.48)%1)
		local talho = acao and (acao.nome == "Talho" or acao.nome == "Revés")
		local fase = if talho and acao then math.clamp(t/acao.duracao,0,1) else 0
		local corteA,corteB,fracao = quadro("Sword_Attack",if acao and acao.nome == "Revés" then 1-fase else fase)
		local recuo = 0
		local choque = CFrame.identity
		if impacto then
			local dt = agora - impacto.inicio
			recuo = suave(dt/impacto.contato)*suave((impacto.duracao-dt)/(impacto.duracao-impacto.contato))
			local um,dois,f = quadro("Hit_Chest",dt/impacto.duracao)
			choque = um.Root:Lerp(dois.Root,f)
			if impacto.nome == "Aparo" then recuo *= 0.46 end
		end
		local bruta: Pose, repouso: Pose = {}, {}
		for chave in a do
			local d = a[chave]:Lerp(b[chave], alfa)
			if talho and acao and chave ~= "RightElbow" and chave ~= "LeftElbow" then
				-- Preserva o contato da lâmina mesmo quando a recuperação é acelerada.
				d = d:Lerp(corteA[chave]:Lerp(corteB[chave],fracao),math.min(0.4,math.abs(t-acao.contato)*3))
			end
			bruta[chave] = d
			repouso[chave] = apoioA[chave]:Lerp(apoioB[chave],passo)
		end
		local ativa = articular(bruta, rig, correndo and rig.perna ~= nil)
		repouso = articular(repouso, rig, andando and rig.perna ~= nil)
		if recolhido and acao then
			local fator = if acao.nome == "Queda" then 26 elseif acao.nome == "Rolamento" then 112*math.sin(math.clamp(t/acao.duracao,0,1)*math.pi) else 48
			if rig.perna then recolher(ativa, bruta, fator) end
		else
			apoiar(ativa, bruta, rig)
		end
		if inimigo then
			andar(repouso, agora, velocidade)
			if not rig.perna then repouso.RightHip, repouso.LeftHip = CFrame.identity, CFrame.identity end
		end
		for chave, osso in rig.ossos do
			local junta = osso.junta
			if not junta.Parent then continue end
			local deslocamento = ativa[chave] or CFrame.identity
			local pesoJunta = if correndo and rig.perna and PERNAS[chave] then 0 else peso
			local base = junta.Transform
			osso.original = base
			local eixo = osso.eixo
			if armado and (inimigo or not PERNAS[chave]) then
				local apoio = repouso[chave] or CFrame.identity
				if chave == "Punho" and not rig.rastro then apoio = CFrame.identity end
				base = base:Lerp(eixo:Inverse()*apoio*eixo,if inimigo then 1 elseif andando then 0.46 else 0.66)
			end
			local alvo = base:Lerp(eixo:Inverse()*deslocamento*eixo, pesoJunta)
			if recuo > 0 and (chave == "Neck" or chave == (if rig.ossos.Waist then "Waist" else "Root")) then
				local forca = if chave == "Neck" then -0.7*recuo else recuo
				alvo = eixo:Inverse()*giro(19*forca, -8*forca, 5*forca)*CFrame.identity:Lerp(choque,forca)*eixo*alvo
			end
			junta.Transform = alvo
		end
	end
end)

local revisao = 0
controle.OnClientEvent:Connect(function(mensagem: string, tipo: any, posicao: any, inicio: number, contato: number, duracao: number)
	if mensagem == "Flecha" then
		local flecha = Instance.new("Part")
		flecha.Name = "Flecha"
		flecha.Size = Vector3.new(0.085,0.085,2.1)
		flecha.Color = Color3.fromRGB(188,131,68)
		flecha.Material = Enum.Material.Wood
		flecha.Anchored, flecha.CanCollide, flecha.CanQuery, flecha.CanTouch = true,false,false,false
		flecha.CFrame = CFrame.lookAt(tipo + Vector3.new(0,0.45,0),posicao)
		flecha.Parent = workspace.CurrentCamera
		local voo = TweenService:Create(flecha,TweenInfo.new(0.065,Enum.EasingStyle.Linear),{CFrame = flecha.CFrame.Rotation + posicao})
		voo.Completed:Once(function() flecha:Destroy() end)
		voo:Play()
		return
	end
	if mensagem == "Pose" then
		receberPose(tipo, posicao, inicio, contato, duracao)
		return
	end
	if mensagem == "Marca" then
		if tipo and tipo:IsDescendantOf(workspace) then Efeitos.marcar(tipo, posicao, inicio, contato, duracao :: any) end
		return
	elseif mensagem == "Cancelar" then
		if tipo then
			Efeitos.cancelar(tipo)
			local rig = ativos[tipo]
			if rig and rig.acao and cortes[rig.acao.nome] then rig.acao = nil end
		end
		return
	elseif mensagem == "Impacto" then
		local dados = inicio :: any
		Efeitos.impacto(tipo, posicao, dados)
		if tipo ~= "Esquiva" and tipo ~= "Derrota" then
			local pausa = if dados.forte or dados.critico or tipo == "Aparo" then 0.1 else 0.055
			local agora = workspace:GetServerTimeNow()
			for _, modelo in { dados.autor, dados.alvo } do
				local rig = modelo and ativos[modelo]
				if rig and rig.acao and cortes[rig.acao.nome] then
					rig.parada = { fase = agora - rig.acao.inicio, ate = agora + pausa }
				end
			end
		end
		return
	elseif mensagem == "Recompensa" then
		Efeitos.recompensa(tipo, posicao)
		return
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
