--!strict
-- Sala de pedra à luz de velas, acima do mapa. Cartas e inventário acontecem nela. Só apresentação.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local Sala = {}
-- Logo acima do teto do Salão. Muito longe do jogador, as luzes demoram segundos para acender.
Sala.ORIGEM = CFrame.new(0, 325, 500)
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local bronze, metal = rgb(104, 84, 62), Enum.Material.Metal
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

function Sala.peca(pai: Instance, nome: string, tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, tamanho, Sala.ORIGEM * pose, cor, material
	if forma then p.Shape = forma end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Parent = pai
	return p
end

-- Vela acesa sobre a mesa.
function Sala.vela(pai: Instance, x: number, alta: number, z: number)
	local peca = Sala.peca
	peca(pai, "Castiçal", v(0.22, 1.1, 1.1), cf(x, -4.9, z) * giro(0, 0, 90), bronze, metal, Enum.PartType.Cylinder)
	peca(pai, "Vela", v(alta, 0.5, 0.5), cf(x, -4.8 + alta / 2, z) * giro(0, 0, 90), rgb(222, 203, 164), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	local chama = peca(pai, "Chama", v(0.2, 0.42, 0.2), cf(x, -4.55 + alta, z), rgb(255, 178, 84), Enum.Material.Neon, Enum.PartType.Ball)
	chama.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color, luz.Brightness, luz.Range, luz.Parent = rgb(255, 170, 100), 1.3, 11, chama
	local fogo = Instance.new("ParticleEmitter")
	fogo.Texture = "rbxasset://textures/particles/fire_main.dds"
	fogo.Color = ColorSequence.new(rgb(255, 214, 140), rgb(255, 120, 40))
	fogo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.34), NumberSequenceKeypoint.new(0.3, 0.42), NumberSequenceKeypoint.new(1, 0) })
	fogo.Transparency, fogo.LightEmission = NumberSequence.new(0.15, 0.9), 0.9
	fogo.Lifetime, fogo.Speed, fogo.Rate = NumberRange.new(0.35, 0.5), NumberRange.new(1.2, 1.7), 26
	fogo.SpreadAngle, fogo.LockedToPart, fogo.Parent = Vector2.new(4, 4), true, chama
end

-- Parede de pedra, mesa, velas e a luz da frente.
function Sala.montar(pai: Instance, velas: { number }?)
	local peca = Sala.peca
	local pedra = rgb(30, 29, 31)
	peca(pai, "Fundo", v(70, 44, 1), cf(0, 0, -7), rgb(14, 13, 14), Enum.Material.Slate)
	local sorte = Random.new(7)
	for linha = -5, 5 do
		for coluna = -7, 7 do
			local largura = 3.5 + sorte:NextNumber(-0.25, 0.25)
			peca(pai, "Pedra", v(largura, 1.85, 0.7 + sorte:NextNumber(0, 0.35)), cf(coluna * 3.7 + (linha % 2) * 1.85, linha * 1.98, -6.4)
				* giro(0, 0, sorte:NextNumber(-0.6, 0.6)), pedra:Lerp(rgb(46, 43, 42), sorte:NextNumber(0, 0.6)), Enum.Material.Slate)
		end
	end
	peca(pai, "Teto", v(70, 1, 50), cf(0, 22, 12), pedra, Enum.Material.Slate)
	peca(pai, "Mesa", v(60, 0.6, 5), cf(0, -5.3, -4), rgb(46, 33, 25), Enum.Material.WoodPlanks)
	peca(pai, "Beira da mesa", v(60, 0.35, 0.3), cf(0, -5.25, -1.4), rgb(34, 24, 18), Enum.Material.Wood)
	for _, x in velas or { -11.5, -8.4, -0.45, 0.6, 8.2, 11.8 } do
		local alta = 1.1 + sorte:NextNumber(0, 1.3)
		local z = -4.6 + sorte:NextNumber(-0.6, 0.6)
		Sala.vela(pai, x, alta, z)
	end
	local foco = peca(pai, "Luz das cartas", v(0.2, 0.2, 0.2), CFrame.lookAt(v(0, 5, 13), v(0, 0, 0)), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	foco.Transparency = 1
	local luz = Instance.new("SpotLight")
	luz.Face, luz.Angle, luz.Range, luz.Brightness, luz.Color = Enum.NormalId.Front, 75, 40, 1.7, rgb(255, 240, 222)
	luz.Shadows = velas == nil
	luz.Parent = foco
end

local sons = {
	-- arquivo, volume, velocidade, início e fim em segundos
	Papel = { "rbxassetid://9118835414", 0.8, 1.35, 0.1, 0.9 },
	Toque = { "rbxassetid://9118835414", 0.25, 1.9, 0.1, 0.4 },
	Fogo = { "rbxassetid://9114156391", 0.8, 0.55, 0.1, 1.3 },
	Aco = { "rbxassetid://9119747120", 0.5, 0.85, 0, 0.68 },
}

-- Devolve a função que toca cada som pelo nome.
function Sala.sonoplastia(pai: Instance): (string) -> ()
	local saida = Instance.new("AudioDeviceOutput")
	saida.Parent = pai
	local tocadores: { [string]: AudioPlayer } = {}
	for nome, dados in sons do
		local t = Instance.new("AudioPlayer")
		t.Name, t.Asset, t.Volume, t.PlaybackSpeed = nome, dados[1] :: string, dados[2] :: number, dados[3] :: number
		t.Parent = pai
		local fio = Instance.new("Wire")
		fio.SourceInstance, fio.TargetInstance, fio.Parent = t, saida, t
		tocadores[nome] = t
	end
	return function(nome: string)
		local t, dados = tocadores[nome], sons[nome]
		t.Volume = (dados[2] :: number) * Ajustes.som("avisos")
		t.TimePosition = dados[4] :: number
		t:Play()
		task.delay(((dados[5] :: number) - (dados[4] :: number)) / (dados[3] :: number), function()
			if t.Parent then TweenService:Create(t, TweenInfo.new(0.1), { Volume = 0 }):Play() end
		end)
	end
end

-- Troca a luz do mundo só neste cliente. Devolve a função que restaura.
local LUZ = {
	Ambient = rgb(44, 42, 44), OutdoorAmbient = rgb(44, 42, 44), Brightness = 0, ExposureCompensation = 0.1,
	EnvironmentDiffuseScale = 0.1, EnvironmentSpecularScale = 0.35,
}
function Sala.iluminar(): () -> ()
	local antes: { [string]: any } = {}
	for nome, valor in LUZ do
		antes[nome] = (Lighting :: any)[nome];
		(Lighting :: any)[nome] = valor
	end
	return function()
		for nome, valor in antes do (Lighting :: any)[nome] = valor end
	end
end

return Sala
