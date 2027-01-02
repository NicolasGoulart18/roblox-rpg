--!strict
-- Bússola do canto da tela. Aponta para a missão em curso e, ao toque, desenha o caminho no chão.
-- Só apresentação: lê o que o servidor publica e não pede nada a ele.
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Objetivo = require(script.Parent:WaitForChild("Objetivo"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local ilha = workspace:WaitForChild("Ponta da Vigília")
local px, rgb, C = UDim2.fromOffset, Color3.fromRGB, Hud.cores
local PLANO = Vector3.new(1, 0, 1)
local RADAR = 90 -- alcance dos pontos vermelhos, em studs
local PASSOS, VAO = 13, 4.5 -- setas no chão e distância entre elas

-- DESTINOS
-- As posições valem enquanto o lugar ainda não chegou a este cliente.
type Destino = { nome: string, posicao: Vector3, inimigos: string? }
local LUGARES: { [string]: { nome: string, caminho: { string }, posicao: Vector3 } } = {
	vigia = { nome = "Vigia do cais", caminho = { "Vigia do cais", "HumanoidRootPart" }, posicao = Vector3.new(-14, 10, 357) },
	costa = { nome = "Bandidos", caminho = { "Costa do Saqueador", "Ponto do saqueador" }, posicao = Vector3.new(-145, 37, -30) },
	campo = { nome = "Guardas do acampamento", caminho = { "Terras do Estuário", "Acampamento dos saqueadores", "Ponto do saqueador" }, posicao = Vector3.new(42, 68, -311) },
	carga = { nome = "Carga da vila", caminho = { "Acampamento dos bandidos", "Carga da vila", "Colisor" }, posicao = Vector3.new(9.5, 66, -309) },
	chefe = { nome = "Chefe dos bandidos", caminho = { "Arena do chefe", "Ponto do chefe" }, posicao = Vector3.new(-113, 66, -327) },
	lobo = { nome = "Lobos", caminho = { "Bichos da mata", "Ponto do lobo" }, posicao = Vector3.new(-112, 30, 2) },
	slime = { nome = "Slimes", caminho = { "Bichos da mata", "Ponto do slime" }, posicao = Vector3.new(-118, 23, 45) },
	arqueiro = { nome = "Arqueiro do posto", caminho = { "Posto do leste", "Ponto do arqueiro" }, posicao = Vector3.new(241, 38, -76) },
	peixe = { nome = "Varas de pesca", caminho = { "Quebra-mar", "Vara 2", "Ponto" }, posicao = Vector3.new(151, 6, 463) },
	bigorna = { nome = "Bigorna do ferreiro", caminho = { "Forja da Enseada", "Pontos de uso", "Bigorna" }, posicao = Vector3.new(-63, 22, 195) },
	prova = { nome = "Santuário", caminho = { "Santuário da Vigília" }, posicao = Vector3.new(-299, 62, -155) },
	bau = { nome = "Baú do chefe", caminho = { "Arena do chefe", "Baú do chefe", "Colisor" }, posicao = Vector3.new(-107, 64, -341) },
}
-- Nome do lugar em que nascem os inimigos de cada destino.
local MORADA: { [string]: string } = { costa = "Costa do Saqueador", campo = "Acampamento dos saqueadores", chefe = "Arena do chefe", lobo = "Bichos da mata", slime = "Bichos da mata", arqueiro = "Posto do leste" }
-- Onde vários tipos dividem o lugar, só o tipo pedido conta.
local SO_ESTE: { [string]: string } = { lobo = "lobo", slime = "slime", arqueiro = "Arqueiro" }
local DO_PEDIDO: { [string]: string } = { bandido = "costa", guarda = "campo", especial = "costa" }

local function qualLugar(): string
	local baus = jogador:GetAttribute("BausDoChefe")
	if typeof(baus) == "number" and baus > 0 then return "bau" end
	if Objetivo.prova() then return "prova" end
	local pedido = Objetivo.pedido()
	if pedido then return DO_PEDIDO[pedido.id] or pedido.id end
	local nivel = jogador:GetAttribute("Nivel") or 1
	local ronda, carga, chefe = jogador:GetAttribute("MissaoVigilia"), jogador:GetAttribute("MissaoCarga"), jogador:GetAttribute("MissaoChefe")
	if ronda ~= "Concluida" then return if ronda == "EmCurso" then "costa" else "vigia" end
	if carga ~= "Concluida" then
		if carga == "EmCurso" then return "campo" end
		if carga == "ParaRecolher" then return "carga" end
		-- Sem nível para o próximo serviço, o caminho é treinar.
		return if carga ~= "ParaEntregar" and nivel < Catalogo.missoes.carga.nivel then "costa" else "vigia"
	end
	if chefe == "EmCurso" or chefe == "Concluida" then return "chefe" end
	return if chefe ~= "ParaEntregar" and nivel < Catalogo.missoes.chefe.nivel then "campo" else "vigia"
end

local function inimigosDe(morada: string, so: string?): { BasePart }
	local lista: { BasePart } = {}
	for _, modelo in CollectionService:GetTagged("InimigoVigilia") do
		local casa = modelo.Parent
		local corpo, vida = modelo:FindFirstChild("HumanoidRootPart"), modelo:FindFirstChildOfClass("Humanoid")
		if casa and casa.Name == morada and corpo and corpo:IsA("BasePart") and vida and vida.Health > 0
			and (not so or modelo.Name == so or modelo:GetAttribute("Bicho") == so) then table.insert(lista, corpo) end
	end
	return lista
end

local ultimoAlvo: BasePart? = nil
local function destino(de: Vector3): Destino
	local id = qualLugar()
	local lugar = LUGARES[id]
	local morada = MORADA[id]
	if morada then
		local melhor: BasePart?, menor = nil, math.huge
		for _, corpo in inimigosDe(morada, SO_ESTE[id]) do
			-- Quem já era o alvo leva vantagem, para a seta não ficar trocando.
			local d = (corpo.Position - de).Magnitude - (if corpo == ultimoAlvo then 12 else 0)
			if d < menor then melhor, menor = corpo, d end
		end
		ultimoAlvo = melhor
		if melhor then return { nome = lugar.nome, posicao = melhor.Position, inimigos = morada } end
	end
	local item: Instance? = ilha
	for _, nome in lugar.caminho do item = item and item:FindFirstChild(nome) end
	return { nome = lugar.nome, posicao = if item and item:IsA("BasePart") then item.Position else lugar.posicao, inimigos = morada }
end

-- DESENHO
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Bussola", false, 4
gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
local disco = Hud.botao(gui, "Disco")
disco.AnchorPoint = Vector2.new(1, 0)
local aro = disco:FindFirstChildOfClass("UIStroke") :: UIStroke
local legenda = disco:FindFirstChild("Legenda") :: TextLabel
legenda.AnchorPoint, legenda.Position, legenda.Size = Vector2.new(1, 0.5), UDim2.new(0, -12, 0.5, 0), px(190, 18)
legenda.TextXAlignment = Enum.TextXAlignment.Right

local function peca(pai: Instance, nome: string, cor: Color3, largura: number, altura: number, z: number): Frame
	local f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BorderSizePixel, f.AnchorPoint = nome, cor, 0, Vector2.new(0.5, 0.5)
	f.Size, f.ZIndex, f.Parent = px(largura, altura), z, pai
	return f
end
-- Marcas da volta inteira e as quatro letras. Tudo gira com a câmera.
local rosa: { { item: GuiObject, angulo: number, raio: number, vira: boolean } } = {}
for n = 0, 23 do
	if n % 6 == 0 then
		local letra = Hud.texto(disco, "Letra", ({ "N", "L", "S", "O" })[n / 6 + 1], Enum.Font.GothamBold, 13, if n == 0 then rgb(236, 92, 70) else C.creme)
		letra.AnchorPoint, letra.Size, letra.ZIndex = Vector2.new(0.5, 0.5), px(20, 20), 3
		table.insert(rosa, { item = letra, angulo = n * 15, raio = 0.37, vira = false })
	else
		local risco = peca(disco, "Risco", C.apagado, 1, if n % 3 == 0 then 6 else 4, 2)
		risco.BackgroundTransparency = if n % 3 == 0 then 0.15 else 0.5
		table.insert(rosa, { item = risco, angulo = n * 15, raio = 0.43, vira = true })
	end
end
-- Agulha: lança dourada presa ao centro.
local agulha = peca(disco, "Agulha", C.ouro, 0, 0, 5)
agulha.BackgroundTransparency, agulha.Position, agulha.Size = 1, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
local haste = peca(agulha, "Haste", C.ouro, 3, 0, 5)
haste.AnchorPoint, haste.Position, haste.Size = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.5), UDim2.new(0, 3, 0.25, 0)
local some = Instance.new("UIGradient")
some.Rotation, some.Transparency, some.Parent = 90, NumberSequence.new(0, 0.9), haste
local bico = peca(agulha, "Bico", rgb(255, 214, 128), 11, 11, 6)
bico.Position, bico.Rotation = UDim2.fromScale(0.5, 0.24), 45
local contorno = Instance.new("UIStroke")
contorno.Color, contorno.Thickness, contorno.Parent = rgb(60, 34, 14), 1, bico
local pino = peca(disco, "Pino", C.ouro, 6, 6, 6)
pino.Position = UDim2.fromScale(0.5, 0.5)
Hud.cantos(pino, UDim.new(0.5, 0))
local pontos: { Frame } = {}
for n = 1, 4 do
	local p = peca(disco, "Inimigo", rgb(226, 52, 40), 6, 6, 4)
	Hud.cantos(p, UDim.new(0.5, 0))
	p.Visible = false
	pontos[n] = p
end
local distancia = Hud.texto(disco, "Distancia", "", Enum.Font.GothamBold, 12, C.creme)
distancia.AnchorPoint, distancia.Position, distancia.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, 5), px(90, 14)
local tecla = Hud.tecla(disco, "G")
tecla.Position = UDim2.fromScale(0.1, 0.9)

