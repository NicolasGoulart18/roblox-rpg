--!strict
-- A forja: a bolsa de armas, a cena do ferreiro na bigorna e a arma nova girando na tela.
-- O servidor confere, cobra e entrega antes da cena. Aqui é só escolha e apresentação.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Retratos = require(script.Parent:WaitForChild("Retratos"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local pedido = rede:WaitForChild("Forja") :: RemoteEvent
local equipamento = rede:WaitForChild("Equipamento") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
local posar = rede:WaitForChild("PoseLocal") :: BindableEvent
local px, rgb, cf, v = UDim2.fromOffset, Color3.fromRGB, CFrame.new, Vector3.new
local cores, escrever, quadro = Pecas.cores, Pecas.escrever, Pecas.quadro
local ABERTA, OCUPADA = "ForjaAberta", "ConversaAberta" -- OCUPADA esconde as outras telas e trava a luta
local QUANTAS, RECEITAS, RESULTADOS = Catalogo.forja.quantas, Catalogo.forja.receitas, Catalogo.forja.resultados
local DISTANCIA = 13
local BRASA = { claro = rgb(255, 240, 200), cor = rgb(255, 150, 50), fundo = rgb(200, 60, 16) }

local function nova(nome: string, ordem: number): ScreenGui
	local t = Instance.new("ScreenGui")
	t.Name, t.ResetOnSpawn, t.DisplayOrder, t.Enabled = nome, false, ordem, false
	t.ScreenInsets, t.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
	return t
end
local function por(o: GuiObject, x: number, y: number, l: number, a: number)
	o.Position, o.Size = px(math.round(x), math.round(y)), px(math.round(l), math.round(a))
end

-- TELA DE ESCOLHA
local tela = nova("Forja", 12)
local caixa, folha = Pecas.painel(tela, "Bancada")
caixa.AnchorPoint, caixa.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.52)
Pecas.fita(caixa, "Forja", 150)
local escala = Instance.new("UIScale")
escala.Parent = caixa
local guia = escrever(folha, "Guia", "", Enum.Font.Garamond, cores.tinta)
guia.TextXAlignment, guia.TextWrapped = Enum.TextXAlignment.Center, true
local encaixes: { Retratos.Celula } = {}
for n = 1, QUANTAS do
	encaixes[n] = Retratos.celula(folha, "Encaixe" .. n)
	encaixes[n].botao.SelectionOrder = 40 + n
end
local seta = escrever(folha, "Seta", "»", Enum.Font.GrenzeGotisch, cores.vinho)
seta.TextXAlignment = Enum.TextXAlignment.Center
local resultado = Retratos.celula(folha, "Resultado")
resultado.botao.Selectable = false
local interroga = escrever(resultado.botao, "Pergunta", "?", Enum.Font.GrenzeGotisch, rgb(150, 112, 72))
interroga.Size, interroga.TextXAlignment, interroga.ZIndex = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, 3
local preco = escrever(folha, "Preco", "", Enum.Font.Garamond, cores.tinta)
preco.TextXAlignment = Enum.TextXAlignment.Center
local grade = Instance.new("ScrollingFrame")
grade.Name, grade.BackgroundTransparency, grade.BorderSizePixel = "Armas", 1, 0
grade.CanvasSize, grade.AutomaticCanvasSize, grade.ScrollingDirection = UDim2.new(), Enum.AutomaticSize.Y, Enum.ScrollingDirection.Y
grade.ScrollBarThickness, grade.ScrollBarImageColor3 = 5, cores.madeira
grade.Parent = folha
local malha = Instance.new("UIGridLayout")
malha.SortOrder, malha.HorizontalAlignment, malha.Parent = Enum.SortOrder.LayoutOrder, Enum.HorizontalAlignment.Center, grade
local margem = Instance.new("UIPadding")
margem.PaddingTop, margem.PaddingBottom, margem.Parent = UDim.new(0, 4), UDim.new(0, 4), grade
local vazio = escrever(folha, "Vazio", "", Enum.Font.Garamond, cores.tintaFraca)
vazio.TextXAlignment, vazio.TextWrapped = Enum.TextXAlignment.Center, true
local forjar = Pecas.botaoVinho(folha, "Forjar", "Forjar")
local sair = Pecas.botaoMadeira(folha, "Sair", "Sair")
forjar.SelectionOrder, sair.SelectionOrder = 50, 51

-- Só entra na lista o que o ferreiro sabe juntar.
local forjaveis: { string } = {}
for id, item in Catalogo.itens do
	local receita = item.espaco == "arma" and RECEITAS[item.raridade]
	if receita and RESULTADOS[item.tipo] and RESULTADOS[item.tipo][receita.para] then table.insert(forjaveis, id) end
end
table.sort(forjaveis, function(a, b) return Catalogo.itens[a].ordem < Catalogo.itens[b].ordem end)
local opcoes: { [string]: Retratos.Celula } = {}
for n, id in forjaveis do
	local c = Retratos.celula(grade, id)
	c.botao.LayoutOrder, c.botao.SelectionOrder, c.id = n, n, id
	opcoes[id] = c
end

local function arrumar()
	local tam = tela.AbsoluteSize
	if tam.X < 10 or tam.Y < 10 then return end
	local emPe = tam.X < 560 and tam.Y > tam.X
	local L, A = if emPe then 400 else 640, if emPe then 600 else 500
	caixa.Size = px(L, A)
	escala.Scale = math.min(1, (tam.X - 12) / L, (tam.Y - 34) / A)
	local dentro, borda = L - 16, 24
	por(guia, borda, 24, dentro - borda * 2, if emPe then 44 else 26)
	guia.TextSize, preco.TextSize, vazio.TextSize = if emPe then 20 else 23, 23, 22
	local lado, vao, meio = if emPe then 70 else 92, if emPe then 7 else 12, if emPe then 34 else 58
	local fim = if emPe then 88 else 112
	local topo = if emPe then 76 else 60
	local x = (dentro - (lado * QUANTAS + vao * (QUANTAS - 1) + meio + fim)) / 2
	for n, c in encaixes do por(c.botao, x + (n - 1) * (lado + vao), topo + (fim - lado) / 2, lado, lado) end
	x += QUANTAS * (lado + vao) - vao
	por(seta, x, topo + fim / 2 - 32, meio, 56)
	seta.TextSize, interroga.TextSize = if emPe then 40 else 58, if emPe then 52 else 66
	por(resultado.botao, x + meio, topo, fim, fim)
	por(preco, borda, topo + fim + 8, dentro - borda * 2, 26)
	local yGrade, yBotao = topo + fim + 42, A - 16 - 46 - 18
	por(grade, borda, yGrade, dentro - borda * 2, yBotao - yGrade - 10)
	por(vazio, borda + 10, yGrade, dentro - borda * 2 - 20, yBotao - yGrade - 10)
	malha.CellSize, malha.CellPadding = px(76, 76), px(10, 10)
	por(forjar, dentro - borda - 180, yBotao, 180, 46)
	por(sair, borda, yBotao, 130, 46)
	forjar.TextSize, sair.TextSize = 29, 25
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

local escolhidas: { string } = {}
local girarResultado: ((number) -> ())? = nil
local aviso: string? = nil
local pedindo = false
local pedidos = 0

local function encher(c: Retratos.Celula, id: string?): ((number) -> ())?
	c.id = id
	local raridade = if id then Catalogo.itens[id].raridade else nil
	c.brilho.Visible, c.gema.Visible = id ~= nil, id ~= nil
	if raridade then c.brilho.BackgroundColor3, c.gema.BackgroundColor3 = Retratos.raridade[raridade], Retratos.raridade[raridade] end
	local gravado = c.botao:FindFirstChild("Gravado") :: Frame
	gravado.Visible = id == nil
	if c.botao:GetAttribute("Peca") == (id or "-") then return nil end
	c.botao:SetAttribute("Peca", id or "-")
	c.miolo:ClearAllChildren()
	return if id then Retratos.peca(c.miolo, id) else nil
end

local function atualizar()
	if not tela.Enabled then return end
	local estoque = Retratos.livres()
	-- Se a bolsa mudou, solta o que não existe mais.
	local usadas: { [string]: number } = {}
	for n = #escolhidas, 1, -1 do
		local id = escolhidas[n]
		if (usadas[id] or 0) >= (estoque[id] or 0) then table.remove(escolhidas, n) else usadas[id] = (usadas[id] or 0) + 1 end
	end
	local base = if escolhidas[1] then Catalogo.itens[escolhidas[1]] else nil
	local tem, algumTrio = false, false
	local somas: { [string]: number } = {}
	for _, id in forjaveis do
		local c, item = opcoes[id], Catalogo.itens[id]
		local total = estoque[id] or 0
		local resta = total - (usadas[id] or 0)
		c.botao.Visible = total > 0
		if total < 1 then continue end
		tem = true
		local grupo = item.tipo .. item.raridade
		somas[grupo] = (somas[grupo] or 0) + total
		if somas[grupo] >= QUANTAS then algumTrio = true end
		encher(c, id)
		c.conta.Text = "×" .. resta
		local serve = resta > 0 and #escolhidas < QUANTAS and (not base or (base.tipo == item.tipo and base.raridade == item.raridade))
		c.botao:SetAttribute("Serve", serve)
		local janela = c.miolo:FindFirstChild("Peca")
		if janela and janela:IsA("ViewportFrame") then janela.ImageTransparency = if serve then 0 else 0.65 end
		c.brilho.BackgroundTransparency = if serve then 0 else 0.7
	end
	for n, c in encaixes do encher(c, escolhidas[n]) end
	local receita = base and RECEITAS[base.raridade]
	local saida = if base and receita then RESULTADOS[base.tipo][receita.para] else nil
	local girar = encher(resultado, saida)
	if saida == nil then girarResultado = nil elseif girar then girarResultado = girar end
	interroga.Visible = saida == nil
	local moedas = tonumber(jogador:GetAttribute("Moedas")) or 0
	local cheio, pago = #escolhidas == QUANTAS, receita ~= nil and moedas >= receita.moedas
	guia.Text = if saida then Catalogo.itens[saida].nome .. " · " .. Catalogo.itens[saida].raridade else "Escolha três armas do mesmo tipo e da mesma raridade."
	preco.TextColor3 = if aviso or (receita and not pago) then rgb(156, 32, 26) else cores.tinta
	preco.Text = aviso or (if receita then string.format("%s: %d moedas. Você tem %d.", if pago then "Serviço" else "Faltam moedas", receita.moedas, moedas) else "")
	vazio.Visible = not tem
	vazio.Text = "Nenhuma arma para juntar ainda.\nOs bandidos e os guardas deixam armas cair. A que está na sua mão não entra."
	if tem and not base and not algumTrio then
		preco.Text = "Ainda faltam armas iguais. Vença bandidos para conseguir mais."
	end
	forjar.Interactable = cheio and pago and not pedindo
	forjar.BackgroundColor3 = if forjar.Interactable then cores.vinho else rgb(92, 72, 56)
	forjar.TextTransparency = if forjar.Interactable then 0 else 0.35
end

local som: ((string) -> ())? = nil
local soltar: (() -> ())? = nil -- devolve prompts, controles e telas
local ligacoes: { RBXScriptConnection } = {}

local function prender()
	if soltar then return end
	local toque = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	ProximityPromptService.Enabled = false
	playerGui:SetAttribute(OCUPADA, true)
	soltar = function()
		soltar = nil
		GuiService.TouchControlsEnabled = toque
		GuiService.SelectedObject = nil
		ProximityPromptService.Enabled = true
		playerGui:SetAttribute(OCUPADA, false)
	end
end

-- Fecha a bancada. Com a cena começando, a tela continua presa até ela acabar.
local function fechar(cena: boolean?)
	if not tela.Enabled then return end
	tela.Enabled = false
	for _, c in ligacoes do c:Disconnect() end
	table.clear(ligacoes)
	table.clear(escolhidas)
	pedindo, aviso = false, nil
	playerGui:SetAttribute(ABERTA, false)
	if not cena and soltar then soltar() end
end

local function acharFerreiro(): (Model?, BasePart?)
	local ilha = workspace:FindFirstChild("Ponta da Vigília")
	local ferreiro = ilha and ilha:FindFirstChild("Ferreiro", true)
	local raiz = ferreiro and ferreiro:FindFirstChild("HumanoidRootPart")
	if ferreiro and ferreiro:IsA("Model") and raiz and raiz:IsA("BasePart") then return ferreiro, raiz end
	return nil, nil
end

local function abrir()
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local _, dele = acharFerreiro()
	if tela.Enabled or soltar or not dele or not humanoide or humanoide.Health <= 0 or not raiz or not raiz:IsA("BasePart") then
		playerGui:SetAttribute(ABERTA, false)
		return
	end
	som = som or Sala.sonoplastia(tela)
	prender()
	tela.Enabled = true
	arrumar()
	atualizar()
	grade.CanvasPosition = Vector2.zero
	if som then som("Papel") end
	local vida = humanoide.Health
	table.insert(ligacoes, humanoide.HealthChanged:Connect(function(agora)
		if agora < vida - 0.5 then fechar() end
		vida = agora
	end))
	table.insert(ligacoes, jogador.CharacterRemoving:Connect(function() fechar() end))
	table.insert(ligacoes, RunService.PreRender:Connect(function()
		if girarResultado then girarResultado(os.clock() * 70 % 360) end
		if not raiz.Parent or (raiz.Position - dele.Position).Magnitude > DISTANCIA then fechar() end
	end))
	local cheia = escala.Scale
	escala.Scale = cheia * 0.85
	TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = cheia }):Play()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = sair
		for _, id in forjaveis do
			if opcoes[id].botao.Visible then GuiService.SelectedObject = opcoes[id].botao break end
		end
	end
