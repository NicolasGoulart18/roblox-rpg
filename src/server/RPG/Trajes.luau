--!strict
-- Oficina da Vigília. Cada detalhe segue um único membro, sem unir articulações.
local Aparencia = require(game:GetService("ReplicatedStorage"):WaitForChild("Aparencia"))
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Trajes = {}
type Papel = "Jogador" | "Cavaleiro" | "Comerciante" | "Habitante"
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
	local civil = papel == "Habitante" or papel == "Comerciante"
	local r6 = tronco == cintura
	local cor, sombra, placa, friso = rgb(16, 126, 122), rgb(13, 65, 73), ferro, ouro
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
	por(tronco, "Peitoral", v(x*.93,y*.68,.17), cf(0,y*.09,frente-.09), placa, if civil then pano else metal)
	por(tronco, "Bandoleira", v(.23,y*1.11,.09), cf(0,0,frente-.2)*giro(0,0,-32), couro,pano)
	por(tronco, "Gola", v(x+.1,.3,z+.35), cf(0,topo-.1,0), cor,pano)
	por(tronco, "Broche", v(.35,.35,.1), cf(.49,topo-.24,frente-.25)*giro(0,0,45),friso,metal)
	por(tronco, "Pedra do broche", v(.23,.23,.13), cf(.49,topo-.24,frente-.32),sombra,metal,"oval")

	local costas = cf(0,topo,.5*z+.14)*giro(-10,0,0)
	local largura = x * .97
	local altura = if civil then 1.22 elseif cavaleiro then 3.29 else 2.74
	por(tronco,"Manto",v(largura,altura,.13),costas*cf(0,-altura/2,0),cor,pano)
	por(tronco,"Bainha",v(largura,.13,.15),costas*cf(0,-altura+.12,0),friso,pano)
	if civil then
		por(tronco,"Avental",v(1.56,1.86,.09),cf(0,-.66,frente-.17),cor,pano)
		por(tronco,"Bolso",v(.87,.48,.13),cf(.22,-1.27,frente-.22),sombra,pano)
	else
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
			por(braco,"Espaldeira",v(a.X+.32,.78,a.Z+.37),cf(0,a.Y/2-.19,0),aco,metal,"oval")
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
	end
	local anterior = modelo:FindFirstChild(traje.Name)
	if anterior then anterior:Destroy() end
	traje.Parent = modelo
	-- A ombreira de Veterano ou Mestre já cobre a do traje.
	if modelo:FindFirstChild("Insígnias do grau") then
		for _, p in traje:GetChildren() do
			if p:IsA("BasePart") and (p.Name == "Espaldeira" or p.Name == "Debrum") then p.Transparency = 1 end
		end
	end
	if papel == "Jogador" then Aparencia.pintarRoupa(modelo) end
end

-- Postura de quem fica parado no mapa: braços dobrados no encaixe e respiração leve.
local function dobrar(modelo: Model, parte: string, encaixe: string, x: number, z: number)
	local base = modelo:FindFirstChild(parte)
	local ponto = base and base:FindFirstChild(encaixe)
	if ponto and ponto:IsA("Attachment") then ponto.CFrame *= giro(x,0,z) end
end
local function respirar(humano: Humanoid)
	local animador = humano:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animador.Parent = humano
	local parado = Instance.new("Animation")
	parado.AnimationId = "rbxassetid://507766388"
	local faixa = animador:LoadAnimation(parado)
	faixa.Looped = true
	faixa.Priority = Enum.AnimationPriority.Idle
	faixa:Play(0,1,.7)
end

-- Lanterna de latão que pende da mão esquerda.
local function pendurarLanterna(por: any, esquerda: BasePart)
	local lanterna = cf(0,-.15,-.05)*giro(-18,-4,24)*cf(0,-.78,0)
	por(esquerda,"Alça",v(.07,.5,.07),lanterna*cf(0,.55,0),ferro,metal)
	por(esquerda,"Tampa",v(.34,.14,.34),lanterna*cf(0,.33,0),rgb(168,120,58),metal)
	por(esquerda,"Aba da lanterna",v(.56,.09,.56),lanterna*cf(0,.23,0),rgb(168,120,58),metal)
	por(esquerda,"Fundo da lanterna",v(.56,.12,.56),lanterna*cf(0,-.4,0),rgb(168,120,58),metal)
	for _, x in {-.22,.22} do
		for _, z in {-.22,.22} do
			por(esquerda,"Grade da lanterna",v(.06,.56,.06),lanterna*cf(x,-.08,z),rgb(168,120,58),metal)
		end
	end
	local chama = por(esquerda,"Chama",v(.26,.4,.26),lanterna*cf(0,-.12,0),rgb(255,190,104),Enum.Material.Neon,"oval")
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Shadows = rgb(255,186,110), .9, 11, false
	luz.Parent = chama
