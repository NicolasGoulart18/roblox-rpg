--!strict
-- Loja do Mercador: o que se compra com Robux. Abre na tela inicial e no jogo, pelo atributo LojaAberta.
-- Vitrine apenas. Nenhum item tem produto ainda, então nada é cobrado nem entregue.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo")) :: any
local Anuncio = require(script.Parent:WaitForChild("Anuncio"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Pausa = require(script.Parent:WaitForChild("Pausa"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia")) :: any
local Salao = require(script.Parent:WaitForChild("Salao"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local ABERTA = "LojaAberta" -- atributo lido pelas outras telas
-- O preço diz "Robux" por extenso e é branco. O dourado fica para as moedas do jogo.
local function emRobux(preco: number): string return utf8.char(0xE002) .. " " .. preco .. " Robux" end
local BRASA: Brilhos.Tom = { claro = rgb(255, 236, 190), cor = rgb(255, 128, 40), fundo = rgb(210, 40, 14) }
type Item = { id: string, nome: string, preco: number, mostra: string?, figura: number?, frase: string }

-- O armário é uma imagem só, de 1325 por 1037, com oito nichos e oito plaquinhas.
local LADO = 1325 / 1037
local NICHOS, PLACAS = { { 60, 337 }, { 357, 652 }, { 672, 964 }, { 987, 1262 } }, { { { 57, 317 }, { 375, 634 }, { 692, 952 }, { 1010, 1270 } }, { { 45, 309 }, { 368, 634 }, { 692, 957 }, { 1016, 1280 } } }
local ALTURAS = { { nicho = { 108, 488 }, placa = { 530, 603 } }, { nicho = { 612, 890 }, placa = { 937, 1012 } } }

local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ScreenInsets, gui.ResetOnSpawn = "Loja", 11, Enum.ScreenInsets.CoreUISafeInsets, false
-- As sombras e o clarão passam da área segura, até a borda do aparelho.
gui.ClipToDeviceSafeArea = false
gui.ZIndexBehavior, gui.Enabled, gui.Parent = Enum.ZIndexBehavior.Sibling, false, playerGui
local tocar = Sala.sonoplastia(gui) :: (string) -> ()

local function sombrear(nome: string, rotacao: number): Frame
	local f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BorderSizePixel, f.Parent = nome, rgb(10, 6, 7), 0, gui
	local g = Instance.new("UIGradient")
	g.Rotation, g.Transparency = rotacao, NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.25), NumberSequenceKeypoint.new(1, 0.05) })
	g.Parent = f
	return f
end
local lateral, baixo = sombrear("Lateral", 0), sombrear("Baixo", 90)

-- Arrastar em qualquer ponto livre gira o que está no pedestal.
local giro = Instance.new("TextButton")
giro.Name, giro.Text, giro.BackgroundTransparency, giro.AutoButtonColor, giro.Selectable, giro.Size, giro.Parent = "Giro", "", 1, false, false, UDim2.fromScale(1, 1), gui

-- As peças sem modelo aparecem como figura sobre o pedestal. A imagem traz quatro, lado a lado.
local janela = Instance.new("Frame")
janela.Name, janela.BackgroundTransparency, janela.ClipsDescendants, janela.AnchorPoint, janela.ZIndex, janela.Parent = "Figura", 1, true, MEIO, 2, gui
local figura = Instance.new("ImageLabel")
figura.Name, figura.BackgroundTransparency, figura.Image, figura.Size, figura.Parent = "Imagem", 1, Catalogo.itensDaLoja, UDim2.fromScale(4, 1), janela

local titulo = Anuncio.escrever(gui, "Titulo", "Loja do Mercador", Anuncio.GOTICA, 54, rgb(255, 224, 160))
local aviso = Anuncio.escrever(gui, "Aviso", "Aqui se paga com Robux, não com moedas", Anuncio.LETRA, 18, rgb(255, 255, 255))
local nome = Anuncio.escrever(gui, "Nome", "", Anuncio.GOTICA, 46, rgb(255, 232, 186))
local frase = Anuncio.escrever(gui, "Frase", "", Anuncio.LETRA, 18, rgb(236, 216, 184))
local dica = Anuncio.escrever(gui, "Dica", "Arraste para girar", Anuncio.LETRA, 15, rgb(226, 208, 182))
for _, t in { titulo, aviso, nome, frase } do t.TextXAlignment, t.ZIndex = Enum.TextXAlignment.Left, 3 end
frase.TextWrapped, frase.TextYAlignment, dica.ZIndex = true, Enum.TextYAlignment.Top, 3

local function fechar() playerGui:SetAttribute(ABERTA, false) end
local sair = Anuncio.placa(gui, "Voltar", false, fechar)
sair.dizer("Voltar")
-- Quando os produtos existirem, este botão pede a compra ao Roblox e o servidor entrega.
local comprar = Anuncio.placa(gui, "Comprar", true, function() end)
sair.botao.ZIndex, comprar.botao.ZIndex = 4, 4

-- ARMÁRIO
local armario = Instance.new("ImageLabel")
armario.Name, armario.BackgroundTransparency, armario.Image, armario.ZIndex, armario.Parent = "Armario", 1, Catalogo.armario, 4, gui
type Vaga = { botao: TextButton, moldura: UIStroke, luz: Frame, nome: TextLabel, preco: TextLabel }
local vagas: { Vaga } = {}
local escolher: (number) -> ()
for n, item: Item in Catalogo.loja do
	local linha, coluna = (n - 1) // 4 + 1, (n - 1) % 4 + 1
	local x, y, p = NICHOS[coluna], ALTURAS[linha], PLACAS[linha][coluna]
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.BackgroundTransparency, b.AutoButtonColor = item.id, "", 1, false
	b.Position, b.Size = UDim2.fromScale(x[1] / 1325, y.nicho[1] / 1037), UDim2.fromScale((x[2] - x[1]) / 1325, (y.placa[2] - y.nicho[1]) / 1037)
	local vazio = Instance.new("Frame")
	vazio.BackgroundTransparency = 1
	b.SelectionImageObject = vazio
	local luz = Instance.new("Frame")
	luz.Name, luz.BackgroundColor3, luz.BackgroundTransparency, luz.BorderSizePixel = "Luz", rgb(255, 196, 96), 1, 0
	luz.Size = UDim2.fromScale(1, (y.nicho[2] - y.nicho[1]) / (y.placa[2] - y.nicho[1]))
	local moldura = Instance.new("UIStroke")
	moldura.Color, moldura.Thickness, moldura.Transparency, moldura.Parent = rgb(255, 214, 128), 3, 1, luz
	luz.Parent = b
	b.Parent = armario
	local placa = Instance.new("Frame")
	placa.Name, placa.BackgroundTransparency, placa.ZIndex = "Placa", 1, 2
	placa.Position, placa.Size = UDim2.fromScale(p[1] / 1325, y.placa[1] / 1037), UDim2.fromScale((p[2] - p[1]) / 1325, (y.placa[2] - y.placa[1]) / 1037)
	placa.Parent = armario
	local t = Anuncio.escrever(placa, "Nome", item.nome, Anuncio.GOTICA, 20, rgb(255, 228, 168))
	local v = Anuncio.escrever(placa, "Preco", emRobux(item.preco), Anuncio.LETRA, 15, rgb(255, 255, 255))
	vagas[n] = { botao = b, moldura = moldura, luz = luz, nome = t, preco = v }
	b.Activated:Connect(function() escolher(n) end)
	b.SelectionGained:Connect(function() escolher(n) end)
end

-- ESTADO
local palco: Salao.Palco? = nil
local atual = 1
local emPe = false
local arrumar: () -> ()

-- VITRINE
local function capa(corpo: Model)
	local tronco = corpo:FindFirstChild("UpperTorso")
	local molde = ReplicatedStorage:FindFirstChild("Loja do Mercador") and ReplicatedStorage["Loja do Mercador"]:FindFirstChild("Capa")
	if not tronco or not tronco:IsA("BasePart") or not molde then return end
	-- A capa do traje sai para dar lugar a esta.
	for _, d in corpo:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Manto" or d.Name == "Dobra" or d.Name == "Bainha" or d.Name == "Rosa dos ventos" or d.Name == "Esmalte" or d.Name == "Agulha" or d.Name == "Capa") then d.Transparency = 1 end
	end
	local nova = molde:Clone()
	nova:ScaleTo(1.72)
	nova:PivotTo(tronco.CFrame * CFrame.new(0, -1.05, 0.28) * CFrame.Angles(0, math.pi, 0))
	for _, d in nova:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			local solda = Instance.new("WeldConstraint")
			solda.Part0, solda.Part1, solda.Parent = tronco, d, d
		end
	end
	nova.Parent = corpo
end
local function acender(corpo: Model)
	local arma = corpo:FindFirstChild("Espada de guarda")
	if not arma then return end
	local brilho = Instance.new("Highlight")
	brilho.FillColor, brilho.FillTransparency, brilho.OutlineColor, brilho.OutlineTransparency = rgb(255, 104, 20), 0.72, rgb(255, 214, 120), 0
	brilho.DepthMode, brilho.Adornee, brilho.Parent = Enum.HighlightDepthMode.Occluded, arma, corpo
	local maior: BasePart? = nil
	for _, d in arma:GetDescendants() do
		if d:IsA("BasePart") and (not maior or d.Size.Magnitude > maior.Size.Magnitude) then maior = d end
	end
	if not maior then return end
	-- A lâmina vira metal em brasa: cor acesa, sem a textura velha por cima.
	if maior:IsA("MeshPart") then maior.TextureID = "" end
	for _, d in maior:GetChildren() do
		if d:IsA("SurfaceAppearance") or d:IsA("Decal") then d:Destroy() end
	end
	maior.Material, maior.Color = Enum.Material.Neon, rgb(255, 92, 22)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Parent = BRASA.cor, 9, 2.4, maior
	local fagulhas = Instance.new("ParticleEmitter")
	fagulhas.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	fagulhas.Color, fagulhas.LightEmission, fagulhas.Rate = ColorSequence.new(rgb(255, 220, 130), rgb(255, 70, 16)), 1, if GuiService.ReducedMotionEnabled then 6 else 34
	fagulhas.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(1, 0) })
	fagulhas.Lifetime, fagulhas.Speed, fagulhas.SpreadAngle = NumberRange.new(0.6, 1.3), NumberRange.new(0.3, 1.4), Vector2.new(180, 180)
	fagulhas.Acceleration, fagulhas.Parent = Vector3.new(0, 2.6, 0), maior
	if GuiService.ReducedMotionEnabled then return end
	local chama = Instance.new("ParticleEmitter")
	chama.Texture = "rbxasset://textures/particles/fire_main.dds"
	chama.Color, chama.LightEmission, chama.Rate = ColorSequence.new(rgb(255, 196, 90), rgb(255, 60, 10)), 1, 46
	chama.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.4, 0.75), NumberSequenceKeypoint.new(1, 0.1) })
	chama.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) })
	chama.Lifetime, chama.Speed, chama.Rotation = NumberRange.new(0.3, 0.55), NumberRange.new(0.2, 0.6), NumberRange.new(-30, 30)
	chama.Acceleration, chama.Parent = Vector3.new(0, 4, 0), maior
