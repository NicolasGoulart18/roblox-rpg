--!strict
-- A peça em 3D num quadro, a célula da bolsa e as cores de cada raridade.
-- Usados pelo inventário, pela forja e pelos prêmios.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))

local Retratos = {}
local vitrine = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Vitrine")
local v, cf, rgb, px = Vector3.new, CFrame.new, Color3.fromRGB, UDim2.fromOffset
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local quadro, traco, sombrear, losango, envelhecer = Pecas.quadro, Pecas.traco, Pecas.sombrear, Pecas.losango, Pecas.envelhecer
local bronze, ouro, couro = Pecas.cores.bronze, Pecas.cores.ouro, Pecas.cores.couro

Retratos.raridade = {
	Inicial = rgb(150, 124, 96), Comum = rgb(86, 142, 70), Raro = rgb(56, 116, 196), ["Épico"] = rgb(152, 70, 190),
} :: { [string]: Color3 }
-- Tom da luz, cor do texto no pergaminho e força do efeito.
Retratos.luzes = {
	Comum = { { claro = rgb(236, 255, 214), cor = rgb(120, 214, 84), fundo = rgb(34, 120, 52) }, rgb(58, 104, 44), 1 },
	Raro = { { claro = rgb(222, 240, 255), cor = rgb(64, 142, 255), fundo = rgb(26, 52, 190) }, rgb(36, 84, 160), 1.5 },
	["Épico"] = { { claro = rgb(255, 228, 255), cor = rgb(188, 70, 255), fundo = rgb(88, 18, 214) }, rgb(118, 40, 156), 2.4 },
} :: { [string]: { any } }

-- Quantidade de cada peça, publicada pelo servidor como "id:n,id:n".
function Retratos.estoque(): { [string]: number }
	local lista: { [string]: number } = {}
	for id, n in string.gmatch((Players.LocalPlayer:GetAttribute("Estoque") :: string?) or "", "([%w_]+):(%d+)") do
		lista[id] = tonumber(n) :: number
	end
	return lista
end
-- O mesmo, sem a arma que está na mão: ela não pode ir para a forja.
function Retratos.livres(): { [string]: number }
	local lista = Retratos.estoque()
	local emUso = Players.LocalPlayer:GetAttribute("ArmaItem")
	if typeof(emUso) == "string" and lista[emUso] then lista[emUso] -= 1 end
	return lista
end

-- Um par de botas de couro para a amostra.
local function montarBotas(): Model
	local modelo = Instance.new("Model")
	local pele, escuro = rgb(122, 74, 44), rgb(52, 34, 24)
	local function parte(tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.CFrame, b.Color, b.Material = true, tamanho, pose, cor, material
		if forma then b.Shape = forma end
		b.Parent = modelo
	end
	for _, pe in { cf(-0.62, 0, 0.1) * giro(0, 9, 0), cf(0.62, 0, -0.1) * giro(0, -9, 0) } do
		local emPe = giro(0, 0, 90)
		parte(v(1.5, 0.92, 0.92), pe * cf(0, 0.95, 0.35) * emPe, pele, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.42, 1.12, 1.12), pe * cf(0, 1.62, 0.35) * emPe, rgb(150, 98, 60), Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.14, 1.0, 1.0), pe * cf(0, 0.72, 0.35) * emPe, escuro, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.9, 0.5, 1.1), pe * cf(0, 0.1, -0.1), pele, Enum.Material.Leather)
		parte(v(0.5, 0.9, 0.9), pe * cf(0, 0.1, -0.62) * emPe, pele, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.9, 0.42, 0.5), pe * cf(0, 0.5, -0.28), pele, Enum.Material.Leather, Enum.PartType.Wedge)
		parte(v(0.98, 0.16, 1.3), pe * cf(0, -0.22, 0.12), escuro, Enum.Material.Wood)
		parte(v(0.16, 0.98, 0.98), pe * cf(0, -0.22, -0.6) * emPe, escuro, Enum.Material.Wood, Enum.PartType.Cylinder)
		parte(v(0.3, 0.3, 0.1), pe * cf(0, 0.72, -0.16), ouro, Enum.Material.Metal)
	end
	return modelo
end

