--!strict
-- Pega das armas, tiro com arco, esquiva e rolamento. Só apresentação: distância,
-- fôlego, dano e invulnerabilidade continuam decididos no servidor.
-- Eixos do personagem: X direita, Y cima, -Z frente. Ângulos em graus.
local Postura = {}

export type Pose = { [string]: CFrame }
export type Medidas = {
	perna: number, tornozelo: number, tronco: number,
	ombro: Vector3, cotovelo: Vector3, antebraco: number,
}

local X, Y = Vector3.xAxis, Vector3.yAxis
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- Sobe de a até b e desce de c até d.
local function pulso(t: number, a: number, b: number, c: number, d: number): number
	return suave((t - a) / (b - a)) * (1 - suave((t - c) / (d - c)))
end
local function base(eixoY: Vector3, x: Vector3): CFrame
	local y = eixoY.Unit
	local lado = x - y * x:Dot(y)
	if lado.Magnitude < 0.01 then lado = Vector3.zAxis - y * y.Z end
	return CFrame.fromMatrix(Vector3.zero, lado.Unit, y)
end

-- PEGA. "Arma" é a rotação da arma vista da mão reta com o antebraço. O pulso dobra
-- até o limite e só o que falta gira o cabo dentro da mão.
local LIMITE_DO_PULSO = math.rad(48)
local MONTAGEM, FIO = giro(-68, 0, -14), giro(0, 90, 0)
Postura.MONTAGEM = MONTAGEM

-- Converte as poses de golpe, escritas para o cabo inclinado, para a pega fechada.
function Postura.daLamina(punho: CFrame): CFrame
	return MONTAGEM * punho.Rotation * FIO
end

function Postura.empunhar(arma: CFrame, montagem: CFrame, temPulso: boolean): (CFrame, CFrame)
	local fixa = montagem.Rotation
	local pulso = CFrame.identity
	if temPulso then
		local falta = arma * fixa:Inverse()
		local _, angulo = falta:ToAxisAngle()
		pulso = CFrame.identity:Lerp(falta, if angulo > LIMITE_DO_PULSO then LIMITE_DO_PULSO / angulo else 1)
	end
	return pulso, fixa:Inverse() * pulso:Inverse() * arma
end

-- Lâmina à frente, na pega neutra. Positivo levanta a ponta e negativo abaixa.
local function lamina(levantar: number, abrir: number): CFrame
	return giro(0, 0, abrir) * giro(-90 + levantar, 0, 0) * FIO
end
local function arcoSolto(levantar: number, abrir: number): CFrame
	return giro(0, 0, abrir) * giro(-90 + levantar, 0, 0)
end

-- Deixa a haste do cajado numa direção do corpo, seja qual for a posição do braço.
function Postura.firmar(d: Pose, tronco: CFrame, haste: CFrame)
	d.Arma = (tronco.Rotation * d.RightShoulder * d.RightElbow):Inverse() * haste
end

-- REPOUSO de cada arma, parado ou em corrida.
function Postura.repouso(tipo: string, escudo: boolean, andando: boolean, inimigo: boolean, agora: number): Pose
	local ar = math.sin(agora * 1.8)
	local d: Pose = {
		Waist = giro(-2 + ar * 0.8, if andando then 0 else -9, 0),
		Neck = giro(ar * -0.5, if andando then 0 else 8, 0),
		LeftShoulder = giro(3 + ar, 0, -7), LeftElbow = giro(20, 0, 0),
	}
	if tipo == "Arco" then
		d.Waist = giro(-2 + ar * 0.8, if andando then 0 else -14, 0)
		d.LeftShoulder, d.LeftElbow = giro((if andando then 6 else 14) + ar, 0, -12), giro(42, 0, 0)
		d.RightShoulder, d.RightElbow = giro(4, 0, 8), giro(24, 0, 0)
		d.Arma = arcoSolto(-4, 14)
		return d
	end
	if tipo == "Cajado" then
		-- Em pé, ao lado do corpo. Correndo, o cristal vai à frente.
		d.RightShoulder, d.RightElbow = giro(18 + ar, 0, 15), giro(if andando then 58 else 70, 0, 0)
		Postura.firmar(d, d.Waist, if andando then giro(-26, 0, -6) else giro(-4, 0, -5))
		return d
	end
	if tipo == "Machado" then
		d.RightShoulder, d.RightElbow = giro(8 + ar, 0, 9), giro(if andando then 48 else 60, 0, 0)
		d.Arma = lamina(2, -10)
	elseif tipo == "Adaga" then
		d.RightShoulder, d.RightElbow = giro(10 + ar, 0, 8), giro(if andando then 50 else 64, 0, 0)
		d.Arma = lamina(-26, 10)
	else
		d.RightShoulder, d.RightElbow = giro((if inimigo then 16 else 6) + ar, 0, 9), giro(if andando then 40 else 54, 0, 0)
		d.Arma = lamina(-22, 6)
	end
	if escudo then
		d.LeftShoulder, d.LeftElbow = giro(14 + ar, 0, -9), giro(if andando then 62 else 72, 0, 0)
	end
	return d
