--!strict
-- Animações próprias do chefe dos bandidos. Só apresentação: os tempos e o dano vêm do servidor.
-- Eixos do personagem: X direita, Y cima, -Z frente. Ângulos em graus, distâncias em studs.
local Chefe = {}

export type Pose = { [string]: CFrame }
-- u vai de 0 a 1 até o contato e de 1 a 2 na recuperação. "forca" acelera a chegada ao quadro.
type Quadro = { u: number, forca: number, pose: Pose }

local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

type Corpo = {
	corpo: { number }, -- deslocamento x, y, z e giro x, y, z do tronco
	direito: { number }, esquerdo: { number }, arma: { number }, -- ombro x, z e cotovelo
	pernas: { number }, salto: number?, cabeca: { number }?,
}
local function q(u: number, forca: number, c: Corpo): Quadro
	local t, d, e, a = c.corpo, c.direito, c.esquerdo, c.arma
	local rotacao = giro(t[4], t[5], t[6])
	local pescoco = CFrame.identity:Lerp(rotacao:Inverse(), 0.65)
	if c.cabeca then pescoco = giro(c.cabeca[1], c.cabeca[2], 0) end
	return { u = u, forca = forca, pose = {
		Root = CFrame.new(t[1], t[2], t[3]) * rotacao, Neck = pescoco,
		RightShoulder = giro(d[1], 0, d[2]), RightElbow = giro(d[3], 0, 0),
		LeftShoulder = giro(e[1], 0, e[2]), LeftElbow = giro(e[3], 0, 0),
		Punho = giro(a[1], a[2], a[3]),
		RightHip = giro(c.pernas[1], 0, 6), LeftHip = giro(c.pernas[2], 0, -6),
		Salto = CFrame.new(0, c.salto or 0, 0),
	} }
end

-- Fim do primeiro talho e começo da volta: o mesmo quadro, para os dois golpes emendarem.
local aberto: Corpo = { corpo = { .1,-.55,-.35, -12,64,6 }, direito = { 84,-44,14 }, esquerdo = { -34,-48,30 }, arma = { -88,0,10 }, pernas = { -24,30 } }

