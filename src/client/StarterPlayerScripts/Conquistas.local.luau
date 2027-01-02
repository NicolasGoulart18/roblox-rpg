--!strict
-- Festa de missão cumprida e de chefe vencido: faixa na tela, luz no personagem e o prêmio indo para a bolsa.
-- O servidor já pagou tudo. Aqui só se percebe a mudança nos atributos e se apresenta.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Retratos = require(script.Parent:WaitForChild("Retratos"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Objetivo = require(script.Parent:WaitForChild("Objetivo"))
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local equipamento = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Equipamento") :: RemoteEvent
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local escrever, quadro = Pecas.escrever, Pecas.quadro
local OURO, CLARO, JADE = rgb(255, 206, 104), rgb(255, 240, 200), rgb(150, 236, 190)
local DURACAO = 4.6
-- Enquanto está ligada, a festa de nível espera a sua vez.
local FESTA = "FestaAberta"
-- O painel só soma as moedas e a experiência quando elas chegam voando.
local PRESO = "SaldoPreso"

local tela = Instance.new("ScreenGui")
tela.Name, tela.ResetOnSpawn, tela.DisplayOrder = "Conquistas", false, 8
tela.ScreenInsets, tela.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
-- A tela fica sempre ligada, para a medida acompanhar o aparelho. Quem aparece e some é a faixa.
local base = quadro(tela, "Faixa", rgb(18, 10, 8))
base.Visible = false
base.AnchorPoint, base.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.07)
base.BackgroundTransparency = 0.12
-- As pontas somem, para a faixa não parecer uma caixa.
local some = Instance.new("UIGradient")
some.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0.15), NumberSequenceKeypoint.new(0.78, 0.15), NumberSequenceKeypoint.new(1, 1),
})
some.Parent = base
for _, y in { 0, 1 } do
	local fio = quadro(base, "Fio", OURO)
	fio.Position, fio.Size = UDim2.new(0, 0, y, -y * 2), UDim2.new(1, 0, 0, 2)
	some:Clone().Parent = fio
end
local escala = Instance.new("UIScale")
escala.Parent = base

local function texto(nome: string, y: number, alto: number, tamanho: number, fonte: Enum.Font, cor: Color3): TextLabel
	local t = escrever(base, nome, "", fonte, cor)
	t.Position, t.Size, t.TextSize, t.ZIndex = px(0, y), UDim2.new(1, 0, 0, alto), tamanho, 3
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextStrokeColor3, t.TextStrokeTransparency = rgb(28, 14, 8), 0.2
	return t
end
local chamada = texto("Chamada", 14, 26, 21, Enum.Font.Merriweather, CLARO)
local titulo = texto("Titulo", 38, 60, 58, Enum.Font.GrenzeGotisch, OURO)
local ganhoXP = texto("XP", 104, 34, 28, Enum.Font.Merriweather, JADE)
local ganhoMoedas = texto("Moedas", 104, 34, 28, Enum.Font.Merriweather, OURO)
local seguir = texto("Seguir", 0, 26, 17, Enum.Font.Merriweather, CLARO)

-- A peça ganha, com o botão de vestir na hora.
local peca = quadro(base, "Peca", rgb(18, 10, 8))
peca.BackgroundTransparency, peca.AnchorPoint = 1, Vector2.new(0.5, 0)
peca.Position, peca.Size = UDim2.new(0.5, 0, 0, 146), px(430, 68)
local foto = quadro(peca, "Foto", rgb(52, 36, 26))
foto.Size, foto.ZIndex = px(68, 68), 3
local nomeDaPeca = escrever(peca, "Nome", "", Enum.Font.GrenzeGotisch, CLARO)
nomeDaPeca.Position, nomeDaPeca.Size, nomeDaPeca.TextSize, nomeDaPeca.ZIndex = px(82, 4), px(190, 34), 30, 3
local valorDaPeca = escrever(peca, "Valor", "", Enum.Font.Merriweather, JADE)
valorDaPeca.Position, valorDaPeca.Size, valorDaPeca.TextSize, valorDaPeca.ZIndex = px(82, 38), px(190, 22), 17, 3
local equipar = Pecas.botaoVinho(peca, "Equipar", "Equipar")
equipar.AnchorPoint, equipar.Position, equipar.Size = Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5), px(144, 50)
equipar.TextSize, equipar.ZIndex = 27, 3
tela.Parent = playerGui

local contexto = Instance.new("InputContext")
contexto.Name, contexto.Enabled = "VestirPremio", false
local vestir = Instance.new("InputAction")
vestir.Name = "Vestir"
for _, codigo in { Enum.KeyCode.Y, Enum.KeyCode.DPadRight } do
	local atalho = Instance.new("InputBinding")
	atalho.KeyCode, atalho.Parent = codigo, vestir