end

-- Guarda com escudo: antebraço atravessado à frente do peito, face para o inimigo.
function Postura.guardarEscudo(): (CFrame, CFrame)
	local face = CFrame.fromMatrix(Vector3.zero, Vector3.zAxis, -X, -Y)
	local dobra = giro(98, 0, 0)
	return giro(30, -18, 0) * face * dobra:Inverse(), dobra
end

-- PERNAS por cinemática inversa: cada pé vai a um ponto do chão e o joelho dobra o necessário.
-- O quadril gira na altura das coxas, por isso o alvo é medido a partir dele.
local function plantar(d: Pose, m: Medidas, alvos: { [string]: Vector3 }, peso: number)
	local quadril = d.Root
	for lado, passo in alvos do
		local q = Vector3.new(if lado == "Right" then 0.5 else -0.5, 0, 0)
		local alvo = quadril:PointToObjectSpace(q + Vector3.new(0, -m.perna, 0) + passo) - q
		local alcance = math.clamp(alvo.Magnitude, m.perna * 0.42, m.perna * 0.995)
		local meio = math.acos(alcance / m.perna)
		local coxa = base(-alvo, X) * CFrame.Angles(meio, 0, 0)
		local joelho = CFrame.Angles(-2 * meio, 0, 0)
		local pe = (quadril.Rotation * coxa * joelho):Inverse()
		for nome, valor in { Hip = coxa, Knee = joelho, Ankle = pe } do
			local chave = lado .. nome
			d[chave] = (d[chave] or CFrame.identity):Lerp(valor, peso)
		end
	end
end

-- Inclina o corpo na direção pedida, sem girar o rosto.
local function inclinar(direcao: Vector3, graus: number): CFrame
	return CFrame.fromAxisAngle(Y:Cross(direcao), math.rad(graus))
end

-- ESQUIVA: impulso, salto rasante inclinado para o lado escolhido e chegada agachada.
-- direcao é unitária e está nos eixos do corpo.
function Postura.esquivar(u: number, direcao: Vector3, m: Medidas, arco: boolean): Pose
	local impulso = pulso(u, 0, 0.12, 0.16, 0.34)
	local voo = pulso(u, 0.06, 0.26, 0.42, 0.62)
	local chegada = pulso(u, 0.44, 0.62, 0.72, 1)
	local recua = math.max(0, direcao.Z)
	local lado = direcao.X
	local tombo = 34 * voo - 15 * chegada
	local quadril = inclinar(direcao, tombo * 0.42)
	local d: Pose = {
		Root = quadril + Vector3.new(0, -0.42 * impulso + 0.14 * voo - 0.62 * chegada, 0),
		Waist = inclinar(direcao, tombo * 0.7) * giro(-16 * chegada - 8 * impulso, -20 * lado * voo, 0),
	}
	d.Neck = CFrame.identity:Lerp((quadril * d.Waist).Rotation:Inverse(), 0.8)
	-- O pé do lado do movimento abre o passo. O outro empurra e fecha depois.
	local frente = if math.abs(lado) > 0.35 then (if lado > 0 then "Right" else "Left") elseif direcao.Z > 0 then "Right" else "Left"
	local tras = if frente == "Right" then "Left" else "Right"
	local alvos = {
		[frente] = direcao * (1.15 * voo + 0.78 * chegada) + Y * 0.42 * voo,
		[tras] = direcao * (-1.05 * voo - 0.5 * chegada - 0.3 * impulso) + Y * 0.34 * voo,
	}
	plantar(d, m, alvos, 1)
	local abre = voo + 0.45 * chegada
	d.RightShoulder = giro(18 + 26 * recua * voo + 16 * chegada, 0, 12 + 42 * abre)
	d.LeftShoulder = giro(14 + 40 * recua * voo + 26 * chegada, 0, -12 - 54 * abre)
	d.RightElbow, d.LeftElbow = giro(58 - 16 * voo, 0, 0), giro(46 + 14 * chegada, 0, 0)
	d.Arma = if arco then arcoSolto(-10, 20 * abre) else lamina(-18, -16 * abre)
	return d
end

