--!strict
-- Festa das conquistas no salão: o nome que bate na tela, as vantagens e os botões em placa.
-- Serve à raça e à classe. As cores de cada raridade também moram aqui.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Salao = require(script.Parent:WaitForChild("Salao"))

local px, dim, rgb = UDim2.fromOffset, UDim2.new, Color3.fromRGB
local MEIO = Vector2.new(0.5, 0.5)
local GRANDE = 1.7 -- o texto do Roblox para em 100; o nome passa disso com escala
local PLACAS = "rbxassetid://133035490541813"

local Anuncio = {}
Anuncio.GOTICA = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold)
Anuncio.LETRA = Font.fromEnum(Enum.Font.Merriweather)
Anuncio.PESO = { Comum = 1, Raro = 2, ["Épico"] = 3, ["Lendário"] = 4 } :: { [string]: number }
Anuncio.TOM = {
	Comum = { claro = rgb(255, 236, 206), cor = rgb(222, 168, 104), fundo = rgb(140, 84, 42) },
	Raro = { claro = rgb(222, 242, 255), cor = rgb(92, 176, 255), fundo = rgb(34, 84, 196) },
	["Épico"] = { claro = rgb(244, 224, 255), cor = rgb(190, 112, 255), fundo = rgb(104, 32, 190) },
	["Lendário"] = { claro = rgb(255, 244, 206), cor = rgb(255, 172, 54), fundo = rgb(220, 58, 20) },
} :: { [string]: Brilhos.Tom }

local function mudar(alvo: Instance, tempo: number, valores: { [string]: any }, estilo: Enum.EasingStyle?, rumo: Enum.EasingDirection?)
	TweenService:Create(alvo, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad, rumo or Enum.EasingDirection.Out), valores):Play()
end
Anuncio.mudar = mudar