end
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	if playerGui:GetAttribute(ABERTA) then abrir() else fechar() end
end)

for id, c in opcoes do
	c.botao.Activated:Connect(function()
		if pedindo or not c.botao:GetAttribute("Serve") then return end
		aviso = nil
		table.insert(escolhidas, id)
		if som then som("Toque") end
		atualizar()
	end)
end
for n, c in encaixes do
	c.botao.Activated:Connect(function()
		if pedindo or not escolhidas[n] then return end
		aviso = nil
		table.remove(escolhidas, n)
		if som then som("Toque") end
		atualizar()
	end)
end
sair.Activated:Connect(function() fechar() end)
forjar.Activated:Connect(function()
	if not forjar.Interactable or pedindo or #escolhidas ~= QUANTAS then return end
	pedindo, aviso = true, nil
	pedidos += 1
	local este = pedidos
	atualizar()
	pedido:FireServer(table.clone(escolhidas))
	task.delay(3, function()
		if not pedindo or pedidos ~= este then return end
		pedindo, aviso = false, "O ferreiro não ouviu. Tente de novo."
		atualizar()
	end)
end)
for _, nome in { "Estoque", "Moedas", "ArmaItem" } do jogador:GetAttributeChangedSignal(nome):Connect(function()
	if not pedindo then atualizar() end
end) end