-- ROLAMENTO: mergulha, encolhe, dá a volta inteira apoiado nas costas e sai agachado.
-- sentido 1 rola para a frente do corpo e -1 rola para trás.
function Postura.rolar(u: number, sentido: number, m: Medidas, arco: boolean): Pose
	local volta = math.clamp((u - 0.05) / 0.74, 0, 1)
	volta = volta * 0.35 + suave(volta) * 0.65
	local bola = pulso(u, 0, 0.2, 0.66, 0.9)
	local mergulho = pulso(u, 0, 0.1, 0.18, 0.36) * (if sentido > 0 then 1 else 0.3)
	local d: Pose = {
		Root = giro(-360 * volta * sentido, 0, 0),
		Waist = giro(-46 * bola, 0, 5 * bola), Neck = giro(-34 * bola, 0, 0),
		RightShoulder = giro(20 + 72 * bola + 34 * mergulho, 0, 14 + 6 * bola),
		LeftShoulder = giro(16 + 78 * bola + 40 * mergulho, 0, -14 - 4 * bola),
		RightElbow = giro(40 + 52 * bola - 50 * mergulho, 0, 0),
		LeftElbow = giro(34 + 66 * bola - 58 * mergulho, 0, 0),
	}
	for _, lado in { "Right", "Left" } do
		d[lado .. "Hip"] = giro(112 * bola, 0, if lado == "Right" then 7 else -7)
		d[lado .. "Knee"] = giro(-126 * bola, 0, 0)
		d[lado .. "Ankle"] = giro(-18 * bola, 0, 0)
	end
	-- A altura sai do ponto mais baixo do corpo, para a volta rodar sobre o chão sem afundar.
	local baixo = math.huge
	local function encostar(p: Vector3, raio: number) baixo = math.min(baixo, p.Y - raio) end
	local q = d.Root
	local cintura = q * CFrame.new(0, 0.4, 0) * d.Waist
	encostar(q * Vector3.new(0, 0, 0.32), 0.3)
	encostar(q * Vector3.new(0, 0, -0.32), 0.3)
	encostar(cintura * Vector3.new(0, m.tronco * 0.5, 0.25), 0.4)
	encostar(cintura * Vector3.new(0, m.tronco * 0.85, 0.2), 0.42)
	encostar(cintura * Vector3.new(0, m.tronco * 0.85, -0.2), 0.42)
	encostar((cintura * CFrame.new(0, m.tronco, 0) * d.Neck) * Vector3.new(0, 0.6, 0), 0.8)
	local joelho = q * CFrame.new(0.5, 0, 0) * d.RightHip * CFrame.new(0, -m.perna * 0.47, 0) * d.RightKnee
	encostar(joelho.Position, 0.42)
	encostar(joelho * Vector3.new(0, -m.perna * 0.53, 0), m.tornozelo)
	local altura = math.min(0, -baixo - m.perna - m.tornozelo)
	-- Na saída os pés já estão plantados e o corpo só termina de subir.
	local saida = suave((u - 0.68) / 0.16)
	local agachado = -0.85 * (1 - suave((u - 0.78) / 0.22))
	altura += (math.min(agachado, 0) - altura) * saida
	d.Root = d.Root + Vector3.new(0, altura, 0)
	if saida > 0 then
		plantar(d, m, { Right = Vector3.new(0, 0, 0.55 * -agachado), Left = Vector3.new(0, 0, -0.6 * -agachado) }, saida)
	end
	-- Durante a volta a arma fica atravessada, longe do chão e do corpo.
	local atravessada = if arco then giro(0, 0, 82) * giro(0, 90, 0) else giro(0, 0, -82) * FIO
	local pronta = if arco then arcoSolto(-8, 10) else lamina(-20, 0)
	d.Arma = pronta:Lerp(atravessada, bola)
	return d
end

-- ARCO. Alvos medidos do centro do peito, com o corpo de lado para o disparo.
local NO_SOLTO, NO_PUXADO, NO_ALTURA = 0.62, 2.2, 0.55
local EMPUNHADURA = Vector3.new(0.6, 0.3, -2.32)
local MIRA_DO_ARCO = giro(0, 0, -5)
Postura.NO_SOLTO, Postura.NO_ALTURA = NO_SOLTO, NO_ALTURA

-- Quanto a corda está puxada neste instante, medida no eixo do disparo.
function Postura.corda(t: number, contato: number): number
	if t < contato then
		return NO_SOLTO + (NO_PUXADO - NO_SOLTO) * suave((t - 0.15) / (contato - 0.23))
	end
	-- A corda volta vibrando.
	local s = t - contato
	return NO_SOLTO + math.exp(-s * 26) * math.cos(s * 95) * 0.5
