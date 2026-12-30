--!strict
-- Oficina da Vigília. Cada detalhe segue um único membro, sem unir articulações.
local Trajes = {}
type Papel = "Vigia" | "Saqueador" | "Jogador" | "Cavaleiro" | "Comerciante" | "Habitante"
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
	local cavaleiro = papel == "Cavaleiro"
	local vigia, bandido = papel == "Vigia" or cavaleiro, papel == "Saqueador"
	local civil = papel == "Habitante" or papel == "Comerciante"
	local r6 = tronco == cintura
	local cor = if vigia then rgb(43, 81, 149) elseif bandido then rgb(168, 43, 32) else rgb(16, 126, 122)
	local sombra = if vigia then rgb(21, 40, 81) elseif bandido then rgb(62, 39, 36) else rgb(13, 65, 73)
	local placa = if bandido then couro elseif vigia then aco else ferro
	local friso = if bandido then rgb(169, 126, 81) else ouro
	if cavaleiro then
		cor, sombra, placa = rgb(113,38,63), rgb(63,30,56), rgb(183,193,201)
	elseif civil then
		cor = if papel == "Comerciante" then rgb(175,89,36) else rgb(72,113,72)
		sombra, placa, friso = rgb(91,64,48), rgb(211,192,146), rgb(176,123,70)
	end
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
	por(tronco, "Peitoral", v(x*.93,y*.68,.17), cf(0,y*.09,frente-.09), placa, if bandido or civil then pano else metal)
	por(tronco, "Bandoleira", v(.23,y*1.11,.09), cf(0,0,frente-.2)*giro(0,0,-32), couro,pano)
	por(tronco, "Gola", v(x+.1,.3,z+.35), cf(0,topo-.1,0), cor,pano)
	por(tronco, "Broche", v(.35,.35,.1), cf(.49,topo-.24,frente-.25)*giro(0,0,45),friso,metal)
	por(tronco, "Pedra do broche", v(.23,.23,.13), cf(.49,topo-.24,frente-.32),sombra,metal,"oval")

	local costas = cf(0,topo,.5*z+.14)*giro(-10,0,if bandido then -16 else 0)
	local largura = x * (if bandido then .54 else .97)
	local altura = if civil then 1.22 elseif vigia then 3.29 elseif bandido then 1.95 else 2.74
	por(tronco,"Manto",v(largura,altura,.13),costas*cf(0,-altura/2,0),cor,pano)
	por(tronco,"Bainha",v(largura,.13,.15),costas*cf(0,-altura+.12,0),friso,pano)
	if civil then
		por(tronco,"Avental",v(1.56,1.86,.09),cf(0,-.66,frente-.17),cor,pano)
		por(tronco,"Bolso",v(.87,.48,.13),cf(.22,-1.27,frente-.22),sombra,pano)
	elseif not bandido then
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
		if not civil and (vigia or lado == "Left") then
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

	if civil then
		por(cabeca,"Cabelo",v(1.36,1.21,1.19),cf(0,.18,.2),sola,pano,"oval")
		if papel == "Comerciante" then
			por(cabeca,"Boina",v(1.74,.68,1.49),cf(.14,.58,0)*giro(0,0,-12),cor,pano,"oval")
			por(cabeca,"Tira da boina",v(1.49,.22,1.38),cf(0,.42,0),sola,pano,"oval")
			por(cabeca,"Medalhão",v(.29,.29,.1),cf(.35,.48,-.64),ouro,metal,"oval")
			por(cabeca,"Barba",v(1.06,.86,.6),cf(0,-.48,-.28),sola,pano,"oval")
		else
			por(cabeca,"Chapéu de palha",v(2.33,.18,2.24),cf(0,.36,0),rgb(212,169,92),pano,"oval")
			por(cabeca,"Copa",v(1.49,.77,1.48),cf(0,.58,0),rgb(220,189,118),pano,"oval")
			por(cabeca,"Fita",v(1.47,.14,1.44),cf(0,.53,0),cor,pano,"oval")
		end
	elseif vigia then
		por(cabeca,"Elmo",v(1.47,.94,1.44),cf(0,.39,0),aco,metal,"oval")
		por(cabeca,"Aba do elmo",v(1.8,.16,1.64),cf(0,.26,-.03),ouro,metal,"oval")
		por(cabeca,"Crista",v(.17,.32,1.05),cf(0,.78,.04),ouro,metal)
		por(cabeca,"Penacho",v(.26,.49,1.46),cf(0,1,.32)*giro(18,0,0),cor,pano,"oval")
		local mao = membro(modelo,"RightHand","Right Arm")
		if cavaleiro then
			por(cabeca,"Viseira",v(1.26,.55,.28),cf(0,-.16,-.53),ferro,metal)
			for i=-2,2 do
				por(cabeca,"Grade",v(.083,.49,.09),cf(i*.22,-.17,-.68),aco,metal)
			end
		elseif mao then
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