end
vestir.Parent = contexto
contexto.Parent = script

local PUBLICADO: { [string]: string } = { Peitoral = "PeitoralItem", Capacete = "CapaceteItem", ["Calças"] = "CalcasItem" }
local function vestida(id: string): boolean
	local espaco = Catalogo.itens[id].espaco
	if espaco == "Botas" then return jogador:GetAttribute("BotasEquipadas") == true end
	return jogador:GetAttribute(PUBLICADO[espaco] or "") == id
end
local naFaixa: string? = nil
local function rotular()
	local id = naFaixa
	if not id then return end
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	local pronta = vestida(id)
	equipar.Text = if pronta then "Equipado!" elseif teclado then Pecas.comTecla("Equipar", "Y", 15) else "Equipar"
	equipar.BackgroundColor3 = if pronta then rgb(44, 92, 52) else Pecas.cores.vinho
	equipar.Active = not pronta
	contexto.Enabled = base.Visible and not pronta
end
local function pedirPeca()
	local id = naFaixa
	if id and base.Visible and not vestida(id) and not UserInputService:GetFocusedTextBox() then equipamento:FireServer("Equipar", id) end
end
equipar.Activated:Connect(pedirPeca)
vestir.Pressed:Connect(pedirPeca)
for _, nome in { "BotasEquipadas", "PeitoralItem", "CapaceteItem", "CalcasItem" } do
	jogador:GetAttributeChangedSignal(nome):Connect(function()
		local id = naFaixa
		rotular()
		if not id or not base.Visible or not vestida(id) then return end
		Pecas.faiscar(equipar, UDim2.fromScale(0.5, 0.5), OURO, 10, 70)
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if raiz and raiz:IsA("BasePart") then Efeitos.som("Tchim", raiz.Position, 1.3) end
	end)
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rotular)

local DOURADO: Brilhos.Tom = { claro = rgb(255, 250, 226), cor = rgb(255, 190, 70), fundo = rgb(214, 96, 16) }
local RUBRO: Brilhos.Tom = { claro = rgb(255, 236, 210), cor = rgb(255, 104, 50), fundo = rgb(176, 20, 16) }
local function iluminar(tom: Brilhos.Tom, grande: boolean)
	if Ajustes.ler("festa") == "pequena" then grande = false end
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local corpo = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not corpo then return end
	local pes = raiz.Position - Vector3.new(0, raiz.Size.Y / 2 + corpo.HipHeight - 0.15, 0)
	Brilhos.aneis(pes, tom, if grande then 15 else 8, if grande then 4 else 2)
	Brilhos.centelhas(pes, tom, if grande then 80 else 40, if grande then 1.2 else 0.8, 1.5)
	Brilhos.lampada(raiz.Position, tom.cor, if grande then 30 else 18, 1.4, 2.2)
	Efeitos.som("Sininhos", raiz.Position, if grande then 0.85 else 1)
	Efeitos.som("Tchim", raiz.Position, if grande then 0.8 else 1.1)
	if not grande then return end
	Brilhos.coluna(pes, tom, 34, 5, 3)
	Brilhos.espirais(pes + Vector3.new(0, 0.4, 0), tom, 4, 2.8, 5, 3)
	Brilhos.clarao(tom, 0.24, 0.8)
	Efeitos.tremer(0.5)
	Efeitos.som("Quebra", raiz.Position, 0.7)
	for n = 1, 5 do
		local a = n / 5 * math.pi * 2
		local longe = pes + Vector3.new(math.cos(a) * 9, 0, math.sin(a) * 9)
		task.delay(n * 0.16, function()
			Brilhos.relampago(longe + Vector3.new(0, 30, 0), longe, tom, 0.12, 2)
			Efeitos.som("Raio", longe, 0.9 + n * 0.05, 0.7)
		end)
	end
end

-- Fichas que saem da faixa e entram nos contadores do painel.
local function voar(origem: GuiObject, alvo: Instance?, cor: Color3, quantas: number)
	if not alvo or not alvo:IsA("GuiObject") then return end
	local de = origem.AbsolutePosition + origem.AbsoluteSize / 2 - tela.AbsolutePosition
	local ate = alvo.AbsolutePosition + Vector2.new(10, alvo.AbsoluteSize.Y / 2) - tela.AbsolutePosition
	for n = 1, quantas do
		task.delay(n * 0.05, function()
			local f = quadro(tela, "Ficha", cor)
			f.AnchorPoint, f.Size, f.ZIndex = Vector2.new(0.5, 0.5), px(12, 12), 9
			local raio = Instance.new("UICorner")
			raio.CornerRadius, raio.Parent = UDim.new(0.5, 0), f
			Pecas.traco(f, rgb(90, 52, 16), 1)
			local salto = de + Vector2.new(math.random(-90, 90), math.random(-14, 46))
			f.Position = px(de.X, de.Y)
			TweenService:Create(f, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = px(salto.X, salto.Y) }):Play()
			task.wait(0.24)
			local ida = TweenService:Create(f, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = px(ate.X, ate.Y), Size = px(7, 7) })
			ida:Play()
			ida.Completed:Wait()
			f:Destroy()
		end)
	end
