--!strict
-- Peças do painel de jogo: ícones de traço, botões redondos e textos com sombra.
-- Desenhos próprios, feitos com Path2D. Só apresentação.
local TweenService = game:GetService("TweenService")
local px, rgb = UDim2.fromOffset, Color3.fromRGB

local Hud = {}
Hud.cores = {
	fundo = rgb(20, 16, 15), creme = rgb(244, 232, 208), ouro = rgb(226, 186, 112), bronze = rgb(128, 98, 62),
	vinho = rgb(122, 34, 30), apagado = rgb(176, 162, 140), vida = rgb(196, 52, 44), folego = rgb(104, 170, 104),
}
local C = Hud.cores

-- Grade de 24 por 24. "|" separa os traços, "~" faz curva suave e "o" faz arco: centro, raio, começo e fim em graus.
local DESENHOS: { [string]: string } = {
	espada = "21,3 20,7 10.5,16.5 7.5,13.5 17,4 21,3|5,12 12,19|7.5,16.5 3.5,20.5",
	pesado = "10,2 10,12 12,15.5 14,12 14,2|7.5,16.5 3.5,14.5|16.5,16.5 20.5,14.5|12,19 12,22|8,19.5 5,22|16,19.5 19,22",
	escudo = "~12,2.5 16,4.6 20,5.5|20,5.5 19.6,12|~19.6,12 17,17.5 12,21.5 7,17.5 4.4,12|4.4,12 4,5.5|~4,5.5 8,4.6 12,2.5|12,7 12,16.5|8,10.5 16,10.5",
	esquiva = "12,5 19,12 12,19|3,12 19,12|2,7.5 8,7.5|2,16.5 8,16.5",
	rolar = "o12,12,8,-40,235|18,2.5 18.3,7.2 13.6,7.6",
	cajado = "3.5,21 14.5,10|17.5,2 21.5,6.5 17.5,11 13.5,6.5 17.5,2|6.5,4 6.5,9|4,6.5 9,6.5",
	arco = "~8,3 15,5.5 18.5,12 15,18.5 8,21|8,3 8,21|2.5,12 21.5,12|18.5,9.3 21.5,12 18.5,14.7",
	fogo = "~12.5,2 14.5,6.5 18.5,11 18,17.5 12,21.8 6,17.5 5.5,12.5 8,9|~8,9 9.3,11.3 11.5,7.5 12.5,2|~12,13 14.6,16.4 12,19 9.4,16.4 12,13",
	investida = "~15,4 18,5.6 21.5,6.3|21.5,6.3 21,12|~21,12 19,16.5 15,20 11,16.5 9,12|9,12 8.5,6.3|~8.5,6.3 12,5.6 15,4|1.5,7.5 5.5,7.5|2.5,12 6,12|4,16.5 8,16.5",
	chuva = "5,2 5,13|2.5,10.5 5,13.5 7.5,10.5|12,6 12,21|9.5,18.3 12,21.3 14.5,18.3|19,2 19,13|16.5,10.5 19,13.5 21.5,10.5",
	terra = "12,2 12,11|8.5,7.5 12,11.5 15.5,7.5|2,14 7,13 10,15.5 14,13 17,15.5 22,14|10,15.5 8,21|14,13 15.5,21|4,18 6,20|20,18 18.5,20",
	perfurar = "2,22 21,3|14.5,3 21,3 21,9.5|o8,16,3.4,0,360|o14.5,9.5,2.6,0,360",
	raios = "13,2 6,12 11,12 8,20|19,6 15,12 18.5,12 16,18|3.5,15 2.5,19",
	engrenagem = "o12,12,3.2,0,360|o12,12,7,0,360|12,2 12,5|12,19 12,22|2,12 5,12|19,12 22,12|4.9,4.9 7.1,7.1|16.9,16.9 19.1,19.1|4.9,19.1 7.1,16.9|16.9,7.1 19.1,4.9",
	bolsa = "~5.5,9 3.6,14 4,20|4,20 20,20|~20,20 20.4,14 18.5,9|18.5,9 5.5,9|o12,9,4,180,360|9.5,13.5 14.5,13.5|12,13.5 12,16",
	loja = "3,10 5.5,4 18.5,4 21,10 3,10|~3,10 5.2,13.4 7.5,10|~7.5,10 9.7,13.4 12,10|~12,10 14.3,13.4 16.5,10|~16.5,10 18.8,13.4 21,10|4.8,13 4.8,20.5 19.2,20.5 19.2,13|9.5,20.5 9.5,15.5 14.5,15.5 14.5,20.5",
	arvore = "o12,5,2.6,0,360|o5,18.5,2.6,0,360|o19,18.5,2.6,0,360|12,7.6 12,12|5,15.9 5,12 19,12 19,15.9",
	bandeira = "6,22 6,3|~6,3 11,2.4 14,5 19,4|19,4 19,13|~19,13 14,14 11,11.4 6,12",
}

