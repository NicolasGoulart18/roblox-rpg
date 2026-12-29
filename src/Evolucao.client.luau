-- Painel local. Cada compra envia somente uma intenção e aguarda a réplica do servidor.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local jogador = Players.LocalPlayer
local tela = jogador:WaitForChild("PlayerGui")
local C = require(Storage:WaitForChild("Catalogo"))
local pedido = Storage:WaitForChild("Vigilia"):WaitForChild("Evolucao")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local tinta, fundo, ardosia = rgb(13, 23, 29), rgb(20, 36, 43), rgb(35, 55, 61)
local ouro, marfim, prata = rgb(243, 199, 123), rgb(255, 245, 218), rgb(190, 207, 207)
local cinza, bronze = rgb(112, 135, 139), rgb(147, 116, 69)
local cores = { rgb(255, 151, 107), rgb(131, 207, 251), rgb(140, 226, 176) }
local centro = Vector2.new(0.5, 0.5)
local gui = Instance.new("ScreenGui")
gui.Name = "Evolucao"
gui.DisplayOrder = 9
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function criar(classe, pai, nome, pos, tamanho, cor)
	local o = Instance.new(classe)
	o.Name, o.Position, o.Size = nome, pos, tamanho
	o.BorderSizePixel = 0
	if cor then o.BackgroundColor3 = cor else o.BackgroundTransparency = 1 end
	o.Parent = pai
	return o
end

local function borda(o, cor, raio)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, raio or 6)
	canto.Parent = o
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linha.Color, linha.Parent = cor, o
	return linha
end

local function texto(pai, nome, pos, tamanho, conteudo, fonte, cor, base)
	local o = criar(base and "TextButton" or "TextLabel", pai, nome, pos, tamanho, base)
	o.Text, o.TextSize, o.TextColor3 = conteudo, fonte, cor
	o.Font = Enum.Font.GothamBold
	if base then borda(o, bronze) end
	return o
end

local function lista(pai, nome)
	local o = criar("ScrollingFrame", pai, nome, px(8, 100), dim(1, -16, 1, -108), tinta)
	o.ScrollBarThickness, o.ScrollBarImageColor3 = 7, ouro
	o.ElasticBehavior = Enum.ElasticBehavior.Never
	o.Active = true
	return o
end

-- Glifos desenhados em grade local de 24 unidades, sem fontes de ícones externas.
local glifos = {
	{ 4,20,17,7, 17,7,20,4, 20,4,19,10, 20,4,14,5, 6,12,12,18 },
	{ 12,2,22,12, 22,12,12,22, 12,22,2,12, 2,12,12,2, 10,12,14,12 },
	{ 2,13,7,13, 7,13,10,5, 10,5,14,19, 14,19,17,10, 17,10,22,10 },
	{ 3,6,6,18, 6,18,18,18, 18,18,21,6, 3,6,9,12, 9,12,12,4, 12,4,15,12, 15,12,21,6 },
	{ 4,6,12,3, 12,3,20,6, 20,6,18,16, 18,16,12,21, 12,21,6,16, 6,16,4,6, 12,4,12,16 },
	{ 6,20,6,5, 18,20,18,5, 6,9,18,9, 12,5,12,9, 12,14,12,20, 4,20,20,20 },
	{ 4,5,20,21, 4,21,20,5, 4,15,10,21, 14,21,20,15 },
	{ 3,20,3,6, 3,6,8,10, 8,10,12,3, 12,3,16,10, 16,10,21,6, 21,6,21,20, 3,20,21,20, 12,15,12,20 },
	{ 3,16,12,5, 12,5,21,16, 6,20,12,13, 12,13,18,20 },
	{ 4,13,12,3, 12,3,20,13, 20,13,17,20, 17,20,7,20, 7,20,4,13, 9,15,11,17 },
	{ 16,2,5,14, 5,14,13,14, 13,14,8,22, 8,22,20,10, 20,10,12,10, 12,10,16,2 },
	{ 2,10,7,6, 7,6,16,10, 16,10,22,6, 2,17,7,13, 7,13,16,17, 16,17,22,13 },
}

local function segmento(pai, x, y, u, v, cor)
	local delta = Vector2.new(u-x, v-y)
	local o = criar("Frame", pai, "Traço", px((x+u)/2, (y+v)/2), px(delta.Magnitude+1, 2), cor)
	o.AnchorPoint = centro
	o.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	return o
end

local function icone(pai, id, pos, cor)
	local o = criar("Frame", pai, "Selo", pos, px(24,24))
	o.AnchorPoint = centro
	local g = glifos[id]
	for n = 1, #g, 4 do segmento(o, g[n], g[n+1], g[n+2], g[n+3], cor) end
	return o
end