end

type Festa = { chamada: string, titulo: string, xp: number, moedas: number, item: string?, recado: string?, grande: boolean }
local function festejar(f: Festa)
	local compacto = tela.AbsoluteSize.X < 620 or tela.AbsoluteSize.Y < 480
	local cheia = if compacto then math.min(0.66, tela.AbsoluteSize.X / 620) else 1
	-- Em tela estreita, desce para não cobrir os contadores, que estão subindo.
	local estreita = tela.AbsoluteSize.X < 1300 and tela.AbsoluteSize.Y >= 480
	base.Position = if estreita then UDim2.new(0.5, 0, 0, if compacto then 176 else 232) else UDim2.fromScale(0.5, if compacto then 0.03 else 0.07)
	chamada.Text, titulo.Text = f.chamada, f.titulo
	titulo.TextColor3 = if f.grande then rgb(255, 150, 84) else OURO
	local paga = f.xp > 0 or f.moedas > 0
	ganhoXP.Visible, ganhoMoedas.Visible = f.xp > 0, f.moedas > 0
	-- Lado a lado, ou no meio quando só há um.
	ganhoXP.Position = UDim2.new(if f.moedas > 0 then -0.14 else 0, 0, 0, 104)
	ganhoMoedas.Position = UDim2.new(if f.xp > 0 then 0.14 else 0, 0, 0, 104)
	ganhoXP.Text, ganhoMoedas.Text = "+0 XP", "+0 moedas"
	local y = if paga then 146 else 104
	naFaixa, peca.Visible = f.item, f.item ~= nil
	if f.item then
		local item = Catalogo.itens[f.item]
		foto:ClearAllChildren()
		Pecas.traco(foto, Retratos.raridade[item.raridade], 2)
		Retratos.peca(foto, f.item)
		nomeDaPeca.Text, valorDaPeca.Text = item.nome, "Defesa +" .. item.defesa
		peca.Position = UDim2.new(0.5, 0, 0, y)
		y += 78
	end
	seguir.Text = f.recado or ("A seguir: " .. Objetivo.ler().texto)
	seguir.Position = px(0, y)
	base.Size = px(if compacto then 640 else 900, y + 38)
	escala.Scale = cheia * 0.4
	base.Visible = true
	rotular()
	TweenService:Create(escala, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = cheia }):Play()
	iluminar(if f.grande then RUBRO else DOURADO, f.grande)
	Pecas.faiscar(base, UDim2.new(0.5, 0, 0, 66), OURO, if f.grande then 20 else 12, if f.grande then 300 else 200)

	local inicio = os.clock()
	while os.clock() - inicio < 0.9 do
		local t = math.clamp((os.clock() - inicio - 0.3) / 0.6, 0, 1)
		ganhoXP.Text = string.format("+%d XP", math.round(f.xp * t))
		ganhoMoedas.Text = string.format("+%d moedas", math.round(f.moedas * t))
		task.wait()
	end
	ganhoXP.Text, ganhoMoedas.Text = string.format("+%d XP", f.xp), string.format("+%d moedas", f.moedas)
	if paga then
		local painel = playerGui:FindFirstChild("ProgressoVigilia")
		local estado = painel and painel:FindFirstChild("Estado")
		if f.moedas > 0 then voar(ganhoMoedas, estado and estado:FindFirstChild("Moeda"), OURO, 10) end
		if f.xp > 0 then voar(ganhoXP, estado and estado:FindFirstChild("Medalhao"), JADE, 10) end
		task.wait(0.7)
		local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
		if raiz and raiz:IsA("BasePart") then Efeitos.som("Recompensa", raiz.Position) end
	end
	playerGui:SetAttribute(PRESO, nil)
	-- Com peça para vestir, espera um pouco mais, e menos depois que ela foi vestida.
	local limite = inicio + DURACAO + (if f.item then 2.5 else 0)
	while os.clock() < limite and base.Visible do
		if f.item and vestida(f.item) then limite = math.min(limite, os.clock() + 1.4) end
		task.wait(0.1)
	end
	contexto.Enabled = false
	if base.Visible then
		TweenService:Create(escala, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = cheia * 0.2 }):Play()
		task.wait(0.22)
	end
	base.Visible, naFaixa = false, nil
