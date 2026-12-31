--!strict
-- Oficina da Vigília. Cada detalhe segue um único membro, sem unir articulações.
local Trajes = {}
type Papel = "Saqueador" | "Jogador" | "Cavaleiro" | "Comerciante" | "Habitante"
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
	local bandido = papel == "Saqueador"
	local civil = papel == "Habitante" or papel == "Comerciante"
	local r6 = tronco == cintura
	local cor = if bandido then rgb(168, 43, 32) else rgb(16, 126, 122)
	local sombra = if bandido then rgb(62, 39, 36) else rgb(13, 65, 73)
	local placa = if bandido then couro else ferro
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
	local altura = if civil then 1.22 elseif cavaleiro then 3.29 elseif bandido then 1.95 else 2.74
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
		if not civil and (cavaleiro or lado == "Left") then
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
	elseif cavaleiro then
		por(cabeca,"Elmo",v(1.47,.94,1.44),cf(0,.39,0),aco,metal,"oval")
		por(cabeca,"Aba do elmo",v(1.8,.16,1.64),cf(0,.26,-.03),ouro,metal,"oval")
		por(cabeca,"Crista",v(.17,.32,1.05),cf(0,.78,.04),ouro,metal)
		por(cabeca,"Penacho",v(.26,.49,1.46),cf(0,1,.32)*giro(18,0,0),cor,pano,"oval")
		por(cabeca,"Viseira",v(1.26,.55,.28),cf(0,-.16,-.53),ferro,metal)
		for i=-2,2 do
			por(cabeca,"Grade",v(.083,.49,.09),cf(i*.22,-.17,-.68),aco,metal)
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

-- Vigia do cais: boneco R15 comum vestido no mapa com peças do catálogo da Roblox.
-- Aqui entram só a postura, o cajado, a lanterna e a respiração.
function Trajes.sentinela(modelo: Model)
	local direita, esquerda = modelo:FindFirstChild("RightHand"), modelo:FindFirstChild("LeftHand")
	local humano = modelo:FindFirstChildOfClass("Humanoid")
	if not direita or not direita:IsA("BasePart") or not esquerda or not esquerda:IsA("BasePart") or not humano then return end
	local function dobrar(parte: string, encaixe: string, x: number, z: number)
		local ponto = modelo:FindFirstChild(parte) and (modelo:FindFirstChild(parte) :: Instance):FindFirstChild(encaixe)
		if ponto and ponto:IsA("Attachment") then ponto.CFrame *= giro(x,0,z) end
	end
	dobrar("UpperTorso","RightShoulderRigAttachment",24,12)
	dobrar("RightUpperArm","RightElbowRigAttachment",58,0)
	dobrar("UpperTorso","LeftShoulderRigAttachment",14,-8)
	dobrar("LeftUpperArm","LeftElbowRigAttachment",38,0)
	dobrar("UpperTorso","NeckRigAttachment",-5,0)

	local objetos = Instance.new("Model")
	objetos.Name = "Cajado e lanterna"
	local por = oficina(objetos)
	local madeira, latao = rgb(94,62,38), rgb(168,120,58)
	-- Giros medidos na mão já em repouso, para as peças ficarem de pé.
	local cajado = cf(0,-.12,-.05)*giro(-18,2,-17)
	por(direita,"Cajado",v(.2,5.2,.2),cajado*cf(0,.48,0),madeira,Enum.Material.Wood)
	por(direita,"Nó do cajado",v(.42,.5,.42),cajado*cf(0,3.1,0),madeira,Enum.Material.Wood,"oval")
	por(direita,"Couro do cajado",v(.26,.7,.26),cajado,couro,Enum.Material.Leather)
	por(direita,"Ponteira",v(.25,.22,.25),cajado*cf(0,-2.02,0),ferro,metal)

	local lanterna = cf(0,-.15,-.05)*giro(-18,-4,24)*cf(0,-.78,0)
	por(esquerda,"Alça",v(.07,.5,.07),lanterna*cf(0,.55,0),ferro,metal)
	por(esquerda,"Tampa",v(.34,.14,.34),lanterna*cf(0,.33,0),latao,metal)
	por(esquerda,"Aba da lanterna",v(.56,.09,.56),lanterna*cf(0,.23,0),latao,metal)
	por(esquerda,"Fundo da lanterna",v(.56,.12,.56),lanterna*cf(0,-.4,0),latao,metal)
	for _, x in {-.22,.22} do
		for _, z in {-.22,.22} do
			por(esquerda,"Grade da lanterna",v(.06,.56,.06),lanterna*cf(x,-.08,z),latao,metal)
		end
	end
	local chama = por(esquerda,"Chama",v(.26,.4,.26),lanterna*cf(0,-.12,0),rgb(255,190,104),Enum.Material.Neon,"oval")
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Shadows = rgb(255,186,110), .9, 11, false
	luz.Parent = chama
	objetos.Parent = modelo

	local animador = humano:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animador.Parent = humano
	local parado = Instance.new("Animation")
	parado.AnimationId = "rbxassetid://507766388"
	local faixa = animador:LoadAnimation(parado)
	faixa.Looped = true
	faixa.Priority = Enum.AnimationPriority.Idle
	faixa:Play(0,1,.7)
