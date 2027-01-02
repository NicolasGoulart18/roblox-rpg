--!strict
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local controle = rede:WaitForChild("Combate") :: RemoteEvent
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Postura = require(script.Parent:WaitForChild("PosturaCombate"))
local Chefe = require(script.Parent:WaitForChild("PosturaChefe"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Bichos = require(script.Parent:WaitForChild("Bichos"))
local MiraDoArco = require(script.Parent:WaitForChild("MiraDoArco"))
local Magia = require(script.Parent:WaitForChild("Magia"))
local Chuva = require(script.Parent:WaitForChild("ChuvaDeFlechas"))
local Segundo = require(script.Parent:WaitForChild("SegundoGolpe"))
local Toque = require(script.Parent:WaitForChild("BotoesDeToque"))
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local moldeFlecha = ReplicatedStorage:WaitForChild("Flecha da Vigília") :: Model

local gui = Instance.new("ScreenGui")
gui.Name = "Vigilia"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 3
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function rotulo(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2, altura: number): TextLabel
	local linha = Instance.new("TextLabel")
	linha.Name = nome
	linha.Size = tamanho
	linha.Position = posicao
	linha.BackgroundTransparency = 1
	linha.Font = Enum.Font.GrenzeGotisch
	linha.TextColor3 = Pecas.cores.creme
	linha.TextSize = altura
	linha.Text = ""
	linha.Parent = pai
	return linha
end

local aviso = rotulo("Resposta", gui, UDim2.new(0.9, 0, 0, 30), UDim2.new(0.5, 0, 0.65, 0), 24)
aviso.AnchorPoint = Vector2.new(0.5, 0.5)
aviso.TextStrokeTransparency = 0.25

local acoes = Instance.new("Frame")
acoes.Name = "Acoes"
acoes.AnchorPoint = Vector2.new(1, 1)
acoes.Position = UDim2.new(1, -13, 1, -92)
acoes.Size = UDim2.fromOffset(338, 44)
acoes.BackgroundTransparency = 1
acoes.Parent = gui

-- Ao atacar, o próprio personagem vira para o inimigo mais perto e fecha a distância curta.
-- O servidor continua medindo alcance, ângulo e linha de visão no contato.
type Mira = { alvo: BasePart?, frente: Vector3, ate: number, avancar: boolean, apontar: boolean?, avisarApos: number? }
local mira: Mira? = nil

local function inimigoPerto(raiz: BasePart, alcance: number): BasePart?
	local perto: BasePart?, distancia = nil, alcance
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do
		local corpo = inimigo:FindFirstChild("HumanoidRootPart")
		local vida = inimigo:FindFirstChildOfClass("Humanoid")
		local ladrao = inimigo:GetAttribute("Ladrao")
		if corpo and corpo:IsA("BasePart") and vida and vida.Health > 0 and (not ladrao or ladrao == jogador.UserId) then
			local d = (corpo.Position - raiz.Position).Magnitude
			if d < distancia then perto, distancia = corpo, d end
		end
	end
	return perto
end

-- Referência de frente: o inimigo próximo ou, sem ele, para onde a câmera olha.
local function frenteDaLuta(raiz: BasePart, alcance: number): (Vector3, BasePart?)
	local alvo = inimigoPerto(raiz, alcance)
	local camera = workspace.CurrentCamera
	local rumo = if alvo then alvo.Position - raiz.Position elseif camera then camera.CFrame.LookVector else raiz.CFrame.LookVector
	rumo *= Vector3.new(1, 0, 1)
	return if rumo.Magnitude > 0.05 then rumo.Unit else raiz.CFrame.LookVector, alvo
end

local function atiraDeLonge(): boolean
	return Catalogo.deLonge(jogador:GetAttribute("Arma"))
end

local function mirar(pesado: boolean, especial: boolean?, segundo: boolean?)
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	-- Com a arma guardada, o pedido só a puxa.
	if personagem and personagem:GetAttribute("ModoArma") then return end
	local ocupado = jogador:GetAttribute("OcupadoAte")
	if not raiz or not raiz:IsA("BasePart") or (typeof(ocupado) == "number" and workspace:GetServerTimeNow() < ocupado) then return end
	if atiraDeLonge() then
		-- Arqueiro e mago viram para onde a mira aponta e a acompanham até soltar o golpe.
		local arco = jogador:GetAttribute("Arma") == "Arco"
		local tempo = if segundo then (if arco then 0.9 else 0.84) elseif especial then (if arco then 0.72 else 0.84) elseif pesado then (if arco then 0.86 else 1) else 0.57
		mira = { frente = MiraDoArco.ponto() - raiz.Position, ate = os.clock() + tempo, avancar = false, apontar = true }
		MiraDoArco.puxar(tempo)
		return
	end
	local alvo = inimigoPerto(raiz, 9)
	if alvo then mira = { alvo = alvo, frente = raiz.CFrame.LookVector, ate = os.clock() + 0.24, avancar = true } end
end

-- Esquiva e rolamento seguem a direção do movimento. O servidor confere o caminho.
local function evadir(nome: string)
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local corpo = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not corpo then return end
	local passo = corpo.MoveDirection * Vector3.new(1, 0, 1)
	controle:FireServer(nome, if passo.Magnitude > 0.1 then passo.Unit else nil, (frenteDaLuta(raiz, 14)))
end

-- GOLPE ESPECIAL. O servidor guarda a espera; aqui ela só aparece no botão.
local function minhaClasse(): any
	return Catalogo.classe(jogador:GetAttribute("Classe"))
end
-- "Especial" ou "Segundo". O segundo golpe só vem com a primeira evolução da classe.
local function esperaDe(nome: string): number
	return (tonumber(jogador:GetAttribute(nome .. "Ate")) or 0) - workspace:GetServerTimeNow()
end
local function regraDe(nome: string): any
	local classe = minhaClasse()
	return if not classe then nil elseif nome == "Segundo" then classe.segundo else classe.golpe
end
local function travado(nome: string): boolean
	return nome == "Segundo" and (tonumber(jogador:GetAttribute("Grau")) or 1) < Catalogo.grauDoSegundo
end
local revisao = 0
local function avisar(mensagem: string)
	revisao += 1
	local atual = revisao
	aviso.Text = mensagem
	task.delay(1.6, function()
		if atual == revisao then aviso.Text = "" end
	end)
end
local function especial(nome: string)
	local classe = minhaClasse()
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local corpo = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not classe or not raiz or not raiz:IsA("BasePart") or not corpo then return end
	if travado(nome) then
		Efeitos.som("Bloqueio", raiz.Position, 0.8, 0.5)
		avisar(string.format("%s: vire %s no nível %d", classe.segundo.nome, Catalogo.nomeDoGrau(classe.id, Catalogo.grauDoSegundo), Catalogo.graus[Catalogo.grauDoSegundo].nivel))
		return
	end
	if esperaDe(nome) > 0 then
		Efeitos.som("Bloqueio", raiz.Position, 1.4, 0.4)
		return
	end
	if classe.id ~= "guerreiro" then
		if atiraDeLonge() then mirar(false, true, nome == "Segundo") end
		controle:FireServer(nome, MiraDoArco.ponto())
		return
	end
	if nome == "Segundo" then
		controle:FireServer(nome)
		return
	end
	-- A investida vai no inimigo perto. Sem ele, segue o movimento ou a câmera.
	local frente, alvo = frenteDaLuta(raiz, 20)
	local passo = corpo.MoveDirection * Vector3.new(1, 0, 1)
	controle:FireServer("Especial", if not alvo and passo.Magnitude > 0.1 then passo.Unit else frente)
end
-- Cortina que sobe enquanto a espera corre, com os segundos por cima.
local function mostrarEspera(botao: TextButton, nome: string)
	local cortina = Instance.new("Frame")
	cortina.Name, cortina.BorderSizePixel, cortina.ZIndex = "Espera", 0, 4
	cortina.BackgroundColor3, cortina.BackgroundTransparency = Color3.fromRGB(14, 8, 6), 0.25
	cortina.Size, cortina.Visible, cortina.Parent = UDim2.fromScale(1, 1), false, botao
	local raio, corte = Instance.new("UICorner"), Instance.new("UIGradient")
	raio.CornerRadius, raio.Parent = UDim.new(0.5, 0), cortina
	corte.Rotation, corte.Parent = 90, cortina
	local conta = rotulo("Conta", botao, UDim2.fromScale(1, 1), UDim2.new(), 30)
	-- Antes da evolução o golpe já aparece, apagado, com o nível em que ele chega.
	local trava = rotulo("Trava", botao, UDim2.fromScale(1, 1), UDim2.new(), 17)
	trava.ZIndex, trava.TextStrokeTransparency, trava.TextColor3 = 6, 0.1, Color3.fromRGB(255, 214, 128)
	trava.Text = "Nível " .. Catalogo.graus[Catalogo.grauDoSegundo].nivel
	conta.ZIndex, conta.TextStrokeTransparency, conta.Visible = 5, 0.2, false
	local vez = 0
	local function correr()
		vez += 1
		local minha = vez
		local regra, preso = regraDe(nome), travado(nome)
		trava.Visible = preso
		if not regra or preso or esperaDe(nome) <= 0 then
			cortina.Visible, conta.Visible, corte.Transparency = preso, false, NumberSequence.new(0)
			Toque.esconderDesenho(botao, false)
			return
		end
		cortina.Visible, conta.Visible = true, true
		Toque.esconderDesenho(botao, true)
		while vez == minha do
			local falta = esperaDe(nome)
			if falta <= 0 then break end
			local parte = math.clamp(falta / regra.espera, 0.002, 0.997)
			corte.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(parte, 0),
				NumberSequenceKeypoint.new(parte + 0.002, 1), NumberSequenceKeypoint.new(1, 1),
			})
			conta.Text = tostring(math.ceil(falta))
			task.wait(0.05)
		end
		if vez ~= minha then return end
		cortina.Visible, conta.Visible = false, false
		Toque.esconderDesenho(botao, false)
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if acoes.Visible and raiz and raiz:IsA("BasePart") then
			Pecas.faiscar(botao, UDim2.fromScale(0.5, 0.5), Color3.fromRGB(255, 196, 92), 7, 54)
			Efeitos.som("Tchim", raiz.Position, 1.5, 0.45)
		end
	end
	for _, muda in { nome .. "Ate", "Classe", "Grau" } do jogador:GetAttributeChangedSignal(muda):Connect(correr) end
	task.spawn(correr)