-- A ARMA NOVA NA TELA
local premio = nova("ArmaNova", 14)
premio.ScreenInsets = Enum.ScreenInsets.None
local fundo = quadro(premio, "Fundo", rgb(8, 6, 10))
fundo.Size = UDim2.fromScale(1, 1)
fundo.Active = true
local palco = quadro(premio, "Palco", cores.couro)
palco.BackgroundTransparency, palco.AnchorPoint = 1, Vector2.new(0.5, 0.5)
palco.Position, palco.Size = UDim2.fromScale(0.5, 0.5), px(620, 560)
local ampliar = Instance.new("UIScale")
ampliar.Parent = palco
local CENTRO = UDim2.new(0.5, 0, 0, 190)
local raios = quadro(palco, "Raios", cores.ouro)
raios.BackgroundTransparency, raios.AnchorPoint, raios.Position, raios.Size = 1, Vector2.new(0.5, 0.5), CENTRO, px(10, 10)
local tintas: { GuiObject } = {}
for n = 1, 10 do
	local r = quadro(raios, "Raio", cores.ouro)
	r.AnchorPoint, r.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	r.Size, r.Rotation = px(if n % 2 == 0 then 620 else 440, if n % 2 == 0 then 14 else 30), n * 18
	local some = Instance.new("UIGradient")
	some.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(1, 1),
	})
	some.Parent = r
	table.insert(tintas, r)
