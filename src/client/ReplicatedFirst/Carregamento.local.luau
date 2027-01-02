--!strict
-- Tela de carregamento: o nome do jogo, o farol ao fundo e a fileira de lampiões que acende até ele.
-- Roda antes de tudo. A tela inicial conta as etapas no atributo "Carga" e espera "CargaPronta".
-- Só apresentação. Se a tela inicial não responder, esta sai sozinha.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local LOGO, FUNDO = "rbxassetid://105431929918700", "rbxassetid://105048213272793"
local APAGADA, ACESA = "rbxassetid://120916713687838", "rbxassetid://81183641192992"
local GOTICA = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold)
local LETRA = Font.fromEnum(Enum.Font.Merriweather)
-- Onde cada luz fica no desenho da trilha, de 1600 por 430, e até onde a parte acesa aparece.
local LUZES = { { 210, 250, 340 }, { 470, 250, 600 }, { 730, 250, 860 }, { 990, 250, 1150 }, { 1390, 90, 1600 } }
local RITMO, ESPERA = 0.42, 45 -- segundos entre uma luz e outra, e o máximo sem resposta
local ETAPAS = { "Chegando à ilha", "Procurando o seu diário", "Levantando o farol", "Afiando as armas", "Acendendo a fogueira" }
local DICAS = {
	"Três armas do mesmo tipo e da mesma raridade viram uma melhor na forja.",
	"A cada 8 vitórias sem achar arma, a próxima vem certa.",
	"A fonte do santuário cura e deixa seus golpes mais fortes por 5 minutos.",
	"Dormir na taverna devolve fôlego mais rápido por 5 minutos.",
	"Há baús escondidos pela ilha. Quem abre primeiro leva.",
	"Quem levanta a guarda na hora exata do golpe apara o ataque.",
	"O peixe dourado do quebra-mar vale 15 moedas.",
	"Cuidado ao revirar gavetas. O dono da casa pode ver.",
}

local gui = Instance.new("ScreenGui")
gui.Name, gui.ScreenInsets, gui.DisplayOrder, gui.ResetOnSpawn = "Carregamento", Enum.ScreenInsets.None, 58, false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local noite = Instance.new("Frame")
noite.Name, noite.Size, noite.BackgroundColor3, noite.BorderSizePixel, noite.Parent = "Noite", UDim2.fromScale(1, 1), rgb(8, 9, 22), 0, gui
noite.Active, noite.ClipsDescendants = true, true
gui.Parent = playerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()

local function imagem(pai: Instance, nome: string, id: string, ajuste: Enum.ScaleType?): ImageLabel
	local i = Instance.new("ImageLabel")
	i.Name, i.BackgroundTransparency, i.Image, i.ImageTransparency = nome, 1, id, 1
	i.ScaleType = ajuste or Enum.ScaleType.Stretch
	i.Parent = pai
	return i
end
local function escrever(nome: string, fonte: Font, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.FontFace, t.TextColor3, t.BackgroundTransparency, t.TextTransparency = nome, "", fonte, cor, 1, 1
	t.AnchorPoint, t.TextWrapped = MEIO, true
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency, s.Parent = rgb(10, 7, 14), 1.6, 1, t
	t.Parent = gui
	return t
end

local fundo = imagem(noite, "Farol", FUNDO, Enum.ScaleType.Crop)
fundo.AnchorPoint, fundo.Position = MEIO, UDim2.fromScale(0.5, 0.5)
local calmo = GuiService.ReducedMotionEnabled
fundo.Size = if calmo then UDim2.fromScale(1, 1) else UDim2.fromScale(1.08, 1.08)
-- Escurece em cima e embaixo, onde ficam o nome e a trilha.
local veu = Instance.new("Frame")
veu.Name, veu.Size, veu.BackgroundColor3, veu.BorderSizePixel, veu.ZIndex, veu.Parent = "Veu", UDim2.fromScale(1, 1), rgb(6, 7, 18), 0, 2, noite
veu.BackgroundTransparency = 1
local fade = Instance.new("UIGradient")
fade.Rotation = 90
fade.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.62), NumberSequenceKeypoint.new(0.62, 0.45), NumberSequenceKeypoint.new(1, 0.02),
})
fade.Parent = veu

