--!strict
-- Magias do cajado na tela: energia no cristal, feitiço em voo, bola de fogo e explosão.
-- O servidor já decidiu destino, tempo e dano. Aqui é só apresentação.
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local Magia = {}
local BRILHO = "rbxasset://textures/glow.png"
local FAISCA = "rbxasset://textures/particles/sparkles_main.dds"
local CHAMA = "rbxasset://textures/particles/fire_main.dds"
local FUMACA = "rbxasset://textures/particles/smoke_main.dds"
local LONGE = 220
local FOGO: Brilhos.Tom = { claro = Color3.fromRGB(255, 214, 120), cor = Color3.fromRGB(255, 112, 26), fundo = Color3.fromRGB(176, 30, 8) }
-- O fogo muda de cor com o grau: laranja, vermelho, dourado, violeta e azul.
local FOGOS: { Brilhos.Tom } = {
	FOGO,
	{ claro = Color3.fromRGB(255, 190, 120), cor = Color3.fromRGB(255, 72, 24), fundo = Color3.fromRGB(190, 16, 10) },
	{ claro = Color3.fromRGB(255, 246, 190), cor = Color3.fromRGB(255, 176, 40), fundo = Color3.fromRGB(226, 74, 10) },
	{ claro = Color3.fromRGB(244, 220, 255), cor = Color3.fromRGB(184, 84, 255), fundo = Color3.fromRGB(84, 20, 190) },
	{ claro = Color3.fromRGB(214, 244, 255), cor = Color3.fromRGB(64, 156, 255), fundo = Color3.fromRGB(52, 40, 214) },
}

local pasta = Instance.new("Folder")
pasta.Name = "Magias"
pasta.Parent = workspace

local function perto(posicao: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - posicao).Magnitude < LONGE
end

-- A magia tem a cor do cristal do cajado.
local function tomDe(personagem: Model): Brilhos.Tom
	local arma = personagem:FindFirstChild("Espada de guarda")
	local cristal = arma and arma:FindFirstChild("Cristal")
	local cor = if cristal and cristal:IsA("BasePart") then cristal.Color else Color3.fromRGB(86, 150, 255)
	return { claro = cor:Lerp(Color3.new(1, 1, 1), 0.75), cor = cor, fundo = cor:Lerp(Color3.new(), 0.45) }
end

local function cristalDe(personagem: Model): Attachment?
	local arma = personagem:FindFirstChild("Espada de guarda")
	local cabo = arma and arma:IsA("Model") and arma.PrimaryPart
	local ponta = cabo and cabo:FindFirstChild("Cristal")
	return if ponta and ponta:IsA("Attachment") then ponta else nil
end

local function saidaDe(personagem: Model): Vector3?
	local ponta = cristalDe(personagem)
	if ponta then return ponta.WorldPosition end
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	return if raiz and raiz:IsA("BasePart") then raiz.Position + raiz.CFrame.LookVector * 2 + Vector3.new(0, 1, 0) else nil
end

local function emissor(pai: Instance, textura: string, cor: ColorSequence, taxa: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate, e.LightEmission, e.LightInfluence = textura, cor, taxa, 1, 0
	e.Parent = pai
	return e
end
local function degrade(tom: Brilhos.Tom): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, tom.claro), ColorSequenceKeypoint.new(0.4, tom.cor), ColorSequenceKeypoint.new(1, tom.fundo),
	})
end

