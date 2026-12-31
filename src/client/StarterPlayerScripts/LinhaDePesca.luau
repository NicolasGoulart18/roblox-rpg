--!strict
-- Desenha a linha, a boia e o peixe das varas do quebra-mar. Cada vara tem no ponto os anexos Ponta e Boia.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Linha = {}
type Arte = { boia: Part, fio: Beam, onda: RBXScriptConnection?, fundo: number, base: Vector3 }
local artes: { [BasePart]: Arte } = {}
local CORES_DO_PEIXE = { Color3.fromRGB(150, 172, 190), Color3.fromRGB(96, 128, 104), Color3.fromRGB(255, 190, 60) }

local function peca(nome: string, tamanho: Vector3, cor: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = nome, tamanho, cor
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Shape = Enum.PartType.Ball
	return p
end

local function respingo(onde: Vector3, quantos: number)
	local p = peca("Respingo", Vector3.one * 0.1, Color3.new(1, 1, 1))
	p.Transparency, p.Position = 1, onde
	local gotas = Instance.new("ParticleEmitter")
	gotas.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	gotas.Color = ColorSequence.new(Color3.fromRGB(214, 236, 244))
	gotas.Size = NumberSequence.new(0.35, 0.05)
	gotas.Transparency = NumberSequence.new(0.2, 1)
	gotas.Lifetime, gotas.Speed = NumberRange.new(0.4, 0.8), NumberRange.new(6, 11)
	gotas.SpreadAngle, gotas.Acceleration = Vector2.new(38, 38), Vector3.new(0, -28, 0)
	gotas.Rate = 0
	gotas.Parent = p
	p.Parent = workspace
	gotas:Emit(quantos)
	task.delay(1.2, function() p:Destroy() end)
end

local function apagar(ponto: BasePart)
	local arte = artes[ponto]
	if not arte then return end
	artes[ponto] = nil
	if arte.onda then arte.onda:Disconnect() end
	arte.boia:Destroy()
	arte.fio:Destroy()
end

function Linha.lancar(ponto: BasePart)
	apagar(ponto)
	local ponta, alvo = ponto:FindFirstChild("Ponta"), ponto:FindFirstChild("Boia")
	if not ponta or not ponta:IsA("Attachment") or not alvo or not alvo:IsA("Attachment") then return end
	local base = Vector3.new(alvo.WorldPosition.X, 0.15, alvo.WorldPosition.Z)
	local boia = peca("Boia", Vector3.one * 0.7, Color3.fromRGB(196, 44, 36))
	local no = Instance.new("Attachment")
	no.Position = Vector3.new(0, 0.3, 0)
	no.Parent = boia
	local fio = Instance.new("Beam")
	fio.Attachment0, fio.Attachment1 = ponta, no
	fio.Width0, fio.Width1, fio.FaceCamera, fio.Segments = 0.05, 0.05, true, 8
	fio.CurveSize0, fio.CurveSize1 = 0, 0
	fio.Color, fio.Transparency = ColorSequence.new(Color3.fromRGB(232, 228, 210)), NumberSequence.new(0.15)
	fio.LightInfluence = 0.6
	fio.Parent = boia
	boia.Position = ponta.WorldPosition
	boia.Parent = workspace
	local arte: Arte = { boia = boia, fio = fio, fundo = 0, base = base }
	artes[ponto] = arte
	local de, inicio, caiu = ponta.WorldPosition, os.clock(), false
	arte.onda = RunService.PreRender:Connect(function()
		if not ponto.Parent then apagar(ponto) return end
		local t = os.clock() - inicio
		if t < 0.6 then
			local a = t / 0.6
			boia.Position = de:Lerp(base, a) + Vector3.new(0, math.sin(a * math.pi) * 3, 0)
			return
		end
		if not caiu then
			caiu = true
			respingo(base, 14)
		end
		local puxao = if arte.fundo > 0 then math.sin(t * 24) * 0.18 else 0
		boia.Position = base + Vector3.new(puxao, math.sin(t * 2.2) * 0.12 - arte.fundo, puxao)
	end)
end

function Linha.fisgar(ponto: BasePart): Vector3
	local arte = artes[ponto]
	if not arte then return ponto.Position end
	arte.fundo = 0.45
	respingo(arte.base, 34)
	return arte.base
end

-- Recolhe a linha. Com peixe, ele salta da água até a vara.
function Linha.recolher(ponto: BasePart, qual: number?): Vector3
	local arte = artes[ponto]
	local base = if arte then arte.base else ponto.Position
	apagar(ponto)
	if not arte or not qual then return base end
	respingo(base, 40)
	local corpo = peca("Peixe", Vector3.new(0.9, 0.9, 0.9), CORES_DO_PEIXE[qual])
	corpo.Shape = Enum.PartType.Block
	corpo.Transparency = 0
	local malha = Instance.new("SpecialMesh")
	malha.MeshType, malha.Scale = Enum.MeshType.Sphere, Vector3.new(0.45, 0.85, 2)
	malha.Parent = corpo
	local cauda = peca("Cauda", Vector3.new(0.14, 0.8, 0.6), CORES_DO_PEIXE[qual])
	cauda.Shape = Enum.PartType.Wedge
	if qual == 3 then corpo.Material, cauda.Material = Enum.Material.Neon, Enum.Material.Neon end
	cauda.Parent, corpo.Parent = corpo, workspace
	local ate = ponto.Position + Vector3.new(0, 1.2, 0)
	local rumo = CFrame.lookAt(base, Vector3.new(ate.X, base.Y, ate.Z)).Rotation
	task.spawn(function()
		local inicio = os.clock()
		while corpo.Parent do
			local a = math.min(1, (os.clock() - inicio) / 0.7)
			local onde = base:Lerp(ate, a) + Vector3.new(0, math.sin(a * math.pi) * 5, 0)
			corpo.CFrame = CFrame.new(onde) * rumo * CFrame.Angles(math.rad(70 - 140 * a), 0, 0)
			cauda.CFrame = corpo.CFrame * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.sin(a * 30) * 0.5, 0)
			if a >= 1 then break end
			RunService.PreRender:Wait()
		end
		TweenService:Create(corpo, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		TweenService:Create(cauda, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		task.wait(0.35)
		corpo:Destroy()
	end)
	return base
end

return Linha
