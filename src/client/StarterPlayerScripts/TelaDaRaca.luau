-- Aba Raça da tela Evoluir: os giros, a roleta de cartas, a ficha e as chances.
-- O servidor sorteia. A roleta só leva o olhar até o resultado que ele já mandou.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Boneco = require(script.Parent:WaitForChild("Boneco"))
local Aparencia = require(ReplicatedStorage:WaitForChild("Aparencia"))
local CorpoDaRaca = require(ReplicatedStorage:WaitForChild("CorpoDaRaca"))

local jogador = Players.LocalPlayer
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Evolucao")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local cores, quadro, traco, escrever = Pecas.cores, Pecas.quadro, Pecas.traco, Pecas.escrever
local GOTICA, LETRA = Enum.Font.GrenzeGotisch, Enum.Font.Merriweather
local CENTRO = Enum.TextXAlignment.Center
local MEIO = Vector2.new(0.5, 0.5)
-- claro para fundo escuro, tinta para pergaminho
local TOM = {
	Comum = { claro = rgb(206, 190, 164), tinta = rgb(98, 80, 60) },
	Raro = { claro = rgb(112, 172, 226), tinta = rgb(34, 84, 132) },
	["Épico"] = { claro = rgb(190, 126, 232), tinta = rgb(108, 46, 146) },
	["Lendário"] = { claro = rgb(255, 176, 62), tinta = rgb(160, 82, 10) },
}
local FESTA = { Comum = 1, Raro = 2, ["Épico"] = 3, ["Lendário"] = 4 }
local CARTA, VAO, FILA, ALVO = 128, 10, 34, 30
local PASSEIO = 2.8 -- segundos que cada raça fica na prévia de quem ainda não girou