-- A peça em 3D dentro de um quadro. Devolve a função que a gira.
function Retratos.peca(pai: GuiObject, id: string): ((number) -> ())?
	local item = Catalogo.itens[id]
	local molde = if item.tipo == "Botas" then montarBotas() else vitrine:FindFirstChild(id)
	if not molde or not molde:IsA("Model") then
		Pecas.desenharGlifo(pai, if Pecas.glifos[item.tipo] then item.tipo else "Espada", ouro, 0)
		return nil
	end
	local janela = Instance.new("ViewportFrame")
	janela.Name = "Peca"
	janela.BackgroundTransparency, janela.Size = 1, UDim2.fromScale(1, 1)
	janela.Ambient, janela.LightColor, janela.LightDirection = rgb(150, 138, 128), rgb(255, 236, 206), v(-0.6, -0.8, -1)
	local modelo = molde:Clone()
	if item.tipo ~= "Botas" then modelo:PivotTo(CFrame.identity) end
	-- Beam não aparece em ViewportFrame. A corda do arco vira uma peça fina.
	for _, corda in modelo:GetDescendants() do
		if not corda:IsA("Beam") or not corda.Attachment0 or not corda.Attachment1 then continue end
		local a, b = corda.Attachment0.WorldPosition, corda.Attachment1.WorldPosition
		local fio = Instance.new("Part")
		fio.Anchored, fio.Color, fio.Material = true, rgb(226, 212, 180), Enum.Material.SmoothPlastic
		fio.Size, fio.CFrame = v(0.06, 0.06, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b)
		fio.Parent = modelo
	end
	local caixa, tamanho = modelo:GetBoundingBox()
	local centro = modelo:GetPivot():PointToObjectSpace(caixa.Position)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	local deitada = item.espaco == "arma"
	local inclina = if deitada then -38 else 0
	local extensao = if deitada then tamanho.Y * 0.88 else math.max(tamanho.X, tamanho.Y) * 1.2
	camera.CFrame = cf(0, 0, extensao / 2 / math.tan(math.rad(10)))
	camera.Parent = janela
	janela.CurrentCamera = camera
	local frente = if item.tipo == "Escudo" or item.tipo == "Colete" or item.tipo == "Elmo" or item.tipo == "Calças" then 180 elseif item.tipo == "Arco" then 90 elseif item.tipo == "Botas" then 150 else 0
	local function girar(angulo: number)
		modelo:PivotTo(giro(if item.tipo == "Botas" then 14 else 0, 0, inclina) * giro(0, frente + angulo, 0) * cf(-centro))
	end
	girar(if item.tipo == "Escudo" then 14 elseif item.tipo == "Elmo" or item.tipo == "Calças" then 24 else 0)
	modelo.Parent = janela
	janela.Parent = pai
	return girar
end

export type Celula = { conta: TextLabel, botao: TextButton, miolo: Frame, borda: UIStroke, lacre: Frame, brilho: Frame, gema: Frame, id: string? }
function Retratos.celula(pai: Instance, nome: string): Celula
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.BackgroundColor3, b.BorderSizePixel = nome, "", couro, 0
	b.AutoButtonColor = false
	sombrear(b, rgb(150, 140, 132))
	local borda = traco(b, bronze, 1.5)
	-- Fundo cavado, com um losango gravado e a luz da raridade subindo de baixo
	envelhecer(b, rgb(10, 6, 4), 0.6, 9)
	local brilho = quadro(b, "Raridade", rgb(255, 255, 255))
	brilho.Position, brilho.Size, brilho.Visible = UDim2.fromScale(0, 0.35), UDim2.fromScale(1, 0.65), false
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = 270, NumberSequence.new(0.35, 1), brilho
	local gravado = quadro(b, "Gravado", couro)
	gravado.BackgroundTransparency, gravado.AnchorPoint, gravado.Rotation = 1, Vector2.new(0.5, 0.5), 45
	gravado.Position, gravado.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.3, 0.3)
	traco(gravado, bronze, 1).Transparency = 0.55
	local miolo = quadro(b, "Miolo", couro)
	miolo.BackgroundTransparency, miolo.Size, miolo.ZIndex = 1, UDim2.fromScale(1, 1), 2
	local friso = quadro(b, "Friso", couro)
	friso.BackgroundTransparency, friso.Position, friso.Size, friso.ZIndex = 1, px(3, 3), UDim2.new(1, -6, 1, -6), 2
	traco(friso, ouro, 1).Transparency = 0.72
	local gema = losango(b, UDim2.new(0.5, 0, 1, 0), 7, ouro)
	gema.Name, gema.Visible, gema.ZIndex = "Gema", false, 3
	traco(gema, rgb(28, 16, 10), 1)
	-- Quantas cópias há na bolsa
	local conta = Pecas.escrever(b, "Conta", "", Enum.Font.Merriweather, Pecas.cores.creme)
	conta.AnchorPoint, conta.Position, conta.Size = Vector2.new(1, 1), UDim2.new(1, -5, 1, -4), px(40, 16)
	conta.TextXAlignment, conta.TextSize, conta.ZIndex = Enum.TextXAlignment.Right, 14, 4
	conta.TextStrokeColor3, conta.TextStrokeTransparency = rgb(20, 10, 6), 0.25
	-- Lacre de cera: marca o que está em uso.
	local lacre = quadro(b, "EmUso", rgb(166, 34, 30))
	lacre.AnchorPoint, lacre.Position, lacre.Size = Vector2.new(0.5, 0.5), UDim2.new(1, -9, 0, 9), px(15, 15)
	lacre.Visible, lacre.ZIndex = false, 3
	local redondo = Instance.new("UICorner")
	redondo.CornerRadius, redondo.Parent = UDim.new(1, 0), lacre
	sombrear(lacre, rgb(150, 120, 120))
	traco(lacre, rgb(84, 14, 12), 1)
	losango(lacre, UDim2.fromScale(0.5, 0.5), 5, rgb(236, 176, 120))
	-- A célula cresce um pouco sob o mouse ou o controle.
	local escala = Instance.new("UIScale")
	escala.Parent = b
	local c: Celula = { conta = conta, botao = b, miolo = miolo, borda = borda, lacre = lacre, brilho = brilho, gema = gema }
	local function apontar(sobre: boolean)
		b.ZIndex = if sobre then 2 else 1
		TweenService:Create(escala, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = if sobre and c.id then 1.06 else 1 }):Play()
	end
	b.MouseEnter:Connect(function() apontar(true) end)
	b.MouseLeave:Connect(function() apontar(false) end)
	b.SelectionGained:Connect(function() apontar(true) end)
	b.SelectionLost:Connect(function() apontar(false) end)
	b.Parent = pai
	return c
end

return Retratos
