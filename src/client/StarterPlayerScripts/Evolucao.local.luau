-- Painel local. Cada compra envia somente uma intenção e aguarda a réplica do servidor.
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local jogador = Players.LocalPlayer
local tela = jogador:WaitForChild("PlayerGui")
local C = require(Storage:WaitForChild("Catalogo"))
local pedido = Storage:WaitForChild("Vigilia"):WaitForChild("Evolucao")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local tinta, fundo, ardosia = rgb(13, 23, 29), rgb(17, 31, 39), rgb(35, 55, 61)
local ouro, marfim, prata = rgb(233, 190, 113), rgb(255, 245, 218), rgb(190, 207, 207)
local cinza, bronze = rgb(112, 135, 139), rgb(182, 141, 78)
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

local function gradiente(o, a, b, rotacao)
	local luz = Instance.new("UIGradient")
	luz.Color = ColorSequence.new(a,b)
	luz.Rotation = rotacao
	luz.Parent = o
	return luz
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
	if base then
		borda(o, bronze)
		gradiente(o, rgb(255,255,255), rgb(199,207,213), 90)
	end
	return o
end

local function lista(pai, nome)
	local o = criar("ScrollingFrame", pai, nome, px(8, 100), dim(1, -16, 1, -108), tinta)
	o.ScrollBarThickness, o.ScrollBarImageColor3 = 7, ouro
	o.ElasticBehavior = Enum.ElasticBehavior.Never
	o.Active = true
	return o
end

-- Ícones de Lorc · https://game-icons.net/1x1/lorc/ · CC BY 3.0
-- https://creativecommons.org/licenses/by/3.0/ · adaptados para 24 × 24 e recoloridos.
local glifos = {
	"000000000000F800007C00006E00007700003B80001DC0000EE00007700003B80001DC2000EC30007F60003FC0000CC0000CC00007C0000FE000387000103C00001C00001C000000", -- broadsword
	"00000000100000380000000000FE0003FF800783C00E00E00C7C601CFE7019C73019BB3019BB3019933019C7300CFE600E7CE00701C003C78001FF40067CE00E00E00C3860000000", -- archery-target
	"0000004001007007005C0E08623C18293C7034BEF01A5FE00D2FC00697800B4B801DA4001ED2003769600FB4601FDA601FE9E03FC1E06F8FC01E0FA01C001030000C00000E000000", -- sword-wound
	"0000000000000000000000000000000000000800008D11204D9B646DBB6C73D79C7BEFB83FFFF86FFFE06F7DE81EBAF03EBAF01FFFE003FF00000000000000000000000000000000", -- crown
	"0000002000183FFFF83FF0083FF0083FF0083FF0083FF0083FF0083FF0083FF0083FF018301FF0101FF0101FF0101FE0081FE0081FE00C1FC0061F80031F00019E0000FC00001000", -- checked-shield
	"00000000FE000383800610E0181830103818223808663C04477C84473CC6CFACC28F3DE2873DE287FDE2CFFDE247FFA647FFE467FFEC26FFE81FFFF80FFFF007FFC003FF80007C00", -- castle
	"00000000000060000C3000183C00781E00F00F01E007C7E0066EC003198001B30000660000CC00319B181B33B00E6CE006C6C00783C00F836018EE30306C1860000C400004000000", -- crossed-swords
	"0000005000147C005C0E00F00E00E007C3C001DF0000FF00002800003C0000D600019980066CC007D3C005F94005F94005FD40057D4007BBC00666C003398000D300007C00001000", -- gem-pendant
	"0000007F0000FF8004FF801CFFC0F0FFCFCC7FDE381FDBE40FEF9803ECF001EFD800EC70006FE0006E20006DF000EFE000FFC000FE0001FE0003FC0003FC0007F0001FE000020000", -- wingfoot
	"00000000000000F00007F000078000001600011F000300800F00C00F00401E0040180E401CDEE00DFEE00DFEE00EFDE0067DF0079BF007E7F007F7F003FFE003FFC001FC0000E000", -- heart-bottle
	"0000000000000000000400000608007E0C00FF070041C3FE00FFFE001F0001F20001FE0003FC0007F80007F00001FE0001FE0003F80007E00007C0000F00001C0000100000000000", -- lightning-storm
	"00000000400001F98013FE0003FFEC07FFE0087FFC007FDE0077FE1857FE1057BE60538E0093CE01BBC401325C02365C07265E1B245E704442C0CCC20188C60310C60631840C6104", -- wave-crest
}
-- Une os segmentos horizontais coincidentes de linhas consecutivas.
local function icone(pai: Instance, id: number, pos: UDim2, cor: Color3): Frame
	local selo = Instance.new("Frame")
	selo.Name = "Selo"
	selo.BackgroundTransparency = 1
	selo.AnchorPoint = Vector2.new(0.5, 0.5)
	selo.Size = UDim2.fromOffset(24, 24)
	selo.Position = pos
	local anterior: { [number]: Frame } = {}
	local dados = glifos[id]
	for y = 0, 23 do
		local faixa = tonumber(dados:sub(y*6+1, y*6+6), 16) or 0
		local atual: { [number]: Frame } = {}
		local x = 0
		while x < 24 do
			if bit32.extract(faixa, x) == 0 then
				x += 1
				continue
			end
			local inicio = x
			repeat x += 1 until x == 24 or bit32.extract(faixa, x) == 0
			local chave = inicio * 25 + x
			local bloco = anterior[chave]
			if bloco then
				bloco.Size += UDim2.fromOffset(0, 1)
			else
				bloco = Instance.new("Frame")
				bloco.Name = "Trama"
				bloco.Position = UDim2.fromOffset(inicio, y)
				bloco.Size = UDim2.fromOffset(x-inicio, 1)
				bloco.BackgroundColor3 = cor
				bloco.BorderSizePixel = 0
				bloco.Parent = selo
			end
			atual[chave] = bloco
		end
		anterior = atual
	end
	selo.Parent = pai
	return selo
