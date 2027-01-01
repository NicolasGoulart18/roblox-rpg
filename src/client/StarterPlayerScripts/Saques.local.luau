--!strict
-- Arma que cai na luta: pula do inimigo, brilha, voa para o jogador e avisa quantas faltam para a forja.
-- O servidor já sorteou e guardou. Aqui é só apresentação.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Retratos = require(script.Parent:WaitForChild("Retratos"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local saque = rede:WaitForChild("Saque") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
local px = UDim2.fromOffset
local cores, escrever = Pecas.cores, Pecas.escrever

local tela = Instance.new("ScreenGui")
tela.Name, tela.ResetOnSpawn, tela.DisplayOrder = "ArmaAchada", false, 8
tela.ScreenInsets, tela.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
local caixa, folha = Pecas.painel(tela, "Achado")
caixa.AnchorPoint, caixa.Size = Vector2.new(1, 0.5), px(300, 104)
caixa.Visible = false -- a tela segue ligada, para a medida acompanhar o giro do aparelho
local escala = Instance.new("UIScale")
escala.Parent = caixa
local foto = Pecas.quadro(folha, "Foto", cores.couro)
foto.Position, foto.Size = px(12, 12), px(64, 64)
Pecas.traco(foto, cores.ouro, 1.5)
local nome = escrever(folha, "Nome", "", Enum.Font.GrenzeGotisch, cores.vinho)
nome.Position, nome.Size, nome.TextSize, nome.TextTruncate = px(88, 10), UDim2.new(1, -98, 0, 32), 27, Enum.TextTruncate.AtEnd
local detalhe = escrever(folha, "Detalhe", "", Enum.Font.Garamond, cores.tinta)
detalhe.Position, detalhe.Size, detalhe.TextSize, detalhe.TextWrapped = px(88, 42), UDim2.new(1, -98, 0, 36), 18, true
tela.Parent = playerGui

local vez = 0
local function avisar(id: string)
	vez += 1
	local minha = vez
	local item = Catalogo.itens[id]
	-- Conta tudo o que o ferreiro aceita junto com esta arma.
	local total = 0
	for outra, n in Retratos.livres() do
		local ficha = Catalogo.itens[outra]
		if ficha and ficha.espaco == "arma" and ficha.tipo == item.tipo and ficha.raridade == item.raridade then total += n end
	end
	foto:ClearAllChildren()
	Pecas.traco(foto, Retratos.raridade[item.raridade], 2)
	local girar = Retratos.peca(foto, id)
	nome.Text = item.nome
	detalhe.Text = if total >= Catalogo.forja.quantas then string.format("%d armas iguais. O ferreiro já pode juntar!", total)
		else string.format("%s · %d de %d para o ferreiro", item.raridade, total, Catalogo.forja.quantas)
	local compacto = tela.AbsoluteSize.X < 620 or tela.AbsoluteSize.Y < 480
	local cheia = if compacto then 0.78 else 1
	escala.Scale = cheia
	-- Deitado, usa o canto da missão, acima dos botões de luta.
	local altura = if tela.AbsoluteSize.Y < 480 then UDim.new(0, 46) else UDim.new(0.42, 0)
	-- E não cobre a bússola.
	local folga = if tela.AbsoluteSize.Y < 480 then -88 else -14
	caixa.Position = UDim2.new(UDim.new(1, 330), altura)
	caixa.Visible = true
	TweenService:Create(caixa, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(UDim.new(1, folga), altura) }):Play()
	local inicio = os.clock()
	while vez == minha and os.clock() - inicio < 4 do
		if girar then girar((os.clock() - inicio) * 110 % 360) end
		RunService.PreRender:Wait()
	end
	if vez ~= minha then return end
	local saida = TweenService:Create(caixa, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(UDim.new(1, 330), altura) })
	saida:Play()
	saida.Completed:Wait()
	if vez == minha then caixa.Visible = false end
end

saque.OnClientEvent:Connect(function(id: string, onde: Vector3)
	local item = Catalogo.itens[id]
	if not item then return end
	local tom = Retratos.luzes[item.raridade][1]
	local molde = vitrine:FindFirstChild(id)
	if molde and molde:IsA("Model") then
		local peca = molde:Clone()
		local meio = peca:GetBoundingBox()
		local centro = peca:GetPivot():PointToObjectSpace(meio.Position)
		peca.Parent = workspace
		Debris:AddItem(peca, 4)
		Efeitos.som("Tchim", onde, 1.3)
		Brilhos.centelhas(onde, tom, 26, 0.7, 1)
		Brilhos.lampada(onde + Vector3.yAxis, tom.cor, 12, 1.6, 1.4)
		Brilhos.halo(onde + Vector3.new(0, 2.6, 0), tom, 2.6, 1.3)
		local inicio = os.clock()
		while peca.Parent do
			local t = os.clock() - inicio
			local alto = onde + Vector3.new(0, 2.6 * TweenService:GetValue(math.min(1, t / 0.6), Enum.EasingStyle.Back, Enum.EasingDirection.Out), 0)
			local ida = math.clamp((t - 1.25) / 0.4, 0, 1) ^ 2
			local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
			if raiz and raiz:IsA("BasePart") then alto = alto:Lerp(raiz.Position, ida) end
			peca:ScaleTo(1 - 0.8 * ida)
			peca:PivotTo(CFrame.new(alto) * CFrame.Angles(0, t * 7, 0) * CFrame.Angles(0, 0, math.rad(-25)) * CFrame.new(-centro * peca:GetScale()))
			if t >= 1.65 then
				peca:Destroy()
				Efeitos.som("Tchim", alto, 1.7)
				break
			end
			RunService.PreRender:Wait()
		end
	end
	avisar(id)
end)