-- Perfis reduzidos a partir dos OBJ de Quaternius, Modular Weapons Pack (CC0).
-- Y, limite esquerdo e direito da seção do OBJ, preservando apenas os pontos
-- de inflexão. A espessura foi ampliada para leitura na câmera do jogo.
local perfis = {
	Adaga = { { .307,-.152,.15 }, { .8,-.073,.192 }, { 1.3,-.064,.272 }, { 1.6,-.092,.206 }, { 1.8,-.106,.095 }, { 2.027,-.124,-.124 } },
	Machado = { { 1.008,.227,.227 }, { 1.4,.35,.756 }, { 1.8,.07,.947 }, { 2.4,.07,1.031 }, { 2.8,.547,.888 }, { 3.2,.311,.71 }, { 3.54,.29,.29 } },
	Arco = { { .451,-.069,.133 }, { .8,-.468,.185 }, { 1.2,-.299,-.019 }, { 1.6,-.128,.08 }, { 2,.168,.36 }, { 2.4,.379,.968 }, { 2.6,.409,1.091 } },
}
local fio = rgb(219,234,241)
local esmalte = rgb(14,113,121)
type Oficina = (BasePart,string,Vector3,CFrame,Color3,Enum.Material,("cunha" | "oval" | "livre")?) -> BasePart

local function escudoDaCosta(modelo: Model)
	local braco = membro(modelo,"LeftLowerArm","Left Arm")
	if not braco then return end
	local escudo = Instance.new("Model")
	escudo.Name = "Escudo da costa"
	local por = oficina(escudo)
	-- Shield_Heater.obj: 2,006 × 2,563 studs, com bico e aro de aço.
	local centro = cf(-braco.Size.X/2-.18,-.12,0)*giro(0,90,0)
	local base = por(braco,"Aro",v(2.006,1.64,.21),centro*cf(0,.26,0),aco,metal)
	escudo.PrimaryPart = base
	por(braco,"Esmalte",v(1.78,1.49,.08),centro*cf(0,.29,-.136),esmalte,pano)
	for _, s in {-1,1} do
		local angulo = CFrame.fromMatrix(v(.501*s,-.93,0),v(0,0,-s),v(0,-1,0),v(-s,0,0))
		por(braco,"Bico",v(.21,.75,1.003),centro*angulo,aco,metal,"cunha")
		por(braco,"Divisa",v(.115,1.19,.09),centro*cf(.46*s,-.37,-.17)*giro(0,0,-s*51),ouro,metal)
		por(braco,"Rebite",v(.14,.14,.13),centro*cf(.74*s,.84,-.19),ouro,metal,"oval")
	end
	por(braco,"Coroa",v(.95,.19,.22),centro*cf(0,1.16,0),ouro,metal)
	por(braco,"Umbão",v(.74,.74,.11),centro*cf(0,.25,-.21)*giro(0,0,45),ouro,metal)
	por(braco,"Núcleo",v(.62,.62,.3),centro*cf(0,.25,-.28),ferro,metal,"oval")
	escudo.Parent = modelo
