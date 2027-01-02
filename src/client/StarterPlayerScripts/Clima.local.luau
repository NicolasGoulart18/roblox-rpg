--!strict
-- Mostra a ventania e a chuva sorteadas no servidor (atributos Clima e Vento do workspace).
-- Usa efeitos próprios e nunca muda Ambient, Exposure ou ClockTime, que a sala do inventário guarda e devolve.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")

type Tempo = { vento: number, chuva: number, folhas: number, cobre: number, densa: number, nevoa: number, escuro: number, apaga: number }
local TEMPOS: { [string]: Tempo } = {
	Calmo = { vento = 0.15, chuva = 0, folhas = 0, cobre = 0, densa = 0, nevoa = 0, escuro = 0, apaga = 0 },
	Ventania = { vento = 1, chuva = 0, folhas = 1, cobre = 0.05, densa = 0.05, nevoa = 0.25, escuro = -0.015, apaga = -0.06 },
	Chuva = { vento = 0.55, chuva = 1, folhas = 0.25, cobre = 0.12, densa = 0.15, nevoa = 0.7, escuro = -0.035, apaga = -0.14 },
}
local TRANSICAO = 7 -- segundos até o tempo mudar de todo

local pasta = Instance.new("Folder")
pasta.Name = "Clima na tela"
pasta.Parent = workspace
local tom = Instance.new("ColorCorrectionEffect")
tom.Name = "Tom do clima"
tom.Parent = Lighting
local ceu = Lighting:FindFirstChildOfClass("Atmosphere")
local nuvens = workspace.Terrain:FindFirstChildOfClass("Clouds")
local nevoaBase = if ceu then ceu.Haze else 0
local cobreBase = if nuvens then nuvens.Cover else 0
local densaBase = if nuvens then nuvens.Density else 0

local function invisivel(tamanho: Vector3): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size = 1, tamanho
	p.Parent = pasta
	return p
end

-- Gotas caem de uma placa acima da câmera. O risco acompanha a velocidade.
local placa = invisivel(Vector3.new(48, 1, 48))
-- Três emissores, porque cada um tem um limite de partículas por segundo.
local gotas: { ParticleEmitter } = {}
for i = 1, 3 do
	local g = Instance.new("ParticleEmitter")
	g.Texture = "rbxasset://textures/particles/smoke_main.dds"
	g.Color = ColorSequence.new(Color3.fromRGB(204, 216, 228))
	g.Size = NumberSequence.new(0.26 + 0.07 * i)
	g.Squash = NumberSequence.new(-4)
	g.Transparency = NumberSequence.new(0.4)
	g.LightInfluence, g.LightEmission = 0.6, 0.2
	g.Orientation = Enum.ParticleOrientation.VelocityParallel
	g.EmissionDirection = Enum.NormalId.Bottom
	g.Lifetime, g.Speed, g.SpreadAngle = NumberRange.new(0.6, 0.72), NumberRange.new(66, 82), Vector2.new(2, 2)
	g.Rate, g.Enabled = 0, false
	g.Parent = placa
	gotas[i] = g
end
-- Respingos no chão em volta do jogador.
local poca = invisivel(Vector3.new(0.1, 0.1, 0.1))
local bico = Instance.new("Attachment")
bico.Parent = poca
local respingo = Instance.new("ParticleEmitter")
respingo.Texture = "rbxasset://textures/particles/smoke_main.dds"
respingo.Color = ColorSequence.new(Color3.fromRGB(206, 218, 226))
respingo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.5) })
respingo.Transparency = NumberSequence.new(0.5, 1)
respingo.LightInfluence = 0.8
respingo.Lifetime, respingo.Speed, respingo.SpreadAngle = NumberRange.new(0.14, 0.24), NumberRange.new(1.5, 3.5), Vector2.new(70, 70)
respingo.Acceleration = Vector3.new(0, -14, 0)
respingo.Rate, respingo.Enabled = 0, false
respingo.Parent = bico