-- Marca sobre o destino, vista através das árvores.
local placa = Instance.new("Frame")
placa.Name, placa.BackgroundTransparency, placa.Size = "MarcaDaMissao", 1, px(210, 46)
placa.AnchorPoint, placa.Visible, placa.Parent = Vector2.new(0.5, 1), false, gui
local nomeDoDestino = Hud.texto(placa, "Nome", "", Enum.Font.Merriweather, 14, C.creme)
nomeDoDestino.Size = UDim2.new(1, 0, 0, 18)
local joia = peca(placa, "Joia", rgb(255, 206, 112), 12, 12, 2)
joia.Position, joia.Rotation = UDim2.new(0.5, 0, 0, 30), 45
local fioDaJoia = contorno:Clone()
fioDaJoia.Parent = joia

-- CAMINHO NO CHÃO
local pasta = Instance.new("Folder")
pasta.Name = "Caminho da bússola"
local setas: { { BasePart } } = {}
for n = 1, PASSOS do
	local par: { BasePart } = {}
	for lado = 1, 2 do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Material, p.Color = "Seta", Vector3.new(0.3, 0.08, 1.5), Enum.Material.Neon, rgb(255, 150, 56)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Parent = pasta
		par[lado] = p
	end
	setas[n] = par
end
pasta.Parent = workspace
local function apagarSetas()
	for _, par in setas do
		for _, p in par do p.Transparency = 1 end
	end