end

-- Vigia do cais: boneco R15 comum vestido no mapa com peças do catálogo da Roblox.
-- Aqui entram só a postura, o cajado, a lanterna e a respiração.
function Trajes.sentinela(modelo: Model)
	local direita, esquerda = modelo:FindFirstChild("RightHand"), modelo:FindFirstChild("LeftHand")
	local humano = modelo:FindFirstChildOfClass("Humanoid")
	if not direita or not direita:IsA("BasePart") or not esquerda or not esquerda:IsA("BasePart") or not humano then return end
	dobrar(modelo,"UpperTorso","RightShoulderRigAttachment",24,12)
	dobrar(modelo,"RightUpperArm","RightElbowRigAttachment",58,0)
	dobrar(modelo,"UpperTorso","LeftShoulderRigAttachment",14,-8)
	dobrar(modelo,"LeftUpperArm","LeftElbowRigAttachment",38,0)
	dobrar(modelo,"UpperTorso","NeckRigAttachment",-5,0)

	local objetos = Instance.new("Model")
	objetos.Name = "Cajado e lanterna"
	local por = oficina(objetos)
	local madeira = rgb(94,62,38)
	-- Giros medidos na mão já em repouso, para as peças ficarem de pé.
	local cajado = cf(0,-.12,-.05)*giro(-18,2,-17)
	por(direita,"Cajado",v(.2,5.2,.2),cajado*cf(0,.48,0),madeira,Enum.Material.Wood)
	por(direita,"Nó do cajado",v(.42,.5,.42),cajado*cf(0,3.1,0),madeira,Enum.Material.Wood,"oval")
	por(direita,"Couro do cajado",v(.26,.7,.26),cajado,couro,Enum.Material.Leather)
	por(direita,"Ponteira",v(.25,.22,.25),cajado*cf(0,-2.02,0),ferro,metal)

	pendurarLanterna(por, esquerda)
	objetos.Parent = modelo
	respirar(humano)
end

-- Quem trabalha na vila: avental sobre a roupa e a ferramenta do ofício.
function Trajes.oficio(modelo: Model, papel: "Estalajadeiro" | "Ferreiro")
	local tronco, quadril = modelo:FindFirstChild("UpperTorso"), modelo:FindFirstChild("LowerTorso")
	local direita, esquerda = modelo:FindFirstChild("RightHand"), modelo:FindFirstChild("LeftHand")
	local humano = modelo:FindFirstChildOfClass("Humanoid")
	if not tronco or not tronco:IsA("BasePart") or not quadril or not quadril:IsA("BasePart") or not humano
		or not direita or not direita:IsA("BasePart") or not esquerda or not esquerda:IsA("BasePart") then return end
	local ferreiro = papel == "Ferreiro"
	dobrar(modelo,"UpperTorso","RightShoulderRigAttachment",if ferreiro then 20 else 26,8)
	dobrar(modelo,"RightUpperArm","RightElbowRigAttachment",if ferreiro then 62 else 52,0)
	dobrar(modelo,"UpperTorso","LeftShoulderRigAttachment",if ferreiro then 6 else 26,-8)
	dobrar(modelo,"LeftUpperArm","LeftElbowRigAttachment",if ferreiro then 22 else 52,0)

	local objetos = Instance.new("Model")
	objetos.Name = "Avental e ferramenta"
	local por = oficina(objetos)
	local tecido = if ferreiro then rgb(74,46,32) else rgb(214,202,176)
	local barra = if ferreiro then rgb(52,32,24) else rgb(142,58,44)
	local material = if ferreiro then Enum.Material.Leather else pano
	local t, q = tronco.Size, quadril.Size
	local frente = -t.Z/2-.24
	por(tronco,"Peito do avental",v(t.X*.62,t.Y*.72,.08),cf(0,-t.Y*.1,frente),tecido,material)
	por(tronco,"Barra do peito",v(t.X*.64,.1,.1),cf(0,t.Y*.26,frente),barra,material)
	for _, lado in {-1,1} do
		por(tronco,"Alça do avental",v(.13,t.Y*.36,.07),cf(lado*t.X*.24,t.Y*.38,frente+.06)*giro(-16,0,0),barra,material)
	end
	por(quadril,"Cinto",v(t.X*1.06,.2,t.Z+.5),cf(0,q.Y*.35,0),barra,Enum.Material.Leather)
	por(quadril,"Saia do avental",v(t.X*.86,1.25,.08),cf(0,-.42,frente-.05)*giro(3,0,0),tecido,material)
	por(quadril,"Bolso",v(t.X*.4,.4,.07),cf(.1,-.3,frente-.1)*giro(3,0,0),barra,material)
	if ferreiro then
		local cabo = cf(0,-.12,-.05)*giro(-90,0,0)
		por(direita,"Cabo do martelo",v(.2,1.9,.2),cabo*cf(0,.45,0),rgb(104,70,44),Enum.Material.Wood)
		por(direita,"Cabeça do martelo",v(.5,.5,1.05),cabo*cf(0,1.38,0),ferro,metal)
		por(direita,"Aro do martelo",v(.54,.54,.16),cabo*cf(0,1.38,0),rgb(120,96,66),metal)
	else
		por(esquerda,"Pano de prato",v(.5,.9,.14),cf(-.05,-.5,0)*giro(0,0,6),rgb(228,220,200),pano)
		por(direita,"Caneca",v(.42,.5,.42),cf(0,-.12,-.3),rgb(150,108,58),metal)
		por(direita,"Espuma da caneca",v(.36,.12,.36),cf(0,.16,-.3),rgb(244,236,214),pano)
	end
	objetos.Parent = modelo
	respirar(humano)