local clipes: { [string]: { Quadro } } = {
	-- Talho largo, da direita para a esquerda, com o quadril puxando o machado.
	Varrer = {
		q(0, 1, { corpo = { 0,-.2,0, 0,-14,0 }, direito = { 40,30,60 }, esquerdo = { 30,-20,50 }, arma = { -60,0,8 }, pernas = { 8,-10 } }),
		q(.45, 1, { corpo = { 0,-.45,.35, 8,-62,-6 }, direito = { 84,74,46 }, esquerdo = { 66,-6,58 }, arma = { -46,0,12 }, pernas = { -26,24 } }),
		q(.8, 1, { corpo = { 0,-.6,.45, 10,-76,-8 }, direito = { 88,86,54 }, esquerdo = { 74,0,62 }, arma = { -36,0,14 }, pernas = { -30,27 } }),
		q(1, 2.2, { corpo = { 0,-.6,-.5, -15,12,3 }, direito = { 88,8,8 }, esquerdo = { -8,-40,34 }, arma = { -96,0,8 }, pernas = { 32,-24 } }),
		q(1.4, .5, aberto),
		q(2, 1, { corpo = { 0,-.3,0, -4,24,0 }, direito = { 50,-8,60 }, esquerdo = { 10,-24,40 }, arma = { -66,0,8 }, pernas = { 10,-8 } }),
	},
	-- Volta de revés, com um passo à frente.
	Volta = {
		q(0, 1, aberto),
		q(.5, 1, { corpo = { 0,-.6,.2, 4,78,8 }, direito = { 96,-56,40 }, esquerdo = { -40,-56,30 }, arma = { -60,0,4 }, pernas = { 26,-28 } }),
		q(.8, 1, { corpo = { 0,-.7,.3, 7,86,9 }, direito = { 100,-62,50 }, esquerdo = { -46,-60,30 }, arma = { -48,0,2 }, pernas = { 28,-30 } }),
		q(1, 2.2, { corpo = { 0,-.55,-.6, -16,-6,-4 }, direito = { 90,10,6 }, esquerdo = { 24,-50,50 }, arma = { -98,0,8 }, pernas = { -28,32 } }),
		q(1.4, .5, { corpo = { 0,-.5,-.3, -8,-62,-8 }, direito = { 80,84,12 }, esquerdo = { 58,-16,58 }, arma = { -90,0,12 }, pernas = { -24,28 } }),
		q(2, 1, { corpo = { 0,-.2,0, 0,-16,0 }, direito = { 40,30,60 }, esquerdo = { 24,-18,46 }, arma = { -60,0,8 }, pernas = { 8,-10 } }),
	},
	-- Machado acima da cabeça com as duas mãos, um salto curto e a lâmina cravada no chão.
	Rachar = {
		q(0, 1, { corpo = { 0,-.3,0, -6,-10,0 }, direito = { 50,10,60 }, esquerdo = { 50,8,60 }, arma = { -50,0,0 }, pernas = { 10,-12 } }),
		q(.4, 1, { corpo = { 0,-.9,.3, 14,-14,0 }, direito = { 152,-4,64 }, esquerdo = { 150,18,72 }, arma = { -10,0,0 }, pernas = { 26,-30 } }),
		q(.74, 1, { corpo = { 0,-1.1,.45, 26,-12,0 }, direito = { 178,-6,82 }, esquerdo = { 172,20,88 }, arma = { 14,0,0 }, pernas = { 28,-34 } }),
		q(.89, .6, { corpo = { 0,-.2,-.2, 16,-4,0 }, direito = { 174,-6,44 }, esquerdo = { 168,18,50 }, arma = { -18,0,0 }, pernas = { 36,-30 }, salto = 1.9 }),
		q(1, 2, { corpo = { 0,-1.3,-.8, -44,4,0 }, direito = { 68,-8,8 }, esquerdo = { 64,20,14 }, arma = { -84,0,0 }, pernas = { 44,-36 } }),
		q(1.12, .5, { corpo = { 0,-1.6,-.9, -54,5,0 }, direito = { 60,-8,4 }, esquerdo = { 56,20,10 }, arma = { -80,0,0 }, pernas = { 48,-38 } }),
		q(1.6, 1, { corpo = { 0,-1.5,-.8, -50,5,0 }, direito = { 58,-8,10 }, esquerdo = { 52,16,16 }, arma = { -78,0,0 }, pernas = { 46,-38 } }),
		q(2, 1, { corpo = { 0,-.3,0, -8,0,0 }, direito = { 44,14,60 }, esquerdo = { 24,-18,46 }, arma = { -60,0,8 }, pernas = { 10,-10 } }),
	},
	-- Especial: ruge, agacha, salta alto e desce com o punho no chão. Fica preso e depois arranca o braço.
	Soco = {
		q(0, 1, { corpo = { 0,-.3,0, -8,0,0 }, direito = { 40,24,60 }, esquerdo = { 40,-24,60 }, arma = { -60,0,8 }, pernas = { 8,-10 } }),
		q(.2, 1, { corpo = { 0,-.5,.3, 22,0,0 }, direito = { 34,78,44 }, esquerdo = { 34,-78,50 }, arma = { -70,0,8 }, pernas = { 14,-16 }, cabeca = { 26,0 } }),
		q(.4, 1, { corpo = { 0,-.55,.35, 25,3,0 }, direito = { 38,84,50 }, esquerdo = { 38,-84,56 }, arma = { -70,0,8 }, pernas = { 14,-16 }, cabeca = { 30,6 } }),
		q(.62, 1, { corpo = { 0,-1.7,.2, -30,-34,0 }, direito = { 30,50,40 }, esquerdo = { -46,-34,108 }, arma = { -60,0,8 }, pernas = { 40,-34 } }),
		q(.68, 1, { corpo = { 0,-1.8,.2, -32,-36,0 }, direito = { 30,52,40 }, esquerdo = { -50,-34,112 }, arma = { -60,0,8 }, pernas = { 40,-34 } }),
		q(.87, .5, { corpo = { 0,-1,0, 20,-34,0 }, direito = { 70,66,24 }, esquerdo = { 172,-14,74 }, arma = { -70,0,8 }, pernas = { 46,-30 }, salto = 6 }),
		q(1, 2.4, { corpo = { 0,-2,-.7, -56,24,0 }, direito = { -34,64,18 }, esquerdo = { 78,2,2 }, arma = { -80,0,8 }, pernas = { 56,-40 } }),
		q(1.06, .5, { corpo = { 0,-2.3,-.8, -64,28,0 }, direito = { -44,70,14 }, esquerdo = { 84,2,0 }, arma = { -80,0,8 }, pernas = { 58,-42 } }),
		q(1.5, 1, { corpo = { 0,-2.2,-.8, -61,27,0 }, direito = { -38,64,18 }, esquerdo = { 82,2,2 }, arma = { -80,0,8 }, pernas = { 57,-42 } }),
		q(1.72, 1, { corpo = { 0,-1.3,.1, -26,8,0 }, direito = { 20,44,40 }, esquerdo = { 26,-30,74 }, arma = { -66,0,8 }, pernas = { 34,-28 } }),
		q(2, 1, { corpo = { 0,-.3,0, -4,0,0 }, direito = { 30,24,70 }, esquerdo = { 14,-20,40 }, arma = { -60,0,8 }, pernas = { 8,-10 } }),
	},
	-- Entrada na luta: abre os braços, ergue o machado e ruge.
	Rugido = {
		q(0, 1, { corpo = { 0,-.4,-.1, -16,0,0 }, direito = { 30,30,60 }, esquerdo = { 30,-30,60 }, arma = { -60,0,8 }, pernas = { 12,-12 } }),
		q(.5, 1, { corpo = { 0,-1,-.2, -34,-8,0 }, direito = { 20,40,70 }, esquerdo = { 20,-40,80 }, arma = { -60,0,8 }, pernas = { 24,-24 } }),
		q(1, 1.6, { corpo = { 0,-.4,.35, 24,0,0 }, direito = { 158,34,24 }, esquerdo = { 44,-86,54 }, arma = { -30,0,8 }, pernas = { 16,-18 }, cabeca = { 28,-6 } }),
		q(1.2, 1, { corpo = { 0,-.45,.38, 27,4,0 }, direito = { 162,36,20 }, esquerdo = { 46,-90,60 }, arma = { -26,0,8 }, pernas = { 16,-18 }, cabeca = { 31,7 } }),
		q(1.4, 1, { corpo = { 0,-.4,.35, 24,-3,0 }, direito = { 158,34,24 }, esquerdo = { 44,-86,54 }, arma = { -30,0,8 }, pernas = { 16,-18 }, cabeca = { 28,-7 } }),
		q(1.6, 1, { corpo = { 0,-.45,.38, 27,3,0 }, direito = { 162,36,20 }, esquerdo = { 46,-90,60 }, arma = { -26,0,8 }, pernas = { 16,-18 }, cabeca = { 31,5 } }),
		q(2, 1, { corpo = { 0,-.3,0, -4,0,0 }, direito = { 40,24,70 }, esquerdo = { 20,-20,46 }, arma = { -60,0,8 }, pernas = { 8,-10 } }),
	},
}