local abrir = texto(gui, "AbrirEvolucao", px(0,0), px(105,44), "", 14, ouro, fundo)
abrir.AnchorPoint = Vector2.new(1,0)
local sombra = criar("Frame", gui, "Fundo", px(0,0), dim(1,0,1,0), tinta)
sombra.BackgroundTransparency, sombra.Visible, sombra.Active = 0.22, false, true
local painel = criar("Frame", sombra, "Livro", dim(0.5,0,0.5,0), dim(1,-14,1,-12), fundo)
painel.AnchorPoint = centro
borda(painel, ouro, 9)
local limite = Instance.new("UISizeConstraint")
limite.MaxSize, limite.Parent = Vector2.new(812, 584), painel
local stats = texto(painel, "Stats", px(8,6), px(92,44), "Stats", 15, marfim, ardosia)
local arvore = texto(painel, "Habilidades", px(108,6), px(132,44), "Habilidades", 15, marfim, ardosia)
local fechar = texto(painel, "Fechar", dim(1,-52,0,6), px(44,44), "×", 25, marfim, tinta)
local nivel = texto(painel, "Nivel", dim(1,-238,0,6), px(174,44), "", 15, ouro)
nivel.TextXAlignment = Enum.TextXAlignment.Right
local saldo = texto(painel, "Saldo", px(12,53), dim(1,-120,0,44), "", 15, marfim)
saldo.TextXAlignment = Enum.TextXAlignment.Left
local menos = texto(painel, "Reduzir", dim(1,-102,0,53), px(44,44), "−", 23, ouro, tinta)
local mais = texto(painel, "Ampliar", dim(1,-52,0,53), px(44,44), "+", 23, ouro, tinta)