end

MiraDoArco.iniciar(gui)
local botoes: { TextButton } = {}
local contexto = Instance.new("InputContext")
contexto.Name = "ControlesDaVigilia"
for indice, acao in {
	{ "Defender", Enum.KeyCode.F, Enum.KeyCode.ButtonL1 },
	{ "Esquivar", Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
	{ "Atacar", Enum.KeyCode.R, Enum.KeyCode.ButtonR1 },
	{ "Pesado", Enum.KeyCode.X, Enum.KeyCode.ButtonR2 },
	{ "Rolar", Enum.KeyCode.C, Enum.KeyCode.ButtonL2 },
	{ "Especial", Enum.KeyCode.V, Enum.KeyCode.ButtonY },
	{ "Segundo", Enum.KeyCode.Z, Enum.KeyCode.DPadLeft },
} do
	local nome = acao[1] :: string
	local tecla = acao[2] :: Enum.KeyCode
	local daClasse = nome == "Especial" or nome == "Segundo"
	local botao = Hud.botao(acoes, nome, if daClasse then Hud.cores.vinho else nil)
	botoes[indice] = botao
	-- Os nomes aparecem no começo, até o jogador aprender os botões.
	botao:SetAttribute("Ensinar", true)
	local function rotuloAcao()
		local entradaAtual = UserInputService.PreferredInput
		local atalho = if entradaAtual == Enum.PreferredInput.Touch then nil elseif entradaAtual == Enum.PreferredInput.Gamepad then ((acao[3] :: Enum.KeyCode).Name:gsub("Button", ""):gsub("DPadLeft", "<")) else tecla.Name
		local titulo = if nome == "Atacar" and jogador:GetAttribute("Arma") == "Arco" then "Atirar" elseif nome == "Atacar" and jogador:GetAttribute("Arma") == "Cajado" then "Magia" else nome
		local classe = minhaClasse()
		if daClasse and classe then titulo = regraDe(nome).curto end
		Toque.rotular(botao, titulo, if nome == "Segundo" and classe then classe.id .. "2" elseif nome == "Especial" and classe then classe.id elseif titulo == "Atirar" then "Arco" elseif titulo == "Magia" then "Cajado" else nome, atalho)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rotuloAcao)
	jogador:GetAttributeChangedSignal("Arma"):Connect(rotuloAcao)
	jogador:GetAttributeChangedSignal("Classe"):Connect(rotuloAcao)
	rotuloAcao()

	if daClasse then mostrarEspera(botao, nome) end

	local entrada = Instance.new("InputAction")
	entrada.Name = nome
	for _, codigo in { tecla, acao[3] :: Enum.KeyCode } do
		local atalho = Instance.new("InputBinding")
		atalho.KeyCode = codigo
		atalho.Parent = entrada
	end
	local function pedir()
		if not UserInputService:GetFocusedTextBox() then
			if daClasse then
				especial(nome)
				return
			end
			if nome == "Esquivar" or nome == "Rolar" then
				evadir(nome)
				return
			end
			if nome == "Atacar" or nome == "Pesado" then mirar(nome == "Pesado") end
			controle:FireServer(nome, if atiraDeLonge() then MiraDoArco.ponto() else nil)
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
	Toque.afundar(botao, pedir)
	botao.Activated:Connect(function(toque)
		if not toque or toque.UserInputType ~= Enum.UserInputType.Touch then pedir() end
	end)
	entrada.Parent = contexto
