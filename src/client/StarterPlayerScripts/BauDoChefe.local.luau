--!strict
-- Baú do chefe na tela de cada jogador: aparece quando há baú ganho, abre e mostra o prêmio.
-- O sorteio e o crédito já foram feitos no servidor. Aqui é só apresentação.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local premioDoBau = rede:WaitForChild("Bau") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever = Pecas.cores, Pecas.escrever

type Premio = { moedas: number, item: string?, raridade: string?, repetido: number? }
-- Cor da luz, do texto no pergaminho e força do efeito.
local LUZES: { [string]: { any } } = {
	Comum = { rgb(150, 224, 120), rgb(58, 104, 44), 1 },
	Raro = { rgb(92, 160, 255), rgb(36, 84, 160), 1.5 },
	["Épico"] = { rgb(206, 104, 255), rgb(118, 40, 156), 2.4 },
}
local OURO = { rgb(255, 208, 110), rgb(140, 92, 26), 0.8 }

-- CARTÃO DO PRÊMIO
local tela = Instance.new("ScreenGui")
tela.Name = "PremioDoBau"
tela.ResetOnSpawn = false
tela.DisplayOrder = 9
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Enabled = false
local caixa, folha = Pecas.painel(tela, "Premio")
caixa.AnchorPoint = Vector2.new(0.5, 1)
Pecas.fita(caixa, "Baú do chefe", 170)
local escala = Instance.new("UIScale")
escala.Parent = caixa
local raridade = escrever(folha, "Raridade", "", Enum.Font.Merriweather, cores.tinta)
local nome = escrever(folha, "Nome", "", Enum.Font.GrenzeGotisch, cores.vinho)
local detalhe = escrever(folha, "Detalhe", "", Enum.Font.Garamond, cores.tinta)
for _, t in { raridade, nome, detalhe } do t.TextXAlignment = Enum.TextXAlignment.Center end
detalhe.TextWrapped = true

local function arrumar()
	local compacto = tela.AbsoluteSize.X < 620 or tela.AbsoluteSize.Y < 480
	local largura, altura = if compacto then 280 else 400, if compacto then 132 else 172
	caixa.Position = UDim2.new(0.5, 0, 1, if compacto then -14 else -40)
	caixa.Size = px(largura, altura)
	local y = if compacto then 16 else 24
	for _, dados in { { raridade, if compacto then 13 else 16 }, { nome, if compacto then 30 else 42 }, { detalhe, if compacto then 17 else 23 } } do
		local texto, tamanho = dados[1] :: TextLabel, dados[2] :: number
		local alto = tamanho * (if texto == detalhe then 2.1 else 1.12)
		texto.TextSize, texto.Position, texto.Size = tamanho, px(14, y), UDim2.new(1, -28, 0, alto)
		y += alto + 3
	end
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

