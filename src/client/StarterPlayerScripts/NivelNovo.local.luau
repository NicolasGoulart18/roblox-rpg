--!strict
-- Festa ao subir de nível: luz no personagem, faixa na tela e os pontos ganhos.
-- O nível e os pontos vêm do servidor. Aqui é só apresentação.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever, quadro, losango = Pecas.cores, Pecas.escrever, Pecas.quadro, Pecas.losango
local OURO, CLARO = rgb(255, 206, 104), rgb(255, 240, 200)
local DURACAO = 5

local tela = Instance.new("ScreenGui")
tela.Name = "NivelNovo"
tela.ResetOnSpawn = false
tela.DisplayOrder = 8
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Enabled = false

local base = quadro(tela, "Base", cores.couro)
base.BackgroundTransparency, base.AnchorPoint = 1, Vector2.new(0.5, 0)
base.Position, base.Size = UDim2.fromScale(0.5, 0.05), px(520, 270)
local escala = Instance.new("UIScale")
escala.Parent = base

-- Raios que giram atrás do medalhão.
local raios = quadro(base, "Raios", OURO)
raios.BackgroundTransparency, raios.AnchorPoint = 1, Vector2.new(0.5, 0.5)
raios.Position, raios.Size = UDim2.new(0.5, 0, 0, 72), px(10, 10)
local fachos: { Frame } = {}
for n = 1, 6 do
	local r = quadro(raios, "Raio", OURO)
	r.AnchorPoint, r.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	r.Size, r.Rotation = px(if n % 2 == 0 then 300 else 230, if n % 2 == 0 then 9 else 16), n * 30
	local some = Instance.new("UIGradient")
	some.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1),
	})
	some.Parent = r
	fachos[n] = r
end

local medalha = losango(base, UDim2.new(0.5, 0, 0, 72), 78, cores.vinho)
medalha.ZIndex = 2
Pecas.sombrear(medalha, rgb(190, 160, 150))
Pecas.traco(medalha, OURO, 4)
local friso = quadro(medalha, "Friso", cores.vinho)
friso.BackgroundTransparency, friso.Position, friso.Size = 1, px(6, 6), UDim2.new(1, -12, 1, -12)
Pecas.traco(friso, OURO, 1.5).Transparency = 0.45

local function texto(nome: string, y: number, alto: number, tamanho: number, fonte: Enum.Font, cor: Color3): TextLabel
	local t = escrever(base, nome, "", fonte, cor)
	t.Position, t.Size, t.TextSize, t.ZIndex = px(0, y), UDim2.new(1, 0, 0, alto), tamanho, 3
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextStrokeColor3, t.TextStrokeTransparency = rgb(28, 14, 8), 0.15
	return t
end
local numero = texto("Numero", 38, 68, 66, Enum.Font.GrenzeGotisch, CLARO)
local chamada = texto("Chamada", 134, 46, 46, Enum.Font.GrenzeGotisch, OURO)
local pontos = texto("Pontos", 180, 28, 23, Enum.Font.Merriweather, CLARO)
local gastar = Pecas.botaoVinho(base, "Gastar", "Usar pontos")
gastar.AnchorPoint, gastar.Position, gastar.Size, gastar.ZIndex = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 218), px(220, 44), 3
gastar.TextSize = 25

local function ajustar()
	local tam = tela.AbsoluteSize
	base:SetAttribute("Tamanho", if tam.X < 620 or tam.Y < 480 then 0.62 else 1)
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)

-- Coluna de luz, anéis no chão e centelhas subindo em volta do personagem.
local function iluminar()
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local corpo = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not corpo then return end
	local pes = raiz.Position - Vector3.new(0, raiz.Size.Y / 2 + corpo.HipHeight - 0.15, 0)
	local function disco(tamanho: Vector3, posicao: Vector3, transparencia: number, tempo: number, final: Vector3, espera: number)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Shape, p.Material, p.Color = Enum.PartType.Cylinder, Enum.Material.Neon, OURO
		p.Size, p.Transparency = tamanho, transparencia
		p.CFrame = CFrame.new(posicao) * CFrame.Angles(0, 0, math.pi / 2)
		Debris:AddItem(p, tempo + espera + 0.2)
		task.delay(espera, function()
			p.Parent = workspace
			TweenService:Create(p, TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = final, Transparency = 1 }):Play()
		end)
	end
	disco(Vector3.new(16, 4.2, 4.2), pes + Vector3.new(0, 8, 0), 0.55, 1.3, Vector3.new(16, 0.2, 0.2), 0)
	for n = 0, 2 do disco(Vector3.new(0.12, 2, 2), pes, 0.35, 0.8, Vector3.new(0.12, 16, 16), n * 0.16) end

	local ponto = Instance.new("Attachment")
	ponto.Position = Vector3.new(0, -raiz.Size.Y / 2 - corpo.HipHeight + 0.4, 0)
	ponto.Parent = raiz
	Debris:AddItem(ponto, 3.5)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness = OURO, 22, 5
	luz.Parent = ponto
	TweenService:Create(luz, TweenInfo.new(2), { Brightness = 0 }):Play()
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(CLARO, OURO)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime, e.Speed = NumberRange.new(0.9, 1.7), NumberRange.new(5, 11)
	e.SpreadAngle, e.Acceleration, e.Drag = Vector2.new(28, 28), Vector3.new(0, 4, 0), 1
	e.LightEmission, e.LightInfluence, e.Rate = 0.9, 0, 0
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Disc, Enum.ParticleEmitterShapeStyle.Volume
	e.Parent = ponto
	e:Emit(60)
	-- Quatro notas subindo.
	for n, tom in { 0.8, 1, 1.2, 1.6 } do task.delay((n - 1) * 0.11, Efeitos.som, "Recompensa", raiz.Position, tom) end
	Efeitos.som("Aparo", raiz.Position, 0.7)
	Efeitos.tremer(0.3)
