--!strict
-- Oficina da Vigília. Cada detalhe segue um único membro, sem unir articulações.
local Trajes = {}
type Papel = "Vigia" | "Saqueador" | "Jogador"
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local metal, pano = Enum.Material.Metal, Enum.Material.Fabric
local couro, sola = rgb(96, 55, 36), rgb(49, 33, 29)
local ouro, aco, ferro = rgb(234, 173, 78), rgb(132, 157, 173), rgb(51, 63, 77)

local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function oficina(grupo: Model)
	return function(base: BasePart, nome: string, tamanho: Vector3, pose: CFrame, cor: Color3,
		material: Enum.Material, forma: ("cunha" | "oval" | "livre")?): BasePart
		local p: BasePart
		if forma == "cunha" then
			p = Instance.new("WedgePart")
		else
			local bloco = Instance.new("Part")
			if forma == "oval" then bloco.Shape = Enum.PartType.Ball end
			p = bloco
		end
		p.Name, p.Size, p.Color, p.Material = nome, tamanho, cor, material
		p.CFrame = base.CFrame * pose
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Massless, p.CastShadow = true, false
		if forma ~= "livre" then
			local junta = Instance.new("WeldConstraint")
			junta.Part0, junta.Part1 = base, p
			junta.Parent = p
		end
		p.Parent = grupo
		return p
	end
end

local function membro(modelo: Model, nome: string, alternativa: string): BasePart?
	local p = modelo:FindFirstChild(nome) or modelo:FindFirstChild(alternativa)
	return if p and p:IsA("BasePart") then p else nil
end