-- Dois quadros, a mistura entre eles e o peso sobre o repouso. "emendado" evita soltar a pose entre golpes.
function Chefe.amostrar(nome: string, t: number, contato: number, duracao: number, emendado: boolean): (Pose?, Pose, number, number)
	local quadros = clipes[nome]
	if not quadros then return nil, {}, 0, 0 end
	local u = if t < contato then t / contato else 1 + (t - contato) / math.max(0.05, duracao - contato)
	u = math.clamp(u, 0, 2)
	local i = 1
	while i < #quadros - 1 and u >= quadros[i + 1].u do i += 1 end
	local a, b = quadros[i], quadros[i + 1]
	local parte = math.clamp((u - a.u) / (b.u - a.u), 0, 1)
	-- Acima de 1 acelera até o fim; abaixo de 1 chega rápido e freia; 1 é suave.
	local alfa = if b.forca == 1 then suave(parte) else parte ^ b.forca
	local entrada = if emendado then 1 else suave(t / 0.2)
	return a.pose, b.pose, alfa, entrada * suave((duracao - t) / 0.3)
end

local FIO = giro(0, 90, 0)
-- Fase da passada. O contato de cada pé acontece quando ela cruza um múltiplo de pi.
function Chefe.fase(anterior: number, velocidade: number, dt: number): number
	return if velocidade < 1 then anterior else anterior + dt * math.max(4.5, velocidade * 0.62)
end

-- Parado, respira fundo com o machado no ombro. Andando, balança o corpo em passos largos.
function Chefe.repouso(agora: number, fase: number, velocidade: number): Pose
	local ar = math.sin(agora * 1.5)
	local s, c = math.sin(fase), math.cos(fase)
	local andando = velocidade >= 1
	local d: Pose = {
		RightShoulder = giro(22 + ar * 2 + (if andando then s * 6 else 0), 0, 16),
		RightElbow = giro(118 + ar * 2, 0, 0),
		Arma = giro(0, 0, -6) * giro(-78 + ar * 2, 0, 0) * FIO,
	}
	if andando then
		d.Root = CFrame.new(0, -0.22 - 0.16 * math.cos(2 * fase), 0) * giro(-7, 0, 0)
		d.Waist = giro(-5, 11 * s, 5 * c)
		d.Neck = giro(8, -9 * s, -4 * c)
		d.LeftShoulder, d.LeftElbow = giro(-6 + 34 * s, 0, -20), giro(44, 0, 0)
		for indice, lado in { "Right", "Left" } do
			local f = fase + indice * math.pi
			local passada, joelho = 34 * math.sin(f), 14 + 46 * math.max(0, math.cos(f))
			d[lado .. "Hip"] = giro(passada + joelho / 2 + 7, 0, if indice == 1 then 7 else -7)
			d[lado .. "Knee"] = giro(-joelho, 0, 0)
			d[lado .. "Ankle"] = giro(joelho / 2 - passada, 0, 0)
		end
	else
		local olhar = math.sin(agora * 0.45) * 14
		d.Waist = giro(-3 + ar * 2.6, -10, 0)
		d.Neck = giro(2 - ar * 1.6, 10 + olhar, 0)
		d.LeftShoulder, d.LeftElbow = giro(4 + ar * 2, 0, -22 - ar * 2), giro(36 + ar * 3, 0, 0)
		for indice, lado in { "Right", "Left" } do
			local abre = if indice == 1 then 11 else -8
			d[lado .. "Hip"] = giro(abre + 8, 0, if indice == 1 then 9 else -9)
			d[lado .. "Knee"] = giro(-16, 0, 0)
			d[lado .. "Ankle"] = giro(8 - abre, 0, if indice == 1 then -9 else 9)
		end
	end
	return d
end

return Chefe
