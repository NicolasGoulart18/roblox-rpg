--!strict
-- Golpe especial do arqueiro na tela: as flechas caem em ondas e cravam no chão.
-- O servidor já decidiu o centro, os tempos e o dano. Aqui é só apresentação.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local Chuva = {}
local molde = ReplicatedStorage:WaitForChild("Flecha da Vigília") :: Model
local origem = (molde:GetAttribute("Origem") :: CFrame):Inverse()
local POR_ONDA, QUEDA, ALTO = 13, 0.24, 26
local LONGE = 220

type Dados = { raio: number, demora: number, ondas: number, intervalo: number, grau: number? }

local function largar(chao: Vector3, rumo: Vector3, vida: number, tom: Brilhos.Tom?)
	local flecha = molde:Clone()
	local haste = flecha.PrimaryPart :: BasePart
	for _, parte in flecha:GetDescendants() do
		if parte:IsA("BasePart") then
			parte.CanCollide, parte.CanQuery, parte.CanTouch, parte.CastShadow = false, false, false, false
		end
	end
	haste.Anchored = true
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0.05, 0, 0), Vector3.new(-0.05, 0, 0)
	a.Parent, b.Parent = haste, haste
	local fita = Instance.new("Trail")
	fita.Attachment0, fita.Attachment1 = a, b
	fita.Lifetime, fita.MinLength, fita.FaceCamera, fita.LightEmission = 0.14, 0.05, true, 0.5
	fita.Color = if tom then ColorSequence.new(tom.claro, tom.cor) else ColorSequence.new(Color3.fromRGB(255, 244, 220))
	if tom then fita.Lifetime = 0.24 end
	fita.Transparency = NumberSequence.new(0.35, 1)
	fita.Parent = haste
	-- A ponta fica 2,8 studs à frente do encaixe e entra um pouco na terra.
	local fim = chao - rumo * 2.3
	local inicio = os.clock()
	local ligacao: RBXScriptConnection
	local function por(u: number)
		haste.CFrame = CFrame.lookAlong(fim - rumo * ALTO * (1 - u), rumo) * origem
	end
	por(0)
	flecha.Parent = workspace.CurrentCamera
	ligacao = RunService.PreRender:Connect(function()
		local u = math.min(1, (os.clock() - inicio) / QUEDA)
		por(u)
		if u >= 1 then ligacao:Disconnect() end
	end)
	Debris:AddItem(flecha, vida)
end

function Chuva.cair(arqueiro: Model, centro: Vector3, dados: Dados)
	local grau = dados.grau or 1
	local tom = Brilhos.graus[grau]
	local porOnda = POR_ONDA + (grau - 1) * 3
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - centro).Magnitude > LONGE then return end
	Efeitos.marcar(arqueiro, CFrame.new(centro + Vector3.new(0, 2, 0)), workspace:GetServerTimeNow(), dados.demora, {
		alcance = dados.raio, angulo = 180, forte = false, cor = if tom then tom.cor else Color3.fromRGB(150, 214, 255),
	})
	local ignorar: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character then table.insert(ignorar, p.Character) end
	end
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do table.insert(ignorar, inimigo) end
	local filtro = RaycastParams.new()
	filtro.FilterDescendantsInstances = ignorar
	filtro.RespectCanCollide = true
	local saida = arqueiro:FindFirstChild("HumanoidRootPart")
	local vento = if saida and saida:IsA("BasePart") then (centro - saida.Position) * Vector3.new(1, 0, 1) else Vector3.zero
	vento = if vento.Magnitude > 1 then vento.Unit else Vector3.zAxis
	local rumo = (Vector3.new(0, -1, 0) + vento * 0.28).Unit
	for onda = 0, dados.ondas - 1 do
		local chega = dados.demora + onda * dados.intervalo
		task.delay(chega - QUEDA, function()
			Efeitos.som("Flecha", centro + Vector3.new(0, 4, 0), 1.1, 0.9)
			for n = 1, porOnda do
				local volta = (n + math.random()) / porOnda * 2 * math.pi
				local longe = dados.raio * math.sqrt(math.random())
				local p = centro + Vector3.new(math.cos(volta) * longe, 0, math.sin(volta) * longe)
				local chao = workspace:Raycast(p + Vector3.new(0, 5, 0), Vector3.new(0, -12, 0), filtro)
				-- Cada flecha chega um pouco antes ou depois, para soar como chuva.
				if chao then task.delay(math.random() * 0.1, largar, chao.Position, rumo, 2.4 + math.random() * 0.8, tom) end
			end
		end)
		task.delay(chega, function()
			for _ = 1, 3 do
				local p = centro + Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1) * dados.raio * 0.7
				Efeitos.poeira(p + Vector3.new(0, 1.5, 0), 4, 0.9)
			end
			if tom then
				Brilhos.aneis(centro + Vector3.new(0, 0.3, 0), tom, dados.raio * 2, math.ceil((grau - 1) / 2))
				Brilhos.centelhas(centro + Vector3.new(0, 0.5, 0), tom, 14 + grau * 6, 0.9)
				if grau >= 4 and onda == 0 then Brilhos.relampago(centro + Vector3.new(0, 34, 0), centro, tom, 0.16, 2) end
				Brilhos.lampada(centro + Vector3.new(0, 2, 0), tom.cor, 20, 1.6, 0.35)
			end
			Efeitos.som("Cravar", centro, 1, 1)
			Efeitos.som("Cravar", centro, 0.8, 0.7)
			if (camera.CFrame.Position - centro).Magnitude < 60 then Efeitos.tremer(0.14) end
		end)
	end
end

return Chuva