end

-- FILA
local TELAS = { "ConversaAberta", "MochilaVigiliaAberta", "EvolucaoAberta", "AparenciaAberta", "AjustesAbertos", "LojaAberta" }
local function ocupada(): boolean
	for _, nome in TELAS do
		if playerGui:GetAttribute(nome) == true then return true end
	end
	local nivel = playerGui:FindFirstChild("NivelNovo")
	return playerGui:GetAttribute("EscolhaConcluida") ~= true or (nivel ~= nil and nivel:IsA("ScreenGui") and nivel.Enabled)
end
for _, nome in TELAS do
	playerGui:GetAttributeChangedSignal(nome):Connect(function()
		if playerGui:GetAttribute(nome) == true then base.Visible = false end
	end)
end
local fila: { Festa } = {}
local rodando = false
local function juntar(f: Festa)
	table.insert(fila, f)
	playerGui:SetAttribute(FESTA, true)
	if f.xp > 0 or f.moedas > 0 then playerGui:SetAttribute(PRESO, true) end
	if rodando then return end
	rodando = true
	task.spawn(function()
		while #fila > 0 do
			while ocupada() do task.wait(0.1) end
			local certo, erro = pcall(festejar, table.remove(fila, 1) :: Festa)
			if not certo then
				warn("Festa de conquista: " .. tostring(erro))
				base.Visible = false
			end
		end
		rodando = false
		playerGui:SetAttribute(PRESO, nil)
		playerGui:SetAttribute(FESTA, nil)
	end)
end

-- O que já veio com o progresso salvo não é conquista nova.
while not jogador:GetAttribute("PerfilPronto") do jogador:GetAttributeChangedSignal("PerfilPronto"):Wait() end
for atributo, missao in { MissaoVigilia = Catalogo.missoes.vigilia, MissaoCarga = Catalogo.missoes.carga, MissaoChefe = Catalogo.missoes.chefe } :: { [string]: any } do
	local antes = jogador:GetAttribute(atributo)
	jogador:GetAttributeChangedSignal(atributo):Connect(function()
		local agora = jogador:GetAttribute(atributo)
		if antes == "ParaEntregar" and agora == "Concluida" then
			juntar({
				chamada = "MISSÃO CUMPRIDA", titulo = missao.titulo, xp = missao.entrega.xp, moedas = missao.entrega.moedas,
				item = missao.entrega.item, grande = false,
			})
		end
		antes = agora
	end)
end
-- Prova do santuário vencida. Cada classe guarda o próprio grau, então trocar de classe não faz festa.
for _, classe in Catalogo.classes do
	local atributo = "Grau_" .. classe.id
	local antes = tonumber(jogador:GetAttribute(atributo)) or 1
	jogador:GetAttributeChangedSignal(atributo):Connect(function()
		local agora = tonumber(jogador:GetAttribute(atributo)) or 1
		if agora > antes then
			local regra = Catalogo.graus[agora]
			juntar({
				chamada = "EVOLUÇÃO DE CLASSE", titulo = Catalogo.nomeDoGrau(classe.id, agora), xp = 0, moedas = regra.moedas, grande = true,
				recado = "Agora: " .. table.concat(Catalogo.premioDoGrau(classe, agora), "  ·  "),
			})
		end
		antes = agora
	end)
end
-- Pedido do vigia pago na hora. O próximo já aparece no recado.
(ReplicatedStorage.Vigilia:WaitForChild("PedidoPago") :: RemoteEvent).OnClientEvent:Connect(function(pago: any)
	juntar({
		chamada = "PEDIDO CUMPRIDO", titulo = pago.titulo, xp = pago.xp, moedas = pago.moedas, grande = pago.arma ~= nil,
		recado = if pago.arma then "Bônus: " .. Catalogo.itens[pago.arma].nome .. " na sua bolsa!" else nil,
	})
end)
local baus = tonumber(jogador:GetAttribute("BausDoChefe")) or 0
jogador:GetAttributeChangedSignal("BausDoChefe"):Connect(function()
	local agora = tonumber(jogador:GetAttribute("BausDoChefe")) or 0
	if agora > baus then
		-- A experiência e as moedas da luta já voam do chefe até o jogador.
		juntar({
			chamada = "VITÓRIA", titulo = "Chefe vencido!", xp = 0, moedas = 0, grande = true,
			recado = "Você ganhou um baú! Ele está ao lado do trono.",
		})
	end
	baus = agora
end)