local logo = imagem(gui, "Logo", LOGO)
logo.ZIndex = 5
local trilha = Instance.new("Frame")
trilha.Name, trilha.BackgroundTransparency, trilha.AnchorPoint, trilha.ZIndex, trilha.Parent = "Trilha", 1, Vector2.new(0.5, 1), 3, gui
local apagada = imagem(trilha, "Apagada", APAGADA)
apagada.Size = UDim2.fromScale(1, 1)
local janela = Instance.new("Frame") -- mostra a parte acesa da esquerda para a direita
janela.Name, janela.BackgroundTransparency, janela.ClipsDescendants, janela.ZIndex, janela.Parent = "Janela", 1, true, 2, trilha
janela.Size = UDim2.fromScale(0, 1)
local acesa = imagem(janela, "Acesa", ACESA)
local etapa = escrever("Etapa", GOTICA, rgb(255, 222, 156))
local dica = escrever("Dica", LETRA, rgb(226, 212, 190))

local function arrumar()
	local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	if w < 2 or h < 2 then return end
	local emPe = w < h * 0.85
	local lLogo = if emPe then math.min(w * 1.1, 640) else math.min(h * 0.79, w * 0.6)
	logo.Size = px(lLogo, lLogo * 0.672)
	logo.Position = px((w - lLogo) / 2 + lLogo * 0.09, if emPe then h * 0.1 else h * 0.01) -- o desenho tem uma folga à direita
	local lTrilha = if emPe then w * 0.96 else math.min(h * 1.2, w * 0.72)
	local aTrilha = lTrilha * 430 / 1600
	local letra = math.clamp(h * 0.046, 20, 40)
	local pe = letra * 3.1
	trilha.Size, trilha.Position = px(lTrilha, aTrilha), px(w / 2, h - pe)
	acesa.Size = px(lTrilha, aTrilha)
	etapa.TextSize, etapa.Position, etapa.Size = letra, px(w / 2, h - pe + letra * 0.55), px(w * 0.9, letra * 1.2)
	dica.TextSize = math.clamp(h * 0.024, 13, 20)
	dica.Position, dica.Size = px(w / 2, h - letra * 1.1), px(math.min(w * 0.9, 900), dica.TextSize * 2.6)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)
arrumar()

local function mudar(alvo: Instance, tempo: number, valores: { [string]: any }, estilo: Enum.EasingStyle?, rumo: Enum.EasingDirection?)
	local t = TweenService:Create(alvo, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Sine, rumo or Enum.EasingDirection.Out), valores)
	t:Play()
	return t