end
contexto.Parent = script
-- Quem pedir nas configurações fica com os nomes sempre à vista.
local aprendeu = false
local function ensinar()
	local sim = not aprendeu or Ajustes.ler("nomes") == "sempre"
	for _, botao in botoes do botao:SetAttribute("Ensinar", if sim then true else nil) end
end
task.spawn(function()
	-- Conta só o tempo com os botões na tela. As cartas, a aparência e a raça não gastam a dica.
	local visto = 0
	while visto < 25 do
		local passou = task.wait(0.5)
		if acoes.Visible and gui.Enabled and playerGui:GetAttribute("EscolhaConcluida") == true and playerGui:GetAttribute("AparenciaAberta") ~= true then visto += passou end
	end
	aprendeu = true
	ensinar()
end)

local function posicionar()
	local toque = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if toque then Toque.arrumar(gui, acoes, botoes) else Toque.desarrumar(acoes, botoes, gui.AbsoluteSize) end
	-- O aviso sobe um pouco, para não ficar atrás dos botões redondos.
	aviso.Position = UDim2.fromScale(0.5, if toque then 0.56 else 0.65)
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(posicionar)
Toque.acompanhar(posicionar)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(posicionar)
Ajustes.aoMudar(function(id)
	if id == "botoes" then posicionar() elseif id == "nomes" then ensinar() end
end)
posicionar()

local function atualizarControles()
	local emJogo = playerGui:GetAttribute("MochilaVigiliaAberta") ~= true and playerGui:GetAttribute("EvolucaoAberta") ~= true
	emJogo = emJogo and playerGui:GetAttribute("ConversaAberta") ~= true and playerGui:GetAttribute("AparenciaAberta") ~= true and playerGui:GetAttribute("AjustesAbertos") ~= true and playerGui:GetAttribute("LojaAberta") ~= true and playerGui:GetAttribute("EscolhaConcluida") == true
	gui.Enabled = playerGui:GetAttribute("EscolhaConcluida") == true and playerGui:GetAttribute("MochilaVigiliaAberta") ~= true
	contexto.Enabled = emJogo
	MiraDoArco.permitir(emJogo)
	acoes.Visible = emJogo
