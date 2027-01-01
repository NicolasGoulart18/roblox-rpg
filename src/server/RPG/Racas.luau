--!strict
-- Raças: o sorteio dos giros e o que cada uma muda no avatar.
-- As formas são ovais encadeados, presos a um membro só. Nada mexe no tamanho nem nas juntas do corpo.
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Perfil = require(script.Parent.PerfilPersonagem)
local Aparencia = require(game:GetService("ReplicatedStorage"):WaitForChild("Aparencia"))

local Racas = {}
local v, rgb = Vector3.new, Color3.fromRGB
local GRUPO = "Raça da Vigília"
local RUBOR_DO_ELFO = 0.35 -- quanto o lado de dentro da orelha puxa para o avermelhado

-- "sorte" vai de 0 a menos de 1 e vem do servidor. Gasta um giro e troca a raça.
function Racas.girar(p: Perfil.Dados, sorte: number): string?
	if p.giros < 1 then return nil end
	local ponto, soma = sorte * 100, 0
	for _, r in C.racas do
		soma += r.chance
		if ponto < soma then
			p.giros -= 1
			p.raca = r.id
			return r.id
		end
	end
	return nil
end

local function oval(grupo: Model, base: BasePart, nome: string, tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = nome, tamanho, cor, material or Enum.Material.SmoothPlastic
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
	local malha = Instance.new("SpecialMesh")
	malha.MeshType, malha.Parent = Enum.MeshType.Sphere, p
	p.CFrame = base.CFrame * pose
	local junta = Instance.new("WeldConstraint")
	junta.Part0, junta.Part1, junta.Parent = base, p, p
	p.Parent = grupo
end

type Fio = {
	caminho: { Vector3 }, -- em medidas do membro, com o centro dele em zero
	raios: { number }, passos: number, chato: number?, frente: Vector3?,
	cor: Color3, ponta: Color3?, corte: number?, material: Enum.Material?,
}

local function entre(lista: { any }, t: number): any
	local x = t * (#lista - 1)
	local i = math.min(#lista - 1, math.floor(x) + 1)
	local a, b, u = lista[i], lista[i + 1], x - (i - 1)
	if typeof(a) == "number" then return a + (b - a) * u end
	-- Curva macia passando pelos pontos.
	local antes, depois = lista[i - 1] or a * 2 - b, lista[i + 2] or b * 2 - a
	return (a * 2 + (b - antes) * u + (antes * 2 - a * 5 + b * 4 - depois) * u ^ 2 + (a * 3 - antes - b * 3 + depois) * u ^ 3) * 0.5
end

-- Orelhas, chifres, barbas e rabos: ovais compridos que se sobrepõem numa curva, sem anéis aparentes.
local function fio(grupo: Model, base: BasePart, nome: string, f: Fio)
	local pontos = {}
	for i, p in f.caminho do pontos[i] = p * base.Size end
	local passos = math.ceil(f.passos * 1.7)
	for n = 0, passos - 1 do
		local t = n / (passos - 1)
		local aqui, raio = entre(pontos, t) :: Vector3, entre(f.raios, t) :: number
		local rumo = (entre(pontos, math.min(1, t + 0.03)) :: Vector3) - (entre(pontos, math.max(0, t - 0.03)) :: Vector3)
		local passo = rumo.Magnitude / (math.min(1, t + 0.03) - math.max(0, t - 0.03)) / (passos - 1)
		local pose = CFrame.lookAlong(aqui, f.frente or -Vector3.zAxis, rumo)
		-- O comprimento segue a curva; a frente fica o mais perto possível da pedida.
		local cima = rumo.Unit
		local lado = cima:Cross(pose.LookVector * -1)
		if lado.Magnitude > 0.05 then pose = CFrame.fromMatrix(aqui, lado.Unit, cima) end
		oval(grupo, base, nome, v(raio * 2, passo * 5.5, raio * 2 * (f.chato or 1)), pose,
			if f.ponta and t >= (f.corte or 0.7) then f.ponta else f.cor, f.material)
	end
end

type Oficina = { grupo: Model, cabeca: BasePart, tronco: BasePart?, pele: Color3 }

local function orelhasDeBicho(o: Oficina, pelo: Color3, dentro: Color3, alto: number, ponta: Color3?)
	for _, l in { -1, 1 } do
		local meio = v(l * 0.4, 0.42 + alto * 0.55, 0.06)
		fio(o.grupo, o.cabeca, "Orelha", { caminho = { v(l * 0.3, 0.34, 0.04), meio, v(l * 0.45, 0.42 + alto, 0.1) },
			raios = { 0.24, 0.17, 0.02 }, passos = 9, chato = 0.42, frente = v(l * 0.35, 0, -1), cor = pelo, ponta = ponta, corte = 0.7 })
		fio(o.grupo, o.cabeca, "Dentro da orelha", { caminho = { v(l * 0.32, 0.4, -0.04), meio + v(l * 0.02, -0.03, -0.07), v(l * 0.45, 0.42 + alto * 0.8, 0.03) },
			raios = { 0.13, 0.1, 0.015 }, passos = 7, chato = 0.3, frente = v(l * 0.35, 0, -1), cor = dentro })
	end
end

local function rabo(o: Oficina, caminho: { Vector3 }, raios: { number }, cor: Color3, ponta: Color3?, passos: number?)
	if not o.tronco then return end
	fio(o.grupo, o.tronco, "Rabo", { caminho = caminho, raios = raios, passos = passos or 13, cor = cor, ponta = ponta, corte = 0.74 })
end

local VISUAL: { [string]: (Oficina) -> () } = {
	humano = function() end,
	anao = function(o)
		local barba, clara, anel = rgb(128, 66, 34), rgb(152, 84, 44), rgb(196, 148, 72)
		-- Um corpo cheio no queixo, afinando no peito, com mechas claras por cima.
		fio(o.grupo, o.cabeca, "Barba", { caminho = { v(0, -0.22, -0.4), v(0, -0.62, -0.5), v(0, -1.12, -0.5) },
			raios = { 0.4, 0.4, 0.06 }, passos = 10, chato = 0.5, cor = barba })
		for _, x in { -0.2, 0, 0.2 } do
			fio(o.grupo, o.cabeca, "Mecha", { caminho = { v(x, -0.36, -0.58), v(x * 0.9, -0.66, -0.67), v(x * 0.4, -1.08, -0.58) },
				raios = { 0.05, 0.075, 0.02 }, passos = 8, chato = 0.7, cor = clara })
		end
		for _, l in { -1, 1 } do
			fio(o.grupo, o.cabeca, "Costeleta", { caminho = { v(l * 0.49, 0.12, -0.1), v(l * 0.47, -0.16, -0.24), v(l * 0.36, -0.36, -0.42) },
				raios = { 0.05, 0.11, 0.12 }, passos = 7, cor = barba })
			fio(o.grupo, o.cabeca, "Bigode", { caminho = { v(l * 0.02, -0.12, -0.55), v(l * 0.2, -0.16, -0.58), v(l * 0.4, -0.34, -0.52) },
				raios = { 0.07, 0.085, 0.02 }, passos = 8, cor = clara })
			local fim = v(l * 0.24, -0.98, -0.58) * o.cabeca.Size
			oval(o.grupo, o.cabeca, "Anel da barba", v(0.2, 0.1, 0.2), CFrame.new(fim), anel, Enum.Material.Metal)
			fio(o.grupo, o.cabeca, "Trança", { caminho = { v(l * 0.22, -0.44, -0.6), v(l * 0.25, -0.8, -0.64), v(l * 0.24, -1.14, -0.56) },
				raios = { 0.08, 0.075, 0.05 }, passos = 9, cor = barba })
		end
	end,
	coelho = function(o)
		local pelo, rosa = rgb(226, 214, 198), rgb(214, 150, 142)
		for _, l in { -1, 1 } do
			local topo = if l == 1 then v(0.42, 1.42, 0.2) else v(-0.3, 1.5, 0.08)
			fio(o.grupo, o.cabeca, "Orelha", { caminho = { v(l * 0.2, 0.38, 0.02), v(l * 0.27, 0.92, 0.02), topo },
				raios = { 0.1, 0.19, 0.17, 0.03 }, passos = 13, chato = 0.45, frente = v(l * 0.2, 0, -1), cor = pelo })
			fio(o.grupo, o.cabeca, "Dentro da orelha", { caminho = { v(l * 0.2, 0.52, -0.05), v(l * 0.27, 0.92, -0.05), topo * v(0.99, 0.94, 1) - v(0, 0, 0.06) },
				raios = { 0.04, 0.11, 0.09, 0.015 }, passos = 11, chato = 0.4, frente = v(l * 0.2, 0, -1), cor = rosa })
		end
		if o.tronco then
			local z = o.tronco.Size.Z / 2
			oval(o.grupo, o.tronco, "Rabo", v(0.56, 0.54, 0.5), CFrame.new(0, -0.02, z + 0.16), pelo)
			oval(o.grupo, o.tronco, "Rabo", v(0.38, 0.38, 0.36), CFrame.new(0, 0.14, z + 0.3), rgb(240, 232, 220))
		end
	end,
	elfo = function(o)
		for _, l in { -1, 1 } do
			fio(o.grupo, o.cabeca, "Orelha", { caminho = { v(l * 0.46, -0.02, 0.02), v(l * 0.66, 0.12, 0.12), v(l * 1.0, 0.42, 0.3) },
				raios = { 0.13, 0.12, 0.012 }, passos = 12, chato = 0.42, frente = v(l * 0.5, 0.1, -1), cor = o.pele })
			fio(o.grupo, o.cabeca, "Dentro da orelha", { caminho = { v(l * 0.52, 0, -0.03), v(l * 0.66, 0.11, 0.06), v(l * 0.88, 0.31, 0.2) },
				raios = { 0.06, 0.06, 0.01 }, passos = 8, chato = 0.35, frente = v(l * 0.5, 0.1, -1), cor = o.pele:Lerp(Aparencia.RUBOR, RUBOR_DO_ELFO) })
			oval(o.grupo, o.cabeca, "Brinco", v(0.07, 0.12, 0.07), CFrame.new(v(l * 0.56, -0.16, 0) * o.cabeca.Size), rgb(222, 178, 86), Enum.Material.Metal)
		end
	end,
	orc = function(o)
		for _, l in { -1, 1 } do
			fio(o.grupo, o.cabeca, "Presa", { caminho = { v(l * 0.17, -0.3, -0.47), v(l * 0.21, -0.18, -0.58), v(l * 0.23, 0.02, -0.56) },
				raios = { 0.065, 0.055, 0.01 }, passos = 9, cor = rgb(232, 220, 186) })
			fio(o.grupo, o.cabeca, "Orelha", { caminho = { v(l * 0.46, 0, 0.02), v(l * 0.62, 0.06, 0.1), v(l * 0.8, 0.2, 0.18) },
				raios = { 0.14, 0.11, 0.015 }, passos = 9, chato = 0.45, frente = v(l * 0.5, 0, -1), cor = o.pele })
		end
	end,
	lobo = function(o)
		local pelo, claro = rgb(94, 92, 96), rgb(196, 190, 182)
		orelhasDeBicho(o, pelo, rgb(150, 116, 110), 0.5)
		rabo(o, { v(0, -0.05, 0.42), v(0, -0.5, 1.05), v(0, -1.6, 1.5), v(0, -2.6, 1.35) }, { 0.12, 0.25, 0.29, 0.24, 0.13, 0.02 }, pelo, claro)
	end,
	raposa = function(o)
		local pelo, branco, preto = rgb(196, 92, 38), rgb(238, 226, 208), rgb(44, 32, 30)
		orelhasDeBicho(o, pelo, branco, 0.62, preto)
		rabo(o, { v(0, -0.05, 0.42), v(0.1, -0.7, 1.4), v(0.25, -0.9, 2.5), v(0.3, 0.5, 3.1) }, { 0.12, 0.27, 0.37, 0.33, 0.18, 0.02 }, pelo, branco, 16)
	end,
	dragao = function(o)
		local escama, osso, brasa = rgb(116, 26, 24), rgb(54, 44, 42), rgb(232, 128, 48)
		for _, l in { -1, 1 } do
			fio(o.grupo, o.cabeca, "Chifre", { caminho = { v(l * 0.3, 0.36, -0.1), v(l * 0.46, 0.72, 0.16), v(l * 0.56, 0.86, 0.6), v(l * 0.5, 1.22, 0.9) },
				raios = { 0.17, 0.14, 0.09, 0.012 }, passos = 16, cor = osso, ponta = brasa, corte = 0.86 })
			fio(o.grupo, o.cabeca, "Chifre menor", { caminho = { v(l * 0.48, 0.08, 0.05), v(l * 0.66, 0.12, 0.3), v(l * 0.72, 0.3, 0.55) },
				raios = { 0.1, 0.075, 0.01 }, passos = 9, cor = osso })
			for n = 0, 2 do
				oval(o.grupo, o.cabeca, "Escama", v(0.15, 0.2, 0.07) * (1 - n * 0.18), CFrame.new(v(l * (0.43 + n * 0.02), 0.02 - n * 0.14, -0.33 + n * 0.08) * o.cabeca.Size)
					* CFrame.Angles(0, l * -0.9, l * 0.3), escama)
			end
		end
		local curva = { v(0, -0.05, 0.4), v(0, -1.1, 1.3), v(0.1, -3.0, 2.2), v(0.3, -3.9, 3.6), v(0.4, -3.4, 4.6) }
		rabo(o, curva, { 0.27, 0.24, 0.18, 0.11, 0.02 }, escama, nil, 20)
		if o.tronco then
			for n = 1, 8 do
				local t = n / 9
				local aqui, raio = (entre(curva, t) :: Vector3) * o.tronco.Size, entre({ 0.27, 0.24, 0.18, 0.11, 0.02 }, t) :: number
				oval(o.grupo, o.tronco, "Espinho", v(0.07, 0.34 * (1 - t * 0.6), 0.16), CFrame.new(aqui + v(0, raio * 0.75, raio * 0.7)) * CFrame.Angles(0.7, 0, 0), osso)
			end
		end
	end,
}

-- A cor da pele é de Aparencia.vestir, que vem antes.
-- Pode ser chamada de novo a qualquer momento: tira a raça anterior antes de vestir a nova.
function Racas.vestir(personagem: Model, id: string?)
	local anterior = personagem:FindFirstChild(GRUPO)
	if anterior then anterior:Destroy() end
	local corpo = personagem:FindFirstChildOfClass("BodyColors")
	local r = C.raca(id)
	local cabeca = personagem:FindFirstChild("Head")
	local tronco = personagem:FindFirstChild("LowerTorso") or personagem:FindFirstChild("Torso")
	if not r or not cabeca or not cabeca:IsA("BasePart") then return end
	local grupo = Instance.new("Model")
	grupo.Name = GRUPO
	local pele = r.pele or (if corpo then corpo.HeadColor3 else cabeca.Color)
	VISUAL[r.id]({
		grupo = grupo, cabeca = cabeca, tronco = if tronco and tronco:IsA("BasePart") then tronco else nil, pele = pele,
	})
	-- A tela de aparência repinta estas peças quando o tom muda.
	for _, p in grupo:GetChildren() do
		if not p:IsA("BasePart") then continue end
		if p.Color == pele then p:SetAttribute("TomDePele", 0)
		elseif r.id == "elfo" and p.Name == "Dentro da orelha" then p:SetAttribute("TomDePele", RUBOR_DO_ELFO) end
	end
	grupo.Parent = personagem
end

return Racas