end

-- O faroleiro: capa curta de lona e uma lanterna na mão esquerda.
function Trajes.faroleiro(modelo: Model)
	local tronco, esquerda = modelo:FindFirstChild("UpperTorso"), modelo:FindFirstChild("LeftHand")
	local humano = modelo:FindFirstChildOfClass("Humanoid")
	if not tronco or not tronco:IsA("BasePart") or not esquerda or not esquerda:IsA("BasePart") or not humano then return end
	dobrar(modelo,"UpperTorso","RightShoulderRigAttachment",4,7)
	dobrar(modelo,"RightUpperArm","RightElbowRigAttachment",16,0)
	dobrar(modelo,"UpperTorso","LeftShoulderRigAttachment",14,-8)
	dobrar(modelo,"LeftUpperArm","LeftElbowRigAttachment",38,0)
	local objetos = Instance.new("Model")
	objetos.Name = "Capa e lanterna"
	local por = oficina(objetos)
	local t = tronco.Size
	local lona, couro = rgb(92,84,58), rgb(58,38,26)
	por(tronco,"Capa",v(t.X*1.12,2.5,.1),cf(0,-.5,t.Z/2+.3)*giro(-5,0,0),lona,pano)
	por(tronco,"Gola",v(t.X*1.1,.26,t.Z+.5),cf(0,t.Y*.46,.02),lona,pano)
	por(tronco,"Fivela",v(.24,.24,.1),cf(0,t.Y*.4,-t.Z/2-.26),rgb(170,128,62),metal)
	por(tronco,"Correia",v(.2,t.Y*1.2,.07),cf(0,0,-t.Z/2-.24)*giro(0,0,38),couro,Enum.Material.Leather)
	pendurarLanterna(por, esquerda)
	objetos.Parent = modelo
	respirar(humano)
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
	Ferreiro = { v(0,.72,0), v(0,3.5,0) },
	Alfanje = { v(.05,.7,0), v(.1,3.3,0) },
	Cavaleiro = { v(0,.9,0), v(0,4.6,0) },
	Brasas = { v(0,.95,0), v(0,5.25,0) },
	Mare = { v(0,.75,0), v(.25,4.25,0) },
	Sino = { v(.4,2.5,0), v(1.1,4,0) },
}
-- Peças com malha própria. As outras usam a malha do tipo.
local malhas: { [string]: string } = {
	espada_ferreiro = "Ferreiro", alfanje_porto = "Alfanje", espada_cavaleiro = "Cavaleiro",
	montante_brasas = "Brasas", lamina_mare = "Mare", martelo_bronze = "Sino",
	sabre_bandido = "Sabre", espada_dobrada = "Ferreiro", lamina_mestre = "Cavaleiro",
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
	arco_caca = {
		Braco = { rgb(112,74,44), madeira }, Punho = { rgb(74,48,32), madeira },
		Couro = { rgb(86,102,58), Enum.Material.Leather }, Ferragem = { rgb(92,88,84), metal },
	},
	arco_reforcado = {
		Braco = { rgb(92,52,34), madeira }, Punho = { rgb(58,38,30), madeira },
		Couro = { rgb(44,74,118), Enum.Material.Leather }, Ferragem = { rgb(176,188,204), metal },
	},
	cajado_andarilho = {
		Haste = { rgb(122,98,70), madeira }, Cabo = { rgb(84,92,62), pano },
		Ferragem = { rgb(104,84,62), metal }, Cristal = { rgb(104,222,176), Enum.Material.Glass },
	},
	cajado_saque = {
		Haste = { rgb(62,42,34), madeira }, Cabo = { rgb(38,50,78), Enum.Material.Leather },
		Ferragem = { rgb(150,160,172), metal }, Cristal = { rgb(255,128,64), Enum.Material.Glass },
	},
	cajado_reforcado = {
		Haste = { rgb(88,52,36), madeira }, Cabo = { rgb(44,74,118), Enum.Material.Leather },
		Ferragem = { rgb(176,188,204), metal }, Cristal = { rgb(74,206,255), Enum.Material.Glass },
	},
	cajado_mestre = {
		Haste = { rgb(50,34,46), madeira }, Cabo = { rgb(112,40,120), Enum.Material.Leather },
		Ferragem = { rgb(226,172,78), metal }, Cristal = { rgb(186,92,255), Enum.Material.Neon },
	},
	arco_mestre = {
		Braco = { rgb(48,32,44), madeira }, Punho = { rgb(38,26,34), madeira },
		Couro = { rgb(112,40,120), Enum.Material.Leather }, Ferragem = { rgb(226,172,78), metal },
	},
	espada_dobrada = {
		Lamina = { rgb(140,164,196), metal }, Ferragem = { rgb(92,100,116), metal },
		Joia = { rgb(62,126,214), Enum.Material.Glass }, Cabo = { rgb(38,56,92), Enum.Material.Leather },
	},
	lamina_mestre = {
		Lamina = { rgb(206,190,232), metal }, Ferragem = { rgb(222,166,72), metal },
		Joia = { rgb(170,64,226), Enum.Material.Neon }, Cabo = { rgb(74,30,86), Enum.Material.Leather },
	},
	-- Peças do baú do chefe.
	espada_saque = {
		Lamina = { rgb(158,170,184), metal }, Ferragem = { rgb(122,82,48), metal },
		Joia = { rgb(46,98,176), Enum.Material.Glass }, Cabo = { rgb(38,50,78), Enum.Material.Leather },
	},
	arco_saque = {
		Braco = { rgb(66,42,30), madeira }, Punho = { rgb(52,34,26), madeira },
		Couro = { rgb(38,56,92), Enum.Material.Leather }, Ferragem = { rgb(150,160,172), metal },
	},
	machado_chefe = {
		Cabeca = { rgb(44,40,50), metal }, Fio = { rgb(206,190,224), metal },
		Haste = { rgb(48,28,24), madeira }, Ferragem = { rgb(196,142,58), metal },
		Cabo = { rgb(98,32,38), Enum.Material.Leather },
	},
}