end

local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude
filtro.IgnoreWater = false
local rota = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4, Costs = { Water = 20 } })
local trilha: { Vector3 } = {}
local trilhaAte: Vector3? = nil
local calculando, proximaConta = false, 0
-- Reta de reserva, quando ainda não há rota. E a vez do cálculo, para descartar resposta atrasada.
local reserva, vezDaRota = false, 0
local ligada = false

-- A rota vem em degraus curtos. A média com os vizinhos tira os ziguezagues.
local function alisar(lista: { Vector3 }): { Vector3 }
	for _ = 1, 3 do
		local nova = table.clone(lista)
		for n = 2, #lista - 1 do nova[n] = (lista[n - 1] + lista[n] * 2 + lista[n + 1]) / 4 end
		lista = nova
	end
	return lista
end

local function calcular(de: Vector3, ate: Vector3)
	if calculando then return end
	calculando, proximaConta = true, os.clock() + 2.5
	local minha = vezDaRota
	task.spawn(function()
		local achou: { Vector3 }? = nil
		-- Pessoas e baús ocupam o próprio lugar. Se não der para chegar neles, vale parar ao lado.
		local lado = (de - ate) * PLANO
		local perto = if lado.Magnitude > 1 then ate + lado.Unit * 5 else ate
		for _, alvo in { ate, perto } do
			local certo = pcall(function() rota:ComputeAsync(de, alvo) end)
			if certo and rota.Status == Enum.PathStatus.Success then
				local lista = {}
				for _, w in rota:GetWaypoints() do table.insert(lista, w.Position) end
				achou = alisar(lista)
				break
			end
		end
		-- Sem rota, a linha reta ainda mostra o rumo. Tenta de novo depois.
		calculando = false
		if minha ~= vezDaRota then return end
		trilha, trilhaAte, reserva = achou or { de, ate }, ate, achou == nil
		if not achou then proximaConta = os.clock() + 6 end
	end)
