--!strict
-- Botões de luta no celular: redondos, em volta do pulo, ao alcance do polegar direito.
-- No teclado e no controle, a faixa comum continua valendo.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Glifos = require(script.Parent:WaitForChild("GlifosDaArvore"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local px = UDim2.fromOffset
local Toque = {}

-- Centro a partir do pulo e diâmetro. Medidas para o pulo de 70 pixels do celular.
type Lugar = { x: number, y: number, lado: number }
local DEITADO: { [string]: Lugar } = {
	Atacar = { x = -90, y = 4, lado = 76 },
	Esquivar = { x = 4, y = -76, lado = 58 },
	Pesado = { x = -74, y = -74, lado = 58 },
	Defender = { x = -162, y = 8, lado = 58 },
	Especial = { x = -147, y = -63, lado = 62 },
	Rolar = { x = -222, y = -30, lado = 58 },
}
-- Em pé falta largura: o rolamento sobe e deixa o direcional livre.
local EM_PE: { [string]: Lugar } = table.clone(DEITADO)
EM_PE.Rolar = { x = 4, y = -142, lado = 58 }

local GLIFO: { [string]: string } = {
	Defender = "checked-shield", Esquivar = "wingfoot", Atacar = "broadsword", Pesado = "sword-wound", Rolar = "volta",
	guerreiro = "crossed-swords", arqueiro = "chuva", mago = "chama", Arco = "arco", Cajado = "cajado",
}

local function pulo(): GuiObject?
	local toque = playerGui:FindFirstChild("TouchGui")
	local botao = toque and toque:FindFirstChild("JumpButton", true)
	return if botao and botao:IsA("GuiObject") and botao.AbsoluteSize.X > 10 then botao else nil
end

-- Mostra o ícone e o nome curto no lugar do texto comum.
function Toque.rotular(botao: TextButton, titulo: string, chave: string)
	local rosto = botao:FindFirstChild("Rosto")
	if not rosto then
		local novo = Pecas.quadro(botao, "Rosto", Pecas.cores.creme)
		novo.BackgroundTransparency, novo.Size, novo.ZIndex = 1, UDim2.fromScale(1, 1), 2
		local legenda = Pecas.escrever(novo, "Legenda", "", Enum.Font.GrenzeGotisch, Pecas.cores.creme)
		legenda.TextXAlignment, legenda.ZIndex = Enum.TextXAlignment.Center, 3
		legenda.AnchorPoint, legenda.Position, legenda.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.75), UDim2.fromScale(1.1, 0.3)
		legenda.TextStrokeColor3, legenda.TextStrokeTransparency = Color3.fromRGB(24, 12, 8), 0.3
		rosto = novo
	end
	local f = rosto :: Frame
	local desenho = GLIFO[chave]
	if f:GetAttribute("Desenho") ~= desenho then
		f:SetAttribute("Desenho", desenho)
		local velho = f:FindFirstChild("Selo")
		if velho then velho:Destroy() end
		if desenho then
			local selo = Glifos.desenhar(f, desenho, Pecas.cores.creme, 0.42)
			selo.Position, selo.Visible = UDim2.fromScale(0.5, 0.38), f:GetAttribute("Esperando") ~= true
		end
	end
	(f :: any).Legenda.Text = titulo
end

-- Durante a espera, o desenho sai e dá lugar aos segundos.
function Toque.esconderDesenho(botao: TextButton, sim: boolean)
	local rosto = botao:FindFirstChild("Rosto")
	if rosto then rosto:SetAttribute("Esperando", sim) end
	local selo = rosto and rosto:FindFirstChild("Selo")
	if selo and selo:IsA("GuiObject") then selo.Visible = not sim end
end

local function redondo(botao: TextButton, sim: boolean)
	for _, d in botao:GetDescendants() do
		if d:IsA("UICorner") then d.CornerRadius = if sim then UDim.new(0.5, 0) else UDim.new(0, 4) end
	end
end

-- Afunda enquanto o dedo está em cima.
function Toque.afundar(botao: TextButton, aoTocar: () -> ())
	local escala = Instance.new("UIScale")
	escala.Parent = botao
	local function ir(valor: number)
		TweenService:Create(escala, TweenInfo.new(0.09, Enum.EasingStyle.Quad), { Scale = valor }):Play()
	end
	-- Vale ao encostar, sem esperar o dedo sair: na luta, a demora se sente.
	botao.InputBegan:Connect(function(entrada)
		if entrada.UserInputType ~= Enum.UserInputType.Touch or entrada.UserInputState ~= Enum.UserInputState.Begin then return end
		ir(0.88)
		aoTocar()
	end)
	botao.InputEnded:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch then ir(1) end
	end)
	-- Se uma tela abre com o dedo no botão, ele volta ao tamanho normal.
	local faixa = botao.Parent
	if faixa and faixa:IsA("GuiObject") then
		faixa:GetPropertyChangedSignal("Visible"):Connect(function() ir(1) end)
	end