end

local function expor(item: Item)
	local p = palco
	if not p then return end
	p.pose, p.virada, p.balanca = Salao.poses.orgulho, 0, true
	local pasta = ReplicatedStorage:FindFirstChild("Loja do Mercador")
	if item.mostra == "Capa" then
		p.vestir(false, capa)
		p.virada = math.rad(152)
	elseif item.mostra == "Brasa" then
		p.vestir(true)
		p.pose = Salao.poses.vitoria
		if p.corpo then acender(p.corpo) end
	elseif item.mostra and pasta then
		p.expor(pasta:FindFirstChild(item.mostra) :: Model?, if item.mostra == "Cavalo" then 5.6 else 6, if item.mostra == "Cavalo" then math.pi else 0)
		if item.mostra == "Cavalo" then p.virada = math.rad(-58) end
	else
		p.expor(nil, 1, 0)
	end
	janela.Visible = item.figura ~= nil
	if item.figura then figura.Position = UDim2.fromScale(1 - item.figura, 0) end
	dica.Visible = item.figura == nil
	p.tom(if item.mostra == "Brasa" then BRASA.cor else nil)
end

-- MEDIDAS
arrumar = function()
	local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	if w < 2 or h < 2 then return end
	emPe = w < h * 0.85
	local baixa = not emPe and h < 520
	local s = if emPe then math.clamp(w / 430, 0.8, 1.5) else math.clamp(h / 764, 0.45, 1.5)
	local margem = if emPe then 12 elseif baixa then 10 else 40 * s
	local aw = if emPe then math.min(w - 12, h * 0.44 * LADO) elseif baixa then math.min(w * 0.56, (h - 8) * LADO) else math.min(w * 0.52, h * 0.9 * LADO)
	local ah = aw / LADO
	armario.Size = px(aw, ah)
	armario.Position = if emPe then px((w - aw) / 2, h - ah - 4) else px(w - aw - (if baixa then 4 else 22 * s), (h - ah) / 2)
	-- Nas telas pequenas a plaquinha só tem o preço. O nome aparece grande ao lado.
	local aPlaca = 74 / 1037 * ah
	for _, v in vagas do
		local comNome = aPlaca >= 34
		v.nome.Visible = comNome
		v.nome.Position, v.nome.Size, v.nome.TextSize = UDim2.fromScale(0, 0.08), UDim2.fromScale(1, 0.46), aPlaca * 0.47
		v.preco.Position, v.preco.Size, v.preco.TextSize = UDim2.fromScale(0, if comNome then 0.52 else 0), UDim2.fromScale(1, if comNome then 0.42 else 1), if comNome then aPlaca * 0.34 else math.max(12, aPlaca * 0.6)
	end
	local livre = if emPe then w else w - aw - margem - 12 * s
	titulo.TextSize, titulo.Position, titulo.Size = math.max(28, 62 * s), px(margem, if emPe then 0 else 10 * s), px(livre, math.max(32, 64 * s))
	sair.medir(if emPe then 40 elseif baixa then 36 else math.max(36, 56 * s))
	if emPe or baixa then
		-- Tela pequena: placa curta, na mesma linha do título.
		sair.botao.Size = px(112, sair.botao.Size.Y.Offset)
		sair.botao.Position = px(margem + livre - 112 - (if emPe then margem * 2 else 4), 0)
	else
		sair.botao.Position = px(margem, titulo.Position.Y.Offset + titulo.Size.Y.Offset + math.max(13, 20 * s) * 1.4 + 6)
	end
	if emPe then titulo.TextSize = 30 end
	aviso.Text = if emPe then "Preços em Robux" else "Aqui se paga com Robux, não com moedas"
	aviso.TextSize = math.max(13, 20 * s)
	aviso.Position, aviso.Size = px(margem, titulo.Position.Y.Offset + titulo.Size.Y.Offset), px(livre, aviso.TextSize * 1.4)
	-- Texto e botão ficam embaixo à esquerda ou, em pé, logo acima do armário.
	local lBotao = comprar.medir(if emPe then 50 elseif baixa then 46 else 88 * s)
	local aBotao = comprar.botao.Size.Y.Offset
	local lNome = math.max(26, 52 * s)
	nome.TextSize, frase.TextSize = lNome, math.max(13, 20 * s)
	local aFrase = frase.TextSize * (if emPe then 2.6 else 3.7)
	local pe = if emPe then h - ah - 14 else h - (if baixa then 6 else 26 * s)
	local topoTexto
	if baixa then
		comprar.botao.Position = px(margem, pe - aBotao)
		topoTexto = pe - aBotao - 4 - aFrase
		frase.Position, frase.Size = px(margem, topoTexto), px(livre - 8, aFrase)
	else
		comprar.botao.Position = px((if emPe then w else margem + livre) - margem / 2 - lBotao, pe - aBotao)
		topoTexto = pe - aFrase
		frase.Position, frase.Size = px(margem, topoTexto), px((if emPe then w - margem else livre) - lBotao - margem * 1.4, aFrase)
	end
	nome.Position, nome.Size = px(margem, topoTexto - lNome * 1.02), px(livre, lNome)
	local yNome = nome.Position.Y.Offset
	lateral.Visible = not emPe
	lateral.Position, lateral.Size = px(w - aw - 130 * s, -200), dim(0, aw + 130 * s + 200, 1, 400)
	baixo.Position, baixo.Size = px(-200, yNome - 70 * s), dim(1, 400, 0, h - yNome + 70 * s + 200)
	-- Pedestal: no que sobra entre o título e o nome do item.
	local topo = titulo.Size.Y.Offset * (if emPe then 1.05 else 0.7)
	local meioX, meioY, alto = (if emPe then w / 2 else (w - aw) / 2 + (if baixa then 20 else 0)), (topo + yNome) / 2, yNome - topo
	-- A arma erguida pede espaço acima da cabeça.
	local erguida = Catalogo.loja[atual].mostra == "Brasa"
	local q = Anuncio.quadro(gui, meioX + (if erguida then alto * 0.13 else 0), meioY + alto * (if erguida then 0.14 elseif emPe then -0.02 else 0.05), alto * (if erguida then 0.76 elseif emPe then 0.86 else 1.02))
	if palco then palco.quadro = q end
	local lado = alto * 0.78
	janela.Position, janela.Size = px(meioX, meioY + alto * 0.06), px(lado * 500 / 540, lado)
	dica.TextSize, dica.AnchorPoint = math.max(12, 15 * s), Vector2.new(1, 1)
	dica.Position, dica.Size = px((if emPe then w else margem + livre) - margem, yNome + (if emPe then -2 elseif baixa then lNome else lNome * 0.7)), px(170, 20)
	dica.TextXAlignment = Enum.TextXAlignment.Right
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