end

local function ocupada(): boolean
	return playerGui:GetAttribute("ConversaAberta") == true or playerGui:GetAttribute("MochilaVigiliaAberta") == true
		or playerGui:GetAttribute("EvolucaoAberta") == true or playerGui:GetAttribute("EscolhaConcluida") ~= true
end

local vez = 0
local function esconder()
	vez += 1
	tela.Enabled = false
end

local function festejar(antes: number, agora: number)
	vez += 1
	local minha = vez
	local ganhos = agora - antes
	local atributos, habilidades = ganhos * Catalogo.porNivel.atributos, ganhos * Catalogo.porNivel.habilidades
	numero.Text = tostring(antes)
	chamada.Text = if ganhos > 1 then string.format("Você subiu %d níveis!", ganhos) else "Você subiu de nível!"
	pontos.Text = string.format("+%d de atributo   ·   +%d de habilidade", atributos, habilidades)
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	gastar.Text = if teclado then Pecas.comTecla("Usar pontos", "T", 15) else "Usar pontos"
	ajustar()
	local tamanho = base:GetAttribute("Tamanho") :: number
	escala.Scale, raios.Rotation = tamanho * 0.3, 0
	pontos.TextTransparency, pontos.TextStrokeTransparency = 1, 1
	gastar.Visible = false
	tela.Enabled = true
	iluminar()
	TweenService:Create(escala, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = tamanho }):Play()
	TweenService:Create(raios, TweenInfo.new(DURACAO + 1, Enum.EasingStyle.Linear), { Rotation = 160 }):Play()

	-- O número sobe até o nível novo e dá um salto.
	task.wait(0.35)
	for n = antes + 1, agora do
		if vez ~= minha then return end
		numero.Text, numero.TextSize = tostring(n), 96
		TweenService:Create(numero, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { TextSize = 66 }):Play()
		task.wait(math.min(0.22, 0.8 / ganhos))
	end
	if vez ~= minha then return end
	TweenService:Create(pontos, TweenInfo.new(0.3), { TextTransparency = 0, TextStrokeTransparency = 0.15 }):Play()
	task.wait(0.25)
	if vez ~= minha then return end
	gastar.Visible = true
	task.wait(DURACAO - 1)
	if vez ~= minha then return end
	TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = tamanho * 0.2 }):Play()
	task.wait(0.25)
	if vez == minha then tela.Enabled = false end
end

gastar.Activated:Connect(function()
	esconder()
	playerGui:SetAttribute("EvolucaoAberta", true)
end)

-- Junta níveis ganhos quase ao mesmo tempo e espera as outras telas fecharem.
local mostrado = tonumber(jogador:GetAttribute("Nivel")) or 1
local aguardando = false
local function verificar()
	if aguardando then return end
	aguardando = true
	task.wait(0.4)
	while ocupada() do task.wait(0.2) end
	aguardando = false
	local agora = tonumber(jogador:GetAttribute("Nivel")) or 1
	if agora > mostrado then
		local antes = mostrado
		mostrado = agora
		festejar(antes, agora)
	end
	mostrado = agora
end
jogador:GetAttributeChangedSignal("Nivel"):Connect(verificar)
for _, nome in { "ConversaAberta", "MochilaVigiliaAberta", "EvolucaoAberta" } do
	playerGui:GetAttributeChangedSignal(nome):Connect(function()
		if playerGui:GetAttribute(nome) == true and tela.Enabled then esconder() end
	end)
end

tela.Parent = playerGui
