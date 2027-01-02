--!strict
-- Luzes de conquista: coluna, raios de sol, anéis, espirais, relâmpagos e clarão de tela.
-- Usadas pelo baú e pela subida de nível. Só apresentação no cliente.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local Brilhos = {}
-- claro no miolo, cor no corpo e fundo nas pontas.
export type Tom = { claro: Color3, cor: Color3, fundo: Color3 }

local ESTRELA = "rbxasset://textures/glow.png"
local ANEL = "rbxasset://textures/particles/forcefield_vortex_main.dds"
local ONDA = "rbxasset://textures/particles/explosion01_shockwave_main.dds"
local FAISCA = "rbxasset://textures/particles/sparkles_main.dds"

local pasta = Instance.new("Folder")
pasta.Name = "Brilhos"
pasta.Parent = workspace

local function base(posicao: Vector3, vida: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.Position = 1, Vector3.one * 0.1, posicao
	p.Parent = pasta
	Debris:AddItem(p, vida)
	return p
end

local function chaves(...: number): NumberSequence
	local v, lista = { ... }, {}
	for i = 1, #v, 2 do table.insert(lista, NumberSequenceKeypoint.new(v[i], v[i + 1])) end
	return NumberSequence.new(lista)
end
local function degrade(tom: Tom): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, tom.claro), ColorSequenceKeypoint.new(0.35, tom.cor), ColorSequenceKeypoint.new(1, tom.fundo),
	})
end

local function emissor(origem: Instance, textura: string, cor: ColorSequence): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission, e.LightInfluence, e.Rate = textura, cor, 1, 0, 0
	e.Parent = origem
	return e
end

local function feixe(a: Attachment, b: Attachment, cor: ColorSequence, w0: number, w1: number, t: NumberSequence): Beam
	local f = Instance.new("Beam")
	f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments = a, b, true, 4
	f.Color, f.Width0, f.Width1, f.Transparency = cor, w0, w1, t
	f.LightEmission, f.LightInfluence = 1, 0
	f.Parent = a
	return f
end

-- Roda por quadro até o fim do tempo ou até a origem sumir.
local function durante(origem: Instance, tempo: number, passo: (t: number) -> ())
	task.spawn(function()
		local inicio = os.clock()
		while origem.Parent do
			local t = os.clock() - inicio
			if t > tempo then break end
			passo(t)
			RunService.PreRender:Wait()
		end
		if origem.Parent then origem:Destroy() end
	end)
end
-- Entra rápido, fica e some no último trecho.
local function presenca(t: number, tempo: number, entrada: number, saida: number): number
	return math.clamp(t / entrada, 0, 1) * math.clamp((tempo - t) / saida, 0, 1)
end

-- Coluna de luz com bordas macias: muitas camadas fracas que se somam no centro.
-- O miolo claro dura só o golpe inicial, para não cobrir quem está dentro da luz.
local CAMADAS: { { number } } = {}
for i = 1, 14 do CAMADAS[i] = { 1 - (i - 1) / 14 * 0.92, 0.975 - 0.0032 * i } end
local CORPO = #CAMADAS
table.insert(CAMADAS, { 0.13, 0.6 })
table.insert(CAMADAS, { 0.055, 0.1 })
-- Cor de cada grau de classe, do segundo em diante: cobre, aço, rubi e ouro.
Brilhos.graus = {
	[2] = { claro = Color3.fromRGB(255, 232, 210), cor = Color3.fromRGB(232, 146, 84), fundo = Color3.fromRGB(150, 66, 28) },
	[3] = { claro = Color3.fromRGB(232, 246, 255), cor = Color3.fromRGB(128, 190, 255), fundo = Color3.fromRGB(44, 84, 190) },
	[4] = { claro = Color3.fromRGB(255, 220, 224), cor = Color3.fromRGB(255, 78, 96), fundo = Color3.fromRGB(160, 16, 52) },
	[5] = { claro = Color3.fromRGB(255, 248, 220), cor = Color3.fromRGB(255, 196, 76), fundo = Color3.fromRGB(206, 104, 20) },
} :: { [number]: Tom }