function Anuncio.escrever(pai: Instance, nome: string, conteudo: string, fonte: Font, tamanho: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.FontFace, t.TextSize, t.TextColor3, t.BackgroundTransparency = nome, conteudo, fonte, tamanho, cor, 1
	t.RichText = true
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency, s.Parent = rgb(14, 8, 10), 1.6, 0.25, t
	t.Parent = pai
	return t
end

-- Clarão da tela inteira. Respeita a configuração e quem reduz movimentos.
function Anuncio.clarao(gui: Instance, cor: Color3, forca: number, tempo: number)
	if GuiService.ReducedMotionEnabled then return end
	local f = Instance.new("Frame")
	f.Name, f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = "Clarao", px(-200, -200), dim(1, 400, 1, 400), cor, 0, 90
	f.BackgroundTransparency = 1 - math.clamp(forca, 0, 1) * Ajustes.clarao()
	f.Parent = gui
	mudar(f, tempo, { BackgroundTransparency = 1 })
	task.delay(tempo, function() f:Destroy() end)
end

-- Luzes em volta do pedestal. "peso" vai de 1 a 4, conforme a raridade.
function Anuncio.estourar(tom: Brilhos.Tom, peso: number)
	local pe = Salao.PES
	local meio = pe + Vector3.new(0, 3, 0)
	Brilhos.coluna(pe, tom, 16, 2.6 + peso * 0.7, 1.4 + peso * 0.35)
	Brilhos.aneis(pe + Vector3.new(0, 0.1, 0), tom, 11 + peso * 3, 1 + peso, if peso >= 2 then 2.5 + peso else nil)
	Brilhos.centelhas(meio, tom, 24 + peso * 22, 0.7 + peso * 0.14, if peso >= 2 then peso else nil)
	if GuiService.ReducedMotionEnabled then return end
	if peso >= 2 then Brilhos.espirais(pe, tom, 1 + peso, 3.6, 6, 2 + peso * 0.4) end
	if peso >= 3 then Brilhos.raios(meio - Vector3.new(0, 0, 3), tom, 10 + peso * 2, 8 + peso, 3 + peso * 0.6) end
	if peso >= 4 then
		for n = 1, 5 do
			local a = n / 5 * math.pi * 2
			task.delay(n * 0.16, Brilhos.relampago, pe + Vector3.new(math.cos(a) * 5, 17, math.sin(a) * 3 - 2), pe + Vector3.new(math.cos(a) * 4.4, 0, math.sin(a) * 4.4), tom, 0.16, 2)
		end
	end
end

-- PLACAS: as mesmas da tela inicial, de couro para a ação principal e de madeira para as outras.
local RECORTE = { couro = { 57, 147, 888, 234 }, madeira = { 126, 428, 748, 142 } }
export type Placa = { botao: ImageButton, medir: (altura: number) -> number, dizer: (texto: string, sub: string?) -> (), ligar: (sim: boolean) -> () }
function Anuncio.placa(pai: Instance, nome: string, principal: boolean, aoUsar: () -> ()): Placa
	local r = if principal then RECORTE.couro else RECORTE.madeira
	local b = Instance.new("ImageButton")
	b.Name, b.BackgroundTransparency, b.AutoButtonColor, b.Image = nome, 1, false, PLACAS
	b.ImageRectOffset, b.ImageRectSize = Vector2.new(r[1], r[2]), Vector2.new(r[3], r[4])
	local aumento = Instance.new("UIScale")
	aumento.Name, aumento.Parent = "Aumento", b
	local texto = Anuncio.escrever(b, "Texto", "", Anuncio.GOTICA, 30, if principal then rgb(255, 228, 168) else rgb(246, 214, 158))
	texto.AnchorPoint, texto.Size = MEIO, dim(0.84, 0, 0.5, 0)
	local sub = Anuncio.escrever(b, "Sub", "", Anuncio.LETRA, 14, rgb(244, 212, 168))
	sub.AnchorPoint, sub.Position, sub.Size = MEIO, UDim2.fromScale(0.5, 0.72), dim(0.84, 0, 0.3, 0)
	local altura, ligada = 60, true
	local p = {} :: Placa
	p.botao = b
	local function letra()
		local comSub = sub.Text ~= ""
		texto.Position = UDim2.fromScale(0.5, if comSub then 0.4 elseif principal then 0.49 else 0.52)
		texto.TextSize = altura * (if principal then (if comSub then 0.4 else 0.46) else 0.5)
		-- Nome comprido encolhe para caber na placa.
		local cabe = altura * r[3] / r[4] * 0.82
		local largura = texto.TextBounds.X
		if largura > cabe then texto.TextSize *= cabe / largura end
		sub.TextSize = math.max(11, altura * 0.18)
	end
	function p.medir(a: number): number
		altura = a
		local l = a * r[3] / r[4]
		b.Size = px(l, a)
		letra()
		return l
	end
	function p.dizer(t: string, s: string?)
		if texto.Text == t and sub.Text == (s or "") then return end
		texto.Text, sub.Text = t, s or ""
		letra()
	end
	local function destacar(sim: boolean)
		if sim and not ligada then return end
		mudar(aumento, 0.14, { Scale = if sim then 1.05 else 1 })
		b.ImageColor3 = if not ligada then rgb(120, 112, 108) elseif sim then rgb(255, 255, 255) else rgb(232, 232, 232)
	end
	function p.ligar(sim: boolean)
		if ligada == sim and b.Interactable == sim then return end
		ligada = sim
		b.Interactable = sim
		texto.TextTransparency, sub.TextTransparency = if sim then 0 else 0.35, if sim then 0 else 0.35
		b.ImageColor3 = if sim then rgb(232, 232, 232) else rgb(120, 112, 108)
		if not sim then mudar(aumento, 0.14, { Scale = 1 }) end
	end
	b.ImageColor3 = rgb(232, 232, 232)
	b.MouseEnter:Connect(function() destacar(true) end)
	b.MouseLeave:Connect(function() destacar(false) end)
	b.SelectionGained:Connect(function() destacar(true) end)
	b.SelectionLost:Connect(function() destacar(false) end)
	b.Activated:Connect(function()
		if not ligada then return end
		aumento.Scale = 0.95
		mudar(aumento, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		aoUsar()
	end)
	b.Parent = pai
	return p
end

export type Botao = { texto: string, sub: string?, principal: boolean?, aoUsar: (Placa) -> () }
export type Dados = { sobre: string, nome: string, tom: Brilhos.Tom, frase: string, linhas: { string }, botoes: { Botao }, aoBater: (() -> ())?, aoLinha: ((number) -> ())? }

-- Bloco de baixo da tela com o resultado. "mostrar" troca o que estiver lá.
function Anuncio.novo(gui: ScreenGui)
	local atual: Frame? = nil
	local vez = 0
	local obj = {}
	local refazer: (() -> ())? = nil

	function obj.esconder()
		vez += 1
		refazer = nil
		local velho = atual
		atual = nil
		if velho then velho:Destroy() end
	end
	function obj.ajustar()
		if refazer then refazer() end
	end

	function obj.mostrar(d: Dados)
		obj.esconder()
		local minha = vez
		local calmo = GuiService.ReducedMotionEnabled
		local base = Instance.new("Frame")
		base.Name, base.BackgroundTransparency, base.ZIndex, base.Size, base.Parent = "Anuncio", 1, 20, UDim2.fromScale(1, 1), gui
		atual = base
		local veu = Instance.new("Frame")
		veu.Name, veu.BorderSizePixel, veu.BackgroundColor3, veu.Position, veu.Size = "Veu", 0, rgb(8, 5, 8), dim(0, -200, 0.44, 0), dim(1, 400, 0.56, 200)
		local fade = Instance.new("UIGradient")
		fade.Rotation, fade.Transparency = 90, NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.3), NumberSequenceKeypoint.new(1, 0.02) })
		fade.Parent, veu.BackgroundTransparency, veu.Parent = veu, 1, base
		mudar(veu, 0.5, { BackgroundTransparency = 0 })

		local pilha = Instance.new("Frame")
		pilha.Name, pilha.BackgroundTransparency, pilha.ZIndex = "Pilha", 1, 2
		pilha.AnchorPoint, pilha.AutomaticSize, pilha.Parent = Vector2.new(0.5, 1), Enum.AutomaticSize.Y, base
		local ordem = Instance.new("UIListLayout")
		ordem.HorizontalAlignment, ordem.SortOrder, ordem.Parent = Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder, pilha
		local sobre = Anuncio.escrever(pilha, "Sobre", d.sobre, Anuncio.LETRA, 20, d.tom.cor:Lerp(d.tom.claro, 0.3))
		local nome = Anuncio.escrever(pilha, "Nome", d.nome, Anuncio.GOTICA, 90, d.tom.claro)
		local frase = Anuncio.escrever(pilha, "Frase", d.frase, Anuncio.LETRA, 18, rgb(238, 222, 198))
		frase.TextWrapped, frase.AutomaticSize = true, Enum.AutomaticSize.Y
		local function fileira(n: string): (Frame, UIListLayout)
			local f = Instance.new("Frame")
			f.Name, f.BackgroundTransparency, f.AutomaticSize, f.Size, f.Parent = n, 1, Enum.AutomaticSize.Y, UDim2.fromScale(1, 0), pilha
			local l = Instance.new("UIListLayout")
			l.FillDirection, l.Wraps, l.HorizontalAlignment, l.VerticalAlignment, l.SortOrder = Enum.FillDirection.Horizontal, true, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center, Enum.SortOrder.LayoutOrder
			l.Parent = f
			return f, l
		end
		local linhas, arranjoLinhas = fileira("Linhas")
		local botoes, arranjoBotoes = fileira("Botoes")
		for n, item in { sobre, nome, frase, linhas, botoes } do (item :: GuiObject).LayoutOrder = n end
		local fichas: { TextLabel } = {}
		for n, t in d.linhas do
			local f = Anuncio.escrever(linhas, "Linha" .. n, t, Anuncio.LETRA, 18, rgb(255, 240, 214))
			f.BackgroundTransparency, f.BackgroundColor3, f.AutomaticSize, f.LayoutOrder = 0.25, rgb(26, 16, 18), Enum.AutomaticSize.X, n
			local canto, risco, folga = Instance.new("UICorner"), Instance.new("UIStroke"), Instance.new("UIPadding")
			canto.CornerRadius, canto.Parent = UDim.new(0, 6), f
			risco.ApplyStrokeMode, risco.Color, risco.Thickness, risco.Parent = Enum.ApplyStrokeMode.Border, d.tom.cor, 1.5, f
			folga.PaddingLeft, folga.PaddingRight, folga.Parent = UDim.new(0, 14), UDim.new(0, 14), f
			fichas[n] = f
		end
		local escala = Instance.new("UIScale")
		escala.Scale, escala.Parent = GRANDE, nome
		local placas: { Placa } = {}
		for n, b in d.botoes do
			local p: Placa
			p = Anuncio.placa(botoes, b.texto, b.principal == true, function() b.aoUsar(p) end)
			p.dizer(b.texto, b.sub)
			p.botao.LayoutOrder, p.botao.Visible = n, false
			placas[n] = p
		end

		local function medir()
			local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
			local emPe = w < h * 0.85
			local s = if emPe then math.clamp(w / 480, 0.72, 1.2) else math.clamp(h / 764, 0.5, 1.4)
			pilha.Size, pilha.Position = px(math.min(w - 16, 980 * s), 0), dim(0.5, 0, 1, -math.max(6, 22 * s))
			ordem.Padding = UDim.new(0, math.max(3, 8 * s))
			sobre.TextSize, sobre.Size = math.max(14, 25 * s), dim(1, 0, 0, math.max(16, 26 * s))
			nome.TextSize, nome.Size = 150 / GRANDE * s, px(pilha.Size.X.Offset / GRANDE, 112 / GRANDE * s)
			frase.TextSize, frase.Size = math.max(13, 19 * s), dim(1, 0, 0, 0)
			arranjoLinhas.Padding, arranjoBotoes.Padding = UDim.new(0, math.max(6, 12 * s)), UDim.new(0, math.max(8, 20 * s))
			for _, f in fichas do f.TextSize, f.Size = math.max(13, 19 * s), px(0, math.max(24, 36 * s)) end
			for n, p in placas do p.medir(math.max(if d.botoes[n].principal then 52 else 40, (if d.botoes[n].principal then 84 else 62) * s)) end
		end
		refazer = medir
		medir()

		-- O nome cai do alto e bate na tela.
		task.spawn(function()
			if not calmo then
				sobre.TextTransparency, frase.TextTransparency, nome.TextTransparency = 1, 1, 1
				for _, f in fichas do f.Visible = false end
				escala.Scale = GRANDE * 2.6
				mudar(nome, 0.16, { TextTransparency = 0 })
				mudar(escala, 0.24, { Scale = GRANDE }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				task.wait(0.24)
				if vez ~= minha then return end
				local eco = nome:Clone()
				eco.AnchorPoint, eco.Position = MEIO, px(nome.AbsolutePosition.X - base.AbsolutePosition.X + nome.AbsoluteSize.X / 2, nome.AbsolutePosition.Y - base.AbsolutePosition.Y + nome.AbsoluteSize.Y / 2)
				eco.Size, eco.ZIndex, eco.Parent = nome.Size, 1, base
				mudar(eco, 0.55, { TextTransparency = 1 })
				mudar(eco:FindFirstChildOfClass("UIScale") :: UIScale, 0.55, { Scale = GRANDE * 1.5 }, Enum.EasingStyle.Quart)
				for _, x in eco:GetChildren() do
					if x:IsA("UIStroke") then x:Destroy() end
				end
				task.delay(0.6, function() eco:Destroy() end)
				escala.Scale = GRANDE * 1.1
				mudar(escala, 0.35, { Scale = GRANDE }, Enum.EasingStyle.Back)
			end
			if d.aoBater then d.aoBater() end
			mudar(sobre, 0.3, { TextTransparency = 0 })
			if not calmo then task.wait(0.25) end
			if vez ~= minha then return end
			mudar(frase, 0.3, { TextTransparency = 0 })
			for n, f in fichas do
				if not calmo then
					task.wait(0.2)
					if vez ~= minha then return end
					f.Visible = true
					local e = Instance.new("UIScale")
					e.Scale, e.Parent = 0.3, f
					mudar(e, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				end
				if d.aoLinha then d.aoLinha(n) end
			end
			if not calmo then task.wait(0.3) end
			if vez ~= minha then return end
			for _, p in placas do
				p.botao.Visible = true
				local e = p.botao:FindFirstChild("Aumento") :: UIScale
				if not calmo then
					e.Scale = 0.6
					mudar(e, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				end
			end
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and placas[1] then GuiService.SelectedObject = placas[1].botao end
		end)
	end
	return obj
end

-- Onde, na tela inteira, fica um ponto da área segura da interface. É o que o Salão entende.
function Anuncio.quadro(gui: ScreenGui, x: number, y: number, alto: number): Salao.Quadro
	local vista = workspace.CurrentCamera.ViewportSize
	local topo = GuiService:GetGuiInset().Y
	return {
		x = (gui.AbsolutePosition.X + x) / math.max(1, vista.X),
		y = (gui.AbsolutePosition.Y + topo + y) / math.max(1, vista.Y),
		alto = alto / math.max(1, vista.Y),
	}
end

return Anuncio