end
-- Uma luz acende: um anel que abre e brasas que sobem.
local function acender(n: number)
	local l = LUZES[n]
	mudar(janela, 0.4, { Size = UDim2.fromScale(l[3] / 1600, 1) })
	if calmo then return end
	local lugar = UDim2.fromScale(l[1] / 1600, l[2] / 430)
	local ultimo = n == #LUZES
	local anel = Instance.new("Frame")
	anel.AnchorPoint, anel.Position, anel.Size, anel.BackgroundColor3, anel.BackgroundTransparency = MEIO, lugar, px(10, 10), rgb(255, 196, 104), 0.7
	anel.ZIndex = 4
	local canto, risco = Instance.new("UICorner"), Instance.new("UIStroke")
	canto.CornerRadius, canto.Parent = UDim.new(0.5, 0), anel
	risco.Color, risco.Thickness, risco.Parent = rgb(255, 224, 160), 3, anel
	anel.Parent = trilha
	local lado = trilha.AbsoluteSize.Y * (if ultimo then 1 else 0.55)
	mudar(anel, 0.6, { Size = px(lado, lado), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
	mudar(risco, 0.6, { Transparency = 1, Thickness = 0.5 }, Enum.EasingStyle.Quart)
	task.delay(0.65, function() anel:Destroy() end)
	for _ = 1, if ultimo then 22 else 9 do
		local b = Instance.new("Frame")
		local t = math.random(2, 5)
		b.AnchorPoint, b.Position, b.Size, b.Rotation, b.BorderSizePixel = MEIO, lugar, px(t, t), 45, 0
		b.BackgroundColor3, b.ZIndex, b.Parent = rgb(255, math.random(150, 225), 90), 4, trilha
		local tempo = 0.6 + math.random() * 0.7
		mudar(b, tempo, { Position = lugar + px((math.random() - 0.5) * lado * 1.1, -math.random() * lado * 0.8), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
		task.delay(tempo, function() b:Destroy() end)
	end
end

-- Tudo entra junto: espera as quatro imagens por pouco tempo.
local vieram = false
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync({ fundo, logo, apagada, acesa }) end)
	vieram = true
end)
local inicio = os.clock()
while not vieram and os.clock() - inicio < 3 do RunService.PreRender:Wait() end
for _, i in { fundo, logo, apagada, acesa } do mudar(i, 0.45, { ImageTransparency = 0 }) end
mudar(veu, 0.45, { BackgroundTransparency = 0 })
for _, t in { etapa, dica } do
	mudar(t, 0.45, { TextTransparency = 0 })
	mudar(t:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.45, { Transparency = 0.25 })
end
if not calmo then mudar(fundo, 9, { Size = UDim2.fromScale(1, 1) }) end

local sorteada = math.random(#DICAS)
dica.Text, etapa.Text = DICAS[sorteada], ETAPAS[1]
local trocaDica = os.clock() + 5
local brilho = RunService.PreRender:Connect(function()
	local t = os.clock()
	acesa.ImageColor3 = Color3.fromHSV(0, 0, 0.94 + 0.04 * math.sin(t * 7) + 0.02 * math.sin(t * 17))
	if t > trocaDica then
		trocaDica, sorteada = t + 5, sorteada % #DICAS + 1
		dica.Text = DICAS[sorteada]
	end
end)

local acesas, desde = 0, os.clock()
while acesas < #LUZES do
	task.wait(RITMO)
	local carga = tonumber(playerGui:GetAttribute("Carga")) or 0
	if carga > acesas then
		acesas += 1
		desde = os.clock()
		acender(acesas)
		etapa.Text = ETAPAS[acesas + 1] or "Tudo pronto"
	elseif os.clock() - desde > ESPERA then
		break
	elseif os.clock() - desde > 12 then
		etapa.Text = "Falta pouco. A ilha ainda está chegando"
	end
end
task.wait(0.45)

-- O nome desliza até o lugar dele na tela inicial, e o farol de verdade aparece atrás.
playerGui:SetAttribute("CargaPronta", true)
local menu = playerGui:FindFirstChild("MenuInicial")
local destino = menu and menu:FindFirstChild("Logo")
mudar(fundo, 0.3, { Size = UDim2.fromScale(1, 1) })
for _, i in { apagada, acesa } do mudar(i, 0.35, { ImageTransparency = 1 }) end
for _, t in { etapa, dica } do
	mudar(t, 0.3, { TextTransparency = 1 })
	mudar(t:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.3, { Transparency = 1 })
end
mudar(veu, 0.8, { BackgroundTransparency = 1 })
mudar(fundo, 0.9, { ImageTransparency = 1 })
mudar(noite, 0.9, { BackgroundTransparency = 1 })
if destino and destino:IsA("ImageLabel") then
	local tempo = if calmo then 0 else 0.85
	local lugar = destino.AbsolutePosition - gui.AbsolutePosition
	mudar(logo, tempo, { Position = px(lugar.X, lugar.Y), Size = px(destino.AbsoluteSize.X, destino.AbsoluteSize.Y) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	task.wait(math.max(tempo, 0.9) + 0.05)
	destino.ImageTransparency = 0
else
	mudar(logo, 0.6, { ImageTransparency = 1 })
	task.wait(0.95)
end
brilho:Disconnect()
gui:Destroy()