end
playerGui:GetAttributeChangedSignal("EvolucaoAberta"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("ConversaAberta"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("AparenciaAberta"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("AjustesAbertos"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("LojaAberta"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("EscolhaConcluida"):Connect(atualizarControles)
playerGui:GetAttributeChangedSignal("MochilaVigiliaAberta"):Connect(atualizarControles)
atualizarControles()

-- Poses locais em eixos anatômicos. O servidor envia apenas a decisão e os
-- marcos temporais. Nenhum Transform do cliente participa do cálculo de dano.
type Pose = { [string]: CFrame }
type Canal = { nome: string, inicio: number, contato: number, duracao: number, direcao: Vector3?, sentido: number?, emendado: boolean?, alto: boolean? }
-- Trecho autorizado pelo servidor e percorrido pelo dono do personagem.
type Deslize = { inicio: number, tempo: number, origem: Vector3, percurso: Vector3, frente: Vector3, rolar: boolean, correr: boolean, ate: number }
local deslize: Deslize? = nil
type Junta = Motor6D | AnimationConstraint
type Osso = { junta: Junta, eixo: CFrame, original: CFrame? }
type Rig = {
	ossos: { [string]: Osso }, acao: Canal?, impacto: Canal?, rastro: Trail?,
	perna: number?, medidas: Postura.Medidas?, parada: { fase: number, ate: number }?,
	flecha: Model?, no: number?, fase: number?,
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
local levantar = pose(giro(18,-25,-16),giro(158,0,27),giro(122,0,-16),giro(-25,0,8),-21,24,98,92)
local estocada = pose(CFrame.new(0,-0.22,-0.5)*giro(-10,24,0),giro(91,0,-11),giro(-32,0,-28),giro(-106,0,12),30,-24,6,72)
local puxar = pose(giro(0,0,0),giro(0,0,0),giro(0,0,0),giro(0,0,0),-13,15,0,0)
local soltar = pose(giro(0,0,0),giro(0,0,0),giro(0,0,0),giro(0,0,0),-11,12,0,0)
local conjuro = pose(giro(0,0,0),giro(0,0,0),giro(0,0,0),giro(0,0,0),24,-22,0,0)
local tonto = pose(CFrame.new(0,-0.2,0.1)*giro(17,14,9), giro(-9,0,30), giro(24,0,-36), giro(-54,0,24), 14,-20, 34,46)
local esmagar = pose(CFrame.new(0,-0.75,-0.5)*giro(-46,6,0), giro(52,0,-10), giro(46,0,8), giro(-46,0,6), 52,-30, 10,14)
-- A mão direita vai por cima do ombro e a esquerda leva o escudo para trás.
local guardar = pose(giro(3,10,0), giro(168,0,14), giro(-34,0,-16), giro(-30,0,0), 3,-3, 104, 78)
-- Do ferreiro: ergue o martelo, acerta a bigorna, e estende as duas mãos.
local malhoAlto = pose(giro(7,-16,0), giro(114,0,10), giro(26,0,-8), CFrame.identity, 4,-6, 30, 34)
local malhoBaixo = pose(giro(-14,10,0), giro(54,0,-10), giro(34,0,-8), CFrame.identity, 10,-10, 0, 34)
malhoAlto.RightWrist, malhoBaixo.RightWrist = giro(-45,0,0), giro(-110,0,0)
local maos = pose(giro(-5,0,0), giro(40,0,-4), giro(62,0,4), CFrame.identity, 0,0, 24, 34)
-- Mãos ao alto, de quem se rende.
local rendido = pose(CFrame.new(0,-0.12,0)*giro(-6,0,0), giro(158,0,20), giro(158,0,-20), CFrame.identity, 3,-3, 34, 34)
-- Investida: recolhe o escudo e o ombro, corre, e joga os dois contra quem estiver na frente.
local investir = pose(CFrame.new(0,-0.3,-0.2)*giro(-22,30,0), giro(-34,0,26), giro(74,0,22), giro(-20,0,10), 32,-28, 70,96)
local trombar = pose(CFrame.new(0,-0.34,-0.6)*giro(-26,-26,0), giro(-52,0,24), giro(98,0,2), giro(-20,0,10), 40,-36, 44,22)
local cortes: { [string]: { Pose } } = {
	Malhar = { malhoAlto, malhoBaixo, malhoBaixo },
	Talho = { alto, centro, baixo },
	["Revés"] = { baixo, centro, alto },
	Martelo = { erguido, centro, fim },
	Emboscada = { erguido, centro, fim },
	Esmagar = { levantar, centro, esmagar },
	Pesado = { levantar, centro, esmagar },
	-- Do chefe. As poses vêm de PosturaChefe.
	Varrer = {}, Volta = {}, Rachar = {}, Soco = {},
	Investida = { investir, trombar, trombar },
	Riposta = { guarda, estocada, baixo },
	Feitico = { puxar, conjuro, conjuro }, FeiticoForte = { puxar, conjuro, conjuro }, BolaDeFogo = { puxar, conjuro, conjuro }, -- idem, de Postura.conjurar
	Disparo = { puxar, puxar, soltar }, -- tronco e braços vêm de Postura.atirar
}

-- O segundo golpe de cada classe usa o corpo de um golpe já existente. O efeito é próprio.
local CORPO_DE: { [string]: string } = { QuebraTerra = "Pesado", Perfurante = "Disparo", Raios = "FeiticoForte" }
local MAGIAS = { Feitico = true, FeiticoForte = true, BolaDeFogo = true }

-- Quaternius, Universal Animation Library Standard (CC0), UAL1_Standard.glb.
-- https://quaternius.com/packs/universalanimationlibrary.html
-- Amostras em graus relativas à A_TPose: tronco XYZ, braços XZ e quadris X.
-- Cotovelos consolidados no vetor ombro–punho para os dois tipos de rig.
local amostras: { [string]: { {number} } } = {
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
		if nome == "Death01" then
			tronco = CFrame.new(0,-2.28*math.min(1,t*2),t*0.48)*tronco
		elseif nome == "Sword_Attack" then
			tronco = giro(-10,q[2]*0.75,q[3]*0.12)
			arma = giro(-52,0,10)
		end
		local quadro = pose(tronco,giro(q[4],0,q[5]),giro(q[6],0,q[7]),arma,q[8],q[9])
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
	local um, dois, mistura, forca = Chefe.amostrar(nome, t, contato, acao.duracao, acao.emendado == true)
	if um then return um, dois, mistura, forca end
	local corte = cortes[nome]
	if corte then
		local inicio = contato - (if nome == "Emboscada" or nome == "Martelo" or nome == "Pesado" or nome == "Esmagar" or nome == "Malhar" then 0.16 else 0.095)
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
	elseif nome == "Derrubado" then
		-- Cai, fica no chão e se levanta pelo mesmo caminho.
		local a,b,alfa = quadro("Death01",math.min(t/0.5,(acao.duracao-t)/0.7)*0.62)
		return a,b,alfa,suave(t/0.08)*suave((acao.duracao-t)/0.2)
	elseif nome == "Rolamento" or nome == "Esquiva" then
		return guarda,guarda,0,suave(t/0.06)*suave((acao.duracao-t)/0.13)
	end
	if nome == "Tonto" then
		return tonto, guarda, 0.12+0.12*math.sin(t*9), suave(t/contato)*suave((acao.duracao-t)/0.25)
	end
	if nome == "Rendido" then
		return rendido, rendido, 0, suave(t/contato)*suave((acao.duracao-t)/0.5)
	end
	if nome == "Receber" then
		return maos, maos, 0, suave(t/contato)*suave((acao.duracao-t)/0.25)
	end
	if nome == "Guardar" then
		return guardar, guardar, 0, suave(t/contato)*suave((acao.duracao-t)/(acao.duracao-contato-0.04))
	end
	return guarda, guarda, 0, suave(t/0.11)*suave((acao.duracao-t)/(acao.duracao-contato))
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
			local montagem = Postura.MONTAGEM
			d.Punho = montagem:Inverse() * CFrame.Angles(-meio, 0, 0) * montagem * p.Punho
		end
	end
	return d
end

-- Quanto o corpo se joga em cada golpe. Recua na preparação, avança com o passo e assenta.
local PESO = { Talho = 0.3, ["Revés"] = 0.3, Riposta = 0.45, Emboscada = 0.45, Martelo = 0.5, Pesado = 0.65, Esmagar = 0.65 }
local function pesar(p: Pose, acao: Canal, t: number)
	local k = PESO[acao.nome]
	if not k then return end
	local s = t - acao.contato
	local arma = suave(t / (acao.contato * 0.6))
	local solta = math.clamp(s / 0.13 + 1, 0, 1) ^ 1.6
	local assenta = suave((s - 0.08) / 0.28)
	local z = k * (0.55 * arma * (1 - solta) - solta * (1 - assenta))
	local y = -k * 0.3 * (0.6 * arma * (1 - solta) + solta * (1 - assenta))
	-- Tranco do contato: o tronco passa do ponto e volta.
	local tranco = if s > 0 then -11 * k * math.exp(-10 * s) * math.sin(20 * s) else 0
	p.Root = CFrame.new(0, y, z) * p.Root * giro(tranco, 0, 0)
	-- O pé da frente sai do chão enquanto a lâmina desce e pisa no contato.
	p.Passo = CFrame.new(0, 0.9 * k * math.sin(math.pi * solta), z)
end

-- Mantém os pés no chão: a passada define onde cada pé apoia e o joelho dobra o necessário.
local function apoiar(d: Pose, original: Pose, rig: Rig)
	local perna = rig.perna
	if not perna or not rig.ossos.RightKnee then return end
	local inclinacao = anguloX(original.Root.Rotation)
	local limite = math.rad(40)
	local passos, maior = {}, 0
	local passo = if original.Passo then original.Passo.Position else Vector3.zero
	for _, lado in { "Right", "Left" } do
		local s = perna * 0.95 * math.sin(math.clamp(inclinacao + anguloX(original[lado .. "Hip"]), -limite, limite))
		-- O corpo se desloca sobre os pés, que ficam onde estavam.
		s = math.clamp(s + passo.Z, -perna * 0.68, perna * 0.68)
		passos[lado] = s
		maior = math.max(maior, math.abs(s))
	end
	local util = perna * 0.985
	local altura = math.min(util + original.Root.Y, math.sqrt(util * util - maior * maior))
	d.Root = d.Root.Rotation + Vector3.new(0, altura - util, original.Root.Z)
	local base = anguloX(d.Root.Rotation)
	for lado, s in passos do
		local ate = altura - (if lado == "Right" then passo.Y else 0)
		local direcao = math.atan2(s, ate)
		local meio = math.acos(math.clamp(math.sqrt(s * s + ate * ate) / perna, 0, 1))
		d[lado .. "Hip"] = CFrame.Angles(direcao + meio - base, 0, math.rad(if lado == "Right" then 6 else -6))
		d[lado .. "Knee"] = CFrame.Angles(-2 * meio, 0, 0)
		d[lado .. "Ankle"] = CFrame.Angles(meio - direcao, 0, 0)
	end
end

-- Na queda as pernas ficam recolhidas em vez de apoiadas.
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
	Root = true, Neck = true, Waist = true, Punho = true, RightWrist = true, LeftWrist = true, RightShoulder = true, LeftShoulder = true, RightElbow = true, LeftElbow = true,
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
		-- Só o terço de fora da lâmina deixa rastro: lê-se como fio, não como vidraça.
		local meio = base.Parent:FindFirstChild("Meio do fio") :: Attachment?
		if not meio then
			local novo = Instance.new("Attachment")
			novo.Name, novo.Position = "Meio do fio", base.Position:Lerp(ponta.Position, 0.62)
			novo.Parent = base.Parent
			meio = novo
		end
		local fita = Instance.new("Trail")
		fita.Enabled = false
		fita.Attachment0 = meio
		fita.Attachment1 = ponta
		fita.Lifetime = 0.17
		fita.MinLength = 0.02
		fita.LightEmission = 0.55
		fita.LightInfluence = 0.2
		fita.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.35, 0.55), NumberSequenceKeypoint.new(1, 1) })
		fita.WidthScale = NumberSequence.new(1, 0.1)
		fita.Color = if modelo:HasTag("InimigoVigilia")
			then ColorSequence.new(Color3.fromRGB(255,142,74), Color3.fromRGB(190,52,30))
			else ColorSequence.new(Color3.fromRGB(255,250,236), Color3.fromRGB(150,205,224))
		fita.Parent = arma
		rastro = fita
	end
	return { ossos = ossos, rastro = rastro, perna = medirPerna(modelo), medidas = Postura.medir(modelo) }
end

local function receberPose(modelo: Model?, nome: string, inicio: number, contato: number, duracao: number, dados: any?)
	if not modelo or not modelo:IsDescendantOf(workspace) then return end
	nome = CORPO_DE[nome] or nome
	if modelo:GetAttribute("Bicho") then
		Bichos.pose(modelo, nome, inicio, contato, duracao)
		return
	end
	local rig = ativos[modelo] or lerRig(modelo)
	ativos[modelo] = rig
	if rig.acao and rig.acao.nome == "Queda" then return end
	local canal: Canal = { nome = nome, inicio = inicio, contato = contato, duracao = duracao, emendado = nome == "Volta" and rig.acao ~= nil, alto = dados ~= nil and dados.alto == true }
	local raiz = modelo:FindFirstChild("HumanoidRootPart")
	if dados and dados.percurso and raiz and raiz:IsA("BasePart") then
		local percurso, frente = dados.percurso :: Vector3, dados.frente :: Vector3
		local rumo = percurso.Unit
		local rolar = nome == "Rolamento"
		if rolar then
			-- Rola de frente para onde vai. Só o recuo direto vira cambalhota para trás.
			canal.sentido = if rumo:Dot(frente) < -0.55 then -1 else 1
			frente = rumo * canal.sentido :: number
		end
		canal.direcao = CFrame.lookAlong(Vector3.zero, frente):VectorToObjectSpace(rumo)
		if modelo == jogador.Character then
			local agora = os.clock()
			mira = nil
			deslize = { inicio = agora, tempo = dados.tempo, origem = raiz.Position, percurso = percurso, frente = frente, rolar = rolar, correr = nome == "Investida", ate = agora + duracao - 0.12 }
		end
	end
	if raiz and raiz:IsA("BasePart") then
		if nome == "Disparo" then
			Efeitos.som("Corda", raiz.Position, if contato > 0.6 then 0.8 else 1.15)
		elseif MAGIAS[nome] then
			Magia.carregar(modelo, nome, inicio + contato, function() return rig.acao == canal end)
			if nome ~= "Feitico" then Efeitos.poeira(raiz.Position, 5, 0.8) end
		elseif cortes[nome] then
			local pesado = nome == "Pesado" or nome == "Martelo" or nome == "Esmagar" or nome == "Soco" or nome == "Rachar"
			task.delay(math.max(0, inicio + contato - 0.13 - workspace:GetServerTimeNow()), function()
				if rig.acao == canal then
					Efeitos.som(if pesado then "CortePesado" else "Corte", raiz.Position, if nome == "Emboscada" then 0.88 else 1)
				end
			end)
			if nome == "Soco" then
				task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), function()
					if rig.acao == canal then Efeitos.quebrarChao(raiz.Position, raiz.CFrame.LookVector) end
				end)
			elseif nome == "Rachar" then
				task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), function()
					if rig.acao == canal then Efeitos.fenda(raiz.Position + raiz.CFrame.LookVector * 3.2, raiz.CFrame.LookVector) end
				end)
			elseif nome == "Investida" then
				Efeitos.poeira(raiz.Position, 12, 1.2)
				Efeitos.som("CortePesado", raiz.Position, 0.7)
				for passo = 1, 4 do
					task.delay(passo * contato / 5, function()
						if rig.acao == canal then Efeitos.poeira(raiz.Position, 5, 1) end
					end)
				end
				task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), function()
					if rig.acao ~= canal then return end
					local frente = raiz.CFrame.LookVector
					Efeitos.fenda(raiz.Position + frente * 2, frente)
					-- Cada grau abre mais a pedra para os lados, com luz.
					local grau = dados and dados.grau or 1
					local tom = Brilhos.graus[grau]
					if not tom then return end
					local meio = raiz.Position + frente * 2 - Vector3.new(0, 2.6, 0)
					for volta = 1, if grau >= 4 then 5 elseif grau == 3 then 2 else 0 do
						local giro = CFrame.Angles(0, math.rad(if grau >= 4 then volta * 60 else volta * 120 - 180), 0)
						Efeitos.fenda(raiz.Position + giro * frente * 2, giro * frente)
					end
					Brilhos.aneis(meio, tom, if grau >= 4 then 20 else 15, math.ceil(grau / 2))
					Brilhos.centelhas(meio, tom, 20 + grau * 13, 1)
					Brilhos.lampada(meio, tom.cor, 22, 2.2, 0.6)
					if grau >= 4 then Brilhos.relampago(meio + Vector3.new(0, 34, 0), meio, tom, 0.16, 2) end
					if grau >= 5 then Brilhos.coluna(meio, tom, 16, 4, 0.9) end
				end)
			elseif nome == "Pesado" or nome == "Esmagar" then
				task.delay(math.max(0, inicio + contato + 0.06 - workspace:GetServerTimeNow()), function()
					if rig.acao == canal then Efeitos.poeira(raiz.Position + raiz.CFrame.LookVector * 3.4, 12, 1.3) end
				end)
			end
		elseif nome == "Guardar" then
			task.delay(contato, Efeitos.som, "Bloqueio", raiz.Position, 1.5)
		elseif nome == "Rugido" then
			task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), function()
				if rig.acao == canal then Efeitos.rugido(raiz.Position) end
			end)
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