local function acabar(modelo: Model, item: string?)
	local pecas = item and acabamentos[item]
	if not pecas then return end
	for _, parte in modelo:GetDescendants() do
		local a = parte:IsA("MeshPart") and pecas[parte:GetAttribute("Peca") or parte.Name]
		if a then parte.Color, parte.Material, parte.Reflectance = a[1], a[2], 0 end
		-- A luz do cristal acompanha a cor dele.
		local luz = a and parte.Name == "Cristal" and parte:FindFirstChildOfClass("PointLight")
		if luz then luz.Color = a[1] end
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

-- Põe as malhas da arma em volta da pega.
local function rechear(arma: Model, cabo: BasePart, tipo: string, item: string?, dono: string)
	if tipo == "Arco" then
		arco(arma,cabo)
	else
		local molde = item and malhas[item] or (if tipo == "Espada" and dono == "Bandido" then "Sabre" else tipo)
		for _, parte in (armas:FindFirstChild(molde) :: Instance):GetChildren() do
			colocar(arma, molde, parte.Name, cabo, cf())
		end
		if tipo == "Cajado" then
			-- Daqui sai a magia. Sem lâmina, não há rastro de corte.
			ponto("Cristal", cabo, v(0,3.08,0))
		else
			ponto("Base", cabo, laminas[molde][1])
			ponto("Ponta", cabo, laminas[molde][2])
		end
	end
	acabar(arma, item)