-- Folhas levadas pelo vento, poucas e sempre as mesmas.
type Folha = { parte: Part, posicao: Vector3, semente: number, vida: number }
local folhas: { Folha } = {}
local CORES = { Color3.fromRGB(122, 78, 38), Color3.fromRGB(148, 100, 44), Color3.fromRGB(92, 84, 40), Color3.fromRGB(108, 52, 32) }
for i = 1, 34 do
	local p = invisivel(Vector3.new(0.34, 0.04, 0.22) * (0.8 + math.random() * 0.7))
	p.Color, p.Material = CORES[i % #CORES + 1], Enum.Material.Grass
	folhas[i] = { parte = p, posicao = Vector3.zero, semente = math.random() * 100, vida = 0 }
end

-- Sons de Pro Sound Effects pela Creator Store. Créditos em docs/assets-v03.md.
local saida = Instance.new("AudioDeviceOutput")
saida.Player = jogador
saida.Parent = pasta
local function som(arquivo: string, repete: boolean): AudioPlayer
	local t = Instance.new("AudioPlayer")
	t.Asset, t.Looping, t.Volume = "rbxassetid://" .. arquivo, repete, 0
	local fio = Instance.new("Wire")
	fio.SourceInstance, fio.TargetInstance, fio.Parent = t, saida, t
	t.Parent = pasta
	return t
end
local chuvaSom, ventoSom = som("9120018695", true), som("9112781689", true)
ventoSom.PlaybackSpeed = 1.18
local RAJADAS = { "9120697823", "9120698415", "9120698168" }

local atual: Tempo = table.clone(TEMPOS.Calmo)
local vento = Vector3.new(3, 0, 1)
local rajadaApos, clarearApos, respingarApos, tetoApos = 0, 0, 0, 0
local coberto, abrigo = false, 0

local filtro = RaycastParams.new()
filtro.RespectCanCollide = true
local function semTeto(p: Vector3): boolean
	return workspace:Raycast(p, Vector3.new(0, 60, 0), filtro) == nil
end

-- Clarão ao longe, um só e suave.
local function relampago()
	local claro = Instance.new("ColorCorrectionEffect")
	claro.Brightness, claro.TintColor = 0, Color3.fromRGB(214, 226, 255)
	claro.Parent = Lighting
	local sobe = TweenService:Create(claro, TweenInfo.new(0.12), { Brightness = 0.12 * Ajustes.clarao() })
	sobe:Play()
	sobe.Completed:Once(function() TweenService:Create(claro, TweenInfo.new(0.7), { Brightness = 0 }):Play() end)
	Debris:AddItem(claro, 1.2)
end

RunService.PreRender:Connect(function(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then return end
	local agora = os.clock()
	local nome = workspace:GetAttribute("Clima")
	local alvo = TEMPOS[if typeof(nome) == "string" then nome else "Calmo"] or TEMPOS.Calmo
	local agoraTempo = atual :: any
	for chave, valor in alvo :: any do
		local de = agoraTempo[chave]
		agoraTempo[chave] = de + math.clamp(valor - de, -dt / TRANSICAO, dt / TRANSICAO)
	end
	local pedido = workspace:GetAttribute("Vento")
	if typeof(pedido) == "Vector3" then vento = vento:Lerp(pedido, math.min(1, dt / 3)) end
	-- Rajadas: o vento respira em vez de soprar igual.
	local sopro = vento * (0.7 + 0.5 * math.noise(agora * 0.35, 3))
	workspace.GlobalWind = sopro

	local olho = camera.CFrame.Position
	if agora >= tetoApos then
		tetoApos = agora + 0.25
		filtro.FilterDescendantsInstances = { pasta, jogador.Character :: any }
		coberto = not semTeto(olho)
	end
	abrigo += ((if coberto then 1 else 0) - abrigo) * math.min(1, dt * 4)
	-- Na cena do inventário, longe do mapa, o tempo não aparece.
	local emCena = camera.CameraType ~= Enum.CameraType.Scriptable
	tom.Enabled = emCena
	tom.Brightness, tom.Saturation = atual.escuro, atual.apaga
	-- O menu inicial e o salão têm o ar deles.
	local noMenu = playerGui:GetAttribute("MenuAberto") == true or playerGui:GetAttribute("SalaoAberto") == true
	if ceu and not noMenu then ceu.Haze = nevoaBase + atual.nevoa end
	if nuvens and not noMenu then nuvens.Cover, nuvens.Density = math.min(1, cobreBase + atual.cobre), math.min(1, densaBase + atual.densa) end

	local chove = atual.chuva > 0.02 and emCena
	local leve = Ajustes.ler("graficos") == "leve"
	for _, g in gotas do
		g.Enabled = chove and not coberto
		g.Rate = (if leve then 150 else 420) * atual.chuva
	end
	if chove then
		local frente = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		local inclina = sopro * 0.022
		placa.CFrame = CFrame.new(olho + frente * 16 + Vector3.new(-inclina.X * 26, 27, -inclina.Z * 26))
			* CFrame.Angles(inclina.Z, 0, -inclina.X)
		if agora >= respingarApos then
			respingarApos = agora + 0.045
			for _ = 1, 2 do
				local volta, longe = math.random() * math.pi * 2, 3 + math.random() * 22
				local onde = olho + frente * 12 + Vector3.new(math.cos(volta) * longe, 24, math.sin(volta) * longe)
				local chao = workspace:Raycast(onde, Vector3.new(0, -60, 0), filtro)
				if chao then
					bico.WorldPosition = chao.Position + Vector3.new(0, 0.08, 0)
					respingo:Emit(math.ceil(3 * atual.chuva))
				end
			end
		end
		if atual.chuva > 0.8 and agora >= clarearApos then
			if clarearApos > 0 and not coberto then relampago() end
			clarearApos = agora + 22 + math.random() * 26
		end
	elseif atual.chuva <= 0 then
		clarearApos = 0
	end

	-- Folhas.
	local partes, lugares = {}, {}
	local quantas = if emCena and not leve then math.floor(#folhas * atual.folhas + 0.5) else 0
	for i, folha in folhas do
		if i > quantas then
			folha.parte.Transparency = 1
			folha.vida = 0
			continue
		end
		folha.vida -= dt
		if folha.vida <= 0 then
			folha.vida = 2 + math.random() * 3
			local de = -vento.Unit * (10 + math.random() * 20)
			local lado = vento.Unit:Cross(Vector3.yAxis) * (math.random() * 50 - 25)
			folha.posicao = olho + camera.CFrame.LookVector * 14 * Vector3.new(1, 0, 1) + de + lado + Vector3.new(0, math.random() * 9 - 3, 0)
			folha.parte.Transparency = if semTeto(folha.posicao) then 0 else 1
		end
		local s = agora * 2 + folha.semente
		folha.posicao += (sopro * 0.9 + Vector3.new(math.noise(s, 1) * 9, math.noise(s, 5) * 8 - 0.8, math.noise(s, 9) * 9)) * dt
		table.insert(partes, folha.parte)
		table.insert(lugares, CFrame.new(folha.posicao) * CFrame.Angles(s * 2.3, s * 1.7, s * 3.1))
	end
	if #partes > 0 then workspace:BulkMoveTo(partes, lugares, Enum.BulkMoveMode.FireCFrameChanged) end

	-- Sons, mais baixos debaixo de um teto.
	local abafa = (1 - 0.55 * abrigo) * Ajustes.som("ambiente")
	chuvaSom.Volume = 0.75 * math.clamp(atual.chuva, 0, 1) * abafa
	ventoSom.Volume = 0.6 * math.max(0, atual.vento - 0.15) * abafa
	for _, t in { chuvaSom, ventoSom } do
		if t.Volume > 0.004 and not t.IsPlaying then t:Play() elseif t.Volume <= 0.004 and t.IsPlaying then t:Stop() end
	end
	if atual.vento > 0.5 and agora >= rajadaApos then
		if rajadaApos > 0 then
			local rajada = som(RAJADAS[math.random(#RAJADAS)], false)
			rajada.Volume = 0.4 * atual.vento * abafa
			rajada:Play()
			Debris:AddItem(rajada, 8)
		end
		rajadaApos = agora + 6 + math.random() * 9
	end
end)
