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
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local premioDoBau = rede:WaitForChild("Bau") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever = Pecas.cores, Pecas.escrever

type Premio = { moedas: number, item: string?, raridade: string?, repetido: number? }
-- Tom da luz, cor do texto no pergaminho e força do efeito.
local LUZES: { [string]: { any } } = {
	Comum = { { claro = rgb(236, 255, 214), cor = rgb(120, 214, 84), fundo = rgb(34, 120, 52) }, rgb(58, 104, 44), 1 },
	Raro = { { claro = rgb(222, 240, 255), cor = rgb(64, 142, 255), fundo = rgb(26, 52, 190) }, rgb(36, 84, 160), 1.5 },
	["Épico"] = { { claro = rgb(255, 228, 255), cor = rgb(188, 70, 255), fundo = rgb(88, 18, 214) }, rgb(118, 40, 156), 2.4 },
}
local OURO = { { claro = rgb(255, 246, 214), cor = rgb(255, 186, 70), fundo = rgb(190, 96, 20) }, rgb(140, 92, 26), 0.8 }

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

local function abrir(bau: Model, tampa: Model, premio: Premio)
	local base = bau:GetPivot()
	local fechada = tampa:GetPivot()
	local boca = (base * CFrame.new(0, 2.3, 0)).Position
	local chao = (base * CFrame.new(0, 0.15, 0)).Position
	local luz = premio.raridade and LUZES[premio.raridade] or OURO
	local tom, forca = luz[1] :: Brilhos.Tom, luz[3] :: number
	local raro, epico = forca >= 1.5, forca > 2
	local alto = boca + Vector3.new(0, 3.1, 0)

	-- Treme antes de abrir. Quanto mais rara a peça, mais luz é puxada para dentro.
	local espera = if epico then 1.15 elseif raro then 0.8 else 0.55
	Efeitos.som("Bloqueio", boca, 0.6)
	if raro then Brilhos.carregar(boca, tom, if epico then 4 else 2.8, espera) end
	if epico then
		Brilhos.escurecer(0.14, espera)
		Efeitos.som("Alerta", boca, 0.8)
	end
	local inicio = os.clock()
	while os.clock() - inicio < espera and tampa.Parent do
		local t = (os.clock() - inicio) / espera
		tampa:PivotTo(fechada * CFrame.Angles(math.rad(-math.abs(math.sin(t * espera * 40)) * 6 * t), 0, 0))
		if epico then Efeitos.tremer(0.05 * t) end
		RunService.PreRender:Wait()
	end

	-- A explosão de luz.
	Efeitos.som("Quebra", boca, 0.9)
	Efeitos.som("Tchim", boca, if epico then 0.8 elseif raro then 1 else 1.2)
	Efeitos.poeira(boca, 8, 1.2)
	Efeitos.tremer(0.15 * forca)
	task.spawn(girarTampa, tampa, fechada, 0, -72, 0.55, Enum.EasingStyle.Back)
	Brilhos.lampada(boca + Vector3.yAxis, tom.cor, 9 + 3 * forca, 0.9 + 0.5 * forca, 6.4)
	Brilhos.coluna(boca - Vector3.new(0, 0.9, 0), tom, 8 + 11 * forca, 1.6 + 1.5 * forca, if epico then 5.4 elseif raro then 3.6 else 2)
	Brilhos.aneis(chao, tom, math.min(10, 5 + 2.4 * forca), if epico then 3 elseif raro then 2 else 1, if raro then 6 else nil)
	Brilhos.centelhas(boca, tom, math.floor(26 * forca), 0.75 + 0.2 * forca, if raro then 5 else 2)
	if raro then
		Efeitos.som("Sininhos", boca, if epico then 1 else 1.2)
		Brilhos.clarao(tom, if epico then 0.32 else 0.14, if epico then 0.8 else 0.5)
	end
	if epico then
		-- Relâmpagos saem do baú para o chão em volta.
		Efeitos.som("Raio", boca, 0.9)
		task.spawn(function()
			for n = 1, 9 do
				local a = n * 2.4 + math.random() * 0.6
				local fora = chao + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + math.random() * 2.5)
				Brilhos.relampago(boca, fora, tom, 0.055, 2)
				task.wait(if n < 5 then 0.07 else 0.4)
			end
		end)
	end
	Efeitos.recompensa(boca, { xp = 0, moedas = premio.moedas + (premio.repetido or 0) })

	-- A peça sobe girando, fica diante do jogador e no fim voa para a bolsa.
	local molde = premio.item and vitrine:FindFirstChild(premio.item)
	if molde and molde:IsA("Model") then
		local peca = molde:Clone()
		local _, tamanho = peca:GetBoundingBox()
		local cheio = (if epico then 4.8 else 3.8) / math.max(tamanho.X, tamanho.Y, tamanho.Z)
		peca:ScaleTo(cheio)
		local meio = peca:GetBoundingBox()
		local centro = peca:GetPivot():PointToObjectSpace(meio.Position)
		local contorno = Instance.new("Highlight")
		contorno.FillColor, contorno.FillTransparency = tom.claro, 0
		contorno.OutlineColor, contorno.OutlineTransparency, contorno.DepthMode = tom.claro, 0.35, Enum.HighlightDepthMode.Occluded
		contorno.Parent = peca
		-- Surge como luz pura e ganha forma.
		TweenService:Create(contorno, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { FillTransparency = if raro then 0.72 else 0.85 }):Play()
		peca.Parent = workspace
		Debris:AddItem(peca, 7)
		task.delay(0.35, function()
			Brilhos.halo(alto, tom, 3.6 + 1.5 * forca, 5.4)
			if raro then
				Brilhos.raios(alto, tom, if epico then 14 else 10, if epico then 6.5 else 4.5, 5.4)
				Brilhos.espirais(boca - Vector3.new(0, 0.6, 0), tom, if epico then 3 else 2, 2.1, 3.3, 5.6)
			end
		end)
		task.spawn(function()
			local comeco = os.clock()
			while peca.Parent do
				local t = os.clock() - comeco
				local subida = TweenService:GetValue(math.min(1, t / 1.1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				local lugar = boca + Vector3.new(0, -1 + 4.1 * subida + math.sin(t * 2) * 0.12, 0)
				if t > 5.9 then
					local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
					local ida = math.min(1, (t - 5.9) / 0.4) ^ 2
					if raiz and raiz:IsA("BasePart") then lugar = lugar:Lerp(raiz.Position, ida) end
					peca:ScaleTo(cheio * (1 - 0.85 * ida))
					if t > 6.3 then
						Efeitos.som("Tchim", lugar, 1.7)
						Brilhos.centelhas(lugar, tom, 16, 0.5)
						peca:Destroy()
						return
					end
				end
				local escalaAgora = peca:GetScale() / cheio
				peca:PivotTo(CFrame.new(lugar) * base.Rotation * CFrame.Angles(0, t * 1.6 + 5 * math.exp(-t * 2.5), 0) * CFrame.new(-centro * escalaAgora))
				RunService.PreRender:Wait()
			end
		end)
	end
	task.wait(if epico then 1.1 else 0.75)
	mostrarCartao(premio)
	task.wait(5.6)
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