end

-- Armas nas costas: a lâmina cruza por trás com a pega no ombro direito e o escudo vai por cima.
-- A adaga fica deitada na cintura. O plano acompanha a queda do manto.
local function guardar(modelo: Model, tipo: string, escudo: boolean, item: string?, itemEscudo: string?)
	local tronco = membro(modelo,"UpperTorso","Torso")
	if not tronco then return end
	local guardadas = Instance.new("Model")
	guardadas.Name = "Armas guardadas"
	local fundo = tronco.Size.Z/2 + .47
	local plano = cf(0,0,fundo)*giro(-10,0,0)
	-- Com a carga da missão nas costas, tudo vai para a cintura e o escudo fica de fora.
	local carregando = modelo:FindFirstChild("Carga nas costas") ~= nil
	local pose = if carregando and tipo ~= "Adaga" then cf(-1.2,-.9,-.35)*giro(128,0,0)
		elseif tipo == "Arco" then plano*giro(0,0,32)*giro(0,90,0)
		elseif tipo == "Cajado" then plano*cf(-.1,-.35,.05)*giro(0,0,-32)
		elseif tipo == "Adaga" then plano*cf(.75,-1,.05)*giro(0,0,98)
		else plano*cf(1,1,0)*giro(0,0,145)
	local arma = Instance.new("Model")
	arma.Name = "Arma"
	local cabo = oficina(arma)(tronco,"Eixo guardado",v(.2,.2,.2),pose,sola,pano)
	cabo.Transparency = 1
	rechear(arma,cabo,tipo,item,modelo.Name)
	arma.Parent = guardadas
	if escudo and not Catalogo.deLonge(tipo) and not carregando then
		local placa = Instance.new("Model")
		placa.Name = "Escudo"
		local folga = if tipo == "Machado" then .5 elseif tipo == "Adaga" then .16 else .3
		for _, nome in { "Aro", "Face", "Costas", "Emblema" } do
			colocar(placa,"Escudo",nome,tronco,plano*cf(0,-.2,folga)*giro(0,180,0))
		end
		acabar(placa,itemEscudo)
		placa.Parent = guardadas
	end
	for _, parte in guardadas:GetDescendants() do
		if parte:IsA("BasePart") then parte.Massless, parte.CanCollide, parte.CanTouch, parte.CanQuery = true, false, false, false end
	end
	guardadas.Parent = modelo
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
	rechear(arma,cabo,tipo,item,modelo.Name)
	local junta = Instance.new("Motor6D")
	junta.Name = "Empunhadura da espada"
	junta.Part0, junta.Part1, junta.C0 = mao,cabo,pose
	junta.Parent = cabo
	arma.Parent = modelo
	return junta
end

-- Sem as peças, usa o acabamento original das malhas, como no cavaleiro da vila.
function Trajes.equipar(modelo: Model, arma: string, escudo: boolean, itemArma: string?, itemEscudo: string?): Motor6D?
	if arma~="Espada" and arma~="Adaga" and arma~="Machado" and arma~="Arco" and arma~="Cajado" then return nil end
	-- ModoArma: "Costas" guarda tudo, "Nenhuma" tira de vista (dormindo) e vazio deixa na mão.
	local modo = modelo:GetAttribute("ModoArma")
	local guardadas = modelo:FindFirstChild("Armas guardadas")
	if guardadas then guardadas:Destroy() end
	if modo == "Costas" or modo == "Nenhuma" then
		for _, nome in { "Espada de guarda", "Escudo da costa" } do
			local naMao = modelo:FindFirstChild(nome)
			if naMao then naMao:Destroy() end
		end
		if modo == "Costas" then guardar(modelo,arma,escudo,itemArma,itemEscudo) end
		return nil
	end
	local anterior = modelo:FindFirstChild("Escudo da costa")
	local braco = membro(modelo,"LeftLowerArm","Left Arm")
	if anterior then
		local junta = anterior:FindFirstChildWhichIsA("WeldConstraint",true)
		if not escudo or Catalogo.deLonge(arma) or not junta or junta.Part0~=braco or anterior:GetAttribute("Item")~=itemEscudo then
			anterior:Destroy()
			anterior = nil
		end
	end
	if escudo and not Catalogo.deLonge(arma) and not anterior then escudoDaCosta(modelo,itemEscudo) end
	return montar(modelo,arma,itemArma)