local linhas = {}
local tabela = lista(painel, "Atributos")
tabela.ScrollingDirection = Enum.ScrollingDirection.Y
tabela.CanvasSize = px(0, #C.atributos * 60 + 6)
tabela.Size = dim(1,-16,1,-152)
local rodape = texto(painel, "PorNivel", dim(0,10,1,-50), dim(1,-20,0,48),
	string.format("Por nível   ·   +%d atributos   ·   +%d habilidade", C.porNivel.atributos, C.porNivel.habilidades), 14, ouro)
rodape.TextWrapped = true
for n, a in C.atributos do
	local linha = criar("Frame", tabela, a[1], px(5,(n-1)*60+5), dim(1,-17,0,55), n%2 == 1 and ardosia or fundo)
	local cor = cores[({2,1,2,1,3,2,3})[n]]
	icone(linha, ({3,1,5,2,10,11,9})[n], dim(0,24,0.5,0), cor)
	local nome = texto(linha, "Nome", px(48,3), dim(1,-148,0,21), a[1], 16, marfim)
	nome.TextXAlignment = Enum.TextXAlignment.Left
	local efeito = texto(linha, "Efeito", px(48,23), dim(1,-146,0,31), a[2], 13, prata)
	efeito.TextXAlignment, efeito.TextWrapped, efeito.Font = Enum.TextXAlignment.Left, true, Enum.Font.GothamMedium
	local valor = texto(linha, "Pontos", dim(1,-99,0,0), px(43,55), "", 20, cor)
	local somar = texto(linha, "Somar", dim(1,-51,0,5), px(44,44), "+", 22, tinta, ouro)
	somar.Activated:Connect(function()
		if somar.Interactable then pedido:FireServer("Atributo", a[1]) end
	end)
	linhas[n] = { valor = valor, somar = somar }
end

local mapa = lista(painel, "Arvore")
mapa.Size = dim(1,-16,1,-198)
local folha = criar("Frame", mapa, "Ramos", px(0,0), px(540,378))
local escala = Instance.new("UIScale")
escala.Parent = folha
local detalhe = criar("Frame", painel, "Detalhe", dim(0,8,1,-93), dim(1,-16,0,86), ardosia)
local titulo = texto(detalhe, "Nome", px(10,3), dim(1,-140,0,22), "", 16, ouro)
local descricao = texto(detalhe, "Descricao", px(10,23), dim(1,-136,0,38), "", 13, marfim)
local requisito = texto(detalhe, "Requisito", px(10,60), dim(1,-136,0,22), "", 12, prata)
for _, t in { titulo, descricao, requisito } do
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
end
descricao.Font = Enum.Font.GothamMedium
local aprender = texto(detalhe, "Aprender", dim(1,-122,0,8), px(114,46), "", 14, tinta, ouro)
local custo = texto(detalhe, "Custo", dim(1,-122,0,56), px(114,24), "", 12, prata)
local nos, ramos, porId = {}, {}, {}
local escolhido = C.habilidades[1]
local aba, zoom = "Stats", 1
local atualizar

for r, nome in C.ramos do
	ramos[r] = texto(folha, nome, px(0,0), px(110,28), string.upper(nome), 13, cores[r])
end
for n, h in C.habilidades do
	local cor = cores[h.ramo]
	local elo = criar("Frame", folha, "Conexao", px(0,0), px(0,0), cinza)
	elo.AnchorPoint = centro
	local botao = texto(folha, h.id, px(0,0), px(48,48), "", 14, marfim, fundo)
	botao.AnchorPoint, botao.ZIndex = centro, 2
	botao.UICorner.CornerRadius = UDim.new(1,0)
	local glifo = icone(botao, n, dim(0.5,0,0.5,0), cor)
	local nome = texto(folha, "Nome", px(0,0), px(102,20), h.nome, 13, marfim, tinta)
	nome.AnchorPoint, nome.ZIndex, nome.AutoButtonColor = centro, 3, false
	nome.UIStroke.Enabled = false
	local function selecionar()
		escolhido = h
		atualizar()
	end
	botao.Activated:Connect(selecionar)
	nome.Activated:Connect(selecionar)
	nos[n] = { botao = botao, glifo = glifo, nome = nome, elo = elo }
	porId[h.id] = h
end

local function tem(id)
	return jogador:GetAttribute("Hab_"..id) == true
end

local function realcar(o, ativo)
	o.BackgroundColor3 = ativo and ouro or fundo
	o.TextColor3 = ativo and tinta or prata
end

local function disponivel(o, ativo)
	o.Interactable = ativo
	realcar(o, ativo)
end

atualizar = function()
	local pa = jogador:GetAttribute("PontosAtributo") or 0
	local ph = jogador:GetAttribute("PontosHabilidade") or 0
	local teclado = Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	abrir.Text = "Evoluir" .. (pa+ph > 0 and "  +"..(pa+ph) or (teclado and " [T]" or ""))
	abrir.Visible = not sombra.Visible and not tela:GetAttribute("MochilaVigiliaAberta")
	if not sombra.Visible then return end
	local ficha = aba == "Stats"
	stats.Text, arvore.Text = teclado and "Stats [T]" or "Stats", teclado and "Habilidades [H]" or "Habilidades"
	realcar(stats, ficha)
	realcar(arvore, not ficha)
	nivel.Text = "NÍVEL   "..(jogador:GetAttribute("Nivel") or 1)
	tabela.Visible, rodape.Visible = ficha, ficha
	menos.Visible, mais.Visible, mapa.Visible, detalhe.Visible = not ficha, not ficha, not ficha, not ficha
	if ficha then
		saldo.Text = "Atributos    /    "..pa..(pa == 1 and " ponto" or " pontos")
		for n, linha in linhas do
			linha.valor.Text = tostring(jogador:GetAttribute("Stat"..n) or 0)
			local maximo = C.atributos[n][5]
			local cheio = maximo and (jogador:GetAttribute("Stat"..n) or 0) >= maximo
			linha.somar.Text = cheio and "Máx." or "+"
			linha.somar.TextSize = cheio and 12 or 22
			disponivel(linha.somar, pa > 0 and not cheio)
		end
		return
	end
	saldo.Text = "Árvore    /    "..ph..(ph == 1 and " ponto" or " pontos")
	for n, h in C.habilidades do
		local o, cor = nos[n], cores[h.ramo]
		local livre = not h.anterior or tem(h.anterior)
		local ativa = tem(h.id)
		o.elo.BackgroundColor3 = livre and cor or ardosia
		o.botao.BackgroundColor3 = ativa and cor or fundo
		o.botao.UIStroke.Color = escolhido == h and ouro or (livre and cor or cinza)
		o.botao.UIStroke.Thickness = escolhido == h and 4 or 1.5
		o.nome.TextColor3 = escolhido == h and ouro or (livre and marfim or prata)
		o.nome.Text = (ativa and "✓ " or "")..h.nome
		for _, t in o.glifo:GetChildren() do t.BackgroundColor3 = ativa and tinta or (livre and cor or cinza) end
	end
	local h = escolhido
	local livre = not h.anterior or tem(h.anterior)
	titulo.Text, titulo.TextColor3, descricao.Text = h.nome, cores[h.ramo], h.descricao
	requisito.Text = h.anterior and "Requer "..porId[h.anterior].nome or "Sem pré-requisito"
	custo.Text = "Custo  ·  "..h.custo.." pt"
	local ativa = tem(h.id)
	aprender.Text = ativa and "Aprendida" or (not livre and "Bloqueada" or (ph >= h.custo and "Aprender" or "Sem pontos"))
	disponivel(aprender, not ativa and livre and ph >= h.custo)
end

local function ajustar()
	local largura = painel.AbsoluteSize.X
	nivel.Visible = largura >= 470
	local larguraBotao = math.clamp(gui.AbsoluteSize.X*0.33-28, 60, 105)
	if gui.AbsoluteSize.X >= 900 then
		abrir.Position = dim(0.5,-4,0,58)
	elseif gui.AbsoluteSize.X >= 420 then
		abrir.Position = dim(1,-20-larguraBotao,0,58)
	else
		abrir.Position = dim(1,-12,0,110)
	end
	abrir.Size = px(larguraBotao,44)
	local lateral = largura >= 560 and painel.AbsoluteSize.Y < 450
	if lateral then
		mapa.Size = dim(1,-206,1,-108)
		detalhe.Position, detalhe.Size = dim(1,-190,0,100), dim(0,182,1,-108)
		titulo.Size, descricao.Size, requisito.Size = px(162,22), px(162,38), px(162,22)
		aprender.Position, custo.Position = dim(0.5,-57,1,-71), dim(0,10,1,-25)
		custo.Size = px(162,24)
	else
		mapa.Size = dim(1,-16,1,-198)
		detalhe.Position, detalhe.Size = dim(0,8,1,-93), dim(1,-16,0,86)
		titulo.Size, descricao.Size, requisito.Size = dim(1,-140,0,22), dim(1,-136,0,38), dim(1,-136,0,22)
		aprender.Position, custo.Position = dim(1,-122,0,8), dim(1,-122,0,56)
		custo.Size = px(114,24)
	end
	local area = largura - (lateral and 190 or 0)
	local w = math.clamp(area-28, 360, 770)
	local col = w / 3
	folha.Size = px(w,378)
	escala.Scale = zoom
	folha.Position = px(math.max(0, (area-25-w*zoom)/2),0)
	mapa.CanvasSize = px(w*zoom+8,378*zoom+8)
	for r, nome in ramos do nome.Position = px(col*(r-0.5)-55,2) end
	for n, h in C.habilidades do
		local o = nos[n]
		local ordem = (n-1)%4
		local base = col*(h.ramo-0.5)
		local dx = math.min(0.10*col, (col-106)/2)
		local x, y = base + (ordem%2 == 0 and -dx or dx), 62 + ordem*86
		o.botao.Position, o.nome.Position = px(x,y), px(x,y+36)
		local a = h.anterior and Vector2.new(2*base-x,y-86) or Vector2.new(base,30)
		local b = Vector2.new(x,y)
		o.elo.Position = px((a.X+b.X)/2,(a.Y+b.Y)/2)
		o.elo.Rotation = math.deg(math.atan2(b.Y-a.Y,b.X-a.X))
		o.elo.Size = px((b-a).Magnitude, 2)
	end
end

local function ampliar(delta)
	local antes = zoom
	local meio = mapa.AbsoluteWindowSize/2
	local foco = mapa.CanvasPosition + meio
	zoom = math.clamp(zoom + delta, 1, 2)
	ajustar()
	mapa.CanvasPosition = foco*(zoom/antes) - meio
end

local function mostrar(destino)
	if tela:GetAttribute("MochilaVigiliaAberta") then return end
	aba = destino or aba
	sombra.Visible = destino ~= nil
	tela:SetAttribute("EvolucaoAberta", sombra.Visible)
	ajustar()
	atualizar()
end

abrir.Activated:Connect(function() mostrar("Stats") end)
fechar.Activated:Connect(function() mostrar(nil) end)
stats.Activated:Connect(function() mostrar("Stats") end)
arvore.Activated:Connect(function() mostrar("Habilidades") end)
menos.Activated:Connect(function() ampliar(-0.25) end)
mais.Activated:Connect(function() ampliar(0.25) end)
aprender.Activated:Connect(function()
	if aprender.Interactable then pedido:FireServer("Habilidade", escolhido.id) end
end)
local contexto = Instance.new("InputContext")
for destino, tecla in { Stats = Enum.KeyCode.T, Habilidades = Enum.KeyCode.H } do
	local acao = Instance.new("InputAction")
	acao.Name = destino
	local binding = Instance.new("InputBinding")
	binding.KeyCode, binding.Parent = tecla, acao
	acao.Pressed:Connect(function()
		if Input:GetFocusedTextBox() then return end
		if sombra.Visible and aba == destino then mostrar(nil) else mostrar(destino) end
	end)
	acao.Parent = contexto
end
contexto.Parent = script

jogador.AttributeChanged:Connect(function(nome)
	if nome ~= "Folego" then atualizar() end
end)
tela:GetAttributeChangedSignal("MochilaVigiliaAberta"):Connect(atualizar)
Input:GetPropertyChangedSignal("PreferredInput"):Connect(atualizar)
painel:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
gui.Parent = tela
ajustar()
atualizar()