local function ponto(x: number, y: number, tx: number?, ty: number?): Path2DControlPoint
	local onde = UDim2.fromScale(x / 24, y / 24)
	if not tx or not ty then return Path2DControlPoint.new(onde) end
	return Path2DControlPoint.new(onde, UDim2.fromScale(-tx / 24, -ty / 24), UDim2.fromScale(tx / 24, ty / 24))
end

local function pontos(traco: string): { Path2DControlPoint }
	local lista: { Path2DControlPoint } = {}
	if traco:sub(1, 1) == "o" then
		local n = string.split(traco:sub(2), ",")
		local cx, cy, r, de, ate = tonumber(n[1]) :: number, tonumber(n[2]) :: number, tonumber(n[3]) :: number, tonumber(n[4]) :: number, tonumber(n[5]) :: number
		local partes = math.ceil((ate - de) / 45)
		local passo = math.rad((ate - de) / partes)
		local puxa = 4 / 3 * math.tan(passo / 4) * r
		for i = 0, partes do
			local a = math.rad(de) + passo * i
			table.insert(lista, ponto(cx + math.cos(a) * r, cy + math.sin(a) * r, -math.sin(a) * puxa, math.cos(a) * puxa))
		end
		return lista
	end
	local curva = traco:sub(1, 1) == "~"
	local xy: { Vector2 } = {}
	for par in (if curva then traco:sub(2) else traco):gmatch("%S+") do
		local n = string.split(par, ",")
		table.insert(xy, Vector2.new(tonumber(n[1]), tonumber(n[2])))
	end
	for i, p in xy do
		local t = ((xy[i + 1] or p) - (xy[i - 1] or p)) / 6
		table.insert(lista, if curva then ponto(p.X, p.Y, t.X, t.Y) else ponto(p.X, p.Y))
	end
	return lista
end

-- Desenha o ícone no centro do pai. A espessura acompanha o tamanho.
function Hud.icone(pai: Instance, nome: string, cor: Color3, lado: number, peso: number?): Frame
	local caixa = Instance.new("Frame")
	caixa.Name, caixa.BackgroundTransparency = "Icone", 1
	caixa.AnchorPoint, caixa.Position, caixa.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(lado, lado)
	caixa.ZIndex = 3
	local tracos: { Path2D } = {}
	for _, traco in string.split(DESENHOS[nome] or "", "|") do
		if traco == "" then continue end
		local p = Instance.new("Path2D")
		p.Color3, p.ZIndex = cor, 3
		p.Parent = caixa
		p:SetControlPoints(pontos(traco))
		table.insert(tracos, p)
	end
	local function engrossar()
		for _, p in tracos do p.Thickness = math.max(1.4, caixa.AbsoluteSize.X / 24 * (peso or 1.75)) end
	end
	caixa:GetPropertyChangedSignal("AbsoluteSize"):Connect(engrossar)
	caixa.Parent = pai
	engrossar()
	return caixa
end

function Hud.cantos(alvo: Instance, raio: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = raio, alvo
end

-- Borda de metal: clara em cima, escura embaixo.
function Hud.metal(alvo: GuiObject, espessura: number, cor: Color3?): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode, s.Color, s.Thickness = Enum.ApplyStrokeMode.Border, cor or C.ouro, espessura
	local luz = Instance.new("UIGradient")
	luz.Rotation, luz.Color, luz.Parent = 60, ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 250, 235)), ColorSequenceKeypoint.new(0.5, rgb(150, 126, 98)), ColorSequenceKeypoint.new(1, rgb(220, 196, 160)),
	}), s
	s.Parent = alvo
	return s
end

-- Texto solto na tela, com sombra para ler sobre qualquer fundo.
function Hud.texto(pai: Instance, nome: string, conteudo: string, fonte: Enum.Font, tamanho: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.Font, t.TextSize, t.TextColor3 = nome, conteudo, fonte, tamanho, cor
	t.BackgroundTransparency = 1
	t.TextStrokeColor3, t.TextStrokeTransparency = rgb(10, 7, 6), 0.35
	t.Parent = pai
	return t
end

-- Etiqueta pequena com a tecla.
function Hud.tecla(pai: Instance, conteudo: string): TextLabel
	local t = Hud.texto(pai, "Tecla", conteudo, Enum.Font.GothamBold, 10, C.creme)
	t.TextStrokeTransparency = 1
	t.BackgroundColor3, t.BackgroundTransparency = rgb(12, 9, 8), 0.1
	t.AnchorPoint, t.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, 0)
	t.Size, t.ZIndex = px(17, 15), 7
	Hud.cantos(t, UDim.new(0, 4))
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode, s.Color, s.Thickness, s.Parent = Enum.ApplyStrokeMode.Border, C.bronze, 1, t
	return t
end

