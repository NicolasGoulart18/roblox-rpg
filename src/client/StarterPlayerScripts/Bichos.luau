--!strict
-- Corpo e movimento dos bichos da mata. O servidor decide golpe, dano e lugar; aqui só se desenha.
-- O lobo usa a pele com ossos de LoboMalha. O slime é uma peça só, que estica e espalha.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local LoboMalha = require(script.Parent:WaitForChild("LoboMalha"))

local Bichos = {}
local LONGE = 170
local SALTO = 0.28 -- o mesmo tempo de avanço usado no servidor

type Acao = { nome: string, inicio: number, contato: number, duracao: number, marcada: boolean? }
type Peca = { parte: BasePart, opaca: number }
type Pele = { motor: Motor6D, ossos: { [string]: Bone }, repouso: { [string]: Vector3 } }
type Bicho = {
	raiz: BasePart, tipo: string, motores: { [string]: Motor6D }, pecas: { Peca }, tamanho: Vector3,
	fase: number, ritmo: number, alerta: number, semente: number, desde: number, noChao: boolean,
	acao: Acao?, recuo: Acao?, pele: Pele?, rosnouEm: number, sinal: RBXScriptConnection?,
}
local vivos: { [Model]: Bicho } = {}

local function suave(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- Troca a peça rígida do molde pela pele com ossos, só na tela deste jogador.
local function vestirLobo(modelo: Model, corpo: MeshPart)
	local pronta = LoboMalha.montar(corpo)
	local bicho = vivos[modelo]
	if not pronta or not bicho or not modelo:IsDescendantOf(workspace) then return end
	local parte = pronta.parte:Clone()
	local altura = modelo:GetAttribute("AlturaDaPele")
	local folga = CFrame.new(0, if typeof(altura) == "number" then altura else 0, 0)
	parte.CFrame = bicho.raiz.CFrame * folga
	local motor = Instance.new("Motor6D")
	motor.Name, motor.Part0, motor.Part1, motor.C0 = "Raiz da pele", bicho.raiz, parte, folga
	motor.Parent = parte
	local ossos: { [string]: Bone } = {}
	for _, d in parte:GetDescendants() do
		if d:IsA("Bone") then ossos[d.Name] = d end
	end
	parte.Transparency = corpo.Transparency
	parte.Parent = modelo
	corpo.Transparency = 1
	bicho.pecas = { { parte = parte, opaca = 0 } }
	bicho.pele = { motor = motor, ossos = ossos, repouso = pronta.repouso }
end

local function registrar(instancia: Instance)
	if not instancia:IsA("Model") or not instancia:IsDescendantOf(workspace) then return end
	local tipo = instancia:GetAttribute("Bicho")
	if typeof(tipo) ~= "string" then return end
	-- Em aparelho lento as peças podem chegar bem depois do modelo.
	local raiz, corpo = instancia:FindFirstChild("HumanoidRootPart"), instancia:FindFirstChild("Corpo")
	while not raiz or not corpo do
		task.wait(0.25)
		if not instancia:IsDescendantOf(workspace) then return end
		raiz, corpo = instancia:FindFirstChild("HumanoidRootPart"), instancia:FindFirstChild("Corpo")
	end
	if vivos[instancia] then return end
	if not raiz or not raiz:IsA("BasePart") or not corpo or not corpo:IsA("BasePart") then return end
	local motores: { [string]: Motor6D }, pecas: { Peca } = {}, {}
	for _, d in instancia:GetDescendants() do
		if d:IsA("Motor6D") then
			motores[d.Name] = d
		elseif d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(pecas, { parte = d, opaca = d.Transparency })
		end
	end
	local semente = math.random() * 100
	vivos[instancia] = {
		raiz = raiz, tipo = tipo, motores = motores, pecas = pecas, tamanho = corpo.Size, fase = semente, ritmo = 0,
		alerta = 0, semente = semente, desde = os.clock(), noChao = true, rosnouEm = 0,
	}
	if tipo == "lobo" and corpo:IsA("MeshPart") then task.spawn(vestirLobo, instancia, corpo) end
	vivos[instancia].sinal = instancia:GetAttributeChangedSignal("Alerta"):Connect(function()
		local bicho = vivos[instancia]
		-- Rosna ao notar alguém, sem repetir a cada passo na borda da mata.
		if tipo == "lobo" and bicho and instancia:GetAttribute("Alerta") and os.clock() - bicho.rosnouEm > 9 then
			bicho.rosnouEm = os.clock()
			Efeitos.som("Rosnado", raiz.Position)
		end
	end)
end
CollectionService:GetInstanceAddedSignal("InimigoVigilia"):Connect(function(i) task.spawn(registrar, i) end)
for _, i in CollectionService:GetTagged("InimigoVigilia") do task.spawn(registrar, i) end

function Bichos.pose(modelo: Model, nome: string, inicio: number, contato: number, duracao: number)
	local bicho = vivos[modelo]
	if not bicho or (bicho.acao and bicho.acao.nome == "Queda") then return end
	local acao: Acao = { nome = nome, inicio = inicio, contato = contato, duracao = duracao }
	if nome == "Recuo" then
		bicho.recuo = acao
	else
		bicho.acao = acao
	end
	if bicho.tipo == "slime" then
		if nome == "Recuo" then Efeitos.gosma(bicho.raiz.Position, 9, 0.9) end
		if nome == "Queda" then
			Efeitos.gosma(bicho.raiz.Position, 30, 1.4)
			Efeitos.som("Gosma", bicho.raiz.Position, 0.8, 1.3)
		end
	elseif nome == "Queda" then
		Efeitos.som("Ganido", bicho.raiz.Position)
	end
end

function Bichos.cancelar(modelo: Model)
	local bicho = vivos[modelo]
	if bicho and bicho.acao and bicho.acao.nome ~= "Queda" and bicho.acao.nome ~= "Tonto" then bicho.acao = nil end
end

-- Efeito único no instante do contato.
local function aoContato(acao: Acao, t: number, fazer: () -> ())
	if not acao.marcada and t >= acao.contato then
		acao.marcada = true
		fazer()
	end
end

-- LOBO. O corpo se move livre e cada pata busca o próprio ponto no chão, com as juntas dobrando para chegar lá.
type Pata = { cima: string, meio: string, baixo: string, ponta: string?, tras: boolean, fase: number, galope: number }
local PATAS: { [string]: Pata } = {
	FE = { cima = "OmbroE", meio = "CotoveloE", baixo = "PulsoE", tras = false, fase = 0, galope = 0 },
	FD = { cima = "OmbroD", meio = "CotoveloD", baixo = "PulsoD", tras = false, fase = 0.5, galope = 0.12 },
	TE = { cima = "CoxaE", meio = "JoelhoE", baixo = "JarreteE", ponta = "PeE", tras = true, fase = 0.5, galope = 0.5 },
	TD = { cima = "CoxaD", meio = "JoelhoD", baixo = "JarreteD", ponta = "PeD", tras = true, fase = 0, galope = -0.38 },
}

-- Ângulo no plano lateral do corpo, no mesmo sentido de CFrame.Angles(x, 0, 0).
local function angulo(v: Vector3): number return math.atan2(v.Z, v.Y) end
local function tombo(cf: CFrame): number
	local cima = cf.UpVector
	return math.atan2(cima.Z, cima.Y)
end

-- Reserva para quando o aparelho não monta os ossos: a peça inteira avança, salta e tomba.
local function loboSemOssos(bicho: Bicho, agora: number)
	local motor, acao = bicho.motores.Raiz, bicho.acao
	if not motor then return end
	local anda = math.clamp(bicho.ritmo / 6, 0, 1)
	local y, z = math.abs(math.sin(agora * 11 + bicho.semente)) * 0.3 * anda, 0
	local inclina, tomba = math.sin(agora * 11 + bicho.semente) * 0.08 * anda, 0
	if acao then
		local t, c = agora - acao.inicio, acao.contato
		local volta = 1 - suave((t - c - 0.1) / math.max(0.1, acao.duracao - c - 0.1))
		if acao.nome == "Mordida" then
			local recua = suave(t / (c * 0.6)) * volta
			local ataca = suave((t - c * 0.68) / (c * 0.32)) * volta
			z, inclina = 0.8 * recua - 2.5 * ataca, 0.14 * recua - 0.3 * ataca
			aoContato(acao, t, function() Efeitos.som("Mordida", bicho.raiz.Position) end)
		elseif acao.nome == "Bote" then
			local voo = math.clamp((t - c + SALTO) / (SALTO + 0.1), 0, 1)
			local arco = math.sin(voo * math.pi)
			y, inclina = 1.8 * arco - 0.3 * suave(t / 0.4) * (1 - voo), arco * (0.5 - voo)
			aoContato(acao, t, function() Efeitos.som("Mordida", bicho.raiz.Position, 0.92) end)
		elseif acao.nome == "Tonto" then
			tomba = math.sin(t * 6) * 0.15
		elseif acao.nome == "Queda" then
			tomba, y = 1.45 * suave(t / 0.5), -1.1 * suave(t / 0.5)
		end
	end
	if bicho.recuo then z += 0.4 end
	motor.Transform = CFrame.new(0, y, z) * CFrame.Angles(inclina, 0, tomba)
end

local function lobo(bicho: Bicho, dt: number, agora: number)
	local pele = bicho.pele
	if not pele then
		loboSemOssos(bicho, agora)
		return
	end
	local ossos, rep = pele.ossos, pele.repouso
	local ritmo, alerta = bicho.ritmo, bicho.alerta
	local anda = math.clamp(ritmo / 2.5, 0, 1)
	local corre = math.clamp((ritmo - 8) / 5, 0, 1)
	local parado = 1 - anda
	local ciclo = 0.66 - 0.24 * corre
	local apoio = 0.6 - 0.26 * corre
	bicho.fase += dt / ciclo * anda
	local f = bicho.fase
	local volta = f * math.pi * 2
	local respira = math.sin(agora * (1.6 + alerta * 2.4) + bicho.semente)
	local espia = 1 - alerta

	-- Corpo inteiro, coluna, pescoço, cabeça, boca e rabo.
	local x, y, z = 0, -0.16 - 0.16 * alerta * parado + respira * 0.02 * parado + 0.05 * anda * math.sin(volta * 2) * (1 - corre), 0
	local inclina, vira, tomba = -0.05 * alerta * parado, 0, 0.03 * anda * math.sin(volta) * (1 - corre)
	-- No galope a coluna junta e estica, e o corpo todo sobe entre um apoio e outro.
	local encolhe = -math.cos(volta) * corre
	y += 0.2 * corre * math.max(0, math.sin(volta - 0.9))
	inclina += 0.1 * corre * math.sin(volta + 0.6)
	local quadril, peito, peitoVira = 0.16 * encolhe, -0.34 * encolhe, 0.06 * math.sin(volta) * anda * (1 - corre)
	local olha = math.noise(agora * 0.27, bicho.semente) * 1.5 * parado * espia
	local cheira = math.clamp(math.noise(agora * 0.15, bicho.semente + 40) * 2.4 - 0.3, 0, 1) * parado * espia
	local pescoco = -0.18 - 0.42 * alerta * (1 - corre * 0.4) - 0.38 * corre - 0.8 * cheira + 0.04 * math.sin(volta * 2) * anda
	local cabeca = 0.06 + 0.36 * alerta + 0.3 * corre + 0.25 * cheira + respira * 0.02
	local cabecaRola = 0
	local boca = 0.05 + 0.32 * alerta + 0.18 * corre + 0.06 * alerta * math.sin(agora * 23)
	local rabo, raboLado = -0.3 - 0.75 * corre - 0.3 * alerta, math.sin(agora * (2 + anda * 4) + bicho.semente) * (0.14 + 0.1 * anda)
	local rabo2 = -0.1 - 0.25 * corre + 0.18 * math.sin(volta + 1) * corre

	-- Pontos das patas em relação ao descanso, no espaço da raiz: altura e avanço.
	local ponto: { [string]: { number } } = {}
	local dobraPe: { [string]: number } = {}
	for nome, pata in PATAS do
		local u = (f + pata.fase + (pata.galope - pata.fase) * corre) % 1
		local passada = math.min(2.5, ritmo * ciclo * apoio)
		local sobe, avanco, dobra = 0, 0, 0
		if u < apoio then
			-- No chão a pata recua na velocidade do corpo e não escorrega.
			avanco = -passada * (0.5 - u / apoio)
		else
			local v = (u - apoio) / (1 - apoio)
			avanco = -passada * (suave(v) - 0.5)
			sobe = math.sin(v * math.pi) * (0.34 + 0.4 * corre)
			dobra = math.sin(math.min(1, v * 1.35) * math.pi)
		end
		ponto[nome] = { sobe * anda, avanco * anda }
		dobraPe[nome] = dobra * anda
	end
	local solto = 0 -- 1 quando as pernas largam o chão e só pendem

	local acao = bicho.acao
	if acao then
		local t, c, d = agora - acao.inicio, acao.contato, acao.duracao
		local fim = 1 - suave((t - c - 0.1) / (d - c - 0.1))
		if acao.nome == "Mordida" then
			-- Recolhe o pescoço de boca aberta, avança com o corpo, fecha os dentes e sacode.
			local recua = suave(t / (c * 0.62)) * fim
			local ataca = suave((t - c * 0.68) / (c * 0.32)) * fim
			local arma = recua * (1 - ataca)
			local fecha = suave((t - c + 0.05) / 0.07)
			z += 0.75 * arma - 1.75 * ataca
			y += -0.42 * arma - 0.1 * ataca
			inclina += 0.1 * arma - 0.07 * ataca
			pescoco += 0.62 * arma - 0.5 * ataca
			cabeca += -0.1 * arma + 0.32 * ataca
			boca += (0.95 * arma + 1.35 * ataca) * (1 - fecha)
			if fecha > 0 then
				boca = boca * (1 - fecha * fim) - 0.05 * fecha * fim
				local sacode = math.sin((t - c) * 34) * math.exp(-5 * math.max(0, t - c)) * fim
				olha += sacode * 0.6
				cabecaRola += sacode * 0.45
				peitoVira += sacode * 0.12
			end
			-- A pata da frente dá um passo para sustentar o avanço.
			local passo = math.sin(math.clamp((t - c * 0.66) / (c * 0.34), 0, 1) * math.pi)
			ponto.FE[1] += 0.55 * passo
			ponto.FE[2] -= 1.55 * ataca
			ponto.FD[2] -= 0.85 * ataca
			ponto.FD[1] += 0.25 * passo
			rabo -= 0.7 * ataca
			aoContato(acao, t, function() Efeitos.som("Mordida", bicho.raiz.Position) end)
		elseif acao.nome == "Bote" then
			-- Agacha rebolando as ancas, salta esticado de boca aberta e cai sobre as patas da frente.
			local saida = c - SALTO
			local agacha = suave(t / (saida * 0.6)) * (1 - suave((t - saida) / 0.08))
			local voo = math.clamp((t - saida) / (SALTO + 0.1), 0, 1)
			local arco = math.sin(voo * math.pi)
			local baque = math.sin(math.clamp((t - c - 0.08) / 0.34, 0, 1) * math.pi)
			y += -0.85 * agacha + 1.75 * arco - 0.5 * baque
			z += 0.65 * agacha - 0.35 * arco
			inclina += 0.05 * agacha + arco * (0.62 - 1.15 * voo) - 0.1 * baque
			vira += math.sin(t * 15) * 0.07 * agacha
			raboLado += math.sin(t * 15) * 0.25 * agacha
			peito += -0.12 * agacha + 0.24 * arco
			pescoco += -0.42 * agacha + 0.12 * arco - 0.25 * baque
			cabeca += 0.42 * agacha + 0.05 * arco
			boca += 0.25 * agacha + 1.4 * suave(voo * 3) * (1 - suave((t - c + 0.02) / 0.07))
			rabo += -0.3 * agacha - 0.9 * arco
			ponto.FE[1] += arco * 2.1
			ponto.FE[2] -= 1.7 * arco
			ponto.FD[1] += arco * 1.8
			ponto.FD[2] -= 1.35 * arco
			for _, nome in { "TE", "TD" } do
				ponto[nome][1] += arco * 1.15
				ponto[nome][2] += 1.35 * arco - 0.35 * agacha
				dobraPe[nome] -= 0.7 * arco
			end
			aoContato(acao, t, function()
				Efeitos.som("Mordida", bicho.raiz.Position, 0.92)
				Efeitos.poeira(bicho.raiz.Position, 12, 1.2)
			end)
		elseif acao.nome == "Tonto" then
			local peso = suave(t / 0.15) * (1 - suave((t - d + 0.3) / 0.3))
			y -= 0.4 * peso
			x += math.sin(t * 5) * 0.16 * peso
			tomba += math.sin(t * 5) * 0.12 * peso
			pescoco -= 0.5 * peso
			olha += math.sin(t * 9) * 0.4 * peso
			cabecaRola += math.sin(t * 9 + 1) * 0.4 * peso
			boca += 0.3 * peso
			rabo += 0.3 * peso
		elseif acao.nome == "Queda" then
			-- As pernas cedem primeiro e o corpo deita de lado.
			local cede, deita = suave(t / 0.3), suave((t - 0.14) / 0.42)
			local lado = if bicho.semente % 2 < 1 then 1 else -1
			local morto = 1 - cede
			x, z, inclina, vira = 0, 0, inclina * morto - 0.12 * cede * (1 - deita), 0
			y = -0.7 * cede - 0.72 * deita
			tomba = 1.45 * deita * lado
			quadril, peito, peitoVira = 0.1 * deita, -0.22 * deita, 0
			pescoco, cabeca, olha = 0.35 * (1 - deita) * cede - 0.35 * deita, 0.1, 0.3 * deita * lado
			boca, rabo, raboLado, rabo2 = 0.55 * deita, -0.2, 0, 0
			solto = suave((t - 0.12) / 0.3)
		end
	end
	local recuo = bicho.recuo
	if recuo then
		local forca = math.sin(math.sqrt(math.clamp((agora - recuo.inicio) / recuo.duracao, 0, 1)) * math.pi)
		local lado = if bicho.semente % 2 < 1 then 1 else -1
		z += 0.4 * forca
		y -= 0.16 * forca
		peitoVira += 0.18 * forca * lado
		pescoco += 0.35 * forca
		olha += 0.55 * forca * lado
		boca += 0.6 * forca
	end

	local raiz = CFrame.new(x, y, z) * CFrame.Angles(inclina, vira, tomba)
	pele.motor.Transform = raiz
	local function girar(nome: string, valor: CFrame) ossos[nome].Transform = valor end
	local giroQuadril = CFrame.Angles(quadril, 0, 0)
	local giroPeito = CFrame.Angles(peito, peitoVira, 0)
	girar("Quadril", giroQuadril)
	girar("Peito", giroPeito)
	girar("Pescoco", CFrame.Angles(pescoco, olha * 0.45, 0))
	girar("Cabeca", CFrame.Angles(cabeca, olha * 0.55, cabecaRola))
	-- Na malha a boca está aberta. Fechar é girar a mandíbula para cima.
	girar("Mandibula", CFrame.Angles((1 - math.clamp(boca, -0.1, 1.45)) * 0.46, 0, 0))
	girar("Rabo1", CFrame.Angles(rabo, 0, raboLado))
	girar("Rabo2", CFrame.Angles(rabo2, 0, raboLado * 0.8))

	local base = raiz -- espaço da raiz para o da pele, já com a folga do motor em C0
	local espacoQuadril = base * CFrame.new(rep.Quadril) * giroQuadril
	local espacoPeito = espacoQuadril * CFrame.new(rep.Peito - rep.Quadril) * giroPeito
	for nome, pata in PATAS do
		local pai, origem = espacoPeito, rep.Peito
		if pata.tras then pai, origem = espacoQuadril, rep.Quadril end
		local junta = pai * CFrame.new(rep[pata.cima] - origem)
		local tomboPai = tombo(junta)
		local coxa, canela = rep[pata.meio] - rep[pata.cima], rep[pata.baixo] - rep[pata.meio]
		local desvio = Vector3.new(0, ponto[nome][1], ponto[nome][2])
		local dobra = dobraPe[nome]
		local alvo: Vector3
		local pe = 0
		if pata.tras then
			-- O jarrete acompanha a perna: deita para trás no fim do passo e no salto.
			pe = math.clamp(-ponto[nome][2] * 0.2 + 0.5 * dobra, -0.7, 0.6)
			local ponta = rep[pata.ponta :: string]
			alvo = ponta + desvio - CFrame.Angles(pe, 0, 0) * (ponta - rep[pata.baixo])
		else
			alvo = rep[pata.baixo] + desvio
		end
		local q = junta:PointToObjectSpace(alvo)
		q = Vector3.new(0, q.Y, q.Z)
		local a, b = Vector2.new(coxa.Y, coxa.Z).Magnitude, Vector2.new(canela.Y, canela.Z).Magnitude
		local longe = math.clamp(q.Magnitude, math.abs(a - b) + 0.12, (a + b) * 0.997)
		local abre = math.acos(math.clamp((longe * longe - a * a - b * b) / (2 * a * b), -1, 1))
		if pata.tras then abre = -abre end
		local giroMeio = (abre - angulo(canela) + angulo(coxa) + math.pi) % (2 * math.pi) - math.pi
		local resto = coxa * Vector3.new(0, 1, 1) + CFrame.Angles(giroMeio, 0, 0) * (canela * Vector3.new(0, 1, 1))
		local giroCima = (angulo(q) - angulo(resto) + math.pi) % (2 * math.pi) - math.pi
		local giroBaixo = pe - tomboPai - giroCima - giroMeio
		local giroPonta = -pe - 0.5 * dobra
		if not pata.tras then giroBaixo = -tomboPai - giroCima - giroMeio - 1.05 * math.max(0, dobra) end
		if solto > 0 then
			local jeito = math.sin(bicho.semente + pata.fase * 9 + (if pata.tras then 2 else 0)) * 0.25
			local s1, s2, s3 = 0.25 + jeito, 0.45, -0.4
			if pata.tras then s1, s2, s3 = 0.1 + jeito, -0.35, 0.3 end
			giroCima += (s1 - giroCima) * solto
			giroMeio += (s2 - giroMeio) * solto
			giroBaixo += (s3 - giroBaixo) * solto
			giroPonta *= 1 - solto
		end
		girar(pata.cima, CFrame.Angles(giroCima, 0, 0))
		girar(pata.meio, CFrame.Angles(giroMeio, 0, 0))
		girar(pata.baixo, CFrame.Angles(math.clamp(giroBaixo, -2, 2), 0, 0))
		if pata.ponta then girar(pata.ponta, CFrame.Angles(giroPonta, 0, 0)) end
	end
end

local function slime(bicho: Bicho, dt: number, agora: number)
	local anda = math.clamp(bicho.ritmo / 2, 0, 1)
	bicho.fase += dt * (5 + bicho.ritmo * 0.35) * anda
	local f = bicho.fase
	local onda = math.sin(f)
	-- Anda aos pulinhos: estica no ar e espalha ao cair.
	local alto = 1 + math.sin(agora * 2.3 + bicho.semente) * 0.045 * (1 - anda) + (if onda > 0 then 0.14 else 0.26) * onda * anda
	local sobe, torto, frente = math.max(0, onda) * 0.75 * anda, math.sin(agora * 1.3 + bicho.semente) * 0.03, 0
	local noChao = onda <= 0 or anda < 0.3
	if noChao and not bicho.noChao then Efeitos.som("Gosma", bicho.raiz.Position, 1.15, 0.35) end
	bicho.noChao = noChao

	local acao = bicho.acao
	if acao then
		local t, c, d = agora - acao.inicio, acao.contato, acao.duracao
		local depois = t - c
		if acao.nome == "Pulo" then
			local voo = math.clamp((t - (c - SALTO)) / SALTO, 0, 1)
			if t < c then
				local aperta = suave(t / (c - SALTO)) * (1 - suave(voo * 3))
				alto = 1 - 0.4 * aperta + 0.25 * math.sin(voo * math.pi)
				sobe = math.sin(voo * math.pi) * 1.9
				frente = -0.25 * math.sin(voo * math.pi)
			else
				alto, sobe = 1 - 0.42 * math.exp(-6 * depois) * math.cos(14 * depois), 0
			end
			aoContato(acao, t, function()
				Efeitos.som("Gosma", bicho.raiz.Position, 1)
				Efeitos.gosma(bicho.raiz.Position - Vector3.new(0, 0.8, 0), 10, 0.9)
			end)
		elseif acao.nome == "Esborracho" then
			sobe = 0
			if t < c then
				-- Cresce tremendo e despenca de uma vez.
				local cresce, cai = suave(t / (c - 0.16)), suave((t - (c - 0.16)) / 0.16)
				alto = 1 + 0.6 * cresce - 1.25 * cai
				torto = math.sin(t * 34) * 0.06 * cresce * (1 - cai)
			else
				alto = 1 - 0.65 * math.exp(-4.5 * depois) * math.cos(11 * depois)
			end
			aoContato(acao, t, function()
				Efeitos.som("Gosma", bicho.raiz.Position, 0.75, 1.5)
				Efeitos.gosma(bicho.raiz.Position - Vector3.new(0, 0.8, 0), 34, 1.5)
				Efeitos.poeira(bicho.raiz.Position, 12, 1.3)
			end)
		elseif acao.nome == "Tonto" then
			local peso = suave(t / 0.15) * (1 - suave((t - d + 0.3) / 0.3))
			alto = 1 - 0.28 * peso + math.sin(t * 13) * 0.08 * peso
			torto = math.sin(t * 7) * 0.2 * peso
		elseif acao.nome == "Queda" then
			alto, sobe, torto = 1 - 0.86 * suave(t / (c * 1.3)), 0, 0
		end
	end
	local recuo = bicho.recuo
	if recuo then
		local u = math.clamp((agora - recuo.inicio) / recuo.duracao, 0, 1)
		alto *= 1 - 0.24 * math.sin(u * math.pi * 2) * (1 - u)
		frente += 0.16 * math.sin(u * math.pi)
	end
	alto = math.max(0.12, alto)
	local largo = 1 / math.sqrt(math.max(alto, 0.3))
	local corpo = bicho.motores.Raiz
	local parte = corpo and corpo.Part1
	if not parte then return end
	local base = bicho.tamanho
	parte.Size = Vector3.new(base.X * largo, base.Y * alto, base.Z * largo)
	local pe = -base.Y / 2
	local giro = CFrame.new(0, pe + sobe, 0) * CFrame.Angles(frente, 0, torto)
	corpo.Transform = giro * CFrame.new(0, base.Y * alto / 2, 0)
	-- O que boia lá dentro acompanha o aperto com um pouco de atraso.
	for _, nome in { "Nucleo", "OlhoE", "OlhoD", "Osso" } do
		local motor = bicho.motores[nome]
		if motor then
			local casa = motor.C0.Position - corpo.C0.Position
			local novo = giro * Vector3.new(casa.X * largo, (casa.Y - pe) * alto, casa.Z * largo)
			local boia = if nome == "Osso" then math.sin(agora * 0.9 + bicho.semente) * 0.12 else 0
			motor.Transform = CFrame.new(novo - casa + Vector3.new(0, boia, 0)) * CFrame.Angles(boia, boia * 3, 0)
		end
	end
end

RunService.PreSimulation:Connect(function(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then return end
	local agora = workspace:GetServerTimeNow()
	for modelo, bicho in vivos do
		if not modelo:IsDescendantOf(workspace) then
			vivos[modelo] = nil
			if bicho.sinal then bicho.sinal:Disconnect() end
			continue
		end
		-- A raiz saiu da memória por estar longe. Registra de novo quando ela voltar.
		if not bicho.raiz:IsDescendantOf(modelo) then
			vivos[modelo] = nil
			if bicho.sinal then bicho.sinal:Disconnect() end
			if bicho.pele then bicho.pele.motor.Parent:Destroy() end
			task.spawn(registrar, modelo)
			continue
		end
		if (camera.CFrame.Position - bicho.raiz.Position).Magnitude > LONGE then continue end
		local acao, recuo = bicho.acao, bicho.recuo
		if acao and acao.nome ~= "Queda" and agora - acao.inicio >= acao.duracao then bicho.acao = nil end
		if recuo and agora - recuo.inicio >= recuo.duracao then bicho.recuo = nil end
		local velocidade = (bicho.raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		-- No bote o avanço é do salto, não do passo.
		if acao then velocidade = 0 end
		bicho.ritmo += (velocidade - bicho.ritmo) * math.min(1, dt * 9)
		bicho.alerta += ((if modelo:GetAttribute("Alerta") then 1 else 0) - bicho.alerta) * math.min(1, dt * 5)
		if bicho.tipo == "slime" then slime(bicho, dt, agora) else lobo(bicho, dt, agora) end
		-- Surge aos poucos e some aos poucos depois da queda.
		local some = 0
		if os.clock() - bicho.desde < 1.2 then some = 1 - (os.clock() - bicho.desde) / 1.2 end
		if acao and acao.nome == "Queda" then some = suave((agora - acao.inicio - 0.9) / 0.5) end
		for _, peca in bicho.pecas do
			peca.parte.Transparency = peca.opaca + (1 - peca.opaca) * some
		end
	end
end)

return Bichos
