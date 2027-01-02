--!strict
-- Festa ao subir de nível: luz no personagem, faixa na tela e os pontos ganhos.
-- O nível e os pontos vêm do servidor. Aqui é só apresentação.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Objetivo = require(script.Parent:WaitForChild("Objetivo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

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
base.Position, base.Size = UDim2.fromScale(0.5, 0.03), px(760, 410)
local escala = Instance.new("UIScale")
escala.Parent = base

-- Raios que giram atrás do medalhão.
local raios = quadro(base, "Raios", OURO)
raios.BackgroundTransparency, raios.AnchorPoint = 1, Vector2.new(0.5, 0.5)
raios.Position, raios.Size = UDim2.new(0.5, 0, 0, 100), px(10, 10)
for n = 1, 8 do
	local r = quadro(raios, "Raio", OURO)
	r.AnchorPoint, r.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	r.Size, r.Rotation = px(if n % 2 == 0 then 520 else 360, if n % 2 == 0 then 12 else 24), n * 22.5
	local some = Instance.new("UIGradient")
	some.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1),
	})
	some.Parent = r
end

-- Estrela de luz, círculo que gira e onda que se abre atrás do medalhão.
local function imagem(textura: string, tamanho: number, cor: Color3): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency, i.Image, i.ImageColor3 = 1, "rbxasset://textures/particles/" .. textura, cor
	i.AnchorPoint, i.Position, i.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0, 100), px(tamanho, tamanho)
	i.Parent = base
	return i
end
local estrela = imagem("sparkles_main.dds", 460, rgb(255, 214, 120))
local circulo = imagem("forcefield_vortex_main.dds", 250, CLARO)
local onda = imagem("explosion01_shockwave_main.dds", 100, CLARO)

local medalha = losango(base, UDim2.new(0.5, 0, 0, 100), 104, cores.vinho)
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
local numero = texto("Numero", 54, 92, 90, Enum.Font.GrenzeGotisch, CLARO)
local chamada = texto("Chamada", 184, 62, 62, Enum.Font.GrenzeGotisch, OURO)
local pontos = texto("Pontos", 246, 36, 29, Enum.Font.Merriweather, CLARO)
local extra = texto("Extra", 280, 30, 21, Enum.Font.Merriweather, CLARO)
local classe = texto("Classe", 308, 36, 30, Enum.Font.GrenzeGotisch, rgb(255, 170, 84))
local gastar = Pecas.botaoVinho(base, "Gastar", "Usar pontos")
gastar.AnchorPoint, gastar.Position, gastar.Size, gastar.ZIndex = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 352), px(240, 48), 3
gastar.TextSize = 27
-- Reflexo que passa pelas letras.
local reflexo = Instance.new("UIGradient")
reflexo.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, OURO), ColorSequenceKeypoint.new(0.42, OURO), ColorSequenceKeypoint.new(0.5, rgb(255, 255, 255)),
	ColorSequenceKeypoint.new(0.58, OURO), ColorSequenceKeypoint.new(1, OURO),
})
reflexo.Rotation = 20
reflexo.Parent = chamada
chamada.TextColor3 = rgb(255, 255, 255)

-- Centelhas que saltam do medalhão pela tela.
local function salpicar()
	for n = 1, 18 do
		local f = imagem("sparkles_main.dds", math.random(26, 58), if n % 3 == 0 then CLARO else OURO)
		local a, longe = n / 18 * math.pi * 2 + math.random() * 0.3, math.random(130, 330)
		TweenService:Create(f, TweenInfo.new(0.7 + math.random() * 0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, math.cos(a) * longe, 0, 100 + math.sin(a) * longe * 0.6), Size = px(4, 4), ImageTransparency = 1, Rotation = 180,
		}):Play()
		task.delay(1.4, f.Destroy, f)
	end
end

local function ajustar()
	-- A tela desligada guarda a medida antiga. A da câmera está sempre certa.
	local tam = workspace.CurrentCamera.ViewportSize
	base:SetAttribute("Tamanho", (if tam.X < 620 or tam.Y < 480 then 0.52 else 1) * (if Ajustes.ler("festa") == "pequena" then 0.72 else 1))
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
Ajustes.aoMudar(function(id)
	if id == "festa" then ajustar() end
end)

-- Relâmpago que cai no personagem, coluna de luz, anéis, espirais e centelhas.
local TOM: Brilhos.Tom = { claro = rgb(255, 250, 226), cor = rgb(255, 190, 70), fundo = rgb(214, 96, 16) }
local function iluminar()
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local corpo = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not corpo then return end
	local pes = raiz.Position - Vector3.new(0, raiz.Size.Y / 2 + corpo.HipHeight - 0.15, 0)
	if Ajustes.ler("festa") == "pequena" then
		Brilhos.centelhas(pes, TOM, 30, 0.8, 1.5)
		Efeitos.som("Tchim", raiz.Position)
		return
	end
	Brilhos.relampago(pes + Vector3.new(math.random(-7, 7), 34, math.random(-7, 7)), pes, TOM, 0.16, 3)
	Brilhos.clarao(TOM, 0.2, 0.7)
	Brilhos.coluna(pes, TOM, 26, 4.6, 2.8)
	Brilhos.aneis(pes, TOM, 10, 3, 3.2)
	Brilhos.espirais(pes + Vector3.new(0, 0.4, 0), TOM, 3, 2.3, 4.4, 2.6)
	Brilhos.centelhas(pes, TOM, 60, 1, 2)
	Brilhos.lampada(raiz.Position, TOM.cor, 24, 1.6, 2.6)
	Efeitos.som("Raio", raiz.Position)
	Efeitos.som("Tchim", raiz.Position)
	Efeitos.som("Sininhos", raiz.Position)
	task.delay(0.35, Efeitos.som, "Tchim", raiz.Position, 1.5)
	Efeitos.tremer(0.4)
