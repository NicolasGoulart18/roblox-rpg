--!strict
-- Baús escondidos na tela de cada jogador: brilho fraco e som baixo só de perto, e a cena de quem achou.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Abertura = require(script.Parent:WaitForChild("AberturaDeBau"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local jogador = Players.LocalPlayer
local achado = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("BauEscondido") :: RemoteEvent
local rgb = Color3.fromRGB
local ETIQUETA = "BauEscondido"
local VER, OUVIR = 42, 34 -- studs
local CONSOLO = "Há outros escondidos por aí."
-- Cor da luz e da letra de cada tipo, no mesmo formato das raridades.
local LUZES: { [string]: any } = {
	Bronze = { { claro = rgb(255, 232, 206), cor = rgb(236, 150, 84), fundo = rgb(150, 76, 34) }, rgb(134, 76, 36), 0.8 },
	Prata = { { claro = rgb(248, 252, 255), cor = rgb(178, 206, 236), fundo = rgb(92, 118, 158) }, rgb(74, 88, 112), 1.1 },
	Ouro = { { claro = rgb(255, 246, 214), cor = rgb(255, 186, 70), fundo = rgb(190, 96, 20) }, rgb(140, 92, 26), 1.6 },
}

type Pista = { luz: PointLight, faisca: ParticleEmitter, corpo: BasePart, som: number }
local pistas: { [Instance]: Pista } = {}

local function apagar(bau: Instance)
	local pista = pistas[bau]
	if not pista then return end
	pistas[bau] = nil
	pista.luz:Destroy()
	pista.faisca.Enabled = false
end

local function preparar(bau: Instance)
	local corpo = bau:FindFirstChild("Colisor", true) or bau:WaitForChild("Colisor", 5)
	if pistas[bau] or not corpo or not corpo:IsA("BasePart") then return end
	local tom = (LUZES[tostring(bau:GetAttribute("Tipo"))] or LUZES.Bronze)[1]
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Enabled = tom.cor, 9, 0.55, false
	luz.Parent = corpo
	local faisca = Instance.new("ParticleEmitter")
	faisca.Texture, faisca.Color = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(tom.claro, tom.cor)
	faisca.LightEmission, faisca.LightInfluence, faisca.Rate, faisca.Enabled = 1, 0, 3, false
	faisca.Lifetime, faisca.Speed, faisca.SpreadAngle = NumberRange.new(0.8, 1.6), NumberRange.new(0.5, 1.2), Vector2.new(30, 30)
	faisca.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.3), NumberSequenceKeypoint.new(1, 0) })
	faisca.Parent = corpo
	pistas[bau] = { luz = luz, faisca = faisca, corpo = corpo, som = 0 }
end

CollectionService:GetInstanceAddedSignal(ETIQUETA):Connect(preparar)
CollectionService:GetInstanceRemovedSignal(ETIQUETA):Connect(apagar)
for _, bau in CollectionService:GetTagged(ETIQUETA) do task.spawn(preparar, bau) end

-- Quem está perto vê o brilho e ouve um tilintar baixo de tempos em tempos.
task.spawn(function()
	while true do
		task.wait(0.4)
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if not raiz or not raiz:IsA("BasePart") then continue end
		for _, pista in pistas do
			local longe = (raiz.Position - pista.corpo.Position).Magnitude
			pista.luz.Enabled, pista.faisca.Enabled = longe < VER, longe < VER
			if longe < OUVIR and os.clock() > pista.som then
				pista.som = os.clock() + 4 + math.random() * 1.5
				Efeitos.som("Sininhos", pista.corpo.Position, 1.6, 0.45)
			end
		end
	end
end)

-- Some aos poucos depois de aberto.
local function sumir(bau: Instance)
	for _, peca in bau:GetDescendants() do
		if peca:IsA("BasePart") and peca.Transparency < 1 then
			TweenService:Create(peca, TweenInfo.new(1), { Transparency = 1 }):Play()
		end
	end
end

achado.OnClientEvent:Connect(function(bau: Instance?, tipo: string, premio: Abertura.Premio?)
	if bau then apagar(bau) end
	local tampa = bau and bau:FindFirstChild("Tampa")
	local pronto = bau and bau:IsA("Model") and tampa and tampa:IsA("Model")
	if not premio then
		-- Outra pessoa achou este.
		if pronto then
			local dobra = (tampa :: Model):GetPivot();
			(tampa :: Model):PivotTo(dobra * CFrame.Angles(math.rad(-72), 0, 0))
			Efeitos.som("Tchim", dobra.Position, 1.2)
			task.delay(6, sumir, bau :: Instance)
		end
		return
	end
	local modo: Abertura.Modo = { titulo = "Baú de " .. string.lower(tipo), consolo = CONSOLO, luz = LUZES[tipo] }
	if not pronto then
		Abertura.cartao(premio, modo)
		return
	end
	local certo, erro = pcall(Abertura.abrir, bau, tampa, premio, modo)
	if not certo then warn("Abertura do baú escondido: " .. tostring(erro)) end
	if bau and bau.Parent then sumir(bau) end
end)