end

local function segmento(por: Oficina, cabo: BasePart, a: Vector3, b: Vector3, largura: number, cor: Color3)
	por(cabo,"Perfil",v(largura,.16,(b-a).Magnitude+.06),CFrame.lookAt((a+b)/2,b,Vector3.xAxis),cor,metal)
end

local function arco(por: Oficina, cabo: BasePart)
	for _, lado in {-1,1} do
		local ultimo = v(0,lado*.4,0)
		for i, p in perfis.Arco do
			local atual = v(0,p[1]*lado,(p[2]+p[3])*.5)
			local cor = if i<=2 or i==6 then ouro else couro
			segmento(por,cabo,ultimo,atual,math.clamp(p[3]-p[2],.14,.29),cor)
			ultimo = atual
		end
		por(cabo,"Encaixe",v(.16,.25,.29),cf(0,lado*2.57,.92),ouro,metal)
		por(cabo,"Nó",v(.21,.17,.24),cf(0,lado*.44,0),esmalte,metal)
	end
	por(cabo,"Corda",v(.035,5.1,.035),cf(0,0,1.032),rgb(209,181,126),pano)
end

local function laminaCurva(por: Oficina, cabo: BasePart, machado: boolean)
	local perfil = if machado then perfis.Machado else perfis.Adaga
	local escalaX = if machado then 1.35 else 1.3
	for i=2,#perfil do
		local a,b = perfil[i-1],perfil[i]
		local x1,x2 = (a[2]+a[3])*.5*escalaX,(b[2]+b[3])*.5*escalaX
		local largura = ((a[3]-a[2])+(b[3]-b[2]))*.5*escalaX
		local pose = cf((x1+x2)/2,(b[1]+a[1])/2,0)*giro(0,0,-math.deg(math.atan2(x2-x1,b[1]-a[1])))
		local altura = Vector2.new(x2-x1,b[1]-a[1]).Magnitude
		por(cabo,"Lâmina",v(largura,altura+.065,.15),pose,if machado then ferro else aco,metal)
		local xa,xb = a[3]*escalaX,b[3]*escalaX
		local gume = cf((xa+xb)/2,(a[1]+b[1])/2,0)*giro(0,0,-math.deg(math.atan2(xb-xa,b[1]-a[1])))
		por(cabo,"Gume",v(.084,Vector2.new(xb-xa,b[1]-a[1]).Magnitude+.05,.13),gume,fio,metal)
	end
	if machado then
		por(cabo,"Haste",v(.214,4.16,.213),cf(0,.36,0),couro,Enum.Material.Wood)
		por(cabo,"Olhal",v(.45,.84,.4),cf(0,2.07,0),aco,metal)
		por(cabo,"Cravo",v(.27,.27,.45),cf(0,2.07,0)*giro(0,0,45),ouro,metal)
		por(cabo,"Tala",v(.31,.28,.31),cf(0,-1.55,0),ouro,metal)
	else
		por(cabo,"Guarda",v(.78,.13,.24),cf(0,.324,0),ouro,metal)
		por(cabo,"Pomo",v(.31,.26,.31),cf(0,-.53,0),ouro,metal,"oval")
	end
end