-- Núcleo claro com halo, luz e, no fogo, chamas que ficam para trás.
local function criar(tom: Brilhos.Tom, raio: number, fogo: boolean): Part
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Material, p.Color = "Magia", Enum.PartType.Ball, Enum.Material.Neon, if fogo then tom.claro:Lerp(tom.cor, 0.5) else tom.claro:Lerp(tom.cor, 0.25)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Size = Vector3.one * raio * 2
	local halo = emissor(p, BRILHO, ColorSequence.new(tom.cor), 34)
	halo.Name, halo.LockedToPart = "Halo", true
	halo.Lifetime, halo.Speed = NumberRange.new(0.12), NumberRange.new(0)
	halo.Size, halo.Transparency = NumberSequence.new(raio * 6.5), NumberSequence.new(if fogo then 0.72 else 0.5)
	local faiscas = emissor(p, FAISCA, degrade(tom), if fogo then 46 else 30)
	faiscas.Name = "Faiscas"
	faiscas.Lifetime, faiscas.Speed = NumberRange.new(0.25, 0.55), NumberRange.new(0.5, 3)
	faiscas.SpreadAngle, faiscas.Size = Vector2.new(180, 180), NumberSequence.new(raio * 1.1, 0)
	if fogo then
		-- O miolo é menor que a bola: quem dá o volume são as labaredas em volta.
		local casca = emissor(p, CHAMA, degrade(tom), 60)
		casca.Name, casca.LightEmission, casca.LockedToPart, casca.ZOffset = "Casca", 0.85, true, raio
		casca.Lifetime, casca.Speed, casca.RotSpeed = NumberRange.new(0.18, 0.3), NumberRange.new(0), NumberRange.new(-320, 320)
		casca.Rotation = NumberRange.new(0, 360)
		casca.Size, casca.Transparency = NumberSequence.new(raio * 2.4, raio * 3.4), NumberSequence.new(0.35, 1)
		local chamas = emissor(p, CHAMA, degrade(tom), 70)
		chamas.Name, chamas.LightEmission = "Chamas", 0.8
		chamas.Lifetime, chamas.Speed, chamas.RotSpeed = NumberRange.new(0.22, 0.42), NumberRange.new(0.5, 2.5), NumberRange.new(-160, 160)
		chamas.Rotation, chamas.SpreadAngle = NumberRange.new(0, 360), Vector2.new(180, 180)
		chamas.Size, chamas.Transparency = NumberSequence.new(raio * 3.6, raio * 0.8), NumberSequence.new(0.15, 1)
	end
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = tom.cor, if fogo then 22 else 12, if fogo then 1.2 else 2.2, p
	return p
end

-- Solta a cauda: some com o núcleo e deixa as últimas partículas morrerem.
local function apagar(p: Part)
	p.Transparency = 1
	for _, d in p:GetDescendants() do
		if d:IsA("ParticleEmitter") or d:IsA("Light") then (d :: any).Enabled = false end
	end
	Debris:AddItem(p, 1)
end

-- Energia que cresce no cristal até o instante do lançamento. "vale" diz se o golpe continua.
function Magia.carregar(personagem: Model, nome: string, fim: number, vale: () -> boolean)
	local ponta = cristalDe(personagem)
	if not ponta or not perto(ponta.WorldPosition) then return end
	local fogo = nome == "BolaDeFogo"
	local tom = if fogo then FOGOS[personagem:GetAttribute("Grau")] or FOGO else tomDe(personagem)
	local raio = if fogo then 1.15 elseif nome == "FeiticoForte" then 0.55 else 0.34
	local p = criar(tom, 0.1, fogo)
	local halo, chamas, casca = p:FindFirstChild("Halo") :: ParticleEmitter, p:FindFirstChild("Chamas") :: ParticleEmitter?, p:FindFirstChild("Casca") :: ParticleEmitter?
	-- Fagulhas puxadas para dentro.
	local puxa = emissor(p, FAISCA, degrade(tom), if nome == "Feitico" then 40 else 90)
	local volta = raio * 2.6 + 0.8
	puxa.Shape, puxa.ShapeInOut, puxa.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeInOut.Inward, Enum.ParticleEmitterShapeStyle.Surface
	puxa.LockedToPart = true
	puxa.Lifetime, puxa.Speed, puxa.Size = NumberRange.new(0.22), NumberRange.new(volta / 0.3), NumberSequence.new(0.12, 0.34)
	local inicio = workspace:GetServerTimeNow()
	p.Parent = pasta
	Efeitos.som(if fogo then "Chama" else "Energia", ponta.WorldPosition, if fogo then 1.15 else 1, if fogo then 0.55 else 0.8)
	local ligacao: RBXScriptConnection
	ligacao = RunService.PreRender:Connect(function()
		local agora = workspace:GetServerTimeNow()
		if agora >= fim or not vale() or not ponta:IsDescendantOf(workspace) then
			ligacao:Disconnect()
			p:Destroy()
			return
		end
		local u = math.clamp((agora - inicio) / math.max(0.05, fim - inicio), 0, 1)
		local r = raio * (0.15 + 0.85 * u * u) * (1 + 0.06 * math.sin(agora * 40))
		p.Size = Vector3.one * r * (if fogo then 1.3 else 2)
		-- A bola de fogo cresce acima do cristal, sem engolir o cajado.
		p.Position = ponta.WorldPosition + (if fogo then Vector3.new(0, r * 1.1, 0) else Vector3.zero)
		halo.Size = NumberSequence.new(r * 6.5)
		if chamas then chamas.Size = NumberSequence.new(r * 3.6, r * 0.8) end
		if casca then casca.Size, casca.ZOffset = NumberSequence.new(r * 2.4, r * 3.4), r end
	end)
