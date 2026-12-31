--!strict
-- A chama do farol: brasa fraca por padrão. Acesa, sobe alta e dois fachos de luz varrem a ilha.
-- O servidor diz até quando ela brilha, no atributo AcesaAte. Aqui é só apresentação.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local VOLTA = 16 -- segundos para o facho dar uma volta
local ALCANCE = 230
local BEIRA = 14 -- o facho começa fora da varanda, para não ofuscar quem está nela
local COR = Color3.fromRGB(255, 196, 110)

-- Cada facho são várias faixas, da mais larga à mais fina, para a borda sumir aos poucos.
local FAIXAS = { { 1, 0.975 }, { 0.74, 0.96 }, { 0.48, 0.92 }, { 0.24, 0.87 } }

type Facho = { inicio: Attachment, fim: Attachment, faixas: { Beam } }
local function facho(chama: BasePart): Facho
	local inicio, fim = Instance.new("Attachment"), Instance.new("Attachment")
	inicio.Name, fim.Name = "Inicio do facho", "Fim do facho"
	inicio.Parent, fim.Parent = chama, chama
	local faixas: { Beam } = {}
	for i, f in FAIXAS do
		local luz = Instance.new("Beam")
		luz.Name = "Facho"
		luz.Attachment0, luz.Attachment1 = inicio, fim
		luz.Color = ColorSequence.new(COR)
		luz.LightEmission, luz.LightInfluence = 1, 0
		luz.Width0, luz.Width1 = 1.4 * f[1], 30 * f[1]
		luz.Segments, luz.FaceCamera = 1, true
		luz.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, f[2] - 0.12),
			NumberSequenceKeypoint.new(0.4, f[2]),
			NumberSequenceKeypoint.new(1, 1),
		})
		luz.Enabled = false
		luz.Parent = chama
		faixas[i] = luz
	end
	return { inicio = inicio, fim = fim, faixas = faixas }
end

local function cuidar(chama: Instance)
	if not chama:IsA("BasePart") then return end
	local fogo = chama:WaitForChild("Fogo", 10)
	local luz = chama:WaitForChild("Luz", 10)
	if not fogo or not fogo:IsA("Fire") or not luz or not luz:IsA("PointLight") then return end
	local fraca = { fogo = fogo.Size, calor = fogo.Heat, brilho = luz.Brightness, alcance = luz.Range }
	local fachos = { facho(chama), facho(chama) }
	local girando: RBXScriptConnection? = nil

	local function acesa(): boolean
		return (tonumber(chama:GetAttribute("AcesaAte")) or 0) > workspace:GetServerTimeNow()
	end
	local function mostrar()
		local sim = acesa()
		if sim == (girando ~= nil) then return end
		local tempo = TweenInfo.new(if sim then 1.2 else 3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(fogo, tempo, { Size = if sim then 13 else fraca.fogo, Heat = if sim then 16 else fraca.calor }):Play()
		TweenService:Create(luz, tempo, { Brightness = if sim then 1.8 else fraca.brilho, Range = if sim then 34 else fraca.alcance }):Play()
		for _, f in fachos do
			for _, faixa in f.faixas do faixa.Enabled = sim end
		end
		if girando then
			girando:Disconnect()
			girando = nil
			return
		end
		girando = RunService.PreRender:Connect(function()
			-- A hora do servidor deixa o facho no mesmo rumo para todo mundo.
			local rumo = workspace:GetServerTimeNow() % VOLTA / VOLTA * math.pi * 2
			for i, f in fachos do
				local lado = Vector3.new(math.cos(rumo + i * math.pi), 0, math.sin(rumo + i * math.pi))
				f.inicio.Position = lado * BEIRA + Vector3.new(0, 2, 0)
				f.fim.Position = lado * ALCANCE - Vector3.new(0, 12, 0)
			end
			if not acesa() then mostrar() end
		end)
	end
	chama:GetAttributeChangedSignal("AcesaAte"):Connect(mostrar)
	chama.Destroying:Once(function()
		if girando then girando:Disconnect() end
	end)
	mostrar()
end

CollectionService:GetInstanceAddedSignal("ChamaDoFarol"):Connect(cuidar)
for _, chama in CollectionService:GetTagged("ChamaDoFarol") do task.spawn(cuidar, chama) end
