--!strict
-- Corpo e movimento dos bichos da mata. O servidor decide golpe, dano e lugar; aqui só se desenha.
-- Todas as peças ficam presas à raiz por Motor6D, e o lobo gira cada pata no próprio ombro ou quadril.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local Bichos = {}
local LONGE = 170
local SALTO = 0.28 -- o mesmo tempo de avanço usado no servidor

type Acao = { nome: string, inicio: number, contato: number, duracao: number, marcada: boolean? }
type Peca = { parte: BasePart, opaca: number }
type Bicho = {
	raiz: BasePart, tipo: string, motores: { [string]: Motor6D }, pecas: { Peca }, tamanho: Vector3,
	fase: number, ritmo: number, alerta: number, semente: number, desde: number, noChao: boolean,
	acao: Acao?, recuo: Acao?,
}
local vivos: { [Model]: Bicho } = {}

local function suave(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local function registrar(instancia: Instance)
	if not instancia:IsA("Model") or not instancia:IsDescendantOf(workspace) then return end
	local tipo = instancia:GetAttribute("Bicho")
	if typeof(tipo) ~= "string" then return end
	local raiz = instancia:WaitForChild("HumanoidRootPart", 5)
	local corpo = instancia:WaitForChild("Corpo", 5)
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
		alerta = 0, semente = semente, desde = os.clock(), noChao = true,
	}
	instancia:GetAttributeChangedSignal("Alerta"):Connect(function()
		if instancia:GetAttribute("Alerta") and tipo == "lobo" then Efeitos.som("Rosnado", raiz.Position) end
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
		Efeitos.som("Mordida", bicho.raiz.Position, 1.35, 0.8)
	end
end

function Bichos.cancelar(modelo: Model)
	local bicho = vivos[modelo]
	if bicho and bicho.acao and bicho.acao.nome ~= "Queda" and bicho.acao.nome ~= "Tonto" then bicho.acao = nil end
end

local function por(bicho: Bicho, nome: string, valor: CFrame)
	local motor = bicho.motores[nome]
	if motor then motor.Transform = valor end
end

-- Efeito único no instante do contato.
local function aoContato(acao: Acao, t: number, fazer: () -> ())
	if not acao.marcada and t >= acao.contato then
		acao.marcada = true
		fazer()
	end
end

local function lobo(bicho: Bicho, dt: number, agora: number, velocidade: number)
	local anda = math.clamp(bicho.ritmo / 2.5, 0, 1)
	local corre = math.clamp((bicho.ritmo - 8) / 5, 0, 1)
	bicho.fase += dt * (5.4 + bicho.ritmo * 0.7) * anda
	local f = bicho.fase
	local passo = 0.42 * anda + 0.34 * corre
	-- No trote as patas andam em diagonal. No galope, as da frente e as de trás vão aos pares.
	local fe = math.sin(f) * passo
	local fd = math.sin(f + math.pi * (1 - corre) + 0.7 * corre) * passo
	local te = math.sin(f + math.pi) * passo
	local td = math.sin(f + (math.pi + 0.7) * corre) * passo
	local parado = 1 - anda
	local alerta = bicho.alerta
	local respira = math.sin(agora * (1.7 + alerta * 2.2) + bicho.semente)
	local x, y, z = 0, 0.09 * anda * math.abs(math.sin(f)) + 0.24 * corre * math.max(0, math.sin(f + 0.8)) + respira * 0.018 * parado - 0.13 * alerta * parado, 0
	local inclina, vira, tomba = corre * 0.12 * math.sin(f + 0.4) - 0.05 * alerta * parado, 0, 0.035 * anda * math.sin(f)
	local olha = math.noise(agora * 0.28, bicho.semente) * 1.3 * parado * (1 - alerta)
	local cabeca = -0.24 * alerta * parado + 0.05 * math.sin(f * 2) * anda + respira * 0.025 - 0.1 * corre
	local cheira = math.max(0, math.noise(agora * 0.16, bicho.semente + 40)) * parado * (1 - alerta)
	cabeca -= cheira * 0.7
	local rabo, raboLado = -0.12 - 0.55 * corre + 0.16 * alerta, math.sin(agora * (2.1 + anda * 3) + bicho.semente) * (0.16 + 0.1 * anda)
	local rolaCabeca = 0

	local acao = bicho.acao
	if acao then
		local t, c, d = agora - acao.inicio, acao.contato, acao.duracao
		local fim = 1 - suave((t - c) / (d - c))
		if acao.nome == "Mordida" then
			local recua, ataca = suave(t / (c * 0.78)), suave((t - c * 0.78) / (c * 0.22))
			z += (0.6 * recua - 2.1 * ataca) * fim
			y += (-0.24 * recua + 0.32 * ataca) * fim
			inclina += (-0.07 * recua + 0.16 * ataca) * fim
			cabeca += (0.42 * recua - 0.75 * ataca) * fim
			fe += (-0.2 * recua + 0.75 * ataca) * fim
			fd += (-0.2 * recua + 0.55 * ataca) * fim
			te += (0.25 * recua - 0.6 * ataca) * fim
			td += (0.25 * recua - 0.6 * ataca) * fim
			aoContato(acao, t, function() Efeitos.som("Mordida", bicho.raiz.Position) end)
		elseif acao.nome == "Bote" then
			local agacha = suave(t / (c - SALTO))
			local voo = math.clamp((t - (c - SALTO)) / (SALTO + 0.06), 0, 1)
			local arco = math.sin(voo * math.pi)
			local peso = agacha * (1 - suave(voo * 2.2))
			y += -0.42 * peso + 1.5 * arco - 0.22 * suave(voo * 4 - 3) * fim
			z += 0.55 * peso
			inclina += -0.12 * peso + 0.42 * arco * (1 - 1.7 * voo)
			cabeca += 0.24 * peso - 0.25 * arco
			rabo += -0.4 * peso - 0.6 * arco
			fe += 0.42 * peso + 1.05 * arco
			fd += 0.3 * peso + 0.9 * arco
			te += -0.45 * peso - 1.1 * arco
			td += -0.35 * peso - 0.95 * arco
			-- Balança as ancas antes de saltar.
			vira += math.sin(t * 17) * 0.05 * peso
			aoContato(acao, t, function()
				Efeitos.som("Mordida", bicho.raiz.Position, 0.85)
				Efeitos.poeira(bicho.raiz.Position, 9, 1)
			end)
		elseif acao.nome == "Tonto" then
			local peso = suave(t / 0.15) * (1 - suave((t - d + 0.3) / 0.3))
			y -= 0.24 * peso
			tomba += math.sin(t * 8) * 0.13 * peso
			vira += math.sin(t * 5) * 0.12 * peso
			cabeca -= 0.4 * peso
			rolaCabeca = math.sin(t * 9) * 0.35 * peso
			fe += 0.3 * peso
			fd -= 0.25 * peso
		elseif acao.nome == "Queda" then
			local cai = suave(t / c)
			local lado = if bicho.semente % 2 < 1 then 1 else -1
			local morto = 1 - cai
			x, z, inclina, vira = x * morto, z * morto, inclina * morto, 0
			y = -1.42 * cai + math.sin(cai * math.pi) * 0.35
			tomba = 1.48 * cai * lado
			cabeca, olha = -0.3 * cai, 0.25 * cai * lado
			fe, fd, te, td = 0.5 * cai, 0.15 * cai, -0.15 * cai, -0.5 * cai
			rabo, raboLado = 0.2 * cai, 0
		end
	end
	local recuo = bicho.recuo
	if recuo then
		local forca = math.sin(math.clamp((agora - recuo.inicio) / recuo.duracao, 0, 1) * math.pi)
		z += 0.45 * forca
		inclina += 0.14 * forca
		cabeca += 0.3 * forca
		olha += 0.45 * forca * (if bicho.semente % 2 < 1 then 1 else -1)
	end
	por(bicho, "Raiz", CFrame.new(x, y, z) * CFrame.Angles(inclina, vira, tomba))
	por(bicho, "Pescoço", CFrame.Angles(cabeca, olha, rolaCabeca))
	por(bicho, "PataFE", CFrame.Angles(fe - inclina, 0, 0))
	por(bicho, "PataFD", CFrame.Angles(fd - inclina, 0, 0))
	por(bicho, "PataTE", CFrame.Angles(te - inclina, 0, 0))
	por(bicho, "PataTD", CFrame.Angles(td - inclina, 0, 0))
	por(bicho, "Rabo", CFrame.Angles(rabo, raboLado, 0))
end

local function slime(bicho: Bicho, dt: number, agora: number, velocidade: number)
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
		if bicho.tipo == "slime" then slime(bicho, dt, agora, velocidade) else lobo(bicho, dt, agora, velocidade) end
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
