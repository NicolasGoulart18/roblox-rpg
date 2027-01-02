--!strict
-- Botões de luta no celular: redondos, em volta do pulo, ao alcance do polegar direito.
-- No teclado e no controle, a mesma família vira uma fileira no centro de baixo.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Hud = require(script.Parent:WaitForChild("PecasDoHud"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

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
	Segundo = { x = -213, y = -97, lado = 58 },
}
-- Em pé falta largura: o rolamento sobe e deixa o direcional livre.
local EM_PE: { [string]: Lugar } = table.clone(DEITADO)
EM_PE.Rolar = { x = 4, y = -142, lado = 58 }
EM_PE.Segundo = { x = -110, y = -136, lado = 58 }

local ICONE: { [string]: string } = {
	Defender = "escudo", Esquivar = "esquiva", Atacar = "espada", Pesado = "pesado", Rolar = "rolar",
	guerreiro = "investida", arqueiro = "chuva", mago = "fogo", guerreiro2 = "terra", arqueiro2 = "perfurar", mago2 = "raios", Arco = "arco", Cajado = "cajado",
}

local function pulo(): GuiObject?
	local toque = playerGui:FindFirstChild("TouchGui")
	local botao = toque and toque:FindFirstChild("JumpButton", true)
	return if botao and botao:IsA("GuiObject") and botao.AbsoluteSize.X > 10 then botao else nil
end

-- Ícone, nome e tecla do botão. O nome só aparece com o mouse em cima ou nos primeiros segundos.
function Toque.rotular(botao: TextButton, titulo: string, chave: string, tecla: string?)
	Hud.trocarIcone(botao, ICONE[chave] or "espada", 0.58);
	(botao :: any).Legenda.Text = titulo
	local etiqueta = botao:FindFirstChild("Tecla") or Hud.tecla(botao, "")
	local e = etiqueta :: TextLabel
	e.Text, e.Visible = tecla or "", tecla ~= nil
	e.Size = px(if tecla and #tecla > 1 then 22 else 17, 15)
end

-- Durante a espera, o desenho sai e dá lugar aos segundos.
function Toque.esconderDesenho(botao: TextButton, sim: boolean)
	botao:SetAttribute("Esperando", sim)
	local icone = botao:FindFirstChild("Icone")
	if icone and icone:IsA("GuiObject") then icone.Visible = not sim end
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
	escala *= Ajustes.botoes()
	acoes.AnchorPoint, acoes.Position, acoes.Size = Vector2.zero, px(0, 0), UDim2.fromScale(1, 1)
	local lugares = if tam.X < 560 then EM_PE else DEITADO
	for _, botao in botoes do
		local l = lugares[botao.Name]
		local lado = l.lado * escala
		botao.AnchorPoint, botao.Size = Vector2.new(0.5, 0.5), px(lado, lado)
		botao.Position = px(math.min(centro.X + l.x * escala, tam.X - lado / 2 - 2), centro.Y + l.y * escala)
		-- No toque o nome fica dentro do botão, pequeno, e some quando o jogador já aprendeu.
		local legenda = (botao :: any).Legenda :: TextLabel
		legenda.AnchorPoint, legenda.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -2)
		legenda.TextSize = math.round(lado * 0.17)
	end
end

-- Fileira no centro de baixo, para o computador e o controle. O golpe especial é maior.
function Toque.desarrumar(acoes: Frame, botoes: { TextButton }, tela: Vector2)
	local escala = math.min(math.clamp(math.min((tela.X - 24) / 410, tela.Y / 560), 0.62, 1) * Ajustes.botoes(), math.max(0.62, (tela.X - 24) / 410))
	local comum, maior, vao = 48 * escala, 62 * escala, 10 * escala
	acoes.AnchorPoint = Vector2.new(0.5, 1)
	acoes.Size = px(comum * (#botoes - 1) + maior + vao * (#botoes - 1), maior)
	acoes.Position = UDim2.new(0.5, 0, 1, -18)
	local x = 0
	for _, botao in botoes do
		local lado = if botao.Name == "Especial" then maior else comum
		botao.AnchorPoint, botao.Position, botao.Size = Vector2.new(0, 0.5), UDim2.new(0, x, 0.5, 0), px(lado, lado)
		x += lado + vao
		local legenda = (botao :: any).Legenda :: TextLabel
		legenda.AnchorPoint, legenda.Position, legenda.TextSize = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -6), 12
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