end

-- Ponto da trilha mais perto do jogador: o trecho e quanto dele já ficou para trás.
local function ondeEstou(de: Vector3): (number, Vector3, number)
	local trecho, ponto, menor = 1, trilha[1], math.huge
	for n = 1, #trilha - 1 do
		local a, b = trilha[n], trilha[n + 1]
		local ab = b - a
		local t = if ab.Magnitude > 0.01 then math.clamp((de - a):Dot(ab) / ab:Dot(ab), 0, 1) else 0
		local q = a + ab * t
		local d = (q - de).Magnitude
		if d < menor then trecho, ponto, menor = n, q, d end
	end
	return trecho, ponto, menor
end

local function desenharCaminho(de: Vector3, agora: number)
	if #trilha < 2 then
		apagarSetas()
		return
	end
	local trecho, ponto = ondeEstou(de)
	local falta = VAO
	local usada = 0
	while usada < PASSOS and trecho < #trilha do
		local fim = trilha[trecho + 1]
		local resto = (fim - ponto).Magnitude
		if resto < falta then
			falta -= resto
			ponto = fim
			trecho += 1
			continue
		end
		local rumo = (fim - ponto).Unit
		ponto += rumo * falta
		falta = VAO
		usada += 1
		local par = setas[usada]
		local chao = workspace:Raycast(ponto + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), filtro)
		local plano = rumo * PLANO
		if not chao or chao.Material == Enum.Material.Water or plano.Magnitude < 0.05 then
			for _, p in par do p.Transparency = 1 end
			continue
		end
		-- Encosta a seta na inclinação do chão.
		local frente = (plano - chao.Normal * plano:Dot(chao.Normal)).Unit
		-- Na grama alta ela flutua, para não sumir entre as folhas.
		local grama = chao.Material == Enum.Material.Grass or chao.Material == Enum.Material.LeafyGrass
		local base = CFrame.lookAlong(chao.Position + chao.Normal * (if grama then 1.5 else 0.12), frente, chao.Normal)
		-- Um brilho corre da frente do jogador para o destino.
		local onda = 0.5 + 0.5 * math.cos((agora * 1.6 - usada / 5) * math.pi * 2)
		local claro = 0.72 - 0.55 * onda ^ 3 + usada / PASSOS * 0.2
		for lado, p in par do
			local s = if lado == 1 then -1 else 1
			p.CFrame = base * CFrame.new(s * 0.5, 0, 0) * CFrame.Angles(0, s * math.rad(42), 0)
			p.Transparency = claro
		end
	end
	for n = usada + 1, PASSOS do
		for _, p in setas[n] do p.Transparency = 1 end
	end