end

-- Colete de tiras de couro, por cima do traje.
local function colete(por: any, tronco: BasePart)
	local x, y, z = tronco.Size.X, tronco.Size.Y, tronco.Size.Z
	local frente, pele = -z/2, Enum.Material.Leather
	local claro, medio, escuro, bronze = rgb(100,64,42), rgb(82,51,35), rgb(46,31,25), rgb(150,112,62)
	por(tronco,"Frente",v(x*.97,y*.7,.2),cf(0,-y*.14,frente-.2),escuro,pele)
	por(tronco,"Costas",v(x*.97,y*.9,.1),cf(0,-y*.04,z/2+.06),medio,pele)
	for _, lado in {-1,1} do
		por(tronco,"Lateral",v(.1,y*.66,z+.3),cf(lado*(x/2+.01),-y*.16,-.05),medio,pele)
		-- As alças abrem para os ombros e deixam a gola à vista.
		por(tronco,"Alça",v(.36,y*.46,.14),cf(lado*x*.33,y*.3,frente-.24)*giro(0,0,lado*-9),medio,pele)
		por(tronco,"Ombro",v(.4,.13,z+.42),cf(lado*x*.36,y/2+.05,-.02),medio,pele)
		por(tronco,"Fivela da alça",v(.24,.18,.07),cf(lado*x*.32,y*.24,frente-.36),bronze,metal)
		-- Tiras em V, da cintura para o peito. Cada uma cobre a de cima.
		for n = 0, 3 do
			local altura = y*.12-n*y*.175
			por(tronco,"Tira",v(x*.53,y*.2,.09),cf(lado*x*.245,altura,frente-.31-n*.02)*giro(5,0,lado*13),
				if n%2==0 then claro else medio,pele)
			por(tronco,"Rebite",v(.09,.09,.08),cf(lado*x*.42,altura+.09,frente-.37-n*.02),bronze,metal,"oval")
		end
	end
	por(tronco,"Couro do meio",v(.2,y*.66,.07),cf(0,-y*.16,frente-.41),escuro,pele)
	for n = 0, 2 do
		por(tronco,"Fecho",v(.34,.12,.05),cf(0,-y*.38+n*y*.2,frente-.45),bronze,metal)
	end
end

function Trajes.peitoral(modelo: Model, item: string?)
	local anterior = modelo:FindFirstChild("Peitoral da Vigília")
	if anterior then anterior:Destroy() end
	local tronco = membro(modelo,"UpperTorso","Torso")
	if item ~= "colete_couro" or not tronco then return end
	local grupo = Instance.new("Model")
	grupo.Name = "Peitoral da Vigília"
	colete(oficina(grupo),tronco)
	grupo.Parent = modelo
end