end

local function cauda(p: Part, tom: Brilhos.Tom, largura: number, vida: number)
	for _, eixo in { Vector3.xAxis, Vector3.yAxis } do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = eixo * largura, eixo * -largura
		a.Parent, b.Parent = p, p
		local fita = Instance.new("Trail")
		fita.Attachment0, fita.Attachment1, fita.Lifetime, fita.MinLength = a, b, vida, 0.05
		fita.LightEmission, fita.LightInfluence = 1, 0
		fita.Color = ColorSequence.new(tom.claro:Lerp(tom.cor, 0.4), tom.fundo)
		fita.Transparency, fita.WidthScale = NumberSequence.new(0.25, 1), NumberSequence.new(1, 0.1)
		fita.Parent = p
	end
end

local function percorrer(p: Part, de: Vector3, ate: Vector3, tempo: number, arco: number, chegar: () -> ())
	local inicio = os.clock()
	local ligacao: RBXScriptConnection
	local function em(u: number): Vector3
		return de:Lerp(ate, u) + Vector3.new(0, arco * 4 * u * (1 - u), 0)
	end
	p.CFrame = CFrame.lookAt(de, em(0.03))
	p.Parent = pasta
	ligacao = RunService.PreRender:Connect(function()
		local u = math.min(1, (os.clock() - inicio) / tempo)
		p.CFrame = CFrame.lookAt(em(u), em(u + 0.03))
		if u < 1 then return end
		ligacao:Disconnect()
		chegar()
	end)
end

type Voo = { tempo: number, cravar: boolean?, alvo: Model?, forte: boolean? }
function Magia.lancar(personagem: Model, destino: Vector3, dados: Voo)
	local saida = saidaDe(personagem)
	if not saida or not perto(saida) or (destino - saida).Magnitude < 0.3 then return end
	local tom, forte = tomDe(personagem), dados.forte == true
	local p = criar(tom, if forte then 0.5 else 0.3, false)
	cauda(p, tom, if forte then 0.55 else 0.32, 0.22)
	Brilhos.aneis(saida, tom, if forte then 3.4 else 2, 1)
	Efeitos.som("Feitico", saida, if forte then 0.8 else 1.1)
	percorrer(p, saida, destino, math.max(0.05, dados.tempo), 0, function()
		apagar(p)
		-- No fim do alcance a magia só se desfaz.
		if not dados.alvo and not dados.cravar then return end
		Brilhos.centelhas(destino, tom, if forte then 26 else 14, if forte then 0.75 else 0.5)
		Brilhos.halo(destino, tom, if forte then 5 else 3, 0.28)
		Brilhos.lampada(destino, tom.cor, if forte then 16 else 10, 2.4, 0.3)
		Efeitos.som("Estalo", destino, if forte then 0.8 else 1.1)
	end)
end