end

-- LIGAR E DESLIGAR
local function atualizarAro()
	aro.Color = if ligada then rgb(255, 206, 112) else C.ouro
	disco.BackgroundColor3 = if ligada then rgb(74, 46, 20) else C.fundo
	legenda.Text = if ligada then "Esconder o caminho" else "Mostrar o caminho"
end
local function alternar()
	ligada = not ligada
	vezDaRota += 1
	trilha, trilhaAte, proximaConta = {}, nil, 0
	disco:SetAttribute("Ensinar", nil)
	if not ligada then
		placa.Visible = false
		apagarSetas()
	end
	atualizarAro()
end
disco.Activated:Connect(alternar)
local contexto = Instance.new("InputContext")
contexto.Name = "ControlesDaBussola"
local acao = Instance.new("InputAction")
acao.Name = "Caminho"
for _, codigo in { Enum.KeyCode.G, Enum.KeyCode.DPadUp } do
	local atalho = Instance.new("InputBinding")
	atalho.KeyCode, atalho.Parent = codigo, acao
end
acao.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then alternar() end
end)
acao.Parent = contexto
contexto.Parent = script

-- Missão nova: a bússola pulsa e ensina o toque a quem ainda não usou.
local batida = Instance.new("UIScale")
batida.Parent = disco
local lugarAntes = ""
local function chamar()
	local agora = qualLugar()
	if agora == lugarAntes then return end
	local primeira = lugarAntes == ""
	vezDaRota += 1
	lugarAntes, trilha, trilhaAte, proximaConta = agora, {}, nil, 0
	if primeira then
		-- Quem está começando já entra com o caminho até o vigia no chão.
		if jogador:GetAttribute("MissaoVigilia") ~= "Disponivel" then return end
		if not ligada then alternar() end
	end
	if not ligada then disco:SetAttribute("Ensinar", true) end
	TweenService:Create(batida, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 2, true), { Scale = 1.14 }):Play()
	task.delay(8, function() disco:SetAttribute("Ensinar", nil) end)
end
for _, nome in { "MissaoVigilia", "MissaoCarga", "MissaoChefe", "BausDoChefe", "Nivel", "XPDaProva" } do
	jogador:GetAttributeChangedSignal(nome):Connect(chamar)
end

local function arrumar()
	local tam = gui.AbsoluteSize
	local compacto = tam.X < 620 or tam.Y < 480
	local lado = if compacto then 64 else 88
	disco.Size, disco.Position = px(lado, lado), UDim2.new(1, if compacto then -12 else -20, 0, if compacto then 8 else 12)
	for _, r in rosa do
		if r.item:IsA("TextLabel") then r.item.TextSize = if compacto then 10 else 13 end
	end
	distancia.TextSize = if compacto then 11 else 12
	-- Com a tela deitada e baixa, o texto da missão fica ao lado do disco: a dica desce.
	local embaixo = compacto and tam.X >= 560
	legenda.AnchorPoint = Vector2.new(1, if embaixo then 0 else 0.5)
	legenda.Position = if embaixo then UDim2.new(1, 0, 1, 20) else UDim2.new(0, -12, 0.5, 0)
	tecla.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(arrumar)

local TELAS = { "EvolucaoAberta", "MochilaVigiliaAberta", "ConversaAberta", "AparenciaAberta", "AjustesAbertos", "LojaAberta" }
local function sincronizar()
	local livre = playerGui:GetAttribute("EscolhaConcluida") == true
	for _, nome in TELAS do livre = livre and playerGui:GetAttribute(nome) ~= true end
	gui.Enabled, contexto.Enabled = livre, livre
	if not livre then apagarSetas() end