end

local function ocupada(): boolean
	-- A festa da missão ou do chefe vem primeiro.
	return playerGui:GetAttribute("FestaAberta") == true or playerGui:GetAttribute("ConversaAberta") == true or playerGui:GetAttribute("MochilaVigiliaAberta") == true
		or playerGui:GetAttribute("EvolucaoAberta") == true or playerGui:GetAttribute("AparenciaAberta") == true or playerGui:GetAttribute("AjustesAbertos") == true or playerGui:GetAttribute("LojaAberta") == true or playerGui:GetAttribute("EscolhaConcluida") ~= true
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
	local atributos, habilidades = Catalogo.pontosAte(agora)
	local atributosAntes, habilidadesAntes = Catalogo.pontosAte(antes)
	atributos, habilidades = atributos - atributosAntes, habilidades - habilidadesAntes
	numero.Text = tostring(antes)
	chamada.Text = if ganhos > 1 then string.format("Você subiu %d níveis!", ganhos) else "Você subiu de nível!"
	local partes = {}
	if atributos > 0 then table.insert(partes, string.format("+%d de atributo", atributos)) end
	if habilidades > 0 then table.insert(partes, string.format("+%d de habilidade", habilidades)) end
	pontos.Text = table.concat(partes, "   ·   ")
	-- O prêmio deste nível, ou o que vem a seguir, e o caminho até a próxima evolução.
	local ganho: string? = nil
	for n = antes + 1, agora do
		local premio = Catalogo.premioDoNivel(n)
		if premio then ganho = string.format("Prêmio do nível %d: %s", n, Catalogo.textoDoPremio(premio, jogador:GetAttribute("Classe"))) end
	end
	local evolucao = Objetivo.evolucao()
	local alvo, dela = Catalogo.proximoPremio(agora)
	extra.Text = ganho or if evolucao and alvo >= evolucao.alvo then "" else string.format("No nível %d: %s", alvo, Catalogo.textoDoPremio(dela, jogador:GetAttribute("Classe")))
	extra.TextColor3 = if ganho then rgb(150, 236, 190) else CLARO
	local falta = if evolucao then evolucao.alvo - agora else 0
	classe.Text = if not evolucao then "" elseif falta <= 0 then string.format("A prova de %s está aberta!", evolucao.nome)
		else string.format("%s %d %s para virar %s", if falta == 1 then "Falta" else "Faltam", falta, if falta == 1 then "nível" else "níveis", evolucao.nome)
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	gastar.Text = if teclado then Pecas.comTecla("Usar pontos", "T", 15) else "Usar pontos"
	ajustar()
	local tamanho = base:GetAttribute("Tamanho") :: number
	escala.Scale, raios.Rotation = tamanho * 0.3, 0
	pontos.TextTransparency, pontos.TextStrokeTransparency = 1, 1
	gastar.Visible = false
	tela.Enabled = true
	iluminar()
	salpicar()
	estrela.Rotation, estrela.Size, estrela.ImageTransparency = 0, px(760, 760), 0
	circulo.Rotation, circulo.ImageTransparency = 0, 0.25
	onda.Size, onda.ImageTransparency = px(100, 100), 0
	reflexo.Offset = Vector2.new(-1, 0)
	TweenService:Create(estrela, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = px(430, 430), ImageTransparency = 0.25 }):Play()
	TweenService:Create(estrela, TweenInfo.new(DURACAO + 1, Enum.EasingStyle.Linear), { Rotation = 60 }):Play()
	TweenService:Create(circulo, TweenInfo.new(DURACAO + 1, Enum.EasingStyle.Linear), { Rotation = -240 }):Play()
	TweenService:Create(onda, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = px(900, 900), ImageTransparency = 1 }):Play()
	TweenService:Create(reflexo, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 1, false, 0.5), { Offset = Vector2.new(1, 0) }):Play()
	TweenService:Create(escala, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = tamanho }):Play()
	TweenService:Create(raios, TweenInfo.new(DURACAO + 1, Enum.EasingStyle.Linear), { Rotation = 160 }):Play()

	-- O número sobe até o nível novo e dá um salto.
	task.wait(0.35)
	for n = antes + 1, agora do
		if vez ~= minha then return end
		numero.Text, numero.TextSize = tostring(n), 100
		TweenService:Create(numero, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { TextSize = 90 }):Play()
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
-- O nível que chega com o progresso salvo não é conquista nova.
while not jogador:GetAttribute("PerfilPronto") do jogador:GetAttributeChangedSignal("PerfilPronto"):Wait() end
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
for _, nome in { "ConversaAberta", "MochilaVigiliaAberta", "EvolucaoAberta", "AparenciaAberta", "AjustesAbertos", "LojaAberta" } do
	playerGui:GetAttributeChangedSignal(nome):Connect(function()
		if playerGui:GetAttribute(nome) == true and tela.Enabled then esconder() end
	end)
end

tela.Parent = playerGui