end

local function braco(lado: number, tronco: CFrame, alvo: Vector3, dobra: Vector3, m: Medidas): (CFrame, CFrame)
	local ombro = Vector3.new(m.ombro.X * lado, m.ombro.Y, m.ombro.Z)
	local a = Vector3.new(m.cotovelo.X * lado, m.cotovelo.Y, m.cotovelo.Z)
	local rumo = tronco:VectorToObjectSpace(alvo) - ombro
	local l = m.antebraco
	local angulo = math.acos(math.clamp((a:Dot(a) + l * l - rumo:Dot(rumo)) / (2 * l * a.Y), -0.92, 1))
	local mao = a + Vector3.new(0, -l * math.cos(angulo), -l * math.sin(angulo))
	local eixo = tronco:VectorToObjectSpace(dobra)
	return base(rumo, eixo) * base(mao, X):Inverse(), CFrame.Angles(angulo, 0, 0)
end

function Postura.atirar(t: number, contato: number, m: Medidas, correndo: boolean): Pose
	local d: Pose = {}
	local quadril = if correndo then CFrame.identity else giro(0, -24, 0)
	local tronco = giro(0, -58, 0)
	d.Root, d.Waist, d.Neck = quadril, quadril:Inverse() * tronco, giro(0, 50, 0)
	local solto = suave((t - contato) / 0.1)
	d.LeftShoulder, d.LeftElbow = braco(-1, tronco, EMPUNHADURA, X, m)
	d.Arma = (tronco * d.LeftShoulder * d.LeftElbow):Inverse() * MIRA_DO_ARCO
	-- A mão direita leva a flecha à corda, puxa até o rosto e abre para trás ao soltar.
	local no = if t < contato then Postura.corda(t, contato) else NO_PUXADO
	local mao = EMPUNHADURA + MIRA_DO_ARCO * Vector3.new(0, NO_ALTURA, no) + Vector3.new(0.95, 0.1, 0.15) * solto
	d.RightShoulder, d.RightElbow = braco(1, tronco, mao, Vector3.new(0.25, 1, 0), m)
	return d
end

-- CAJADO. Cada magia prepara com o corpo torcido para trás e lança com o passo à frente.
type Conjuro = { tronco: CFrame, direita: CFrame, cotovelo: number, esquerda: CFrame, cotoveloE: number, haste: CFrame }
-- Os braços são dados nos eixos do corpo e a torção do tronco é descontada.
local LANCAR: Conjuro = {
	tronco = giro(-12, 34, 0), direita = giro(92, 0, 4), cotovelo = 8, esquerda = giro(-26, 0, -34), cotoveloE = 34, haste = giro(-66, 0, 0),
}
local PREPARAR: { [string]: Conjuro } = {
	-- Recolhe o cajado junto ao ombro, com a mão livre apontando.
	Feitico = { tronco = giro(7, -38, 0), direita = giro(34, 0, 34), cotovelo = 96, esquerda = giro(82, 0, -6), cotoveloE = 16, haste = giro(26, 0, -14) },
	-- Leva o cajado para trás e para baixo, para varrer de baixo para cima.
	FeiticoForte = { tronco = giro(10, -58, -6), direita = giro(-34, 0, 40), cotovelo = 42, esquerda = giro(96, 0, 10), cotoveloE = 30, haste = giro(62, 0, -34) },
	-- Ergue o cajado acima da cabeça, onde a bola de fogo cresce.
	BolaDeFogo = { tronco = giro(15, -16, 0), direita = giro(158, 0, 12), cotovelo = 26, esquerda = giro(150, 0, -22), cotoveloE = 30, haste = giro(10, 0, 0) },
}
function Postura.conjurar(nome: string, t: number, contato: number, correndo: boolean): Pose
	local a, b = PREPARAR[nome], LANCAR
	-- Prepara, segura um instante e solta de uma vez.
	local arma = suave(t / (contato * 0.55))
	local solta = math.clamp((t - contato + 0.14) / 0.14, 0, 1) ^ 1.7
	local s = math.max(0, t - contato)
	-- O coice levanta o cajado e o corpo cede, depois assenta.
	local coice = math.exp(-s * 7) * math.sin(math.min(s * 16, math.pi)) * (if nome == "Feitico" then 8 else 17)
	-- Enquanto a energia cresce, o corpo treme de leve.
	local tremor = if nome == "Feitico" or t > contato then 0 else math.sin(t * 46) * 1.1 * arma
	local tronco = a.tronco:Lerp(b.tronco, solta) * giro(coice * 0.5 + tremor, 0, 0)
	local quadril = if correndo then CFrame.identity else CFrame.identity:Lerp(tronco, 0.34)
	local d: Pose = { Root = quadril, Waist = quadril:Inverse() * tronco }
	d.Neck = CFrame.identity:Lerp(tronco:Inverse(), 0.88)
	d.RightShoulder = tronco:Inverse() * a.direita:Lerp(b.direita, solta)
	d.LeftShoulder = tronco:Inverse() * a.esquerda:Lerp(b.esquerda, solta)
	d.RightElbow = giro(a.cotovelo + (b.cotovelo - a.cotovelo) * solta, 0, 0)
	d.LeftElbow = giro(a.cotoveloE + (b.cotoveloE - a.cotoveloE) * solta, 0, 0)
	Postura.firmar(d, tronco, giro(coice, 0, 0) * a.haste:Lerp(b.haste, solta))
	return d