end

-- Malhas próprias modeladas no Blender por tools/armas.py. A origem de cada
-- molde é o centro da pega: Y segue a lâmina, X aponta para o fio.
local armas = game:GetService("ServerStorage"):WaitForChild("Modelos da Vigília"):WaitForChild("Armas")
local FIO = giro(0,90,0) -- leva o fio para o lado dos dedos
-- Início e fim da lâmina no cabo, usados pelo rastro do golpe.
local laminas: { [string]: { Vector3 } } = {
	Espada = { v(0,.72,0), v(0,3.65,0) },
	Sabre = { v(.1,.72,0), v(.2,3.4,0) },
	Adaga = { v(0,.62,0), v(0,2.06,0) },
	Machado = { v(.75,1.45,0), v(1.24,2.8,0) },
}

-- Aparência de cada peça sobre a mesma malha: cor, material e brilho.
type Acabamento = { [string]: { any } }
local corroido, madeira = Enum.Material.CorrodedMetal, Enum.Material.Wood
local acabamentos: { [string]: Acabamento } = {
	espada_enferrujada = {
		Lamina = { rgb(142,122,108), corroido }, Ferragem = { rgb(84,62,50), corroido },
		Joia = { rgb(60,48,42), corroido }, Cabo = { rgb(70,54,42), Enum.Material.Leather },
	},
	arco_madeira = {
		Braco = { rgb(134,100,66), madeira }, Punho = { rgb(120,88,58), madeira },
		Couro = { rgb(98,80,58), pano }, Ferragem = { rgb(98,80,58), pano },
	},
	escudo_velho = {
		Aro = { rgb(74,70,68), Enum.Material.Metal }, Emblema = { rgb(62,46,34), madeira },
		Face = { rgb(112,82,56), Enum.Material.WoodPlanks }, Costas = { rgb(88,64,44), madeira },
	},
}

local function acabar(modelo: Model, item: string?)
	local pecas = item and acabamentos[item]
	if not pecas then return end
	for _, parte in modelo:GetDescendants() do
		local a = parte:IsA("MeshPart") and pecas[parte:GetAttribute("Peca") or parte.Name]
		if a then parte.Color, parte.Material, parte.Reflectance = a[1], a[2], 0 end
	end
end

local function solda(base: BasePart, parte: BasePart)
	local junta = Instance.new("WeldConstraint")
	junta.Part0, junta.Part1 = base, parte
	junta.Parent = parte
end

local function colocar(destino: Instance, molde: string, nome: string, base: BasePart, pose: CFrame): BasePart
	local original = (armas:FindFirstChild(molde) :: Instance):FindFirstChild(nome) :: BasePart
	local parte = original:Clone()
	parte:SetAttribute("Peca", nome)
	parte.CFrame = base.CFrame * pose * original.CFrame
	solda(base, parte)
	parte.Parent = destino
	return parte
end

local function escudoDaCosta(modelo: Model, item: string?)
	local braco = membro(modelo,"LeftLowerArm","Left Arm")
	if not braco then return end
	local escudo = Instance.new("Model")
	escudo.Name = "Escudo da costa"
	-- No R15 o antebraço fica dobrado e o topo do escudo acompanha o lado do polegar.
	local fora = -braco.Size.X/2
	local centro = if braco.Name == "Left Arm" then cf(fora-.34,-.35,0)*giro(0,90,0)
		else CFrame.fromMatrix(v(fora-.34,-.2,0), v(0,-1,0), v(0,0,-1), v(1,0,0))
	for _, nome in { "Aro", "Face", "Costas", "Emblema" } do
		colocar(escudo, "Escudo", nome, braco, centro)
	end
	acabar(escudo, item)
	escudo:SetAttribute("Item", item)
	escudo.PrimaryPart = escudo:FindFirstChild("Aro") :: BasePart
	escudo.Parent = modelo
end

local function ponto(nome: string, parte: BasePart, posicao: Vector3): Attachment
	local a = Instance.new("Attachment")
	a.Name, a.Position, a.Parent = nome, posicao, parte
	return a
end

-- Cada braço do arco gira na emenda. O cliente move os braços e o nó da corda ao puxar.
local function arco(arma: Model, cabo: BasePart)
	colocar(arma, "Arco", "Punho", cabo, cf())
	colocar(arma, "Arco", "Couro", cabo, cf())
	local no = ponto("Nó da corda", cabo, v(0,.55,.62))
	for nome, pose in { ["Braço superior"] = cf(), ["Braço inferior"] = giro(0,0,180) } do
		local braco = colocar(arma, "Arco", "Braco", cabo, pose)
		braco.Name = nome
		local fixa = braco:FindFirstChildOfClass("WeldConstraint")
		if fixa then fixa:Destroy() end
		local flexao = Instance.new("Weld")
		flexao.Name = "Flexão"
		flexao.Part0, flexao.Part1 = cabo, braco
		flexao.C0 = cabo.CFrame:ToObjectSpace(braco.CFrame)
		flexao.Parent = braco
		local ferragem = colocar(arma, "Arco", "Ferragem", cabo, pose)
		local presa = ferragem:FindFirstChildOfClass("WeldConstraint")
		if presa then presa.Part0 = braco end
		local ponta = ponto("Ponta da corda", braco, braco.CFrame:PointToObjectSpace(cabo.CFrame * pose * v(0,2.95,.62)))
		local corda = Instance.new("Beam")
		corda.Name = "Corda"
		corda.Attachment0, corda.Attachment1 = ponta, no
		corda.Width0, corda.Width1, corda.Segments = .05, .05, 1
		corda.FaceCamera, corda.LightInfluence = true, 1
		corda.Color = ColorSequence.new(rgb(226,212,180))
		corda.Transparency = NumberSequence.new(0)
		corda.Parent = arma
	end