local vez = 0
local function mostrarCartao(premio: Premio)
	vez += 1
	local minha = vez
	local item = premio.item and Catalogo.itens[premio.item]
	local luz = premio.raridade and LUZES[premio.raridade] or OURO
	raridade.Text = if item then string.upper(premio.raridade or "") else "SÓ MOEDAS DESTA VEZ"
	raridade.TextColor3 = luz[2]
	nome.Text = if item then item.nome else premio.moedas .. " moedas"
	if not item then
		detalhe.Text = "Vença o chefe de novo e tente a sorte."
	elseif premio.repetido then
		detalhe.Text = string.format("Você já tem esta peça: +%d moedas.\nMais %d moedas do baú.", premio.repetido, premio.moedas)
	else
		local status = Catalogo.status(premio.item)
		local ganho = if status then "Dano " .. Catalogo.numero(status.dano) else "Defesa +" .. item.defesa
		detalhe.Text = string.format("%s e %d moedas.\nEstá na sua bolsa. Equipe no Inventário.", ganho, premio.moedas)
	end
	arrumar()
	escala.Scale = 0.6
	tela.Enabled = true
	TweenService:Create(escala, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(5.5, function()
		if vez == minha then tela.Enabled = false end
	end)
end

-- BAÚ NO MAPA
local ocupado = false
local function mostrarBau(bau: Instance)
	local visivel = ocupado or (tonumber(jogador:GetAttribute("BausDoChefe")) or 0) > 0
	for _, d in bau:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = if visivel then 0 else 1
			if d.Name == "Colisor" then d.CanCollide = visivel end
		elseif d:IsA("ProximityPrompt") then
			d.Enabled = visivel and not ocupado
		end
	end
	local brilho = bau:FindFirstChild("Brilho") :: Highlight?
	if not brilho then
		local novo = Instance.new("Highlight")
		novo.Name, novo.FillColor, novo.FillTransparency, novo.OutlineColor = "Brilho", rgb(255, 196, 96), 0.86, rgb(255, 222, 150)
		novo.Parent = bau
		brilho = novo
	end
	(brilho :: Highlight).Enabled = visivel and not ocupado
end
local function sincronizar()
	for _, bau in CollectionService:GetTagged("BauDoChefe") do mostrarBau(bau) end
end
jogador:GetAttributeChangedSignal("BausDoChefe"):Connect(sincronizar)
CollectionService:GetInstanceAddedSignal("BauDoChefe"):Connect(function(bau) task.defer(mostrarBau, bau) end)

local function girarTampa(tampa: Model, fechada: CFrame, de: number, para: number, tempo: number, estilo: Enum.EasingStyle)
	local inicio = os.clock()
	while tampa.Parent do
		local t = math.min(1, (os.clock() - inicio) / tempo)
		local a = TweenService:GetValue(t, estilo, Enum.EasingDirection.Out)
		tampa:PivotTo(fechada * CFrame.Angles(math.rad(de + (para - de) * a), 0, 0))
		if t >= 1 then return end
		RunService.PreRender:Wait()
	end
end

local function parteDeLuz(tamanho: Vector3, cor: Color3, vida: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size = Enum.Material.Neon, cor, tamanho
	Debris:AddItem(p, vida)
	return p
end

local function abrir(bau: Model, tampa: Model, premio: Premio)
	local base = bau:GetPivot()
	local fechada = tampa:GetPivot()
	local boca = (base * CFrame.new(0, 2.3, 0)).Position
	local luz = premio.raridade and LUZES[premio.raridade] or OURO
	local cor, forca = luz[1] :: Color3, luz[3] :: number

	-- Treme antes de abrir, cada vez mais forte.
	Efeitos.som("Bloqueio", boca, 0.6)
	local inicio = os.clock()
	while os.clock() - inicio < 0.55 and tampa.Parent do
		local t = (os.clock() - inicio) / 0.55
		tampa:PivotTo(fechada * CFrame.Angles(math.rad(-math.abs(math.sin(t * 22)) * 5 * t), 0, 0))
		RunService.PreRender:Wait()
	end
	Efeitos.som("Quebra", boca, 0.9)
	Efeitos.poeira(boca, 8, 1.2)
	Efeitos.tremer(0.15 * forca)

	local lampada = Instance.new("PointLight")
	lampada.Color, lampada.Range, lampada.Brightness = cor, 8 + 2.5 * forca, 0
	local fonte = parteDeLuz(Vector3.one * 0.1, cor, 7)
	fonte.Transparency, fonte.Position, fonte.Parent = 1, boca, workspace
	lampada.Parent = fonte
	TweenService:Create(lampada, TweenInfo.new(0.4), { Brightness = 0.8 + 0.4 * forca }):Play()
	-- Facho para o céu. Quanto mais rara a peça, mais alto e largo.
	local facho = parteDeLuz(Vector3.new(14 * forca, 0.7 * forca, 0.7 * forca), cor, 7)
	facho.Shape = Enum.PartType.Cylinder
	facho.Transparency = 0.55
	facho.CFrame = CFrame.new(boca + Vector3.new(0, 7 * forca, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	facho.Parent = workspace
	TweenService:Create(facho, TweenInfo.new(if forca > 2 then 3.5 else 1.4), { Transparency = 1, Size = Vector3.new(14 * forca, 0.1, 0.1) }):Play()
	task.spawn(girarTampa, tampa, fechada, 0, -72, 0.55, Enum.EasingStyle.Back)
	Efeitos.recompensa(boca, { xp = 0, moedas = premio.moedas + (premio.repetido or 0) })

	-- A peça sobe girando e fica diante do jogador.
	local molde = premio.item and vitrine:FindFirstChild(premio.item)
	if molde and molde:IsA("Model") then
		local peca = molde:Clone()
		local _, tamanho = peca:GetBoundingBox()
		peca:ScaleTo(2.9 / math.max(tamanho.X, tamanho.Y, tamanho.Z))
		local meio = peca:GetBoundingBox()
		local centro = peca:GetPivot():PointToObjectSpace(meio.Position)
		local contorno = Instance.new("Highlight")
		contorno.FillTransparency, contorno.OutlineColor, contorno.DepthMode = 1, cor, Enum.HighlightDepthMode.Occluded
		contorno.Parent = peca
		peca.Parent = workspace
		Debris:AddItem(peca, 6.5)
		task.spawn(function()
			local comeco = os.clock()
			while peca.Parent do
				local t = os.clock() - comeco
				local subida = TweenService:GetValue(math.min(1, t / 0.9), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				peca:PivotTo(CFrame.new(boca + Vector3.new(0, -1 + 3.6 * subida + math.sin(t * 2) * 0.12, 0))
					* base.Rotation * CFrame.Angles(0, t * 1.6, 0) * CFrame.new(-centro))
				RunService.PreRender:Wait()
			end
		end)
	end
	task.wait(0.75)
	if forca > 1 then Efeitos.som("Aparo", boca, if forca > 2 then 0.7 else 1) end
	mostrarCartao(premio)
	task.wait(5.4)
	girarTampa(tampa, fechada, -72, 0, 0.4, Enum.EasingStyle.Quad)
	tampa:PivotTo(fechada)
end

premioDoBau.OnClientEvent:Connect(function(premio: Premio)
	local bau = CollectionService:GetTagged("BauDoChefe")[1]
	local tampa = bau and bau:FindFirstChild("Tampa")
	-- Sem o baú por perto, o cartão ainda conta o que veio.
	if ocupado or not bau or not bau:IsA("Model") or not tampa or not tampa:IsA("Model") then
		mostrarCartao(premio)
		return
	end
	ocupado = true
	sincronizar()
	local certo, erro = pcall(abrir, bau, tampa, premio)
	ocupado = false
	sincronizar()
	if not certo then warn("Abertura do baú: " .. tostring(erro)) end
end)

tela.Parent = playerGui
sincronizar()