end

-- Defesa com o cajado atravessado à frente do peito, seguro pelas duas mãos.
function Postura.guardarCajado(m: Medidas): Pose
	local tronco = giro(-6, 0, 0)
	local haste = giro(-8, 0, 56)
	local mao = Vector3.new(0.5, 0.15, -1.25)
	local d: Pose = { Root = CFrame.identity, Waist = tronco, Neck = giro(4, 0, 0) }
	d.RightShoulder, d.RightElbow = braco(1, tronco, mao, Vector3.new(1, -0.4, 0), m)
	d.LeftShoulder, d.LeftElbow = braco(-1, tronco, mao + haste.UpVector * 1.35, Vector3.new(1, 0.4, 0), m)
	Postura.firmar(d, tronco, haste)
	return d
end

-- Flexão dos braços do arco para a corda manter o comprimento.
function Postura.flexao(no: number): number
	local comprimento = 2.95 - NO_ALTURA
	local y, z = 2.95 - 0.6, 0.62
	local menor, maior = -0.05, 0.9
	for _ = 1, 9 do
		local b = (menor + maior) / 2
		local py = 0.6 + y * math.cos(b) - z * math.sin(b)
		local pz = y * math.sin(b) + z * math.cos(b)
		if (py - NO_ALTURA) ^ 2 + (no - pz) ^ 2 > comprimento * comprimento then menor = b else maior = b end
	end
	return (menor + maior) / 2
end

function Postura.medir(modelo: Model): Medidas?
	local function ponto(parte: string, nome: string): Vector3?
		local p = modelo:FindFirstChild(parte)
		local a = p and p:FindFirstChild(nome)
		return if a and a:IsA("Attachment") then a.Position else nil
	end
	local quadril, joelhoA = ponto("RightUpperLeg", "RightHipRigAttachment"), ponto("RightUpperLeg", "RightKneeRigAttachment")
	local joelhoB, tornozelo = ponto("RightLowerLeg", "RightKneeRigAttachment"), ponto("RightLowerLeg", "RightAnkleRigAttachment")
	local ombro = ponto("UpperTorso", "RightShoulderRigAttachment")
	local cintura, pescoco = ponto("UpperTorso", "WaistRigAttachment"), ponto("UpperTorso", "NeckRigAttachment")
	local ombroB, cotoveloA = ponto("RightUpperArm", "RightShoulderRigAttachment"), ponto("RightUpperArm", "RightElbowRigAttachment")
	local cotoveloB, pulsoA = ponto("RightLowerArm", "RightElbowRigAttachment"), ponto("RightLowerArm", "RightWristRigAttachment")
	local pulsoB, pe = ponto("RightHand", "RightWristRigAttachment"), ponto("RightFoot", "RightAnkleRigAttachment")
	local mao, sola = modelo:FindFirstChild("RightHand"), modelo:FindFirstChild("RightFoot")
	if not (quadril and joelhoA and joelhoB and tornozelo and ombro and cintura and pescoco and ombroB and cotoveloA
		and cotoveloB and pulsoA and pulsoB and pe) then return nil end
	if not mao or not mao:IsA("BasePart") or not sola or not sola:IsA("BasePart") then return nil end
	return {
		perna = (quadril - joelhoA).Magnitude + (joelhoB - tornozelo).Magnitude,
		tornozelo = pe.Y + sola.Size.Y / 2,
		tronco = pescoco.Y - cintura.Y,
		ombro = ombro, cotovelo = cotoveloA - ombroB,
		-- Do cotovelo ao ponto da mão por onde passa o cabo.
		antebraco = cotoveloB.Y - pulsoA.Y + pulsoB.Y + 0.08 * mao.Size.X,
	}
end

return Postura