end

local function montar(modelo: Model, tipo: string, item: string?): Motor6D?
	local r6 = modelo:FindFirstChild("Right Arm") ~= nil
	-- O arco vai na mão esquerda. A direita puxa a corda.
	local lado = if tipo == "Arco" then "Left" else "Right"
	local mao = membro(modelo,lado .. "Hand",lado .. " Arm")
	if not mao then return nil end
	local anterior = modelo:FindFirstChild("Espada de guarda")
	if anterior then
		local motor = anterior:FindFirstChild("Empunhadura da espada",true)
		if anterior:GetAttribute("Tipo") == tipo and anterior:GetAttribute("Item") == item and motor and motor:IsA("Motor6D") and motor.Part0 == mao then
			return motor
		end
		anterior:Destroy()
	end
	-- O cabo atravessa a mão do personagem. A guarda e o pomo ficam para fora.
	local e = mao.Size.X
	local pose = if r6 then cf(0,-.8,-.42)*giro(-62,0,0)
		else cf(0,-.08*e,0)*giro(-90,0,0)
	if tipo ~= "Arco" then pose *= FIO end
	local arma = Instance.new("Model")
	-- A animação procura este mesmo ponto de montagem para todas as armas.
	arma.Name = "Espada de guarda"
	arma:SetAttribute("Tipo",tipo)
	arma:SetAttribute("Item",item)
	local por = oficina(arma)
	local cabo = por(mao,"Eixo da pega",v(.2,1,.2),pose,sola,pano,"livre")
	cabo.Transparency = 1
	arma.PrimaryPart = cabo
	if tipo == "Arco" then
		arco(arma,cabo)
	else
		local molde = if tipo == "Espada" and modelo.Name == "Saqueador" then "Sabre" else tipo
		for _, parte in (armas:FindFirstChild(molde) :: Instance):GetChildren() do
			colocar(arma, molde, parte.Name, cabo, cf())
		end
		ponto("Base", cabo, laminas[molde][1])
		ponto("Ponta", cabo, laminas[molde][2])
	end
	acabar(arma, item)
	local junta = Instance.new("Motor6D")
	junta.Name = "Empunhadura da espada"
	junta.Part0, junta.Part1, junta.C0 = mao,cabo,pose
	junta.Parent = cabo
	arma.Parent = modelo
	return junta
end

-- Sem as peças, usa o acabamento original das malhas, como no cavaleiro da vila.
function Trajes.equipar(modelo: Model, arma: string, escudo: boolean, itemArma: string?, itemEscudo: string?): Motor6D?
	if arma~="Espada" and arma~="Adaga" and arma~="Machado" and arma~="Arco" then return nil end
	local anterior = modelo:FindFirstChild("Escudo da costa")
	local braco = membro(modelo,"LeftLowerArm","Left Arm")
	if anterior then
		local junta = anterior:FindFirstChildWhichIsA("WeldConstraint",true)
		if not escudo or arma=="Arco" or not junta or junta.Part0~=braco or anterior:GetAttribute("Item")~=itemEscudo then
			anterior:Destroy()
			anterior = nil
		end
	end
	if escudo and arma~="Arco" and not anterior then escudoDaCosta(modelo,itemEscudo) end
	return montar(modelo,arma,itemArma)
end

-- Cópia parada da arma, para o cliente mostrar nas cartas.
function Trajes.vitrine(tipo: string, item: string?): Model
	local modelo = Instance.new("Model")
	modelo.Name = tipo
	local cabo = Instance.new("Part")
	cabo.Name, cabo.Size, cabo.Transparency, cabo.CFrame = "Eixo da pega", v(.2,.2,.2), 1, cf()
	cabo.Parent = modelo
	modelo.PrimaryPart = cabo
	if tipo == "Arco" then
		arco(modelo, cabo)
	else
		for _, parte in (armas:FindFirstChild(tipo) :: Instance):GetChildren() do
			colocar(modelo, tipo, parte.Name, cabo, cf())
		end
	end
	acabar(modelo, item)
	for _, objeto in modelo:GetDescendants() do
		if objeto:IsA("JointInstance") or objeto:IsA("WeldConstraint") then
			objeto:Destroy()
		elseif objeto:IsA("BasePart") then
			objeto.Anchored, objeto.CanCollide, objeto.CanTouch, objeto.CanQuery = true, false, false, false
		end
	end
	return modelo
end

return Trajes