-- Chamas, fumaça e mancha no chão onde a bola caiu.
local function explodir(centro: Vector3, raio: number, fogo: Brilhos.Tom)
	local meio = centro + Vector3.new(0, 1.2, 0)
	local base = Instance.new("Part")
	base.Anchored, base.CanCollide, base.CanTouch, base.CanQuery, base.Transparency = true, false, false, false, 1
	base.Size, base.Position, base.Parent = Vector3.new(raio * 0.9, 0.4, raio * 0.9), meio, pasta
	Debris:AddItem(base, 5)
	local cores = degrade(fogo)
	local estouro = emissor(base, CHAMA, cores, 0)
	estouro.LightEmission, estouro.Brightness = 0.85, 1.6
	estouro.Lifetime, estouro.Speed, estouro.Drag = NumberRange.new(0.35, 0.75), NumberRange.new(raio * 1.6, raio * 3.4), 4.5
	estouro.SpreadAngle, estouro.Rotation, estouro.RotSpeed = Vector2.new(180, 180), NumberRange.new(0, 360), NumberRange.new(-120, 120)
	estouro.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(0.3, 6.5), NumberSequenceKeypoint.new(1, 1.6) })
	estouro.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) })
	estouro:Emit(46)
	local fumaca = emissor(base, FUMACA, ColorSequence.new(Color3.fromRGB(64, 52, 46)), 0)
	fumaca.LightEmission, fumaca.LightInfluence = 0, 1
	fumaca.Lifetime, fumaca.Speed, fumaca.Drag = NumberRange.new(0.9, 1.8), NumberRange.new(5, 12), 2.5
	fumaca.SpreadAngle, fumaca.Rotation, fumaca.Acceleration = Vector2.new(80, 80), NumberRange.new(0, 360), Vector3.new(0, 4, 0)
	fumaca.Size, fumaca.Transparency = NumberSequence.new(2.4, 6.5), NumberSequence.new(0.55, 1)
	fumaca:Emit(16)
	-- Restos de fogo que queimam um pouco. São só enfeite: o dano já foi dado.
	local resto = emissor(base, CHAMA, cores, 26)
	resto.Lifetime, resto.Speed, resto.Rotation = NumberRange.new(0.4, 0.8), NumberRange.new(1, 3), NumberRange.new(0, 360)
	resto.Size, resto.Transparency = NumberSequence.new(1.5, 0.2), NumberSequence.new(0.35, 1)
	task.delay(1.1, function() resto.Enabled = false end)
	local mancha = Instance.new("Part")
	mancha.Shape, mancha.Material, mancha.Color = Enum.PartType.Cylinder, Enum.Material.Slate, Color3.fromRGB(26, 20, 17)
	mancha.Anchored, mancha.CanCollide, mancha.CanTouch, mancha.CanQuery, mancha.CastShadow = true, false, false, false, false
	-- Deitada na inclinação do terreno.
	local chao = workspace:Raycast(centro + Vector3.new(0, 1.5, 0), Vector3.new(0, -5, 0))
	local normal = if chao then chao.Normal else Vector3.yAxis
	local lado = normal:Cross(if math.abs(normal.Z) > 0.9 then Vector3.xAxis else Vector3.zAxis).Unit
	mancha.Size, mancha.Transparency = Vector3.new(0.06, raio * 0.6, raio * 0.6), 0.5
	mancha.CFrame = CFrame.fromMatrix((if chao then chao.Position else centro) + normal * 0.04, normal, lado)
	mancha.Parent = pasta
	TweenService:Create(mancha, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.8), { Transparency = 1 }):Play()
	Debris:AddItem(mancha, 3.2)
	Brilhos.aneis(centro + Vector3.new(0, 0.3, 0), fogo, raio * 2, 2)
	Brilhos.centelhas(meio, fogo, 60, 1.15)
	Brilhos.halo(meio, fogo, raio * 1.9, 0.35)
	Brilhos.lampada(meio, fogo.cor, 30, 2.6, 0.7)
	Efeitos.poeira(meio, 12, 1.8)
	Efeitos.som("Explosao", meio, 1)
	Efeitos.som("Quebra", meio, 0.6, 0.8)
	Efeitos.som("AcertoForte", meio, 0.55, 0.9)
	local camera = workspace.CurrentCamera
	local longe = if camera then (camera.CFrame.Position - centro).Magnitude else 999
	if longe < 70 then Efeitos.tremer(0.75 * (1 - longe / 90)) end
end

function Magia.bola(personagem: Model, centro: Vector3, dados: { tempo: number, raio: number, grau: number? })
	local saida = saidaDe(personagem)
	if not saida or not perto(centro) then return end
	saida += Vector3.new(0, 0.6, 0)
	local grau = dados.grau or 1
	local fogo = FOGOS[grau] or FOGO
	local p = criar(fogo, 1.15 + 0.125 * (grau - 1), true)
	p.Size = Vector3.one * (1.5 + 0.15 * (grau - 1))
	cauda(p, fogo, 1, 0.3)
	Efeitos.som("Chama", saida, 0.9)
	Efeitos.tremer(0.16)
	percorrer(p, saida, centro + Vector3.new(0, 0.6, 0), dados.tempo, math.min(3.5, (centro - saida).Magnitude * 0.09), function()
		apagar(p)
		explodir(centro, dados.raio, fogo)
		if grau >= 4 then Brilhos.relampago(centro + Vector3.new(0, 34, 0), centro, fogo, 0.16, 2) end
	end)
end

return Magia