-- Elmo de ferro remendado: calota, nervuras em cruz, aro de cobre e proteção no nariz.
local function elmo(por: any, cabeca: BasePart)
	local x, y, z = cabeca.Size.X, cabeca.Size.Y, cabeca.Size.Z
	local chapa, escura, remendo, cobre = rgb(104,106,112), rgb(66,66,72), rgb(118,80,56), rgb(150,106,58)
	local base = y*.1
	-- Centro alto: a parte de baixo da calota some dentro da cabeça e o rosto fica livre.
	local meio = base+y*.2
	por(cabeca,"Calota",v(x*1.28,y*.98,z*1.32),cf(0,meio,0),chapa,metal,"oval")
	-- As nervuras seguem a curva da calota, da testa à nuca e de um lado ao outro.
	for n = 0, 10 do
		local a = n*21-15
		local s, c = math.sin(math.rad(a)), math.cos(math.rad(a))
		por(cabeca,"Nervura",v(.19,.07,z*.25),cf(0,meio+s*y*.495,-c*z*.665)*giro(a-90,0,0),escura,metal)
		if n ~= 5 then
			por(cabeca,"Nervura",v(x*.25,.06,.16),cf(c*x*.645,meio+s*y*.49,0)*giro(0,0,a-90),escura,metal)
		end
	end
	por(cabeca,"Pino",v(.24,.24,.24),cf(0,meio+y*.53,0),cobre,metal,"oval")
	-- Remendo torto, preso com rebites.
	local canto = cf(x*.36,meio+y*.27,-z*.37)*giro(0,-44,0)*giro(42,0,14)
	por(cabeca,"Remendo",v(.44,.36,.07),canto,remendo,corroido)
	for _, a in {-1,1} do
		for _, b in {-1,1} do por(cabeca,"Rebite",v(.07,.07,.07),canto*cf(a*.16,b*.12,-.04),cobre,metal,"oval") end
	end
	-- Aro da testa em dezesseis trechos curtos.
	for i = 0, 15 do
		local a = math.rad(i*22.5)
		local aqui = cf(math.sin(a)*x*.63,base,-math.cos(a)*z*.65)*giro(0,-i*22.5,0)
		por(cabeca,"Aro",v(x*.27,.2,.09),aqui,cobre,metal)
		if i%2 == 0 then por(cabeca,"Rebite",v(.08,.08,.08),aqui*cf(0,0,-.05),escura,metal,"oval") end
	end
	por(cabeca,"Nasal",v(.18,y*.42,.09),cf(0,base-y*.2,-z*.66),chapa,metal)
	por(cabeca,"Fio do nasal",v(.06,y*.42,.05),cf(0,base-y*.2,-z*.66-.06),cobre,metal)
	for _, lado in {-1,1} do
		por(cabeca,"Face",v(.08,y*.5,z*.36),cf(lado*x*.61,base-y*.3,-z*.06),chapa,metal)
		por(cabeca,"Barra da face",v(.1,.09,z*.38),cf(lado*x*.61,base-y*.54,-z*.06),cobre,metal)
	end
end

-- Calças de couro com joelheiras redondas e tiras enroladas na canela.
local function calcas(por: any, coxa: BasePart, canela: BasePart, lado: number)
	local a, b, pele = coxa.Size, canela.Size, Enum.Material.Leather
	local claro, medio, escuro, bronze = rgb(104,72,48), rgb(80,54,38), rgb(46,32,26), rgb(140,104,60)
	por(coxa,"Couro",v(a.X+.07,a.Y*.98,a.Z+.07),cf(),medio,pele)
	-- Tira de reforço só por fora, costurada de cima a baixo.
	por(coxa,"Reforço",v(.09,a.Y*.94,a.Z*.62),cf(lado*(a.X/2+.05),0,0),claro,pele)
	for n = -2, 2 do por(coxa,"Ponto",v(.05,.08,.06),cf(lado*(a.X/2+.1),n*a.Y*.18,-a.Z*.24),bronze,metal) end
	por(coxa,"Correia",v(a.X+.13,.13,a.Z+.13),cf(0,a.Y*.12,0)*giro(0,0,lado*7),escuro,pele)
	por(canela,"Couro",v(b.X+.06,b.Y*.78,b.Z+.06),cf(0,b.Y*.11,0),medio,pele)
	por(canela,"Joelheira",v(b.X*.62,b.Y*.27,.12),cf(lado*.04,b.Y*.35,-b.Z/2-.06),claro,pele)
	por(canela,"Correia do joelho",v(b.X+.1,.09,b.Z+.1),cf(0,b.Y*.35,0),escuro,pele)
	-- Costura escura por dentro, para separar uma perna da outra.
	por(coxa,"Entreperna",v(.13,a.Y,.06),cf(-lado*(a.X/2-.05),0,-a.Z/2-.05),escuro,pele)
	por(canela,"Entreperna",v(.13,b.Y*.8,.06),cf(-lado*(b.X/2-.05),b.Y*.1,-b.Z/2-.05),escuro,pele)
	-- Faixas cruzadas na canela.
	for n = 0, 2 do
		por(canela,"Faixa",v(b.X+.1,.11,b.Z+.1),cf(0,b.Y*(.1-n*.13),0)*giro(0,0,if n%2==0 then 9 else -9),escuro,pele)
	end
end