end
playerGui:GetAttributeChangedSignal("EscolhaConcluida"):Connect(sincronizar)
for _, nome in TELAS do playerGui:GetAttributeChangedSignal(nome):Connect(sincronizar) end

-- A CADA QUADRO
local alvo: Destino? = nil
local proximaBusca = 0
local perto: { BasePart } = {}
local function porNaRoda(item: GuiObject, angulo: number, raio: number)
	item.Position = UDim2.fromScale(0.5 + math.sin(angulo) * raio, 0.5 - math.cos(angulo) * raio)
end
RunService:BindToRenderStep("Bussola", Enum.RenderPriority.Camera.Value + 4, function()
	if not gui.Enabled then return end
	local camera = workspace.CurrentCamera
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if not camera or not raiz or not raiz:IsA("BasePart") then
		placa.Visible = false
		apagarSetas()
		return
	end
	local agora = os.clock()
	local de = raiz.Position
	if agora >= proximaBusca then
		proximaBusca = agora + 0.25
		alvo = destino(de)
		perto = if alvo and alvo.inimigos then inimigosDe(alvo.inimigos) else {}
		-- As setas encostam no chão, não em gente nem em bicho.
		local fora: { Instance } = { pasta }
		for _, modelo in CollectionService:GetTagged("InimigoVigilia") do table.insert(fora, modelo) end
		for _, outro in Players:GetPlayers() do
			if outro.Character then table.insert(fora, outro.Character) end
		end
		filtro.FilterDescendantsInstances = fora
	end
	local olhar = camera.CFrame.LookVector
	-- Olhando reto para baixo, o rumo vem do alto da câmera.
	if (olhar * PLANO).Magnitude < 0.1 then olhar = camera.CFrame.UpVector end
	local proa = math.atan2(olhar.X, -olhar.Z)
	for _, r in rosa do
		local a = math.rad(r.angulo) - proa
		porNaRoda(r.item, a, r.raio)
		if r.vira then r.item.Rotation = math.deg(a) end
	end
	local a = alvo
	if not a then return end
	local ate = (a.posicao - de) * PLANO
	agulha.Rotation = math.deg(math.atan2(ate.X, -ate.Z) - proa)
	local longe = math.floor((a.posicao - de).Magnitude)
	distancia.Text = if longe < 12 then "Chegou" else longe .. " m"
	for n, p in pontos do
		local corpo = perto[n]
		local rumo = if corpo then (corpo.Position - de) * PLANO else Vector3.zero
		p.Visible = corpo ~= nil and rumo.Magnitude < RADAR
		if corpo then porNaRoda(p, math.atan2(rumo.X, -rumo.Z) - proa, rumo.Magnitude / RADAR * 0.33) end
	end
	if not ligada then return end
	local naTela = camera:WorldToScreenPoint(a.posicao + Vector3.new(0, 5, 0))
	local x, y = naTela.X - gui.AbsolutePosition.X, naTela.Y - gui.AbsolutePosition.Y
	placa.Visible = naTela.Z > 0 and x > 0 and x < gui.AbsoluteSize.X and y > (if gui.AbsoluteSize.X < 560 then 190 else 46) and y < gui.AbsoluteSize.Y
	placa.Position = px(x, y)
	nomeDoDestino.Text = a.nome .. " · " .. longe .. " m"
	-- De perto, o destino já se vê: as setas saem da frente da luta.
	if longe < 16 then
		apagarSetas()
		return
	end
	if agora >= proximaConta then
		local _, _, desvio = ondeEstou(de)
		local mudou = not trilhaAte or (trilhaAte - a.posicao).Magnitude > 14
		if #trilha < 2 or reserva or mudou or desvio > 10 then calcular(de, a.posicao) else proximaConta = agora + 0.5 end
	end
	desenharCaminho(de, agora)
end)

atualizarAro()
gui.Parent = playerGui
arrumar()
sincronizar()
-- Espera o perfil chegar para não tratar a primeira leitura como missão nova.
while jogador:GetAttribute("MissaoVigilia") == nil do task.wait(0.2) end
chamar()
