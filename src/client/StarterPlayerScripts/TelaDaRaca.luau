--!strict
-- Raça em tela cheia, no salão: o personagem no pedestal, a ficha, as oito cartas e a roleta.
-- O servidor sorteia. A roleta só leva o olhar até o resultado que ele já mandou.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo")) :: any
local Aparencia = require(ReplicatedStorage:WaitForChild("Aparencia")) :: any
local CorpoDaRaca = require(ReplicatedStorage:WaitForChild("CorpoDaRaca")) :: any
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local Anuncio = require(script.Parent:WaitForChild("Anuncio"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Salao = require(script.Parent:WaitForChild("Salao"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Evolucao") :: RemoteEvent
local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local GOTICA, LETRA, TOM, PESO = Anuncio.GOTICA, Anuncio.LETRA, Anuncio.TOM, Anuncio.PESO
local mudar, escrever = Anuncio.mudar, Anuncio.escrever

local PASSEIO = 2.8 -- segundos que cada raça fica na prévia de quem ainda não girou
local PARADA = 34 -- a carta sorteada é a de número 34 da fila
local VAGAS = 9 -- cartas desenhadas ao mesmo tempo na roleta
local SUSPENSE = { 0.45, 0.65, 1, 1.4 } -- por peso da raridade

type Festa = { tocar: (string) -> (), tilintar: (number, number) -> (), sininhos: () -> (), aoMudar: () -> (), sair: () -> (), voltar: () -> () }
type Raca = { id: string, nome: string, raridade: string, chance: number, frase: string, carta: string, bonus: { [string]: number } }

return function(festa: Festa)
	local Tela = { girando = false }
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.ScreenInsets, gui.ResetOnSpawn = "Raca", 10, Enum.ScreenInsets.CoreUISafeInsets, false
	gui.ZIndexBehavior, gui.Enabled = Enum.ZIndexBehavior.Sibling, false
	-- As sombras e o clarão passam da área segura, até a borda do aparelho.
	gui.ClipToDeviceSafeArea = false
	gui.Parent = playerGui
	local calmo = GuiService.ReducedMotionEnabled

	-- SOMBRAS, para os textos lerem bem. Passam das bordas da área segura.
	local function sombrear(nome: string, rotacao: number, cor: Color3): (Frame, UIGradient)
		local f = Instance.new("Frame")
		f.Name, f.BackgroundColor3, f.BorderSizePixel, f.Parent = nome, cor, 0, gui
		local g = Instance.new("UIGradient")
		g.Rotation, g.Transparency = rotacao, NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.25), NumberSequenceKeypoint.new(1, 0.05) })
		g.Parent = f
		return f, g
	end
	local lateral, luzLateral = sombrear("Lateral", 0, rgb(10, 6, 9))
	local baixo = sombrear("Baixo", 90, rgb(8, 5, 8))

	-- TÍTULO
	local titulo = escrever(gui, "Titulo", "Sua raça", GOTICA, 54, rgb(255, 224, 160))
	titulo.TextXAlignment, titulo.ZIndex = Enum.TextXAlignment.Left, 3
	local dica = escrever(gui, "Dica", "Toque em uma carta para ver como você fica", LETRA, 17, rgb(226, 208, 182))
	dica.TextXAlignment, dica.ZIndex, dica.TextWrapped = Enum.TextXAlignment.Left, 3, true

	-- FICHA
	local painel = Instance.new("Frame")
	painel.Name, painel.BackgroundTransparency, painel.ZIndex, painel.AutomaticSize, painel.Parent = "Ficha", 1, 4, Enum.AutomaticSize.Y, gui
	local ordem = Instance.new("UIListLayout")
	ordem.HorizontalAlignment, ordem.SortOrder, ordem.Parent = Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder, painel
	local lugar = 0
	local function linha(nome: string, fonte: Font, cor: Color3): TextLabel
		lugar += 1
		local t = escrever(painel, nome, "", fonte, 18, cor)
		t.LayoutOrder, t.TextWrapped, t.AutomaticSize, t.Size = lugar, true, Enum.AutomaticSize.Y, UDim2.fromScale(1, 0)
		return t
	end
	local raridade = linha("Raridade", LETRA, rgb(255, 255, 255))
	local nome = linha("Nome", GOTICA, rgb(255, 236, 206))
	local frase = linha("Frase", LETRA, rgb(232, 216, 192))
	local friso = Instance.new("Frame")
	friso.Name, friso.BorderSizePixel, friso.Size, friso.LayoutOrder, friso.Parent = "Friso", 0, dim(0.72, 0, 0, 2), 4, painel
	local luzDoFriso = Instance.new("UIGradient")
	luzDoFriso.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
	luzDoFriso.Parent = friso
	lugar = 4
	local bonus: { TextLabel } = {}
	for n = 1, 3 do bonus[n] = linha("Bonus" .. n, LETRA, rgb(255, 240, 214)) end
	local espaco = Instance.new("Frame")
	espaco.Name, espaco.BackgroundTransparency, espaco.LayoutOrder, espaco.Parent = "Espaco", 1, 8, painel

	local function giros(): number return tonumber(jogador:GetAttribute("Giros")) or 0 end
	local function criando(): boolean return playerGui:GetAttribute("Criacao") ~= nil end
	local girar: Anuncio.Placa, segundo: Anuncio.Placa
	local pedir: () -> ()
	girar = Anuncio.placa(painel, "Girar", true, function() pedir() end)
	segundo = Anuncio.placa(painel, "Segundo", false, function()
		if Tela.girando then return end
		festa.tocar("Papel")
		if criando() then festa.sair() else festa.voltar() end
	end)
	girar.botao.LayoutOrder, segundo.botao.LayoutOrder = 9, 10

	-- CARTAS
	local function vestirCarta(pai: Instance, r: Raca): (ImageLabel, TextLabel)
		local i = Instance.new("ImageLabel")
		i.Name, i.BackgroundTransparency, i.Image, i.Size, i.Parent = "Carta", 1, r.carta, UDim2.fromScale(1, 1), pai
		local t = escrever(i, "Nome", r.nome, GOTICA, 20, rgb(255, 242, 214))
		t.AnchorPoint, t.Position, t.Size, t.TextScaled = MEIO, UDim2.fromScale(0.5, 0.847), UDim2.fromScale(0.66, 0.108), true
		return i, t
	end
	local galeria = Instance.new("Frame")
	galeria.Name, galeria.BackgroundTransparency, galeria.ZIndex, galeria.Parent = "Galeria", 1, 4, gui
	type Mini = { botao: ImageButton, imagem: ImageLabel, chance: TextLabel, escala: UIScale }
	local minis: { [string]: Mini } = {}
	local ver: (string?) -> ()
	for n, r: Raca in Catalogo.racas do
		local b = Instance.new("ImageButton")
		b.Name, b.BackgroundTransparency, b.ImageTransparency, b.AutoButtonColor, b.LayoutOrder, b.Parent = r.id, 1, 1, false, n, galeria
		local escala = Instance.new("UIScale")
		escala.Parent = b
		local imagem = vestirCarta(b, r)
		local chance = escrever(b, "Chance", r.chance .. "%", LETRA, 15, TOM[r.raridade].cor)
		chance.AnchorPoint, chance.Position, chance.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 1), dim(1, 0, 0, 18)
		minis[r.id] = { botao = b, imagem = imagem, chance = chance, escala = escala }
		b.Activated:Connect(function()
			if Tela.girando then return end
			festa.tocar("Toque")
			ver(r.id)
		end)
	end

	-- ROLETA
	local banda = Instance.new("Frame")
	banda.Name, banda.BackgroundTransparency, banda.ZIndex, banda.Size, banda.Visible, banda.Parent = "Roleta", 1, 10, UDim2.fromScale(1, 1), false, gui
	local faixa = Instance.new("Frame")
	faixa.Name, faixa.BackgroundColor3, faixa.BackgroundTransparency, faixa.BorderSizePixel, faixa.AnchorPoint, faixa.Parent = "Faixa", rgb(10, 6, 9), 0.35, 0, Vector2.new(0, 0.5), banda
	local bordas = Instance.new("UIGradient")
	bordas.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 0) })
	bordas.Parent = faixa
	local aura = Instance.new("ImageLabel")
	aura.Name, aura.BackgroundTransparency, aura.Image, aura.AnchorPoint, aura.ImageTransparency, aura.Parent = "Aura", 1, "rbxasset://textures/glow.png", MEIO, 1, banda
	type Vaga = { quadro: Frame, imagem: ImageLabel, nome: TextLabel, numero: number }
	local vagas: { Vaga } = {}
	for n = 1, VAGAS do
		local q = Instance.new("Frame")
		q.Name, q.BackgroundTransparency, q.AnchorPoint, q.Parent = "Vaga", 1, MEIO, banda
		local i, t = vestirCarta(q, Catalogo.racas[1])
		vagas[n] = { quadro = q, imagem = i, nome = t, numero = -1 }
	end
	-- Dois losangos dourados apertam a carta do meio. Eles pulam a cada carta que passa.
	local pontas: { Frame } = {}
	for n = 1, 2 do
		local p = Instance.new("Frame")
		p.Name, p.AnchorPoint, p.Rotation, p.BackgroundColor3, p.BorderSizePixel, p.ZIndex, p.Parent = "Ponta", MEIO, 45, rgb(236, 184, 92), 0, 60, banda
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Parent = rgb(62, 30, 14), 3, p
		pontas[n] = p
	end

	-- ESTADO
	local modo: "olhar" | "girando" | "revelado" = "olhar"
	local palco: Salao.Palco? = nil
	local anuncio = Anuncio.novo(gui)
	local mostrada: string? = jogador:GetAttribute("Raca")
	local vendo: string?, tocou, proxima = nil, false, 0
	local confirmar, pedidoEm, vez = false, -9, 0
	local cartaAlta = 300 -- altura da carta do meio, na roleta

	local function raca(id: string?): Raca? return Catalogo.raca(id) end
	local function vantagens(r: Raca): { string }
		local lista = {}
		for efeito, valor in r.bonus do
			local e = Catalogo.efeitos[efeito]
			table.insert(lista, string.format("<b>+%s%s</b> %s", tostring(valor), e.sufixo or "", string.lower(e.nome)))
		end
		table.sort(lista)
		return lista
	end

	-- CORPO NO PEDESTAL
	local function retratar()
		local p = palco
		if not p then return end
		p.vestir(false, if vendo == nil or vendo == mostrada then nil else function(copia)
			local escolha = Catalogo.aparenciaInicial()
			for _, campo in Catalogo.camposAparencia do escolha[campo] = jogador:GetAttribute("Ap_" .. campo) or escolha[campo] end
			Aparencia.vestir(copia, escolha, vendo)
			CorpoDaRaca.vestir(copia, vendo)
		end)
		local r = raca(vendo or mostrada)
		p.tom(if r then TOM[r.raridade].cor else nil)
	end

	-- MEDIDAS
	local function arrumar(tempo: number?)
		local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		if w < 2 or h < 2 then return end
		local emPe = w < h * 0.85
		local s = if emPe then math.clamp(w / 430, 0.8, 1.3) else math.clamp(h / 764, 0.5, 1.35)
		local pw = if emPe then w - 28 else math.clamp(w * 0.33, 250, 470 * s + 60)
		local margem = if emPe then 14 else math.max(10, 34 * s)
		local olhando = modo == "olhar"

		-- Cartas de baixo: numa fila só, do tamanho que couber.
		local livre = if emPe then w - 16 else w - pw - margem * 2 - 16 * s
		local vao = math.max(3, 8 * s)
		local cl = math.min((livre - 7 * vao) / 8, 128 * s)
		local ca = cl / 0.7
		local gl = cl * 8 + vao * 7
		local gx = if emPe then (w - gl) / 2 else margem
		local letraChance = math.clamp(15 * s, 12, 18)
		local gy = h - ca - letraChance - (if emPe then 10 else 14 * s)
		galeria.Size = px(gl, ca)
		for n, r: Raca in Catalogo.racas do
			local m = minis[r.id]
			m.botao.Size, m.botao.AnchorPoint = px(cl, ca), Vector2.new(0.5, 1)
			m.botao.Position = px((n - 1) * (cl + vao) + cl / 2, ca)
			m.chance.TextSize = letraChance
		end

		-- Ficha
		painel.Size = px(pw, 0)
		ordem.Padding = UDim.new(0, math.max(2, 7 * s))
		raridade.TextSize, frase.TextSize = math.max(13, 21 * s), math.max(13, 20 * s)
		nome.TextSize = if emPe then 60 * s else math.max(38, 98 * s)
		for _, b in bonus do b.TextSize = math.max(14, 24 * s) end
		espaco.Size = px(1, math.max(2, 12 * s))
		girar.medir(math.min(math.max(54, 92 * s), pw / 3.8))
		segundo.medir(math.min(math.max(42, 62 * s), pw / 5.27))

		-- Roleta
		cartaAlta = if emPe then math.min(h * 0.42, w * 0.86) else h * 0.56
		local meioY = if emPe then h * 0.62 else h * 0.6
		faixa.Position, faixa.Size = px(-200, meioY), dim(1, 400, 0, cartaAlta * 1.12)
		aura.Position, aura.Size = px(w / 2, meioY), px(cartaAlta * 2.2, cartaAlta * 2.2)
		local lado = math.max(14, 26 * s)
		for n, p in pontas do
			p.Size, p.Position = px(lado, lado), px(w / 2, meioY + (n * 2 - 3) * cartaAlta * 0.56)
		end

		titulo.TextSize, titulo.Position, titulo.Size = math.max(30, 58 * s), px(margem, if emPe then 0 else 12 * s), px(w * 0.5, math.max(34, 62 * s))
		dica.TextSize, dica.Position, dica.Size = math.max(13, 17 * s), px(margem, titulo.Position.Y.Offset + titulo.Size.Y.Offset), px(if emPe then w - margem * 2 else livre, math.max(18, 24 * s))
		lateral.Visible = not emPe
		lateral.Position, lateral.Size = px(w - pw - margem * 2 - 90, -200), dim(0, pw + margem * 2 + 290, 1, 400)
		luzLateral.Rotation = 0

		-- Lugar de cada bloco: fora da tela quando não é a vez dele.
		local pa = painel.AbsoluteSize.Y
		local alvoPainel = if emPe then px(14, gy - pa - 12) else px(w - pw - margem, (h - pa) / 2)
		if not olhando then alvoPainel = if emPe then px(14, h + 40) else px(w + 80, (h - pa) / 2) end
		local alvoGaleria = px(gx, if olhando then gy else h + 60)
		local baixoY = if emPe then gy - pa - 90 else gy - 50 * s
		local alvoBaixo = px(-200, if olhando then baixoY else h + 60)
		baixo.Size = dim(1, 400, 0, h - baixoY + 200)
		local t = if calmo then 0 else tempo or 0
		for alvo, posicao in { [painel] = alvoPainel, [galeria] = alvoGaleria, [baixo] = alvoBaixo } :: { [GuiObject]: UDim2 } do
			if t > 0 then mudar(alvo, t, { Position = posicao }, Enum.EasingStyle.Cubic) else alvo.Position = posicao end
		end
		mudar(lateral, t, { BackgroundTransparency = if olhando then 0 else 1 })
		for _, x in { titulo, dica } do
			mudar(x, t, { TextTransparency = if olhando then 0 else 1 })
			mudar(x:FindFirstChildOfClass("UIStroke") :: UIStroke, t, { Transparency = if olhando then 0.25 else 1 })
		end

		-- Personagem
		local p = palco
		if not p then return end
		if modo == "girando" then
			p.quadro = if emPe then Anuncio.quadro(gui, w / 2, h * 0.3, h * 0.5) else Anuncio.quadro(gui, w / 2, h * 0.4, h * 0.86)
		elseif modo == "revelado" then
			p.quadro = if emPe then Anuncio.quadro(gui, w / 2, h * 0.33, h * 0.46) else Anuncio.quadro(gui, w / 2, h * 0.37, h * 0.68)
		elseif emPe then
			local sobra = gy - pa - 12 - 56
			p.quadro = Anuncio.quadro(gui, w / 2, 50 + sobra * 0.52, sobra * 0.94)
		else
			local teto = titulo.Size.Y.Offset * 0.6
			p.quadro = Anuncio.quadro(gui, (w - pw - margem) / 2, teto + (gy - teto) * 0.54, (gy - teto) * 0.96)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		arrumar()
		anuncio.ajustar()
	end)
	painel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if modo == "olhar" then arrumar() end
	end)

	-- TEXTOS
	function Tela.atualizar()
		if not palco then return end
		local id = vendo or mostrada
		local r = raca(id)
		local previa = r ~= nil and id ~= mostrada
		local tom = TOM[if r then r.raridade else "Comum"]
		raridade.Text = if r and previa then string.format("%s · %d%% de chance", r.raridade, r.chance) elseif r then r.raridade .. " · sua raça" else "Sem raça ainda"
		raridade.TextColor3, nome.TextColor3, friso.BackgroundColor3 = tom.cor, tom.claro, tom.cor
		nome.Text = if r then r.nome else "Quem é você?"
		frase.Text = if r then r.frase else "Cada giro sorteia uma raça, com visual e vantagens próprias."
		local lista = if r then vantagens(r) else {}
		for n, b in bonus do
			b.Visible, b.Text = lista[n] ~= nil, string.gsub(lista[n] or "", "<b>(.-)</b>", '<font color="#' .. tom.cor:ToHex() .. '"><b>%1</b></font>')
		end
		for nomeDela, m in minis do
			local dela = nomeDela == id
			m.imagem.ImageColor3 = if dela then rgb(255, 255, 255) else rgb(168, 162, 168)
			m.botao.ZIndex = if dela then 2 else 1
			mudar(m.escala, 0.2, { Scale = if dela then 1.16 else 1 }, Enum.EasingStyle.Back)
		end
		local resta = giros()
		local minha = raca(mostrada)
		if Tela.girando then
			girar.dizer("Girando…")
		elseif resta < 1 then
			girar.dizer("Sem giros", "Mais giros em breve")
		elseif confirmar and minha then
			girar.dizer("Trocar " .. minha.nome .. "?", "Toque de novo para girar")
		else
			girar.dizer("Girar", if resta == 1 then "Resta 1 giro" else string.format("Restam %d giros", resta))
		end
		-- O servidor recusa giros com menos de 2 segundos entre eles.
		girar.ligar(resta > 0 and not Tela.girando and os.clock() - pedidoEm > 2.2)
		segundo.dizer(if not criando() then "Voltar" elseif mostrada then "Entrar na vila" else "Deixar para depois")
	end
	ver = function(id: string?)
		if vendo == id then return end
		vendo, tocou, confirmar = id, tocou or id ~= nil, false
		retratar()
		if palco and not calmo then palco.rodopio = -2.6 end
		Tela.atualizar()
	end

	-- ROLETA
	local function sortearCarta(): Raca
		local ponto, soma = math.random() * 100, 0
		for _, r: Raca in Catalogo.racas do
			soma += r.chance
			if ponto < soma then return r end
		end
		return Catalogo.racas[1]
	end
	local function desenhar(fila: { Raca }, p: number, cresce: number?)
		local w, meioY = gui.AbsoluteSize.X, faixa.Position.Y.Offset
		local largura = cartaAlta * 0.7
		local inicio = math.round(p) - VAGAS // 2
		for k = inicio, inicio + VAGAS - 1 do
			local vaga, r = vagas[k % VAGAS + 1], fila[k]
			vaga.quadro.Visible = r ~= nil
			if not r then continue end
			if vaga.numero ~= k then
				vaga.numero, vaga.imagem.Image, vaga.nome.Text = k, r.carta, r.nome
			end
			local d = k - p
			local longe = math.abs(d)
			local escala = (if longe < 1 then 1 - 0.24 * longe else math.max(0.42, 0.76 - 0.11 * (longe - 1)))
			local x = math.sign(d) * (if longe < 1 then longe * 0.96 else 0.96 + (longe - 1) * 0.7) * largura
			if longe < 0.5 then escala *= cresce or 1 end
			vaga.quadro.Position, vaga.quadro.Size = px(w / 2 + x, meioY), px(largura * escala, cartaAlta * escala)
			vaga.quadro.ZIndex = 50 - math.floor(longe * 4)
			local brilho = math.clamp(1 - longe * 0.24, 0.25, 1)
			vaga.imagem.ImageColor3 = Color3.new(brilho, brilho, brilho)
		end
	end
	local function esconderRoleta()
		banda.Visible = false
		for _, v in vagas do
			v.numero, v.imagem.ImageTransparency, v.nome.TextTransparency = -1, 0, 0
		end
	end

	local function revelar(r: Raca)
		local p = palco
		mostrada, vendo, Tela.girando = r.id, nil, false
		if not p then return end
		local peso, tom = PESO[r.raridade], TOM[r.raridade]
		esconderRoleta()
		modo = "revelado"
		p.sombra(nil)
		retratar()
		p.pose, p.balanca = Salao.poses.orgulho, true
		if not calmo then
			p.rodopio = 5 + peso * 2.4
			p.tremor = (0.25 + peso * 0.3) * Ajustes.tremor()
		end
		Anuncio.clarao(gui, tom.claro:Lerp(Color3.new(1, 1, 1), 0.4), 0.55 + peso * 0.11, 0.45 + peso * 0.15)
		Anuncio.estourar(tom, peso)
		festa.tilintar(1.3 - peso * 0.12, 0.6 + peso * 0.2)
		if peso > 1 then festa.sininhos() end
		arrumar(0.4)
		local resta = giros()
		local certeza = false
		anuncio.mostrar({
			sobre = if peso > 2 then "◆  " .. string.upper(r.raridade) .. "  ◆" else r.raridade,
			nome = r.nome, tom = tom, frase = r.frase, linhas = vantagens(r),
			aoBater = function()
				festa.tocar("Aco")
				if not calmo and palco then palco.tremor = (0.2 + peso * 0.16) * Ajustes.tremor() end
			end,
			aoLinha = function(n) festa.tilintar(1.1 + n * 0.16, 0.35) end,
			botoes = {
				{
					texto = if criando() then "Entrar na vila" else "Ficar com " .. r.nome, principal = true,
					sub = if resta > 0 and criando() then "Seus giros ficam guardados" else nil,
					aoUsar = function()
						festa.tocar("Papel")
						if criando() then
							festa.sair()
							return
						end
						anuncio.esconder()
						modo = "olhar"
						if palco then palco.pose = Salao.poses.repouso end
						arrumar(0.4)
						Tela.atualizar()
					end,
				},
				if resta > 0 then {
					texto = string.format("Girar de novo (%d)", resta),
					aoUsar = function(placa)
						-- Trocar uma raça boa pede um segundo toque.
						if peso > 1 and not certeza then
							certeza = true
							placa.dizer("Trocar " .. r.nome .. "?")
							return
						end
						confirmar = true
						pedir()
					end,
				} else nil :: any,
			},
		})
		Tela.atualizar()
		festa.aoMudar()
	end

	-- Chamada quando o servidor avisa que um giro foi gasto.
	function Tela.resultado()
		local achada = raca(jogador:GetAttribute("Raca"))
		if not achada then return end
		local r = achada
		confirmar = false
		local p = palco
		if not p then
			mostrada, vendo, Tela.girando = r.id, nil, false
			return
		end
		vez += 1
		local minha = vez
		Tela.girando = true
		anuncio.esconder()
		if calmo then
			task.wait(0.4) -- as peças da raça ainda estão chegando do servidor
			if minha == vez then revelar(r) end
			return
		end
		local fila: { Raca } = {}
		for n = 1, PARADA + VAGAS do fila[n] = if n == PARADA then r else sortearCarta() end
		modo = "girando"
		arrumar(0.35)
		Tela.atualizar()
		p.pose, p.balanca, p.virada = Salao.poses.repouso, false, 0
		aura.ImageTransparency = 1
		banda.Visible = true

		-- Recua, dispara, freia devagar e para quase na divisa antes de cair na carta.
		local inicio, ultima, tique = os.clock(), 2, 0
		local RECUO, CORRIDA, DIVISA, QUEDA = 0.35, 4.3, 0.5, 0.28
		while true do
			if minha ~= vez or not palco then return end
			local t = os.clock() - inicio
			local onde
			if t < RECUO then
				onde = 2 - 0.45 * TweenService:GetValue(t / RECUO, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			elseif t < RECUO + CORRIDA then
				onde = 1.55 + (PARADA - 0.44 - 1.55) * TweenService:GetValue((t - RECUO) / CORRIDA, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			elseif t < RECUO + CORRIDA + DIVISA then
				onde = PARADA - 0.44 + 0.012 * math.sin(t * 40)
			else
				local u = math.min(1, (t - RECUO - CORRIDA - DIVISA) / QUEDA)
				onde = PARADA - 0.44 * (1 - TweenService:GetValue(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				if u >= 1 then break end
			end
			desenhar(fila, onde)
			local passou = math.round(onde)
			if passou ~= ultima then
				ultima = passou
				local agora = os.clock()
				if agora - tique > 0.055 then
					festa.tocar("Toque")
					-- No trecho lento, a borda do vulto toma a cor de cada carta.
					if fila[passou] then p.sombra(TOM[fila[passou].raridade].cor) end
					tique = agora
					for n, ponta in pontas do
						ponta.Rotation = 45 + 26 * (n * 2 - 3)
						mudar(ponta, 0.16, { Rotation = 45 }, Enum.EasingStyle.Back)
					end
				end
			end
			RunService.PreRender:Wait()
		end

		-- A carta cresce, a energia entra e a luz estoura. Quanto mais rara, maior a espera.
		local peso, tom = PESO[r.raridade], TOM[r.raridade]
		festa.tocar("Aco")
		p.sombra(tom.cor)
		p.tom(tom.cor)
		aura.ImageColor3 = tom.cor
		mudar(aura, 0.3, { ImageTransparency = 0.25 })
		for _, v in vagas do
			if v.numero ~= PARADA then
				mudar(v.imagem, 0.3, { ImageTransparency = 1 })
				mudar(v.nome, 0.3, { TextTransparency = 1 })
				mudar(v.nome:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.3, { Transparency = 1 })
			end
		end
		local espera = 0.35 + SUSPENSE[peso]
		Brilhos.carregar(Salao.PES + Vector3.new(0, 3, 0), tom, 6, espera)
		local comeco = os.clock()
		while true do
			if minha ~= vez or not palco then return end
			local u = (os.clock() - comeco) / espera
			if u >= 1 then break end
			p.tremor = u * u * (0.1 + peso * 0.09) * Ajustes.tremor()
			desenhar(fila, PARADA, 1 + 0.16 * u * u + 0.02 * math.sin(u * espera * 26) * u)
			aura.Size = px(cartaAlta * (2.2 + u), cartaAlta * (2.2 + u))
			RunService.PreRender:Wait()
		end
		for _, v in vagas do (v.nome:FindFirstChildOfClass("UIStroke") :: UIStroke).Transparency = 0.25 end
		revelar(r)
	end

	pedir = function()
		if Tela.girando or not palco or giros() < 1 or os.clock() - pedidoEm <= 2.2 then return end
		local r = raca(mostrada)
		if r and PESO[r.raridade] > 1 and not confirmar then
			ver(nil)
			confirmar = true
			Tela.atualizar()
			return
		end
		Tela.girando, pedidoEm = true, os.clock()
		task.delay(2.3, Tela.atualizar)
		Tela.atualizar()
		local antes, minha = giros(), vez
		pedido:FireServer("Girar")
		-- Sem resposta do servidor, o botão volta.
		task.delay(3, function()
			if Tela.girando and giros() == antes and vez == minha then
				Tela.girando, confirmar = false, false
				if modo == "revelado" then
					anuncio.esconder()
					modo = "olhar"
					arrumar(0.3)
				end
				Tela.atualizar()
			end
		end)
	end

	-- ABRIR E FECHAR
	function Tela.mostrar()
		if Tela.girando then return end
		confirmar, mostrada, vendo, tocou, proxima = false, jogador:GetAttribute("Raca"), nil, false, 0
		modo = "olhar"
		anuncio.esconder()
		retratar()
		Tela.atualizar()
		arrumar()
		if palco then palco.pular() end
	end
	function Tela.botao(): GuiButton return girar.botao end
	function Tela.visivel(sim: boolean)
		if sim == (palco ~= nil) then return end
		if sim then
			calmo = GuiService.ReducedMotionEnabled
			gui.Enabled = true
			palco = Salao.abrir({ x = 0.35, y = 0.45, alto = 0.6 })
		else
			vez += 1
			Tela.girando = false
			anuncio.esconder()
			esconderRoleta()
			gui.Enabled = false
			local p = palco
			palco = nil
			if p then p.fechar() end
		end
	end
	RunService.PreRender:Connect(function()
		if not palco or mostrada or tocou or Tela.girando or modo ~= "olhar" or os.clock() < proxima then return end
		-- Quem ainda não girou vê as oito passarem, até tocar em uma.
		proxima = os.clock() + PASSEIO
		local agora = 0
		for n, r: Raca in Catalogo.racas do
			if r.id == vendo then agora = n end
		end
		ver(Catalogo.racas[agora % #Catalogo.racas + 1].id)
		tocou = false
	end)
	return Tela
end