function Brilhos.coluna(posicao: Vector3, tom: Tom, altura: number, largura: number, tempo: number)
	local p = base(posicao, tempo + 1)
	local pe, topo = Instance.new("Attachment"), Instance.new("Attachment")
	pe.Parent, topo.Parent = p, p
	local feixes: { Beam } = {}
	for i, c in CAMADAS do
		local cor = if i > CORPO then ColorSequence.new(tom.claro, tom.cor) else ColorSequence.new(tom.cor, tom.fundo)
		feixes[i] = feixe(pe, topo, cor, 0, 0, NumberSequence.new(1))
	end
	durante(p, tempo, function(t)
		local cresce = TweenService:GetValue(math.min(1, t / 0.35), Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local forca = presenca(t, tempo, 0.08, tempo * 0.45)
		-- Abre num golpe e depois respira devagar.
		local abre = 1 + 0.9 * math.exp(-t * 6) + 0.06 * math.sin(t * 5)
		topo.Position = Vector3.new(0, 0.1 + altura * cresce, 0)
		for i, f in feixes do
			local brilho = if i > CORPO then forca * math.clamp(1.5 - t / 0.55, 0, 1) else forca
			local w, a = CAMADAS[i][1] * largura * abre * (0.35 + 0.65 * forca), 1 - (1 - CAMADAS[i][2]) * brilho
			f.Width0, f.Width1 = w, w * 0.8
			f.Transparency = chaves(0, a, 0.45, a + (1 - a) * 0.25, 1, 1)
		end
	end)
end

-- Raios que abrem do centro e giram devagar atrás da peça, sempre de frente para a câmera.
function Brilhos.raios(posicao: Vector3, tom: Tom, quantos: number, alcance: number, tempo: number)
	local p = base(posicao, tempo + 1)
	local lista = {}
	for i = 1, quantos do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = p, p
		local longo = i % 2 == 0
		local f = feixe(a, b, ColorSequence.new(tom.claro, tom.cor), 0.05, 1, NumberSequence.new(1))
		lista[i] = { a = a, b = b, f = f, angulo = i / quantos * math.pi * 2, longo = longo }
	end
	durante(p, tempo, function(t)
		local camera = workspace.CurrentCamera
		local forca = presenca(t, tempo, 0.35, 0.9)
		local q = camera.CFrame
		p.CFrame = CFrame.new(posicao + q.LookVector * 0.9) * q.Rotation
		for _, r in lista do
			local ang = r.angulo + t * (if r.longo then 0.32 else -0.22)
			local d = Vector3.new(math.cos(ang), math.sin(ang), 0)
			local pulso = 1 + 0.12 * math.sin(t * 3 + r.angulo * 5)
			local compr = alcance * (if r.longo then 1 else 0.68) * pulso * (0.4 + 0.6 * forca)
			r.a.Position, r.b.Position = d * 0.25, d * compr
			r.f.Width1 = compr * (if r.longo then 0.2 else 0.32)
			local alfa = 1 - (if r.longo then 0.5 else 0.3) * forca
			r.f.Transparency = chaves(0, alfa, 0.5, alfa + (1 - alfa) * 0.45, 1, 1)
		end
	end)
end

-- Estrela de luz atrás da peça, com centelhas finas em volta.
function Brilhos.halo(posicao: Vector3, tom: Tom, tamanho: number, tempo: number)
	local p = base(posicao, tempo + 1.5)
	local e = emissor(p, ESTRELA, ColorSequence.new(tom.cor))
	e.Size, e.Transparency = chaves(0, tamanho * 0.7, 0.5, tamanho, 1, tamanho * 0.8), chaves(0, 1, 0.25, 0.45, 0.7, 0.55, 1, 1)
	e.Lifetime, e.Speed, e.Rotation, e.RotSpeed = NumberRange.new(1.2), NumberRange.new(0), NumberRange.new(0, 360), NumberRange.new(-28, 28)
	e.ZOffset, e.LockedToPart, e.Rate = -1.2, true, 3
	e:Emit(2)
	local c = emissor(p, FAISCA, degrade(tom))
	c.Size, c.Lifetime, c.Speed = chaves(0, 0, 0.3, 0.42, 1, 0), NumberRange.new(0.5, 1.1), NumberRange.new(0.3, 1.2)
	c.SpreadAngle, c.Rotation, c.RotSpeed = Vector2.new(180, 180), NumberRange.new(0, 360), NumberRange.new(-90, 90)
	p.Size = Vector3.one * tamanho * 0.45
	c.Shape, c.Rate = Enum.ParticleEmitterShape.Sphere, 5 + tamanho * 2
	task.delay(math.max(0, tempo - 0.9), function() e.Enabled, c.Enabled = false, false end)
end

-- Ondas no chão e, se for especial, um círculo mágico que gira sob o baú.
function Brilhos.aneis(posicao: Vector3, tom: Tom, tamanho: number, quantos: number, circulo: number?)
	local p = base(posicao, (circulo or 0) + 3)
	local onda = emissor(p, ONDA, ColorSequence.new(tom.claro, tom.cor))
	onda.Orientation, onda.EmissionDirection = Enum.ParticleOrientation.VelocityPerpendicular, Enum.NormalId.Top
	onda.Speed, onda.Lifetime = NumberRange.new(0.02), NumberRange.new(0.75)
	onda.Size, onda.Transparency = chaves(0, 0.5, 0.5, tamanho * 0.8, 1, tamanho), chaves(0, 0, 0.5, 0.35, 1, 1)
	for i = 0, quantos - 1 do
		task.delay(i * 0.14, function() if onda.Parent then onda:Emit(2) end end)
	end
	if circulo then
		local a = emissor(p, ANEL, ColorSequence.new(tom.cor))
		a.Orientation, a.EmissionDirection = Enum.ParticleOrientation.VelocityPerpendicular, Enum.NormalId.Top
		a.Speed, a.Lifetime = NumberRange.new(0.01), NumberRange.new(circulo)
		a.Size, a.Transparency = chaves(0, 0.5, 0.1, tamanho * 0.85, 1, tamanho), chaves(0, 1, 0.08, 0.1, 0.75, 0.3, 1, 1)
		a.RotSpeed, a.Rotation = NumberRange.new(40), NumberRange.new(0, 360)
		a:Emit(2)
		a.RotSpeed = NumberRange.new(-28)
		a:Emit(1)
	end
end

-- Fitas de luz que sobem em espiral e ficam girando em volta da peça.
function Brilhos.espirais(posicao: Vector3, tom: Tom, quantas: number, raio: number, altura: number, tempo: number)
	for i = 1, quantas do
		local p = base(posicao, tempo + 1.5)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, 0.13, 0), Vector3.new(0, -0.13, 0)
		a.Parent, b.Parent = p, p
		local fita = Instance.new("Trail")
		fita.Attachment0, fita.Attachment1, fita.FaceCamera, fita.Lifetime = a, b, true, 0.6
		fita.Color, fita.Transparency, fita.WidthScale = degrade(tom), chaves(0, 0, 0.5, 0.35, 1, 1), chaves(0, 1, 1, 0)
		fita.LightEmission, fita.LightInfluence, fita.MinLength = 1, 0, 0.03
		fita.Parent = p
		local ponta = emissor(p, FAISCA, ColorSequence.new(tom.claro, tom.cor))
		ponta.Size, ponta.Lifetime, ponta.Speed, ponta.Rate = chaves(0, 0.6, 1, 0), NumberRange.new(0.12, 0.3), NumberRange.new(0, 0.6), 34
		local fase = i / quantas * math.pi * 2
		durante(p, tempo, function(t)
			local sobe = TweenService:GetValue(math.min(1, t / 1.1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local fim = math.clamp((tempo - t) / 0.6, 0, 1)
			local ang = fase + t * (7.5 - 3.6 * sobe)
			local r = raio * (1.35 - 0.35 * sobe) * fim
			local y = altura * sobe + math.sin(t * 2.2 + fase) * 0.75 * sobe
			p.Position = posicao + Vector3.new(math.cos(ang) * r, y, math.sin(ang) * r)
		end)
	end
end

-- Centelhas em leque para cima e, com chuva, brasas que continuam subindo.
function Brilhos.centelhas(posicao: Vector3, tom: Tom, quantas: number, forca: number, chuva: number?)
	local p = base(posicao, (chuva or 0) + 3)
	local e = emissor(p, FAISCA, degrade(tom))
	e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Top, Vector2.new(48, 48)
	e.Speed, e.Lifetime, e.Drag = NumberRange.new(9 * forca, 24 * forca), NumberRange.new(0.5, 1.3), 2.2
	e.Acceleration, e.Size = Vector3.new(0, -16, 0), chaves(0, 0.55, 0.6, 0.3, 1, 0)
	e.RotSpeed = NumberRange.new(-180, 180)
	e:Emit(quantas)
	if chuva then
		local b = emissor(p, FAISCA, degrade(tom))
		p.Size = Vector3.new(2.6, 0.1, 2.6)
		b.EmissionDirection, b.SpreadAngle, b.Speed = Enum.NormalId.Top, Vector2.new(14, 14), NumberRange.new(1.4, 4)
		b.Lifetime, b.Size, b.Rate = NumberRange.new(1, 2), chaves(0, 0, 0.2, 0.32, 1, 0), 26
		b.Shape = Enum.ParticleEmitterShape.Box
		task.delay(chuva, function() b.Enabled = false end)
	end
end

-- Energia puxada para dentro antes da explosão.
function Brilhos.carregar(posicao: Vector3, tom: Tom, raio: number, tempo: number)
	local p = base(posicao, tempo + 1)
	p.Size = Vector3.one * raio * 2
	local e = emissor(p, FAISCA, degrade(tom))
	e.Shape, e.ShapeInOut, e.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeInOut.Inward, Enum.ParticleEmitterShapeStyle.Surface
	e.Lifetime, e.Speed = NumberRange.new(0.32), NumberRange.new(raio / 0.36)
	e.Size, e.Transparency, e.Rate = chaves(0, 0.15, 0.6, 0.4, 1, 0.1), chaves(0, 1, 0.3, 0.1, 1, 0.2), 90
	local g = emissor(p, ESTRELA, ColorSequence.new(tom.cor))
	local centro = base(posicao, tempo + 1)
	g.Parent = centro
	g.Size, g.Transparency, g.Lifetime = chaves(0, 0.4, 1, raio * 1.6), chaves(0, 0.7, 1, 0.1), NumberRange.new(tempo)
	g.Speed, g.RotSpeed = NumberRange.new(0), NumberRange.new(150)
	g:Emit(2)
	task.delay(tempo - 0.15, function() e.Enabled = false end)
end

-- Relâmpago quebrado entre dois pontos, com miolo claro, brilho em volta e galhos.
local function tracar(de: Vector3, para: Vector3, tom: Tom, grossura: number, vida: number, trechos: number, galhos: number)
	local p = base(Vector3.zero, vida + 0.3)
	p.CFrame = CFrame.identity
	local d = para - de
	local lado = d:Cross(if math.abs(d.Unit.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
	local outro = d:Cross(lado).Unit
	local pontos: { Attachment } = {}
	for i = 0, trechos do
		local t = i / trechos
		local desvio = d.Magnitude * 0.075 * math.sin(math.pi * math.min(1, t * 1.15 + 0.08))
		if i == trechos then desvio = 0 end
		local a = Instance.new("Attachment")
		a.Position = de + d * t + lado * (math.random() * 2 - 1) * desvio + outro * (math.random() * 2 - 1) * desvio
		a.Parent = p
		pontos[i + 1] = a
	end
	local feixes = {}
	for i = 1, trechos do
		for n, c in { { 9, 0.86 }, { 3.6, 0.6 }, { 1, 0 } } do
			local cor = ColorSequence.new(if n == 3 then tom.claro else tom.cor)
			table.insert(feixes, { feixe(pontos[i], pontos[i + 1], cor, grossura * c[1], grossura * c[1], NumberSequence.new(c[2])), c[2] })
		end
	end
	durante(p, vida, function(t)
		local forca = (1 - t / vida) * (if math.random() < 0.2 then 0.45 else 1)
		for _, f in feixes do f[1].Transparency = NumberSequence.new(1 - (1 - f[2]) * forca) end
	end)
	for _ = 1, galhos do
		local de2 = pontos[math.random(2, math.max(2, trechos - 2))].Position
		local rumo = (d.Unit + lado * (math.random() * 2 - 1) * 1.3 + outro * (math.random() * 2 - 1) * 1.3).Unit
		tracar(de2, de2 + rumo * d.Magnitude * (0.16 + math.random() * 0.12), tom, grossura * 0.45, vida * 0.7, 4, 0)
	end
end
function Brilhos.relampago(de: Vector3, para: Vector3, tom: Tom, grossura: number, golpes: number)
	if GuiService.ReducedMotionEnabled then golpes = 1 end
	for n = 0, golpes - 1 do
		task.delay(n * 0.09, tracar, de, para, tom, grossura * (if n == 0 then 1 else 0.7), 0.26, 9, if n == 0 then 3 else 1)
	end
end

-- Clarão curto na tela. Um só por conquista; quem reduz movimentos não o vê.
local clarao = Instance.new("ColorCorrectionEffect")
clarao.Name, clarao.Enabled = "ClaraoDaConquista", false
clarao.Parent = Lighting
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local bloomNormal = if bloom then bloom.Intensity else 0
local vez = 0
function Brilhos.escurecer(forca: number, tempo: number)
	if GuiService.ReducedMotionEnabled then return end
	vez += 1
	clarao.TintColor, clarao.Brightness, clarao.Saturation, clarao.Enabled = Color3.new(1, 1, 1), 0, 0, true
	TweenService:Create(clarao, TweenInfo.new(tempo), { Brightness = -forca }):Play()
	local minha = vez
	-- Se o clarão não vier, a tela volta sozinha.
	task.delay(tempo + 1, function() if vez == minha then clarao.Enabled = false end end)
end
function Brilhos.clarao(tom: Tom, forca: number, tempo: number)
	if GuiService.ReducedMotionEnabled then return end
	forca *= Ajustes.clarao()
	vez += 1
	local minha = vez
	local saida = TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	clarao.TintColor, clarao.Brightness, clarao.Enabled = Color3.new(1, 1, 1):Lerp(tom.cor, 0.35), forca, true
	TweenService:Create(clarao, saida, { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	if bloom then
		bloom.Intensity = bloomNormal + forca * 2.2
		TweenService:Create(bloom, saida, { Intensity = bloomNormal }):Play()
	end
	task.delay(tempo + 0.05, function() if vez == minha then clarao.Enabled = false end end)
end

function Brilhos.lampada(posicao: Vector3, cor: Color3, alcance: number, brilho: number, tempo: number)
	local p = base(posicao, tempo + 0.5)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = cor, alcance, 0, false
	l.Parent = p
	durante(p, tempo, function(t) l.Brightness = brilho * presenca(t, tempo, 0.12, 1) * (1 + 1.6 * math.exp(-t * 5)) end)
end

return Brilhos
