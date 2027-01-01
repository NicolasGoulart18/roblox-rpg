--!strict
-- Avisos do salvamento: a espera na entrada, quando o progresso demora, e a falha durante o jogo.
-- Só mostra o que o servidor informa no atributo Salvamento.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local jogador = Players.LocalPlayer
local DEMORA = 2 -- segundos de tela preta antes de explicar a espera
local ESPERAS: { [string]: string } = {
	Ocupado = "Seu progresso ainda está sendo guardado no outro servidor. Já já você entra.",
	Falhou = "O Roblox demorou para responder. Seu progresso está guardado. Tentando de novo…",
	Novo = "O jogo foi atualizado. Saia e entre de novo para continuar.",
	Estranho = "Não foi possível ler seu progresso. Nada foi apagado. Tentando de novo…",
}

local tela = Instance.new("ScreenGui")
tela.Name, tela.ResetOnSpawn, tela.DisplayOrder = "AvisoDeSalvamento", false, 60
tela.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local texto = Instance.new("TextLabel")
texto.Name = "Recado"
texto.BackgroundTransparency, texto.TextTransparency = 1, 1
texto.Font, texto.TextSize, texto.TextWrapped = Enum.Font.Merriweather, 20, true
texto.TextColor3, texto.TextStrokeColor3 = Color3.fromRGB(246, 226, 188), Color3.fromRGB(20, 14, 10)
texto.AnchorPoint, texto.Position, texto.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.84, 0.3)
local limite = Instance.new("UISizeConstraint")
limite.MaxSize, limite.Parent = Vector2.new(560, 160), texto
texto.Parent = tela
tela.Parent = jogador:WaitForChild("PlayerGui")

local function mostrar(frase: string?)
	if frase then texto.Text = frase end
	TweenService:Create(texto, TweenInfo.new(0.4), { TextTransparency = if frase then 0 else 1, TextStrokeTransparency = if frase then 0.4 else 1 }):Play()
end

local inicio = os.clock()
while not jogador:GetAttribute("PerfilPronto") do
	if os.clock() - inicio > DEMORA then
		local frase = ESPERAS[tostring(jogador:GetAttribute("Salvamento"))] or "Preparando sua jornada…"
		if texto.Text ~= frase then mostrar(frase) end
	end
	task.wait(0.25)
end
mostrar(nil)
task.wait(0.5)

-- Em jogo, o aviso fica pequeno, embaixo da barra do Roblox, só enquanto a gravação falha.
texto.AnchorPoint, texto.Position, texto.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.new(0.5, 0, 0, 44)
texto.TextSize = 15
local function conferir()
	mostrar(if jogador:GetAttribute("Salvamento") == "Falhando" then "Não conseguimos salvar agora. Tentando de novo…" else nil)
end
jogador:GetAttributeChangedSignal("Salvamento"):Connect(conferir)
conferir()