end

local abrir = texto(gui, "AbrirEvolucao", px(0,0), px(105,44), "", 14, ouro, fundo)
abrir.AnchorPoint = Vector2.new(1,0)
local sombra = criar("Frame", gui, "Fundo", px(0,0), dim(1,0,1,0), tinta)
sombra.BackgroundTransparency, sombra.Visible, sombra.Active = 0.22, false, true
local painel = criar("Frame", sombra, "Livro", dim(0.5,0,0.5,0), dim(1,-14,1,-12), fundo)
painel.AnchorPoint = centro
borda(painel, ouro, 9).Thickness = 2
gradiente(painel, rgb(255,255,255), rgb(134,171,183), 90)
local linhaOuro = criar("Frame", painel, "Filete", px(10,52), dim(1,-20,0,1), bronze)
for _, x in {0, 0.5, 1} do
	local joia = criar("Frame", linhaOuro, "Cravo", dim(x,0,0.5,0), px(5,5), ouro)
	joia.AnchorPoint, joia.Rotation = centro, 45
end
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
	linha.BackgroundColor3 = cor:Lerp(fundo, 0.87)
	gradiente(linha, rgb(255,255,255), rgb(140,163,172), 0)
	criar("Frame", linha, "Faixa", px(0,0), dim(0,3,1,0), cor)
	local nome = texto(linha, "Nome", px(48,3), dim(1,-148,0,21), a[1], 16, marfim)
	nome.TextXAlignment = Enum.TextXAlignment.Left
	local efeito = texto(linha, "Efeito", px(48,23), dim(1,-146,0,31), a[2], 13, prata)
	efeito.TextXAlignment, efeito.TextWrapped, efeito.Font = Enum.TextXAlignment.Left, true, Enum.Font.GothamMedium
	local valor = texto(linha, "Pontos", dim(1,-99,0,0), px(43,55), "", 20, cor)
	local somar = texto(linha, "Somar", dim(1,-51,0,5), px(44,44), "+", 22, tinta, ouro)
	somar.Activated:Connect(function()
		if somar.Interactable then pedido:FireServer("Atributo", a[1]) end
	end)
	linhas[n] = { valor = valor, somar = somar, painel = linha, cor = cor }