-- Botão redondo escuro. O nome aparece ao passar o mouse.
function Hud.botao(pai: Instance, nome: string, cor: Color3?): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.AutoButtonColor, b.BorderSizePixel = nome, "", false, 0
	b.BackgroundColor3, b.BackgroundTransparency = cor or C.fundo, if cor then 0.12 else 0.28
	Hud.cantos(b, UDim.new(0.5, 0))
	local luz = Instance.new("UIGradient")
	luz.Rotation, luz.Color, luz.Parent = 90, ColorSequence.new(rgb(255, 255, 255), rgb(150, 140, 136)), b
	local borda = Hud.metal(b, 1.6)
	local legenda = Hud.texto(b, "Legenda", "", Enum.Font.Merriweather, 13, C.creme)
	legenda.AnchorPoint, legenda.Position, legenda.Size, legenda.ZIndex = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -6), px(120, 16), 8
	legenda.Visible = false
	b.MouseEnter:Connect(function()
		borda.Color, borda.Thickness = rgb(255, 222, 150), 2.2
		b:SetAttribute("Sobre", true)
	end)
	b.MouseLeave:Connect(function()
		borda.Color, borda.Thickness = C.ouro, 1.6
		b:SetAttribute("Sobre", nil)
	end)
	b:GetAttributeChangedSignal("Sobre"):Connect(function()
		legenda.Visible = b:GetAttribute("Sobre") == true or b:GetAttribute("Ensinar") == true
	end)
	b:GetAttributeChangedSignal("Ensinar"):Connect(function()
		legenda.Visible = b:GetAttribute("Sobre") == true or b:GetAttribute("Ensinar") == true
	end)
	b.Parent = pai
	return b
end

-- Troca o ícone só quando muda.
function Hud.trocarIcone(botao: GuiObject, nome: string, lado: number, cor: Color3?)
	if botao:GetAttribute("Icone") == nome then return end
	botao:SetAttribute("Icone", nome)
	local velho = botao:FindFirstChild("Icone")
	if velho then velho:Destroy() end
	local novo = Hud.icone(botao, nome, cor or C.creme, lado)
	novo.Visible = botao:GetAttribute("Esperando") ~= true
end

-- Barra fina, sem moldura. Devolve o trilho, o enchimento e a faixa clara que mostra a perda.
function Hud.barra(pai: Instance, nome: string, cor: Color3): (Frame, Frame, Frame)
	local trilho = Instance.new("Frame")
	trilho.Name, trilho.BackgroundColor3, trilho.BackgroundTransparency, trilho.BorderSizePixel = nome, rgb(10, 8, 8), 0.35, 0
	Hud.cantos(trilho, UDim.new(0, 3))
	local s = Instance.new("UIStroke")
	s.Color, s.Transparency, s.Thickness, s.Parent = rgb(0, 0, 0), 0.45, 1, trilho
	local partes: { Frame } = {}
	for n, tom in { rgb(250, 226, 190), cor } do
		local f = Instance.new("Frame")
		f.Name, f.BackgroundColor3, f.BorderSizePixel = if n == 1 then "Perda" else "Cheio", tom, 0
		f.Size, f.ZIndex = UDim2.fromScale(1, 1), n
		Hud.cantos(f, UDim.new(0, 3))
		f.Parent = trilho
		partes[n] = f
	end
	local luz = Instance.new("UIGradient")
	luz.Rotation, luz.Color, luz.Parent = 90, ColorSequence.new(rgb(255, 255, 255), rgb(168, 150, 146)), partes[2]
	trilho.Parent = pai
	return trilho, partes[2], partes[1]
end

-- Anel que enche em volta de um círculo, feito de duas metades.
function Hud.anel(pai: GuiObject, cor: Color3, espessura: number): (number) -> ()
	local giros: { UIGradient } = {}
	for lado = 0, 1 do
		local metade = Instance.new("Frame")
		metade.Name, metade.BackgroundTransparency, metade.ClipsDescendants = "Metade", 1, true
		metade.Position, metade.Size, metade.ZIndex = UDim2.new(0.5 * lado, if lado == 0 then -6 else 0, 0, -6), UDim2.new(0.5, 6, 1, 12), 4
		local roda = Instance.new("Frame")
		roda.BackgroundTransparency = 1
		roda.Position, roda.Size = if lado == 0 then px(6, 6) else UDim2.new(-1, 6, 0, 6), UDim2.new(2, -12, 1, -12)
		Hud.cantos(roda, UDim.new(0.5, 0))
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness = cor, espessura
		local corte = Instance.new("UIGradient")
		corte.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1),
		})
		corte.Parent = s
		s.Parent = roda
		roda.Parent = metade
		metade.Parent = pai
		giros[lado + 1] = corte
	end
	return function(parte: number)
		local volta = math.clamp(parte, 0, 1) * 360
		-- A metade direita enche primeiro, a partir do alto.
		TweenService:Create(giros[2], TweenInfo.new(0.3), { Rotation = math.min(volta, 180) }):Play()
		TweenService:Create(giros[1], TweenInfo.new(0.3), { Rotation = math.clamp(volta, 180, 360) }):Play()
	end
end

return Hud
