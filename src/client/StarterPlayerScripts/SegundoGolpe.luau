--!strict
-- Efeitos do segundo golpe de cada classe: chão rachado, flecha de luz e raios em cadeia. Só apresentação.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local Segundo = {}
local LONGE = 160
export type Dados = { grau: number, raio: number?, de: Vector3?, ate: Vector3?, pontos: { Vector3 }?, passo: number? }

-- Risco de luz que afina até sumir.
local function risco(de: Vector3, ate: Vector3, cor: Color3, grossura: number, vida: number)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency = Enum.Material.Neon, cor, 0.15
	p.Shape, p.Size = Enum.PartType.Cylinder, Vector3.new((ate - de).Magnitude, grossura, grossura)
	p.CFrame = CFrame.lookAt(de:Lerp(ate, 0.5), ate) * CFrame.Angles(0, math.rad(90), 0)
	p.Parent = workspace.CurrentCamera
	TweenService:Create(p, TweenInfo.new(vida, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(p.Size.X, 0.05, 0.05), Transparency = 1 }):Play()
	Debris:AddItem(p, vida + 0.1)
end

function Segundo.mostrar(modelo: Model, classe: string, dados: Dados)
	local raiz, camera = modelo:FindFirstChild("HumanoidRootPart"), workspace.CurrentCamera
	local tom = Brilhos.graus[dados.grau]
	if not raiz or not raiz:IsA("BasePart") or not camera or not tom or (camera.CFrame.Position - raiz.Position).Magnitude > LONGE then return end
	local pes = raiz.Position - Vector3.new(0, 2.7, 0)
	if classe == "guerreiro" then
		Efeitos.quebrarChao(raiz.Position, raiz.CFrame.LookVector)
		Brilhos.aneis(pes, tom, (dados.raio or 10) * 2, 3)
		Brilhos.centelhas(pes, tom, 50 + dados.grau * 12, 1.3)
		Brilhos.lampada(raiz.Position, tom.cor, 28, 2.6, 0.7)
		if dados.grau >= 4 then Brilhos.coluna(pes, tom, 18, 5, 1) end
	elseif classe == "arqueiro" and dados.de and dados.ate then
		local de, ate = dados.de, dados.ate
		risco(de, ate, tom.claro, 0.35, 0.45)
		risco(de, ate, tom.cor, 1.1, 0.3)
		for n = 1, 4 do
			local onde = de:Lerp(ate, n / 4)
			task.delay(n * 0.03, function()
				Brilhos.centelhas(onde, tom, 12 + dados.grau * 3, 0.7)
				Brilhos.halo(onde, tom, 3, 0.35)
			end)
		end
		Brilhos.lampada(de, tom.cor, 20, 2, 0.4)
		Efeitos.som("Flecha", de, 0.7, 1.2)
		Efeitos.som("CortePesado", de, 1.4)
		Efeitos.som("Cravar", ate, 0.8)
		Efeitos.tremer(0.3)
	elseif dados.pontos then
		local antes = dados.de or raiz.Position
		for n, onde in dados.pontos do
			local de = antes
			task.delay((n - 1) * (dados.passo or 0.1), function()
				Brilhos.relampago(de, onde, tom, 0.16, 2)
				Brilhos.relampago(onde + Vector3.new(0, 30, 0), onde, tom, 0.2, 2)
				Brilhos.centelhas(onde, tom, 26 + dados.grau * 6, 1)
				Brilhos.aneis(onde - Vector3.new(0, 2.5, 0), tom, 7, 1)
				Brilhos.lampada(onde, tom.cor, 22, 2.6, 0.4)
				Efeitos.som("Raio", onde, 0.95 + n * 0.1, 0.9)
				Efeitos.tremer(0.25)
			end)
			antes = onde
		end
	end
end

return Segundo