-- Corda, flexão e flecha encaixada seguem o mesmo relógio da mão que puxa.
local origemDaFlecha = moldeFlecha:GetAttribute("Origem") :: CFrame
local function animarArco(rig: Rig, arma: Model, disparo: Canal?, t: number)
	local cabo = arma.PrimaryPart
	local no = cabo and cabo:FindFirstChild("Nó da corda")
	if not cabo or not no or not no:IsA("Attachment") then return end
	local puxada = if disparo then Postura.corda(t, disparo.contato) else Postura.NO_SOLTO
	if rig.no ~= puxada then
		rig.no = puxada
		no.Position = Vector3.new(0, Postura.NO_ALTURA, puxada)
		local flexao = Postura.flexao(puxada)
		for nome, lado in { ["Braço superior"] = 1, ["Braço inferior"] = -1 } do
			local braco = arma:FindFirstChild(nome)
			local solda = braco and braco:FindFirstChild("Flexão")
			if solda and solda:IsA("Weld") then
				local reta = solda:GetAttribute("Reta") or solda.C0
				solda:SetAttribute("Reta", reta)
				local eixo = CFrame.new(0, 0.6 * lado, 0)
				solda.C0 = eixo * CFrame.Angles(flexao * lado, 0, 0) * eixo:Inverse() * reta
			end
		end
	end
	local encaixada = disparo ~= nil and t > 0.1 and t < disparo.contato + 0.12
	local flecha = rig.flecha
	if encaixada and not flecha and disparo and t < disparo.contato then
		local nova = moldeFlecha:Clone()
		local solda = Instance.new("Weld")
		solda.Name = "Encaixe"
		solda.Part0, solda.Part1, solda.C1 = cabo, nova.PrimaryPart, origemDaFlecha
		solda.Parent = nova
		nova.Parent = arma
		rig.flecha, flecha = nova, nova
	elseif not encaixada and flecha then
		flecha:Destroy()
		rig.flecha, flecha = nil, nil
	end
	local encaixe = flecha and flecha:FindFirstChild("Encaixe")
	if encaixe and encaixe:IsA("Weld") then
		-- A flecha apoia ao lado do punho, por cima da mão.
		encaixe.C0 = CFrame.lookAt(no.Position, Vector3.new(-0.2, Postura.NO_ALTURA, 0))
	end