end
local function luz(textura: string, tamanho: number): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency, i.Image = 1, "rbxasset://textures/particles/" .. textura
	i.AnchorPoint, i.Position, i.Size = Vector2.new(0.5, 0.5), CENTRO, px(tamanho, tamanho)
	i.Parent = palco
	return i
end
local estrela, circulo, onda = luz("sparkles_main.dds", 560), luz("forcefield_vortex_main.dds", 330), luz("explosion01_shockwave_main.dds", 100)
local icone = quadro(palco, "Icone", cores.couro)
icone.BackgroundTransparency, icone.AnchorPoint, icone.Position, icone.Size, icone.ZIndex = 1, Vector2.new(0.5, 0.5), CENTRO, px(330, 330), 3
local rotulo = escrever(palco, "Raridade", "", Enum.Font.Merriweather, cores.creme)
local nomeArma = escrever(palco, "Nome", "", Enum.Font.GrenzeGotisch, rgb(250, 232, 190))
local dano = escrever(palco, "Dano", "", Enum.Font.Garamond, cores.creme)
dano.RichText = true
for n, t in { rotulo, nomeArma, dano } do
	t.TextXAlignment, t.ZIndex, t.TextSize = Enum.TextXAlignment.Center, 4, ({ 20, 58, 27 })[n]
	t.TextStrokeColor3, t.TextStrokeTransparency = rgb(16, 8, 6), 0.4
	por(t, 0, ({ 362, 382, 442 })[n], 620, ({ 26, 62, 32 })[n])
end
local equipar = Pecas.botaoVinho(palco, "Equipar", "Equipar")
local guardar = Pecas.botaoMadeira(palco, "Guardar", "Guardar")
por(equipar, 320, 492, 176, 50)
por(guardar, 124, 492, 176, 50)
equipar.TextSize, guardar.TextSize, equipar.ZIndex, guardar.ZIndex = 29, 29, 4, 4
equipar.SelectionOrder, guardar.SelectionOrder = 1, 2

local mostrando: string? = nil
local function esconder()
	if not mostrando then return end
	mostrando = nil
	premio.Enabled = false
	if soltar then soltar() end