function Trajes.capacete(modelo: Model, item: string?)
	local anterior = modelo:FindFirstChild("Capacete da Vigília")
	if anterior then anterior:Destroy() end
	local cabeca = membro(modelo,"Head","Head")
	local cobre = item == "elmo_remendado" and cabeca ~= nil
	-- O cabelo que atravessaria o elmo é escondido por Aparencia.vestir, chamada em seguida.
	if not cobre or not cabeca then return end
	local grupo = Instance.new("Model")
	grupo.Name = "Capacete da Vigília"
	elmo(oficina(grupo),cabeca)
	grupo.Parent = modelo
end

function Trajes.calcas(modelo: Model, item: string?)
	local anterior = modelo:FindFirstChild("Calças da Vigília")
	if anterior then anterior:Destroy() end
	if item ~= "calcas_couro" then return end
	local grupo = Instance.new("Model")
	grupo.Name = "Calças da Vigília"
	for n, lado in {"Left","Right"} do
		local coxa, canela = modelo:FindFirstChild(lado.."UpperLeg"), modelo:FindFirstChild(lado.."LowerLeg")
		if coxa and canela and coxa:IsA("BasePart") and canela:IsA("BasePart") then
			calcas(oficina(grupo),coxa,canela,if n == 1 then -1 else 1)
		end
	end
	grupo.Parent = modelo
end

-- Cópia menor da carga, presa às costas de quem a leva.
function Trajes.carregar(modelo: Model, carga: Model?)
	local anterior = modelo:FindFirstChild("Carga nas costas")
	if anterior then anterior:Destroy() end
	local tronco = membro(modelo,"UpperTorso","Torso")
	if not carga or not tronco then return end
	local copia = carga:Clone()
	copia.Name = "Carga nas costas"
	for _, etiqueta in copia:GetTags() do copia:RemoveTag(etiqueta) end
	for _, d in copia:GetDescendants() do
		if d:IsA("ProximityPrompt") then d:Destroy() end
	end
	copia:ScaleTo(copia:GetScale()*.6)
	local _, tamanho = copia:GetBoundingBox()
	copia:PivotTo(tronco.CFrame*cf(0,.1,tronco.Size.Z/2+.3+tamanho.Z/2))
	for _, d in copia:GetDescendants() do
		if not d:IsA("BasePart") then continue end
		d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, true
		solda(tronco,d)
		d.Anchored = false
	end
	copia.Parent = modelo
end

-- Cópia parada da peça, para o cliente mostrar nas cartas e no inventário.
function Trajes.vitrine(tipo: string, item: string?): Model
	local modelo = Instance.new("Model")
	modelo.Name = tipo
	local cabo = Instance.new("Part")
	cabo.Name, cabo.Size, cabo.Transparency, cabo.CFrame = "Eixo da pega", v(.2,.2,.2), 1, cf()
	cabo.Parent = modelo
	modelo.PrimaryPart = cabo
	if tipo == "Arco" then
		arco(modelo, cabo)
	elseif tipo == "Colete" then
		cabo.Size = v(2,1.7,1)
		colete(oficina(modelo), cabo)
	elseif tipo == "Elmo" then
		cabo.Size = v(1.2,1.2,1.2)
		elmo(oficina(modelo), cabo)
	elseif tipo == "Calças" then
		-- Moldes das pernas, só para medir. Somem no fim.
		local por = oficina(modelo)
		for _, lado in {-1,1} do
			local coxa = por(cabo,"Molde",v(.84,1.35,.84),cf(lado*.55,.66,0)*giro(0,0,lado*4),sola,pano)
			local canela = por(cabo,"Molde",v(.78,1.5,.78),cf(lado*.65,-.66,0)*giro(0,0,lado*4),sola,pano)
			coxa.Transparency, canela.Transparency = 1, 1
			calcas(por,coxa,canela,lado)
		end
		por(cabo,"Cós",v(1.98,.34,.98),cf(0,1.36,0),rgb(50,35,28),Enum.Material.Leather)
		por(cabo,"Fivela do cós",v(.36,.28,.08),cf(0,1.36,-.52),rgb(150,112,62),metal)
	else
		local molde = item and malhas[item] or tipo
		for _, parte in (armas:FindFirstChild(molde) :: Instance):GetChildren() do
			colocar(modelo, molde, parte.Name, cabo, cf())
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