local function espada(por: Oficina, cabo: BasePart, pirata: boolean)
	local liga = if pirata then rgb(164,123,91) else ouro
	-- Espada da Vigília preservada, com guarda e ponta ajustadas a Sword.obj.
	por(cabo,"Pomo",v(.39,.39,.32),cf(0,-.56,0)*giro(0,0,45),liga,metal)
	por(cabo,"Guarda de bronze",v(1.142,.17,.29),cf(0,.544,0),liga,metal)
	por(cabo,"Lâmina",v(.38,2.44,.13),cf(0,1.77,0),if pirata then ferro else aco,metal)
	por(cabo,"Canal central",v(.105,1.98,.15),cf(0,1.84,0),ferro,metal)
	por(cabo,"Escudete",v(.44,.44,.32),cf(0,.51,0)*giro(0,0,45),liga,metal)
	por(cabo,"Granada",v(.27,.27,.42),cf(0,.51,0),if pirata then rgb(152,36,24) else esmalte,metal,"oval")
	for _, sinal in {-1,1} do
		por(cabo,"Quilhão",v(.43,.15,.23),cf(sinal*.52,.7,0)*giro(0,0,sinal*66),liga,metal)
		por(cabo,"Gume",v(.08,2.44,.085),cf(sinal*.22,1.77,0),fio,metal)
		local ponta = CFrame.fromMatrix(v(sinal*.13,3.245,0),v(0,0,-sinal),v(sinal,0,0),v(0,-1,0))
		por(cabo,"Ponta facetada",v(.11,.26,.51),ponta,fio,metal,"cunha")
	end
end

local function montar(modelo: Model, tipo: string, pose: CFrame): Motor6D?
	local mao = membro(modelo,"RightHand","Right Arm")
	if not mao then return nil end
	local anterior = modelo:FindFirstChild("Espada de guarda")
	if anterior then
		local motor = anterior:FindFirstChild("Empunhadura da espada",true)
		if anterior:GetAttribute("Tipo") == tipo and motor and motor:IsA("Motor6D") and motor.Part0 == mao then
			return motor
		end
		anterior:Destroy()
	end
	local arma = Instance.new("Model")
	-- A animação procura este mesmo ponto de montagem para todas as armas.
	arma.Name = "Espada de guarda"
	arma:SetAttribute("Tipo",tipo)
	local por = oficina(arma)
	local cabo = por(mao,"Cabo de couro",v(.23,if tipo=="Adaga" then .72 else 1,.23),pose,sola,pano,"livre")
	arma.PrimaryPart = cabo
	if tipo == "Arco" then
		arco(por,cabo)
	else
		local base,ponta = .72,3.5
		if tipo == "Espada" then
			espada(por,cabo,modelo.Name=="Saqueador")
		else
			laminaCurva(por,cabo,tipo=="Machado")
			if tipo=="Adaga" then base,ponta = .35,2.027 else base,ponta = 1.1,3.54 end
		end
		for nome,altura in {Base=base,Ponta=ponta} do
			local ponto = Instance.new("Attachment")
			ponto.Name, ponto.Position, ponto.Parent = nome,v(0,altura,0),cabo
		end
	end
	local junta = Instance.new("Motor6D")
	junta.Name = "Empunhadura da espada"
	junta.Part0, junta.Part1, junta.C0 = mao,cabo,pose
	junta.Parent = cabo
	arma.Parent = modelo
	return junta
end

function Trajes.espada(modelo: Model, pose: CFrame): Motor6D?
	return montar(modelo,"Espada",pose)
end

function Trajes.equipar(modelo: Model, arma: string, escudo: boolean): Motor6D?
	if arma~="Espada" and arma~="Adaga" and arma~="Machado" and arma~="Arco" then return nil end
	local anterior = modelo:FindFirstChild("Escudo da costa")
	local braco = membro(modelo,"LeftLowerArm","Left Arm")
	if anterior then
		local junta = anterior:FindFirstChildWhichIsA("WeldConstraint",true)
		if not escudo or arma=="Arco" or not junta or junta.Part0~=braco then
			anterior:Destroy()
			anterior = nil
		end
	end
	if escudo and arma~="Arco" and not anterior then escudoDaCosta(modelo) end
	local r6 = modelo:FindFirstChild("Right Arm") ~= nil
	local pose = cf(0,if r6 then -.76 else -.12,-.15)
	if arma~="Arco" then pose *= giro(-68,0,-14) end
	return montar(modelo,arma,pose)
end

return Trajes