end
local function revelar(id: string)
	local item, status = Catalogo.itens[id], Catalogo.status(id)
	local dados = Retratos.luzes[item.raridade]
	local tom = dados[1]
	mostrando = id
	icone:ClearAllChildren()
	local girar = Retratos.peca(icone, id)
	for _, r in tintas do r.BackgroundColor3 = tom.cor end
	estrela.ImageColor3, circulo.ImageColor3, onda.ImageColor3 = tom.cor, tom.claro, tom.claro
	rotulo.Text, rotulo.TextColor3, nomeArma.Text = string.upper(item.raridade), tom.cor:Lerp(tom.claro, 0.45), item.nome
	local emUso = jogador:GetAttribute("ArmaItem")
	local atual = if typeof(emUso) == "string" then Catalogo.status(emUso) else nil
	local ganho = if status and atual then status.dano - atual.dano else 0
	dano.Text = if status then "Dano " .. Catalogo.numero(status.dano)
		.. (if ganho > 0.05 then string.format('  <font color="#8CE070">+%s que a sua arma</font>', Catalogo.numero(ganho)) else "") else ""
	local tam = playerGui:FindFirstChild("Forja") and tela.AbsoluteSize or Vector2.new(1280, 720)
	local cheia = math.min(1.15, tam.X / 640, tam.Y / 580)
	fundo.BackgroundTransparency, ampliar.Scale = 1, cheia * 0.35
	premio.Enabled = true
	TweenService:Create(fundo, TweenInfo.new(0.35), { BackgroundTransparency = 0.28 }):Play()
	TweenService:Create(ampliar, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = cheia }):Play()
	onda.Size, onda.ImageTransparency = px(120, 120), 0
	TweenService:Create(onda, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = px(900, 900), ImageTransparency = 1 }):Play()
	local onde = workspace.CurrentCamera.CFrame.Position
	Efeitos.som("Tchim", onde, if item.raridade == "Épico" then 0.85 else 1.05)
	Efeitos.som("Sininhos", onde, 1)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = equipar end
	task.spawn(function()
		local inicio = os.clock()
		while mostrando == id and premio.Enabled do
			local t = os.clock() - inicio
			-- Começa rodando depressa e assenta num giro calmo.
			if girar then girar((t * 80 + 540 * (1 - math.exp(-t * 2.2))) % 360) end
			raios.Rotation, circulo.Rotation = t * 14, -t * 40
			local pulso = 1 + 0.06 * math.sin(t * 3)
			estrela.Size, estrela.ImageTransparency = px(560 * pulso, 560 * pulso), 0.25 + 0.12 * math.sin(t * 3)
			circulo.ImageTransparency = 0.45
			RunService.PreRender:Wait()
		end
	end)
end
equipar.Activated:Connect(function()
	local id = mostrando
	if not id then return end
	equipamento:FireServer("Equipar", id)
	if som then som("Aco") end
	esconder()
end)
guardar.Activated:Connect(esconder)

-- CENA DO FERREIRO
type Peca = { modelo: Model, centro: Vector3 }
local function trazer(id: string, pasta: Instance): Peca?
	local molde = vitrine:FindFirstChild(id)
	if not molde or not molde:IsA("Model") then return nil end
	local modelo = molde:Clone()
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false end
	end
	local meio = modelo:GetBoundingBox()
	modelo.Parent = pasta
	return { modelo = modelo, centro = modelo:GetPivot():PointToObjectSpace(meio.Position) }
end
local function colocar(p: Peca, pose: CFrame, tamanho: number?)
	if tamanho then p.modelo:ScaleTo(math.max(0.02, tamanho)) end
	p.modelo:PivotTo(pose * cf(-p.centro * p.modelo:GetScale()))
end
local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local PASSOS = { pegar = 0.35, andar = 1.25, bater = { 2.35, 3.05, 3.75, 4.6 }, subir = 4.6, entregar = 5.75, chegar = 6.35 }
local emCena = false

local function sumir(dono: Player, quanto: number)
	if not dono.Character then return end
	for _, d in dono.Character:GetDescendants() do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = quanto end
	end
end