end

function Toque.arrumar(gui: ScreenGui, acoes: Frame, botoes: { TextButton })
	local tam = gui.AbsoluteSize
	local referencia = pulo()
	local centro, escala = tam - Vector2.new(60, 55), 1
	if referencia then
		centro = referencia.AbsolutePosition + referencia.AbsoluteSize / 2 - gui.AbsolutePosition
		-- O pulo do tablet tem 120 pixels. Os outros crescem menos do que ele.
		escala = 1 + (referencia.AbsoluteSize.X / 70 - 1) * 0.6
	end
	acoes.AnchorPoint, acoes.Position, acoes.Size = Vector2.zero, px(0, 0), UDim2.fromScale(1, 1)
	local lugares = if tam.X < 560 then EM_PE else DEITADO
	for _, botao in botoes do
		local l = lugares[botao.Name]
		local lado = l.lado * escala
		botao.AnchorPoint, botao.Size = Vector2.new(0.5, 0.5), px(lado, lado)
		botao.Position = px(math.min(centro.X + l.x * escala, tam.X - lado / 2 - 2), centro.Y + l.y * escala)
		redondo(botao, true)
		local rosto = botao:FindFirstChild("Rosto") :: any
		if rosto then
			rosto.Visible = true
			rosto.Legenda.TextSize = math.round(lado * 0.27)
		end
	end
end

-- Volta à faixa de madeira do computador e do controle.
function Toque.desarrumar(acoes: Frame, botoes: { TextButton }, largura: number)
	acoes.AnchorPoint = Vector2.new(1, 1)
	acoes.Size = px(math.min(420, math.max(254, largura - 24)), 44)
	acoes.Position = UDim2.new(1, -12, 1, if largura < 560 then -158 else -92)
	for n, botao in botoes do
		botao.AnchorPoint = Vector2.zero
		botao.Position, botao.Size = UDim2.fromScale((n - 1) / #botoes, 0), UDim2.new(1 / #botoes, -3, 1, 0)
		botao.TextSize = if largura < 440 then 17 else 20
		redondo(botao, false)
		local rosto = botao:FindFirstChild("Rosto")
		if rosto then (rosto :: Frame).Visible = false end
	end
end

-- O pulo do Roblox nasce depois e muda de tamanho com a tela.
function Toque.acompanhar(mudou: () -> ())
	local function ligar(item: Instance)
		if item.Name == "JumpButton" and item:IsA("GuiObject") then
			item:GetPropertyChangedSignal("AbsolutePosition"):Connect(mudou)
			item:GetPropertyChangedSignal("AbsoluteSize"):Connect(mudou)
			mudou()
		end
	end
	local function vigiar(toque: Instance)
		if toque.Name ~= "TouchGui" then return end
		toque.DescendantAdded:Connect(ligar)
		for _, d in toque:GetDescendants() do ligar(d) end
	end
	playerGui.ChildAdded:Connect(vigiar)
	for _, c in playerGui:GetChildren() do vigiar(c) end
end

return Toque