function Trajes.vestir(modelo: Model, papel: Papel)
	local tronco = membro(modelo, "UpperTorso", "Torso")
	local cintura = membro(modelo, "LowerTorso", "Torso")
	local cabeca = membro(modelo, "Head", "Head")
	if not tronco or not cintura or not cabeca then return end
	local vigia, bandido = papel == "Vigia", papel == "Saqueador"
	local r6 = tronco == cintura
	local cor = if vigia then rgb(43, 81, 149) elseif bandido then rgb(168, 43, 32) else rgb(16, 126, 122)
	local sombra = if vigia then rgb(21, 40, 81) elseif bandido then rgb(62, 39, 36) else rgb(13, 65, 73)
	local placa = if bandido then couro elseif vigia then aco else ferro
	local friso = if bandido then rgb(169, 126, 81) else ouro
	local traje = Instance.new("Model")
	traje.Name = "Traje da costa"
	local por = oficina(traje)
	local x, y, z = tronco.Size.X, tronco.Size.Y, tronco.Size.Z
	local topo, frente = y/2, -z/2

	if papel == "Jogador" then
		-- Mantém rosto e cabelo. Só oculta acessórios que atravessam a armadura da sessão.
		for _, acessorio in modelo:GetChildren() do
			if not acessorio:IsA("Accessory") then continue end
			local tipo = acessorio.AccessoryType
			if tipo == Enum.AccessoryType.Hair or tipo == Enum.AccessoryType.Face
				or tipo == Enum.AccessoryType.Eyebrow or tipo == Enum.AccessoryType.Eyelash then continue end
			for _, p in acessorio:GetDescendants() do
				if p:IsA("BasePart") then p.Transparency = 1 end
			end
		end
	else
		-- Preserva os ornamentos originais no molde, sem sobrepor o novo conjunto.
		for _, nome in { "Capacete remendado", "Braçadeira", "Cinturão", "Tira de couro",
			"Gola de lã", "Capuz de viagem", "Broche da Vigília", "Ombreira" } do
			local p = modelo:FindFirstChild(nome)
			if p and p:IsA("BasePart") then p.Transparency = 1 end
		end
	end

	por(tronco, "Gibão", v(x+.04,y+.02,z+.06), cf(), sombra, pano)
	por(tronco, "Peitoral", v(x*.93,y*.68,.17), cf(0,y*.09,frente-.09), placa, if bandido then pano else metal)
	por(tronco, "Bandoleira", v(.23,y*1.11,.09), cf(0,0,frente-.2)*giro(0,0,-32), couro,pano)
	por(tronco, "Gola", v(x+.1,.3,z+.35), cf(0,topo-.1,0), cor,pano)
	por(tronco, "Broche", v(.35,.35,.1), cf(.49,topo-.24,frente-.25)*giro(0,0,45),friso,metal)
	por(tronco, "Pedra do broche", v(.23,.23,.13), cf(.49,topo-.24,frente-.32),sombra,metal,"oval")

	local costas = cf(0,topo,.5*z+.14)*giro(-10,0,if bandido then -16 else 0)
	local largura = x * (if bandido then .54 else .97)
	local altura = if vigia then 3.29 elseif bandido then 1.95 else 2.74
	por(tronco,"Manto",v(largura,altura,.13),costas*cf(0,-altura/2,0),cor,pano)
	por(tronco,"Bainha",v(largura,.13,.15),costas*cf(0,-altura+.12,0),friso,pano)
	if not bandido then
		for _, lado in {-1,1} do
			por(tronco,"Dobra",v(.24,altura,.18),costas*cf(lado*(largura/2-.11),-altura/2,.02),sombra,pano)
		end
		por(tronco,"Rosa dos ventos",v(.74,.74,.06),costas*cf(0,-1.12,.081)*giro(0,0,45),ouro,metal)
		por(tronco,"Esmalte",v(.52,.52,.06),costas*cf(0,-1.12,.12)*giro(0,0,45),sombra,pano)
		por(tronco,"Agulha",v(.14,1.37,.06),costas*cf(0,-1.12,.16)*giro(0,0,-14),ouro,metal)
	end

	local c = cintura.Size
	local linha = if r6 then -.74 else 0
	if not r6 then por(cintura,"Saio",c+v(.08,.04,.12),cf(),sombra,pano) end
	por(cintura,"Cinto",v(c.X+.19,.32,c.Z+.44),cf(0,linha,0),sola,pano)
	por(cintura,"Fivela",v(.4,.29,.09),cf(0,linha,-c.Z/2-.25),friso,metal)
	por(cintura,"Bornal",v(.46,.49,.28),cf(-c.X*.34,linha-.09,-c.Z/2-.24),couro,pano)
	por(cintura,"Fecho",v(.14,.14,.06),cf(-c.X*.34,linha,-c.Z/2-.39),friso,metal)

	for _, lado in {"Left","Right"} do
		local braco = membro(modelo,lado.."UpperArm",lado.." Arm")
		local pulso = membro(modelo,lado.."LowerArm",lado.." Arm")
		local coxa = membro(modelo,lado.."UpperLeg",lado.." Leg")
		local canela = membro(modelo,lado.."LowerLeg",lado.." Leg")
		if not (braco and pulso and coxa and canela) then continue end
		local a, b = braco.Size, pulso.Size
		por(braco,"Manga",v(a.X+.06,a.Y*.73,a.Z+.06),cf(0,a.Y*.11,0),sombra,pano)
		if vigia or lado == "Left" then
			por(braco,"Espaldeira",v(a.X+.32,.78,a.Z+.37),cf(0,a.Y/2-.19,0),if bandido then ferro else aco,metal,"oval")
			por(braco,"Debrum",v(a.X+.18,.14,a.Z+.18),cf(0,a.Y/2-.39,0),friso,metal)
		end
		local punho = if r6 then -.49 else -.05
		por(pulso,"Bracelete",v(b.X+.1,.56,b.Z+.1),cf(0,punho,0),couro,pano)
		por(pulso,"Aro",v(b.X+.14,.1,b.Z+.14),cf(0,punho-.2,0),friso,metal)
		local perna = coxa.Size
		por(coxa,"Calças",v(perna.X+.03,perna.Y,perna.Z+.03),cf(),ferro,pano)
		local d = canela.Size
		if r6 or papel ~= "Jogador" then
			por(canela,"Polaina",v(d.X+.08,d.Y*.38,d.Z+.1),cf(0,-d.Y*.31,0),sola,pano)
		else
			por(canela,"Perneira",d+v(.04,0,.04),cf(),sola,pano)
		end
	end

	if vigia then
		por(cabeca,"Elmo",v(1.47,.94,1.44),cf(0,.39,0),aco,metal,"oval")
		por(cabeca,"Aba do elmo",v(1.8,.16,1.64),cf(0,.26,-.03),ouro,metal,"oval")
		por(cabeca,"Crista",v(.17,.32,1.05),cf(0,.78,.04),ouro,metal)
		por(cabeca,"Penacho",v(.26,.49,1.46),cf(0,1,.32)*giro(18,0,0),cor,pano,"oval")
		local mao = membro(modelo,"RightHand","Right Arm")
		if mao then
			local haste = cf(.27,if r6 then -.63 else 0,-.6)*giro(-4,0,-8)
			por(mao,"Lança de freixo",v(.13,5.8,.13),haste*cf(0,1,0),couro,Enum.Material.Wood)
			por(mao,"Ponta de lança",v(.41,.41,.13),haste*cf(0,4.08,0)*giro(0,0,45),aco,metal)
			por(mao,"Soquete",v(.24,.31,.24),haste*cf(0,3.76,0),ouro,metal)
		end
	elseif bandido then
		por(cabeca,"Capuz",v(1.57,1.51,1.51),cf(0,.14,.24),sombra,pano,"oval")
		por(cabeca,"Aba do capuz",v(1.49,.45,1.26),cf(0,.4,-.09)*giro(0,0,-7),sombra,pano,"oval")
		por(cabeca,"Máscara",v(1.32,.54,.94),cf(0,-.25,-.27),cor,pano,"oval")
		for _, sinal in {-1,1} do
			por(cabeca,"Cenho",v(.29,.065,.08),cf(sinal*.21,.145,-.59)*giro(0,0,sinal*19),sola,pano)
		end
	end
	local anterior = modelo:FindFirstChild(traje.Name)
	if anterior then anterior:Destroy() end
	traje.Parent = modelo