escolher = function(n: number)
	local p = palco
	if not p then return end
	local mudou = n ~= atual or nome.Text == ""
	atual = n
	local item: Item = Catalogo.loja[n]
	for k, v in vagas do
		local dela = k == n
		Anuncio.mudar(v.moldura, 0.15, { Transparency = if dela then 0 else 1 })
		Anuncio.mudar(v.luz, 0.15, { BackgroundTransparency = if dela then 0.8 else 1 })
	end
	if not mudou then return end
	nome.Text, frase.Text = item.nome, item.frase
	comprar.dizer("Em breve", emRobux(item.preco))
	comprar.ligar(false)
	expor(item)
	arrumar()
	tocar("Toque")
	if GuiService.ReducedMotionEnabled then return end
	p.rodopio = -2.2
	Brilhos.centelhas(Salao.PES + Vector3.new(0, 3, 0), if item.mostra == "Brasa" then BRASA else Anuncio.TOM.Comum, 16, 0.6)
	if item.figura then
		-- A figura sobe do pedestal com um pulo curto.
		local fim = janela.Position
		janela.Position = fim + px(0, 26)
		Anuncio.mudar(janela, 0.35, { Position = fim }, Enum.EasingStyle.Back)
	end
end

-- GIRAR
local dedo: InputObject? = nil
local ultimoX = 0
giro.InputBegan:Connect(function(entrada)
	if entrada.UserInputType ~= Enum.UserInputType.MouseButton1 and entrada.UserInputType ~= Enum.UserInputType.Touch then return end
	dedo, ultimoX = entrada, entrada.Position.X
end)
UserInputService.InputChanged:Connect(function(entrada)
	local d, p = dedo, palco
	if not d or not p then return end
	if entrada ~= d and not (d.UserInputType == Enum.UserInputType.MouseButton1 and entrada.UserInputType == Enum.UserInputType.MouseMovement) then return end
	p.balanca = false
	p.virada += (entrada.Position.X - ultimoX) * 0.011
	ultimoX = entrada.Position.X
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada == dedo then dedo = nil end
end)