end

-- Voo visível para todos. A chegada coincide com o dano resolvido no servidor.
local function voar(personagem: Model?, destino: Vector3, dados: any)
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not personagem or not raiz or not raiz:IsA("BasePart") then return end
	local rig = ativos[personagem]
	local saida = raiz.Position + raiz.CFrame.LookVector * 1.5 + Vector3.new(0, 0.7, 0)
	if rig and rig.flecha then
		local haste = rig.flecha.PrimaryPart
		if haste then saida = (haste.CFrame * origemDaFlecha).Position end
		rig.flecha:Destroy()
		rig.flecha = nil
	end
	if (destino - saida).Magnitude < 0.5 then return end
	local flecha = moldeFlecha:Clone()
	local haste = flecha.PrimaryPart :: BasePart
	haste.Anchored = true
	local frente, tras = Instance.new("Attachment"), Instance.new("Attachment")
	frente.Position, tras.Position = Vector3.new(0.06, 0, 0), Vector3.new(-0.06, 0, 0)
	frente.Parent, tras.Parent = haste, haste
	local fita = Instance.new("Trail")
	fita.Attachment0, fita.Attachment1 = frente, tras
	fita.Lifetime, fita.MinLength, fita.FaceCamera = 0.16, 0.05, true
	fita.LightEmission, fita.LightInfluence = 0.4, 0.4
	fita.Color = ColorSequence.new(Color3.fromRGB(255, 244, 220))
	fita.Transparency = NumberSequence.new(0.45, 1)
	fita.WidthScale = NumberSequence.new(1.4, 0.2)
	fita.Parent = haste
	-- A malha é medida do encaixe. A ponta fica 2,8 studs à frente.
	local rumo = (destino - saida).Unit
	local fim = destino - rumo * (if dados.alvo then 2.2 else 2.5)
	local arco = math.min(1.1, (fim - saida).Magnitude * 0.025)
	local inicio, tempo = os.clock(), math.max(0.03, dados.tempo)
	local function em(u: number): Vector3
		return saida:Lerp(fim, u) + Vector3.new(0, arco * 4 * u * (1 - u), 0)
	end
	local function por(u: number)
		haste.CFrame = CFrame.lookAlong(em(u), em(u + 0.02) - em(u)) * origemDaFlecha:Inverse()
	end
	por(0)
	flecha.Parent = workspace.CurrentCamera
	Efeitos.som("Flecha", saida, 1)
	local ligacao: RBXScriptConnection
	ligacao = run.PreRender:Connect(function()
		local u = (os.clock() - inicio) / tempo
		por(math.min(u, 1))
		if u < 1 then return end
		ligacao:Disconnect()
		local alvo = dados.alvo and (dados.alvo:FindFirstChild("UpperTorso") or dados.alvo:FindFirstChild("Corpo"))
		if alvo and alvo:IsA("BasePart") then
			-- Cravada no alvo, acompanha o corpo.
			local presa = Instance.new("WeldConstraint")
			presa.Part0, presa.Part1, presa.Parent = alvo, haste, haste
			haste.Anchored = false
			Efeitos.som("Cravar", destino, 1.1)
			Debris:AddItem(flecha, 2.5)
		elseif dados.cravar then
			Efeitos.som("Cravar", destino, 0.95)
			Efeitos.poeira(destino, 5, 0.5)
			Debris:AddItem(flecha, 5)
		else
			flecha:Destroy()
		end
	end)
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