end

local mapa = lista(painel, "Arvore")
mapa.Size = dim(1,-16,1,-198)
gradiente(mapa, rgb(255,255,255), rgb(114,154,168), 90)
local folha = criar("Frame", mapa, "Ramos", px(0,0), px(540,378))
local escala = Instance.new("UIScale")
escala.Parent = folha
local detalhe = criar("Frame", painel, "Detalhe", dim(0,8,1,-93), dim(1,-16,0,86), ardosia)
local titulo = texto(detalhe, "Nome", px(10,3), dim(1,-140,0,22), "", 16, ouro)
titulo.Font = Enum.Font.Antique
titulo.TextSize = 20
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
	local cor = cores[r]
	ramos[r] = texto(folha, nome, px(0,0), px(110,28), nome, 20, cor)
	ramos[r].Font = Enum.Font.Antique
	local coluna = criar("Frame", ramos[r], "Estandarte", px(3,30), px(104,340), cor)
	coluna.BackgroundTransparency = 0.88
	local luz = gradiente(coluna, rgb(255,255,255), rgb(99,126,141), 90)
	luz.Transparency = NumberSequence.new(0, 0.9)
	criar("Frame", ramos[r], "Friso", px(3,27), px(104,1), cor)
end
for n, h in C.habilidades do
	local cor = cores[h.ramo]
	local elo = criar("Frame", folha, "Conexao", px(0,0), px(0,0), cinza)
	elo.AnchorPoint = centro
	local botao = texto(folha, h.id, px(0,0), px(48,48), "", 14, marfim, fundo)
	botao.AnchorPoint, botao.ZIndex = centro, 2
	botao.UICorner.CornerRadius = UDim.new(1,0)
	local aro = criar("Frame", botao, "Engaste", dim(0.5,0,0.5,0), px(39,39))
	aro.AnchorPoint = centro
	borda(aro, cor, 24).Transparency = 0.42
	local nome = texto(folha, "Nome", px(0,0), px(102,20), h.nome, 13, marfim, tinta)
	nome.AnchorPoint, nome.ZIndex, nome.AutoButtonColor = centro, 3, false
	nome.UIStroke.Enabled = false
	local function selecionar()
		escolhido = h
		atualizar()
	end
	botao.Activated:Connect(selecionar)
	nome.Activated:Connect(selecionar)
	nos[n] = { botao = botao, aro = aro, nome = nome, elo = elo }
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
			if not linha.icone then
				linha.icone = icone(linha.painel, ({10,1,5,2,9,8,11})[n], dim(0,24,0.5,0), linha.cor)
			end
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
		o.aro.UIStroke.Color = ativa and tinta or (livre and cor or cinza)
		local tom = ativa and tinta or (livre and cor or cinza)
		if not ficha and not o.glifo then
			o.glifo = icone(o.botao, n, dim(0.5,0,0.5,0), tom)
			o.tom = tom
		elseif o.glifo and o.tom ~= tom then
			for _, t in o.glifo:GetChildren() do t.BackgroundColor3 = tom end
			o.tom = tom
		end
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
	if tela:GetAttribute("MochilaVigiliaAberta") or not tela:GetAttribute("EscolhaConcluida") then return end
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
local function aposEscolha() gui.Enabled = tela:GetAttribute("EscolhaConcluida") == true end
tela:GetAttributeChangedSignal("EscolhaConcluida"):Connect(aposEscolha)
aposEscolha()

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