-- CONTROLE: B volta
local contexto = Instance.new("InputContext")
contexto.Name, contexto.Enabled = "Loja", false
local acao, tecla = Instance.new("InputAction"), Instance.new("InputBinding")
acao.Name, tecla.KeyCode, tecla.Parent = "Voltar", Enum.KeyCode.ButtonB, acao
acao.Pressed:Connect(fechar)
acao.Parent = contexto
contexto.Parent = script

-- ABRIR E FECHAR
local desfazer: (() -> ())? = nil
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	if playerGui:GetAttribute(ABERTA) == true then
		if desfazer then return end
		if not Pausa.livre() or playerGui:GetAttribute("AjustesAbertos") or playerGui:GetAttribute("SalaoAberto") then
			fechar()
			return
		end
		local volta = Pausa.abrir(fechar)
		local p = Salao.abrir({ x = 0.25, y = 0.45, alto = 0.6 })
		palco = p
		gui.Enabled, contexto.Enabled, nome.Text = true, true, ""
		arrumar()
		escolher(atual)
		p.pular()
		tocar("Papel")
		desfazer = function()
			palco, dedo = nil, nil
			gui.Enabled, contexto.Enabled, GuiService.SelectedObject = false, false, nil
			p.fechar()
			volta()
		end
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = vagas[atual].botao end
	elseif desfazer then
		local d = desfazer
		desfazer = nil
		d()
	end
end)