local function encenar(ferreiro: Model, corpo: BasePart, bigorna: BasePart, dono: Player, ids: { string }, saida: string)
	local meu = dono == jogador
	local pasta = Instance.new("Folder")
	pasta.Name = "Cena da forja"
	pasta.Parent = workspace
	Debris:AddItem(pasta, 12)
	local casa = corpo.CFrame
	local altura = v(0, casa.Position.Y, 0)
	local plano = v(1, 0, 1)
	local topo = bigorna.CFrame
	-- O ferreiro trabalha do lado da bigorna que fica mais perto dele.
	local lado = topo.LookVector * plano
	if lado:Dot(casa.Position - topo.Position) < 0 then lado = -lado end
	lado = lado.Unit
	local posto = topo.Position * plano + altura + lado * 3.4 - (-lado):Cross(Vector3.yAxis) * 0.95
	local trabalho = CFrame.lookAlong(posto, -lado)
	-- O arco tem a curva de lado e precisa de um quarto de volta para deitar.
	local tombo = CFrame.Angles(0, if Catalogo.itens[ids[1]].tipo == "Arco" then math.rad(90) else 0, 0)
	local mesa = topo.Position + v(0, -0.12, 0)
	local dele = dono.Character and dono.Character:FindFirstChild("HumanoidRootPart")
	local function ondeDono(): Vector3
		if dele and dele:IsA("BasePart") and dele.Parent then return dele.Position end
		return casa.Position + casa.LookVector * 5
	end
	local function olhar(de: Vector3, para: Vector3): CFrame
		local rumo = (para - de) * plano
		return if rumo.Magnitude > 0.1 then CFrame.lookAlong(de, rumo) else CFrame.lookAlong(de, casa.LookVector)
	end
	local function pose(nome: string, em: number, contato: number, duracao: number)
		posar:Fire(ferreiro, nome, workspace:GetServerTimeNow() + em, contato, duracao)
	end

	local velhas: { Peca } = {}
	local quentes = Instance.new("Model")
	quentes.Parent = pasta
	for _, id in ids do
		local p = trazer(id, quentes)
		if p then
			colocar(p, cf(ondeDono()))
			table.insert(velhas, p)
		end
	end
	local calor = Instance.new("Highlight")
	calor.FillColor, calor.FillTransparency, calor.OutlineColor, calor.OutlineTransparency = rgb(255, 104, 24), 1, rgb(255, 196, 96), 1
	calor.DepthMode, calor.Parent = Enum.HighlightDepthMode.Occluded, quentes
	local nova: Peca? = nil
	local dados = Retratos.luzes[Catalogo.itens[saida].raridade]
	local tom, forca = dados[1] :: Brilhos.Tom, dados[3] :: number

	local andador: AnimationTrack? = nil
	local humanoide = ferreiro:FindFirstChildOfClass("Humanoid")
	local animador = humanoide and humanoide:FindFirstChildOfClass("Animator")
	if animador then
		local passo = Instance.new("Animation")
		passo.AnimationId = "rbxassetid://507777826"
		andador = animador:LoadAnimation(passo);
		(andador :: AnimationTrack).Priority = Enum.AnimationPriority.Movement
	end

	-- A câmera só muda para quem pediu a arma.
	local camera = workspace.CurrentCamera
	local antes, campo = camera.CFrame, camera.FieldOfView
	local filmando = meu
	local melhor, distante = topo.Position, -1
	for _, s in { -1, 1 } do
		local onde = topo.Position - lado * 7.4 + lado:Cross(Vector3.yAxis) * s * 4.2 + v(0, 2.5, 0)
		local longe = (onde - ondeDono()).Magnitude
		if longe > distante then melhor, distante = onde, longe end
	end
	local enquadre = CFrame.lookAt(melhor, mesa + lado * 0.9 + v(0, 0.35, 0))
	if meu then camera.CameraType = Enum.CameraType.Scriptable end
	local fimCamera = 0
	local abalo = 0
	local function largarCamera(voltar: boolean)
		if not filmando then return end
		filmando = false
		sumir(dono, 0)
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, campo
		if voltar then camera.CFrame = antes end
	end
	local meuCorpo = meu and jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
	local vida = if meuCorpo then meuCorpo.Health else 0

	local feito: { [string]: boolean } = {}
	local function uma(chave: string, quando: boolean): boolean
		if not quando or feito[chave] then return false end
		feito[chave] = true
		return true
	end
	local golpes, juntas = 0, 1
	local inicio = os.clock()
	pose("Receber", 0, 0.3, 1.5)
	while ferreiro.Parent and pasta.Parent do
		local t = os.clock() - inicio
		-- Apanhar ou cair devolve a câmera na hora. A arma já está na bolsa.
		if filmando and (not meuCorpo or not meuCorpo.Parent or meuCorpo.Health < vida - 0.5 or meuCorpo.Health <= 0) then
			largarCamera(true)
			if soltar then soltar() end
		end

		-- Onde o ferreiro está
		local lugar: CFrame
		if t < PASSOS.andar then
			lugar = casa:Lerp(olhar(casa.Position, ondeDono()), suave(t / 0.35))
		elseif t < PASSOS.entregar then
			local a = suave((t - PASSOS.andar) / 0.6)
			local rumo = olhar(casa.Position, posto)
			local virar = suave((t - PASSOS.andar) / 0.2)
			lugar = olhar(casa.Position, ondeDono()):Lerp(rumo, virar)
			lugar = CFrame.new(casa.Position:Lerp(posto, a)) * lugar.Rotation:Lerp(trabalho.Rotation, suave((t - PASSOS.andar - 0.4) / 0.35))
		else
			lugar = trabalho:Lerp(olhar(posto, ondeDono()), suave((t - PASSOS.entregar) / 0.3))
		end
		corpo.CFrame = lugar
		if andador then
			if uma("anda", t > PASSOS.andar) then andador:Play(0.1, 1, 1.3) end
			if uma("para", t > PASSOS.andar + 0.65) then andador:Stop(0.12) end
		end
		local mao = (lugar * cf(0, 0.35, -1.5)).Position

		-- As três armas: da bolsa para as mãos, das mãos para a bigorna
		for n, p in velhas do
			local saiu = PASSOS.pegar + (n - 1) * 0.2
			local chegou = suave((t - saiu) / 0.4)
			local naMao = CFrame.new(mao) * lugar.Rotation * CFrame.Angles(0, 0, math.rad(90 + (n - 2) * 16)) * cf(0, 0, (n - 2) * 0.12)
			local de = ondeDono()
			local pose1 = CFrame.new(de:Lerp(mao, chegou) + v(0, math.sin(chegou * math.pi) * 1.6, 0)) * CFrame.Angles(0, chegou * 6, 0):Lerp(naMao.Rotation, chegou)
			local pousa = suave((t - PASSOS.andar - 0.6) / 0.3)
			local leque = CFrame.Angles(0, math.rad((n - 2) * 24 * juntas), 0)
			local deitada = CFrame.new(mesa + v(0, n * 0.05, 0) + topo.RightVector * (n - 2) * 0.35 * juntas) * topo.Rotation * leque * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, 0, math.rad(90)) * tombo
			local final = if chegou < 1 then pose1 else naMao:Lerp(deitada, pousa)
			colocar(p, final, if t < saiu then 0.02 else 0.35 + 0.65 * math.min(1, chegou * 1.5))
			if uma("pega" .. n, chegou >= 1) then Efeitos.som("Lamina", mao, 0.95 + n * 0.08) end
		end
		if uma("pousa", t > PASSOS.andar + 0.85) then
			Efeitos.som("Bloqueio", mesa, 0.8)
			Brilhos.lampada(mesa + Vector3.yAxis, BRASA.cor, 11, 1.4, 3)
			TweenService:Create(calor, TweenInfo.new(0.5), { FillTransparency = 0.7, OutlineTransparency = 0.35 }):Play()
		end

		-- As marteladas. Cada uma aproxima as três peças e aquece mais.
		for n, quando in PASSOS.bater do
			if uma("ergue" .. n, t > quando - 0.5) then pose("Malhar", 0, 0.5, 0.78) end
			if uma("bate" .. n, t >= quando) then
				golpes = n
				juntas = 1 - n / #PASSOS.bater
				local ultimo = n == #PASSOS.bater
				Efeitos.som(if ultimo then "Aparo" else "Lamina", mesa, 0.8 + 0.1 * n)
				Efeitos.som("Bloqueio", mesa, 0.7 + 0.08 * n)
				Brilhos.centelhas(mesa + v(0, 0.2, 0), BRASA, if ultimo then 34 else 12 + n * 4, if ultimo then 1 else 0.65)
				Brilhos.lampada(mesa + Vector3.yAxis, BRASA.cor, 10 + 2 * n, 1.4 + 0.3 * n, 0.45)
				abalo = if ultimo then 0.16 else 0.05 + 0.015 * n
				calor.FillTransparency = 0.7 - 0.12 * n
			end
		end

		-- A última batida vira luz, e a arma nova sobe da bigorna
		if uma("nasce", golpes == #PASSOS.bater) then
			for _, p in velhas do p.modelo:Destroy() end
			table.clear(velhas)
			quentes:Destroy()
			nova = trazer(saida, pasta)
			if nova then
				local clarao = Instance.new("Highlight")
				clarao.FillColor, clarao.FillTransparency, clarao.OutlineColor, clarao.OutlineTransparency = tom.claro, 0, tom.claro, 0.3
				clarao.DepthMode, clarao.Parent = Enum.HighlightDepthMode.Occluded, nova.modelo
				TweenService:Create(clarao, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { FillTransparency = 0.85 }):Play()
			end
			Efeitos.som("Tchim", mesa, 1)
			Efeitos.som("Quebra", mesa, 1.1)
			Brilhos.coluna(mesa - v(0, 0.3, 0), tom, 7 + 4 * forca, 1.3 + 0.6 * forca, 1.6)
			Brilhos.aneis(mesa, tom, 5 + forca, 2)
			Brilhos.centelhas(mesa, tom, math.floor(12 * forca), 1, 1.4)
			Brilhos.halo(mesa + v(0, 1.9, 0), tom, 3 + forca, 1.5)
			if forca >= 1.5 then Brilhos.raios(mesa + v(0, 1.9, 0), tom, 10, 4 + forca * 0.6, 1.4) end
			if meu then Brilhos.clarao(tom, 0.12 + 0.07 * forca, 0.5) end
		end
		if nova then
			local s = t - PASSOS.subir
			local alto = mesa + v(0, 2.1 * TweenService:GetValue(math.clamp(s / 0.7, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out), 0)
			local volta = CFrame.Angles(0, s * 3 + 7 * (1 - math.exp(-s * 2)), 0) * CFrame.Angles(0, 0, math.rad(-20))
			local ida = suave((t - PASSOS.entregar) / 0.35)
			local onde = alto:Lerp(mao + v(0, 0.5, 0), ida)
			local voo = math.clamp((t - PASSOS.chegar) / 0.35, 0, 1) ^ 2
			onde = onde:Lerp(ondeDono(), voo)
			colocar(nova, CFrame.new(onde) * volta, 1 - 0.75 * voo)
		end
		if uma("oferece", t > PASSOS.entregar) then pose("Receber", 0, 0.3, 1.2) end

		if filmando then
			-- Aproxima devagar enquanto ele trabalha.
			local perto = enquadre * cf(0, 0, -1.1 * suave((t - 2) / 2.8))
			-- A martelada sacode a câmera. O tremor da luta não alcança uma câmera presa.
			abalo *= 0.86
			camera.CFrame = antes:Lerp(perto, suave(t / 0.7)) * cf(math.sin(t * 71) * abalo, math.cos(t * 83) * abalo, 0)
			-- Quem pediu some da frente da câmera só para si.
			sumir(dono, suave((t - 0.5) / 0.4))
			camera.FieldOfView = campo + (55 - campo) * suave(t / 0.7)
			fimCamera = t
		end
		if t >= PASSOS.chegar + 0.35 then break end
		RunService.PreRender:Wait()
	end
	if nova then
		Efeitos.som("Tchim", ondeDono(), 1.6)
		Brilhos.centelhas(ondeDono(), tom, 18, 0.6)
	end
	pasta:Destroy()
	if filmando and fimCamera > 0 then
		largarCamera(true)
		revelar(saida)
	end
	-- Volta ao lugar de sempre, andando.
	if andador then andador:Play(0.1, 1, 1.2) end
	local volta = os.clock()
	local partida = corpo.CFrame
	while ferreiro.Parent do
		local a = math.min(1, (os.clock() - volta) / 0.7)
		corpo.CFrame = partida:Lerp(casa, suave(a))
		if a >= 1 then break end
		RunService.PreRender:Wait()
	end
	if andador then
		andador:Stop(0.15)
		andador:Destroy()
	end
end

local RECUSAS: { [string]: string } = {
	Longe = "Chegue mais perto do ferreiro.",
	Ocupado = "O ferreiro está com outra encomenda. Espere um pouco.",
	Moedas = "Faltam moedas para o serviço.",
	Escolha = "Essas armas não combinam. Escolha de novo.",
}
pedido.OnClientEvent:Connect(function(tipo: string, dono: any, ids: any, saida: any)
	if tipo == "Recusa" then
		pedindo, aviso = false, RECUSAS[dono] or RECUSAS.Escolha
		atualizar()
		return
	end
	local meu = dono == jogador
	if meu then
		fechar(true)
		prender()
	end
	local ferreiro, corpo = acharFerreiro()
	local casa = ferreiro and ferreiro.Parent
	local bigorna = casa and casa:FindFirstChild("Bigorna", true)
	local camera = workspace.CurrentCamera
	local longe = corpo and (camera.CFrame.Position - corpo.Position).Magnitude > 140
	if emCena or not ferreiro or not corpo or not bigorna or not bigorna:IsA("BasePart") or (longe and not meu) then
		if meu then revelar(saida) end
		return
	end
	emCena = true
	local lugar, campo = corpo.CFrame, camera.FieldOfView
	local certo, erro = pcall(encenar, ferreiro, corpo, bigorna, dono, ids, saida)
	emCena = false
	if not certo then
		warn("Cena da forja: " .. tostring(erro))
		corpo.CFrame = lugar
		if meu then
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, campo
			sumir(dono, 0)
			if not mostrando then revelar(saida) end
		end
	end
end)

jogador.CharacterRemoving:Connect(esconder)
local contexto = Instance.new("InputContext")
contexto.Name = "ForjaDaVigilia"
local voltar = Instance.new("InputAction")
voltar.Name = "Voltar"
for _, tecla in { Enum.KeyCode.Q, Enum.KeyCode.ButtonB } do
	local ligacao = Instance.new("InputBinding")
	ligacao.KeyCode, ligacao.Parent = tecla, voltar
end
voltar.Pressed:Connect(function()
	if UserInputService:GetFocusedTextBox() then return end
	if mostrando then esconder() else fechar() end
end)
voltar.Parent, contexto.Parent = contexto, script
tela.Parent, premio.Parent = playerGui, playerGui
playerGui:SetAttribute(ABERTA, false)