-- Ninguém fica de pé em cima de um inimigo: ali um não alcança o outro. Escorrega para o lado.
local pisando = RaycastParams.new()
pisando.RespectCanCollide = true
local function escorregar(personagem: Model, corpo: Humanoid)
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") or raiz.Anchored or corpo.Sit then return end
	pisando.FilterDescendantsInstances = { personagem }
	local apoio = workspace:Blockcast(raiz.CFrame.Rotation + raiz.Position, Vector3.new(1.6, 0.4, 1.2), Vector3.new(0, -3.6, 0), pisando)
	local inimigo = apoio and apoio.Instance:FindFirstAncestorOfClass("Model")
	while inimigo and not inimigo:HasTag("InimigoVigilia") do inimigo = inimigo:FindFirstAncestorOfClass("Model") end
	if not inimigo then return end
	local fora = (raiz.Position - inimigo:GetPivot().Position) * Vector3.new(1, 0, 1)
	local lado = if fora.Magnitude > 0.2 then fora.Unit else raiz.CFrame.RightVector * Vector3.new(1, 0, 1)
	raiz.AssemblyLinearVelocity = lado * 18 + Vector3.new(0, math.min(raiz.AssemblyLinearVelocity.Y, -6), 0)
end

run.PreSimulation:Connect(function(dt: number)
	local agora = workspace:GetServerTimeNow()
	local foco = mira
	local eu = jogador.Character
	local meuCorpo = eu and eu:FindFirstChildOfClass("Humanoid")
	local fuga = deslize
	if fuga and eu and meuCorpo then
		local minha = eu:FindFirstChild("HumanoidRootPart")
		local passou = os.clock() - fuga.inicio
		if os.clock() >= fuga.ate or meuCorpo.Health <= 0 or not minha or not minha:IsA("BasePart") then
			deslize = nil
			meuCorpo.AutoRotate = true
		else
			meuCorpo.AutoRotate = false
			minha.CFrame = minha.CFrame:Lerp(CFrame.lookAlong(minha.Position, fuga.frente), 0.5)
			if passou < fuga.tempo then
				local u = math.clamp((passou + dt) / fuga.tempo, 0, 1)
				local feito = if fuga.correr then u elseif fuga.rolar then 0.35 * u + 0.65 * math.sin(u * math.pi / 2) else 1 - (1 - u) ^ 2
				local falta = (fuga.origem + fuga.percurso * feito - minha.Position) * Vector3.new(1, 0, 1)
				local v = falta / dt
				if v.Magnitude > 44 then v = v.Unit * 44 end
				minha.AssemblyLinearVelocity = v + Vector3.new(0, minha.AssemblyLinearVelocity.Y, 0)
			elseif passou < fuga.tempo + 0.05 then
				minha.AssemblyLinearVelocity *= Vector3.new(0.4, 1, 0.4)
			end
		end
	elseif foco and eu and meuCorpo then
		local minha = eu:FindFirstChild("HumanoidRootPart")
		local resta = foco.ate - os.clock()
		if resta <= 0 or meuCorpo.Health <= 0 or (foco.alvo and not foco.alvo:IsDescendantOf(workspace)) or not minha or not minha:IsA("BasePart") then
			mira = nil
			meuCorpo.AutoRotate = true
		else
			if foco.apontar then
				local ponto = MiraDoArco.ponto()
				foco.frente = (ponto - minha.Position) * Vector3.new(1, 0, 1)
				if os.clock() >= (foco.avisarApos or 0) then
					foco.avisarApos = os.clock() + 0.07
					controle:FireServer("Mirar", ponto)
				end
			end
			local rumo = if foco.alvo then (foco.alvo.Position - minha.Position) * Vector3.new(1, 0, 1) else foco.frente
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
	if eu and meuCorpo and meuCorpo.Health > 0 then escorregar(eu, meuCorpo) end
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
		local chefe = inimigo and modelo.Name == "Chefe"
		local armado = (inimigo or Players:GetPlayerFromCharacter(modelo) ~= nil) and modelo:FindFirstChild("Espada de guarda")
		local punho = rig.ossos.Punho
		if armado and (not punho or not punho.junta:IsDescendantOf(armado)) then
			if rig.rastro then rig.rastro:Destroy() end
			if rig.flecha then rig.flecha:Destroy() end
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
			if rig.flecha then rig.flecha:Destroy() end
			ativos[modelo] = nil
			continue
		end
		if rig.rastro then
			rig.rastro.Enabled = acao ~= nil and cortes[acao.nome] ~= nil and acao.nome ~= "Soco" and acao.nome ~= "Investida" and t > acao.contato - 0.16 and t < acao.contato + 0.15
		end
		local a, b, alfa, peso = alto, alto, 0, 0
		if acao then a, b, alfa, peso = amostra(acao, t) end
		local velocidade = if raiz and raiz:IsA("BasePart") then (raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude else 0
		local andando = velocidade > 1
		local evasiva = acao ~= nil and (acao.nome == "Rolamento" or acao.nome == "Esquiva")
		local recolhido = acao ~= nil and (evasiva or acao.nome == "Queda" or acao.nome == "Derrubado")
		local tipo = if armado then armado:GetAttribute("Tipo") or "Espada" else "Espada"
		local medidas = rig.medidas
		local comEscudo = modelo:FindFirstChild("Escudo da costa") ~= nil
		-- Correndo, o golpe fica no tronco e as pernas seguem a corrida.
		local correndo = velocidade > 3 and not recolhido
		local talho = acao and (acao.nome == "Talho" or acao.nome == "Revés")
		local fase = if talho and acao then math.clamp(t/acao.duracao,0,1) else 0
		local corteA,corteB,fracao = quadro("Sword_Attack",if acao and acao.nome == "Revés" then 1-fase else fase)
		local recuo = 0
		local choque = CFrame.identity
		if impacto then
			local fase = agora - impacto.inicio
			recuo = suave(fase/impacto.contato)*suave((impacto.duracao-fase)/(impacto.duracao-impacto.contato))
			local um,dois,f = quadro("Hit_Chest",fase/impacto.duracao)
			choque = um.Root:Lerp(dois.Root,f)
			if impacto.nome == "Aparo" or chefe then recuo *= 0.46 end
		end
		local bruta: Pose = {}
		for chave in a do
			local d = a[chave]:Lerp(b[chave], alfa)
			if talho and acao and chave ~= "RightElbow" and chave ~= "LeftElbow" then
				-- Preserva o contato da lâmina mesmo quando a recuperação é acelerada.
				d = d:Lerp(corteA[chave]:Lerp(corteB[chave],fracao),math.min(0.4,math.abs(t-acao.contato)*3))
			end
			bruta[chave] = d
		end
		if acao and rig.perna and not correndo and not chefe then pesar(bruta, acao, t) end
		local ativa = articular(bruta, rig, correndo and rig.perna ~= nil)
		local repouso: Pose
		if chefe then
			local antes = rig.fase or 0
			local fase = Chefe.fase(antes, velocidade, dt)
			rig.fase = fase
			repouso = Chefe.repouso(agora, fase, velocidade)
			if not acao and raiz and raiz:IsA("BasePart") and math.floor(fase / math.pi) ~= math.floor(antes / math.pi) then
				Efeitos.passo(raiz.Position)
			end
		else
			repouso = Postura.repouso(tipo, comEscudo, andando, inimigo, agora)
		end
		if evasiva and acao and medidas then
			local u = math.clamp(t / acao.duracao, 0, 1)
			ativa = if acao.nome == "Rolamento" then Postura.rolar(u, acao.sentido or 1, medidas, tipo == "Arco")
				else Postura.esquivar(u, acao.direcao or Vector3.zAxis, medidas, tipo == "Arco")
		elseif recolhido then
			if rig.perna then recolher(ativa, bruta, 26) end
		else
			if acao and acao.nome == "Disparo" and medidas then
				for chave, valor in Postura.atirar(t, acao.contato, medidas, correndo) do ativa[chave] = valor end
				if acao.alto then
					-- Chuva de flechas: o tronco inteiro se inclina para mirar o céu.
					local quadril = ativa.Root.Rotation
					ativa.Waist = quadril:Inverse() * giro(34, 0, 0) * quadril * ativa.Waist
				end
			end
			if acao and MAGIAS[acao.nome] then
				for chave, valor in Postura.conjurar(acao.nome, t, acao.contato, correndo) do ativa[chave] = valor end
			elseif acao and acao.nome == "Guarda" and tipo == "Cajado" and medidas then
				for chave, valor in Postura.guardarCajado(medidas) do ativa[chave] = valor end
			end
			if acao and acao.nome == "Guarda" and comEscudo and medidas then
				ativa.LeftShoulder, ativa.LeftElbow = Postura.guardarEscudo()
			end
			apoiar(ativa, bruta, rig)
			if bruta.Salto and ativa.Root then ativa.Root += bruta.Salto.Position end
		end
		if Catalogo.deLonge(tipo) then
			ativa.Arma = ativa.Arma or repouso.Arma
		else
			ativa.Arma = ativa.Arma or Postura.daLamina(ativa.Punho or CFrame.identity)
		end
		if inimigo and not chefe then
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
			if armado and (inimigo or repouso[chave]) then
				-- O braço da arma obedece à pega. O outro lado ainda balança com a corrida.
				local direito = string.sub(chave, 1, 5) == "Right"
				local daArma = if tipo == "Arco" then not direito else direito or comEscudo
				local forca = if inimigo then 1 elseif andando then (if daArma then 0.8 else 0.5) else 0.94
				base = base:Lerp(eixo:Inverse()*(repouso[chave] or CFrame.identity)*eixo, forca)
			end
			local alvo = base:Lerp(eixo:Inverse()*deslocamento*eixo, pesoJunta)
			if recuo > 0 and (chave == "Neck" or chave == (if rig.ossos.Waist then "Waist" else "Root")) then
				local forca = if chave == "Neck" then -0.7*recuo else recuo
				alvo = eixo:Inverse()*giro(19*forca, -8*forca, 5*forca)*CFrame.identity:Lerp(choque,forca)*eixo*alvo
			end
			-- Com arma, o pulso é acertado depois. Sem arma, ele segue a pose, como no martelo do ferreiro.
			local pulso = chave == "RightWrist" or chave == "LeftWrist"
			if chave ~= "Punho" and (not pulso or (not armado and ativa[chave])) then junta.Transform = alvo end
		end
		-- Mão e arma por último: o pulso acompanha a lâmina e o cabo fica dentro do punho.
		local pega = rig.ossos.Punho
		if armado and pega and pega.junta.Parent and repouso.Arma then
			local arma = repouso.Arma:Lerp(ativa.Arma, peso)
			local pulso = rig.ossos[if tipo == "Arco" then "LeftWrist" else "RightWrist"]
			local dobra, cabo = Postura.empunhar(arma, pega.junta.C0, pulso ~= nil)
			pega.junta.Transform = cabo
			if pulso then pulso.junta.Transform = dobra end
			local outro = rig.ossos[if tipo == "Arco" then "RightWrist" else "LeftWrist"]
			if outro then outro.junta.Transform = CFrame.identity end
			if tipo == "Arco" then animarArco(rig, armado :: Model, if acao and acao.nome == "Disparo" then acao else nil, t) end
		end
	end
end)

-- Poses pedidas por outra tela deste aparelho, como a cena da forja.
local poseLocal = Instance.new("BindableEvent")
poseLocal.Name = "PoseLocal"
poseLocal.Event:Connect(receberPose)
poseLocal.Parent = controle.Parent

controle.OnClientEvent:Connect(function(mensagem: string, tipo: any, posicao: any, inicio: number, contato: number, duracao: number, dados: any?)
	if mensagem == "Flecha" then
		local dados = inicio :: any
		if tipo and dados.magia then Magia.lancar(tipo, posicao, dados) else voar(tipo, posicao, inicio) end
		return
	end
	if mensagem == "BolaDeFogo" then
		if tipo and tipo:IsDescendantOf(workspace) then Magia.bola(tipo, posicao, inicio :: any) end
		return
	end
	if mensagem == "Segundo" then
		if tipo and tipo:IsDescendantOf(workspace) then
			if posicao == "arqueiro" then task.spawn(voar, tipo, (inicio :: any).ate, { tempo = 0.16, cravar = true }) end
			Segundo.mostrar(tipo, posicao, inicio :: any)
		end
		return
	end
	if mensagem == "Chuva" then
		if not tipo or not tipo:IsDescendantOf(workspace) then return end
		-- Três flechas sobem; a chuva desce no ponto que o servidor marcou.
		local raiz = tipo:FindFirstChild("HumanoidRootPart")
		if raiz and raiz:IsA("BasePart") then
			for n = -1, 1 do
				task.spawn(voar, tipo, raiz.Position + raiz.CFrame.LookVector * 22 + raiz.CFrame.RightVector * n * 4 + Vector3.new(0, 42, 0), { tempo = 0.45 })
			end
		end
		Chuva.cair(tipo, posicao, inicio :: any)
		return
	end
	if mensagem == "Pose" then
		receberPose(tipo, posicao, inicio, contato, duracao, dados)
		return
	end
	if mensagem == "Marca" then
		if tipo and tipo:IsDescendantOf(workspace) then Efeitos.marcar(tipo, posicao, inicio, contato, duracao :: any) end
		return
	elseif mensagem == "Cancelar" then
		if tipo then
			Efeitos.cancelar(tipo)
			Bichos.cancelar(tipo)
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
			for _, modelo in if dados.area then { dados.alvo } else { dados.autor, dados.alvo } do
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
	avisar(mensagem)
end)
gui.Parent = playerGui