-- "festa" traz as funções da tela Evoluir: faiscar, tilintar, pular, tocar, comparar e aoMudar.
return function(pai, festa)
	local Tela = { girando = false }

	local palco = quadro(pai, "Palco", rgb(30, 21, 16))
	palco.ClipsDescendants = true
	traco(palco, rgb(38, 22, 14), 3)
	Pecas.envelhecer(palco, rgb(6, 4, 3), 0.7, 30)
	local halo = Instance.new("ImageLabel")
	halo.Name, halo.BackgroundTransparency, halo.Image = "Halo", 1, "rbxasset://textures/glow.png"
	halo.AnchorPoint, halo.Position, halo.ImageTransparency, halo.ZIndex = MEIO, UDim2.fromScale(0.5, 0.62), 0.55, 2
	halo.Parent = palco
	local vista = Instance.new("ViewportFrame")
	vista.Name, vista.BackgroundTransparency, vista.ZIndex = "Avatar", 1, 3
	vista.Ambient, vista.LightColor, vista.LightDirection = rgb(150, 138, 126), rgb(255, 236, 208), Vector3.new(0.5, -0.6, 1)
	vista.Parent = palco
	local mundo = Instance.new("WorldModel")
	mundo.Parent = vista
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent = 30, vista
	vista.CurrentCamera = camera

	local trilho = quadro(palco, "Trilho", rgb(18, 12, 9))
	trilho.ClipsDescendants, trilho.ZIndex = true, 4
	traco(trilho, cores.bronze, 2)
	local fila = quadro(trilho, "Fila", rgb(0, 0, 0))
	fila.BackgroundTransparency = 1
	local ponteiro = quadro(palco, "Ponteiro", cores.ouro)
	ponteiro.AnchorPoint, ponteiro.ZIndex = Vector2.new(0.5, 0), 6
	for _, y in { 0, 1 } do
		local ponta = Pecas.losango(ponteiro, UDim2.fromScale(0.5, y), 13, cores.ouro)
		ponta.ZIndex = 6
	end
	local legenda = escrever(palco, "Legenda", "", LETRA, rgb(240, 224, 194))
	legenda.AnchorPoint, legenda.Position, legenda.Size = Vector2.new(0.5, 1), dim(0.5, 0, 1, -10), dim(1, -20, 0, 24)
	legenda.TextSize, legenda.TextXAlignment, legenda.ZIndex = 17, CENTRO, 5
	legenda.TextStrokeColor3, legenda.TextStrokeTransparency = rgb(18, 10, 8), 0.3
	local clarao = quadro(palco, "Clarao", rgb(255, 255, 255))
	clarao.Size, clarao.BackgroundTransparency, clarao.ZIndex = UDim2.fromScale(1, 1), 1, 9

	local ficha = quadro(pai, "FichaDaRaca", rgb(226, 204, 162))
	ficha.BackgroundTransparency = 0.25
	traco(ficha, rgb(150, 104, 52), 1.5)
	local rolo = Instance.new("ScrollingFrame")
	rolo.Name, rolo.BackgroundTransparency, rolo.BorderSizePixel = "Conteudo", 1, 0
	rolo.ScrollBarThickness, rolo.ScrollBarImageColor3, rolo.ScrollingDirection = 5, cores.bronze, Enum.ScrollingDirection.Y
	rolo.AutomaticCanvasSize, rolo.CanvasSize = Enum.AutomaticSize.Y, UDim2.new()
	rolo.Parent = ficha
	local ordem = Instance.new("UIListLayout")
	ordem.Padding, ordem.SortOrder, ordem.Parent = UDim.new(0, 5), Enum.SortOrder.LayoutOrder, rolo
	local posicao = 0
	local function linha(nome, tamanho, cor, fonte)
		posicao += 1
		local t = escrever(rolo, nome, "", fonte or LETRA, cor)
		t.LayoutOrder, t.TextSize, t.TextXAlignment = posicao, tamanho, CENTRO
		t.Size, t.AutomaticSize, t.TextWrapped, t.RichText = dim(1, -8, 0, 0), Enum.AutomaticSize.Y, true, true
		return t
	end
	local nivel = linha("Raridade", 16, cores.tinta)
	local nome = linha("Nome", 40, cores.vinho, GOTICA)
	local frase = linha("Frase", 16, cores.tintaFraca)
	local bonus = linha("Bonus", 17, cores.tinta)
	local cabeca = linha("Chances", 16, cores.tintaFraca)
	cabeca.Text = "Toque em uma raça para ver. Ao lado, a chance de cada giro."
	local tabela = {}
	for _, r in Catalogo.racas do
		posicao += 1
		local fundo = Instance.new("TextButton")
		fundo.Name, fundo.Text, fundo.AutoButtonColor, fundo.BorderSizePixel = r.id, "", false, 0
		fundo.BackgroundColor3, fundo.Parent = rgb(150, 104, 52), rolo
		fundo.LayoutOrder, fundo.Size = posicao, dim(1, -8, 0, 29)
		local a = escrever(fundo, "Nome", r.nome, LETRA, TOM[r.raridade].tinta)
		a.TextSize, a.TextXAlignment, a.Position, a.Size = 15, Enum.TextXAlignment.Left, px(8, 0), dim(0.7, -8, 1, 0)
		local b = escrever(fundo, "Chance", r.chance .. "%", LETRA, TOM[r.raridade].tinta)
		b.TextSize, b.TextXAlignment, b.Position, b.Size = 15, Enum.TextXAlignment.Right, UDim2.fromScale(0.7, 0), dim(0.3, -8, 1, 0)
		tabela[r.id] = fundo
	end
	local girar = Pecas.botaoVinho(ficha, "Girar", "Girar")
	girar.AnchorPoint = Vector2.new(0, 1)

	local function giros() return tonumber(jogador:GetAttribute("Giros")) or 0 end
	local mostrada = jogador:GetAttribute("Raca")
	local confirmar, pedidoEm = false, -9
	-- Raça em prévia. Sem raça ainda, as oito passam sozinhas até o jogador tocar em uma.
	local vendo: string?, tocou, proxima = nil, false, 0
	local boneco, nascido = nil, 0

	-- AVATAR
	local function retratar()
		if boneco then boneco:Destroy() end
		boneco, nascido = Boneco.copiar(mundo), os.clock()
		if not boneco or not vendo or vendo == mostrada then return end
		local escolha = Catalogo.aparenciaInicial()
		for _, campo in Catalogo.camposAparencia do escolha[campo] = jogador:GetAttribute("Ap_" .. campo) or escolha[campo] end
		Aparencia.vestir(boneco, escolha, vendo)
		CorpoDaRaca.vestir(boneco, vendo)
	end
	local function ver(id: string?)
		vendo, confirmar = id, false
		retratar()
		Tela.atualizar()
	end
	for id, fundo in tabela do
		fundo.Activated:Connect(function()
			if Tela.girando then return end
			tocou = true
			festa.tocar("Toque")
			ver(id)
		end)
	end
	RunService.PreRender:Connect(function()
		if not palco.Visible or not boneco or not vista.Visible or vista.AbsoluteSize.Y < 1 then return end
		if not mostrada and not tocou and not Tela.girando and os.clock() >= proxima then
			proxima = os.clock() + PASSEIO
			local agora = 0
			for n, r in Catalogo.racas do
				if r.id == vendo then agora = n end
			end
			ver(Catalogo.racas[agora % #Catalogo.racas + 1].id)
		end
		local t = os.clock() - nascido
		-- Entra dando uma volta e depois balança, para mostrar orelhas, chifres e rabo.
		local volta = if GuiService.ReducedMotionEnabled then 0.35 else math.exp(-t * 2.2) * -7 + math.sin(t * 0.7) * 1.15
		local longe = 13.5 * math.max(1, 0.62 * vista.AbsoluteSize.Y / math.max(1, vista.AbsoluteSize.X))
		camera.CFrame = CFrame.lookAt(Vector3.new(math.sin(volta) * longe, 1.8, -math.cos(volta) * longe), Vector3.new(0, 0.35, 0))
	end)

	-- ESTADO
	function Tela.atualizar()
		local id = vendo or mostrada
		local r = Catalogo.raca(id)
		local previa = r ~= nil and id ~= mostrada
		local tom = TOM[r and r.raridade or "Comum"]
		nivel.Text = if r and previa then string.format("%s · %d%% de chance", r.raridade, r.chance) elseif r then r.raridade .. " · sua raça" else "Sem raça ainda"
		legenda.Text = if Tela.girando then "" elseif r and previa then "Prévia: " .. r.nome elseif r then "Você é " .. string.lower(r.nome) else ""
		nivel.TextColor3 = tom.tinta
		nome.Text = if r then r.nome else "Quem é você?"
		frase.Text = if r then r.frase else string.format("Você tem %d giros. Cada um sorteia uma raça, com visual e bônus próprios.", giros())
		local textos = {}
		if r then
			for efeito, valor in r.bonus do
				local e = Catalogo.efeitos[efeito]
				table.insert(textos, string.format("<b>+%s%s</b> %s", tostring(valor), e.sufixo or "", string.lower(e.nome)))
			end
			table.sort(textos)
		end
		bonus.Text, bonus.Visible = table.concat(textos, "\n"), r ~= nil
		for nomeDela, fundo in tabela do fundo.BackgroundTransparency = if nomeDela == id then 0.55 else 0.9 end
		halo.ImageColor3 = tom.claro
		local resta = giros()
		girar.Text = if Tela.girando then "Girando…" elseif resta < 1 then "Mais giros em breve"
			elseif confirmar then "Trocar " .. Catalogo.raca(mostrada).nome .. "?" else string.format("Girar (%d)", resta)
		-- O servidor recusa giros com menos de 2 segundos entre eles.
		local ativo = resta > 0 and not Tela.girando and os.clock() - pedidoEm > 2.2
		girar.Interactable, girar.Selectable = ativo, ativo or resta < 1
		girar.TextTransparency, girar.BackgroundTransparency = if ativo then 0 else 0.35, if ativo then 0 else 0.45
	end

	function Tela.mostrar()
		confirmar = false
		if not Tela.girando then
			mostrada, vendo, tocou, proxima = jogador:GetAttribute("Raca"), nil, false, 0
			trilho.Visible, ponteiro.Visible = false, false
			retratar()
		end
		Tela.atualizar()
	end

	function Tela.esconder()
		if boneco then
			boneco:Destroy()
			boneco = nil
		end
	end

	-- ROLETA
	local function sortearCarta()
		local ponto, soma = math.random() * 100, 0
		for _, r in Catalogo.racas do
			soma += r.chance
			if ponto < soma then return r end
		end
		return Catalogo.racas[1]
	end
	local function carta(r, n, alto)
		local tom = TOM[r.raridade]
		local c = quadro(fila, "Carta", rgb(46, 32, 24))
		c.Position, c.Size = px((n - 1) * (CARTA + VAO), 8), px(CARTA, alto - 16)
		traco(c, tom.claro, 2)
		Pecas.sombrear(c, tom.claro:Lerp(rgb(90, 74, 62), 0.45))
		local a = escrever(c, "Nome", r.nome, GOTICA, rgb(255, 244, 220))
		a.TextSize, a.TextXAlignment, a.Size, a.Position = 30, CENTRO, dim(1, 0, 0.6, 0), UDim2.fromScale(0, 0.06)
		local b = escrever(c, "Raridade", r.raridade, LETRA, tom.claro)
		b.TextSize, b.TextXAlignment, b.Size, b.Position = 14, CENTRO, dim(1, 0, 0.3, 0), UDim2.fromScale(0, 0.6)
		return c
	end

	local function revelar(r)
		local peso = FESTA[r.raridade]
		mostrada, vendo = r.id, nil
		Tela.girando = false
		if not palco.Visible then return end -- fechou no meio do giro
		retratar()
		Tela.atualizar()
		festa.aoMudar()
		festa.pular(nome)
		festa.pular(nivel)
		local tom = TOM[r.raridade].claro
		festa.faiscar(palco, UDim2.fromScale(0.5, 0.6), tom, 8 + peso * 8, 70 + peso * 45)
		festa.tilintar(1.3 - peso * 0.12, 0.5 + peso * 0.2)
		if peso > 1 then festa.sininhos() end
		if not GuiService.ReducedMotionEnabled then
			clarao.BackgroundColor3, clarao.BackgroundTransparency = tom, 0.85 - peso * 0.13
			TweenService:Create(clarao, TweenInfo.new(0.35 + peso * 0.12), { BackgroundTransparency = 1 }):Play()
			local cheio = halo.Size
			halo.Size = px(0, 0)
			TweenService:Create(halo, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = cheio }):Play()
		end
	end

	-- Chamada quando o servidor avisa que um giro foi gasto.
	function Tela.resultado()
		local r = Catalogo.raca(jogador:GetAttribute("Raca"))
		if not r then return end
		Tela.girando, confirmar = true, false
		if not palco.Visible or GuiService.ReducedMotionEnabled then
			trilho.Visible, ponteiro.Visible = false, false
			task.wait(0.3) -- as peças da raça ainda estão chegando do servidor
			revelar(r)
			return
		end
		Tela.esconder()
		fila:ClearAllChildren()
		local alto = trilho.AbsoluteSize.Y
		local certa
		for n = 1, FILA do
			local c = carta(if n == ALVO then r else sortearCarta(), n, alto)
			if n == ALVO then certa = c end
		end
		trilho.Visible, ponteiro.Visible = true, true
		Tela.atualizar()
		local meio = trilho.AbsoluteSize.X / 2
		local de = meio - CARTA / 2 - 2 * (CARTA + VAO)
		-- Para um pouco fora do centro da carta, como uma roleta de verdade.
		local ate = meio - (ALVO - 1) * (CARTA + VAO) - CARTA / 2 + (math.random() - 0.5) * CARTA * 0.6
		fila.Position = px(de, 0)
		local inicio, tempo, ultima = os.clock(), 3.4, -1
		while true do
			local t = math.min(1, (os.clock() - inicio) / tempo)
			local x = de + (ate - de) * TweenService:GetValue(t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			fila.Position = px(x, 0)
			local passou = math.floor((meio - x) / (CARTA + VAO))
			if passou ~= ultima then
				ultima = passou
				festa.tocar("Toque")
			end
			if t >= 1 then break end
			if not palco.Visible then -- fechou ou trocou de aba no meio
				revelar(r)
				return
			end
			RunService.PreRender:Wait()
		end
		traco(certa, rgb(255, 240, 200), 4)
		task.wait(0.25)
		revelar(r)
		-- A roleta sai da frente: orelhas e chifres ficam atrás dela.
		task.wait(1)
		if not Tela.girando then trilho.Visible, ponteiro.Visible = false, false end
	end

	girar.Activated:Connect(function()
		if not girar.Interactable or Tela.girando then return end
		-- Trocar uma raça boa pede um segundo toque.
		local r = Catalogo.raca(mostrada)
		if r and FESTA[r.raridade] > 1 and not confirmar then
			if vendo then ver(nil) end
			confirmar = true
			Tela.atualizar()
			return
		end
		Tela.girando, pedidoEm = true, os.clock()
		task.delay(2.3, Tela.atualizar)
		Tela.atualizar()
		local antes = giros()
		pedido:FireServer("Girar")
		-- Sem resposta do servidor, o botão volta.
		task.delay(3, function()
			if Tela.girando and giros() == antes then
				Tela.girando = false
				Tela.atualizar()
			end
		end)
	end)

	function Tela.botao() return girar end

	function Tela.visivel(sim)
		palco.Visible, ficha.Visible = sim, sim
		if not sim then Tela.esconder() end
	end

	function Tela.ajustar(x, y, largura, altura)
		local lado = largura >= 560
		local fw, fh = if lado then math.clamp(largura * 0.27, 210, 310) else largura, if lado then altura else math.max(210, altura * 0.42)
		local pw, ph = if lado then largura - fw - 14 else largura, if lado then altura else altura - fh - 12
		palco.Position, palco.Size = px(x, y), px(pw, ph)
		ficha.Position = if lado then px(x + largura - fw, y) else px(x, y + altura - fh)
		ficha.Size = px(fw, fh)
		local botao = if fh < 340 then 44 else 54
		rolo.Position, rolo.Size = px(14, 10), px(fw - 24, fh - botao - 30)
		girar.Position, girar.Size, girar.TextSize = dim(0, 14, 1, -12), px(fw - 28, botao), if fh < 340 then 22 else 28
		nome.TextSize = if fh < 340 then 30 else 42
		local faixa = math.clamp(ph * 0.2, 76, 112)
		trilho.Position, trilho.Size = px(10, 12), px(pw - 20, faixa)
		ponteiro.Position, ponteiro.Size = px(pw / 2, 12), px(3, faixa)
		vista.Position, vista.Size = UDim2.new(), px(pw, ph)
		halo.Size = px(ph * 1.25, ph * 1.25)
	end

	return Tela
end