end

function Trajes.espada(modelo: Model, pose: CFrame): Motor6D?
	local mao = membro(modelo,"RightHand","Right Arm")
	if not mao then return nil end
	local anterior = modelo:FindFirstChild("Espada de guarda")
	if anterior then
		local motor = anterior:FindFirstChild("Empunhadura da espada",true)
		if motor and motor:IsA("Motor6D") and motor.Part0 == mao then return motor end
		anterior:Destroy()
	end
	local arma = Instance.new("Model")
	arma.Name = "Espada de guarda"
	local por = oficina(arma)
	local pirata = modelo.Name == "Saqueador"
	local liga = if pirata then rgb(164,123,91) else ouro
	local fio = rgb(216,235,241)
	local cabo = por(mao,"Cabo de couro",v(.21,1,.21),pose,sola,pano,"livre")
	arma.PrimaryPart = cabo
	por(cabo,"Pomo",v(.39,.39,.32),cf(0,-.56,0)*giro(0,0,45),liga,metal)
	por(cabo,"Guarda de bronze",v(1.18,.17,.29),cf(0,.48,0),liga,metal)
	local lamina = por(cabo,"Lâmina",v(.38,2.44,.13),cf(0,1.77,0),if pirata then ferro else aco,metal)
	por(cabo,"Canal central",v(.105,1.98,.15),cf(0,1.84,0),ferro,metal)
	por(cabo,"Escudete",v(.44,.44,.32),cf(0,.51,0)*giro(0,0,45),liga,metal)
	por(cabo,"Granada",v(.27,.27,.42),cf(0,.51,0),if pirata then rgb(152,36,24) else rgb(8,120,124),metal,"oval")
	for _, sinal in {-1,1} do
		por(cabo,"Quilhão",v(.43,.15,.23),cf(sinal*.63,.56,0)*giro(0,0,sinal*29),liga,metal)
		por(cabo,"Gume",v(.08,2.44,.085),cf(sinal*.22,1.77,0),fio,metal)
		-- A aresta alta da cunha aponta para o ricasso, a fina para a ponta.
		local ponta = CFrame.fromMatrix(v(sinal*.13,3.245,0),v(0,0,-sinal),v(sinal,0,0),v(0,-1,0))
		por(cabo,"Ponta facetada",v(.11,.26,.51),ponta,fio,metal,"cunha")
	end
	for nome, altura in {Base=.72,Ponta=3.5} do
		local ponto = Instance.new("Attachment")
		ponto.Name, ponto.Position, ponto.Parent = nome, v(0,altura-1.77,0), lamina
	end
	local junta = Instance.new("Motor6D")
	junta.Name = "Empunhadura da espada"
	junta.Part0, junta.Part1, junta.C0 = mao, cabo, pose
	junta.Parent = cabo
	arma.Parent = modelo
	return junta
end

return Trajes
