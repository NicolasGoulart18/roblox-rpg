--!strict
-- Peças visuais comuns das telas medievais: madeira, pergaminho, fitas, ferragens e ícones.
-- Usadas pelo inventário, pela conversa e pelo painel do jogador.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local px, rgb = UDim2.fromOffset, Color3.fromRGB

local Pecas = {}
Pecas.cores = {
	papel = rgb(206, 180, 136), madeira = rgb(70, 42, 27), bronze = rgb(112, 86, 58), ouro = rgb(206, 168, 98),
	tinta = rgb(58, 34, 20), vinho = rgb(96, 34, 26), creme = rgb(250, 226, 178), couro = rgb(52, 36, 26),
	tintaFraca = rgb(112, 80, 54),
}
local papel, madeira, bronze = Pecas.cores.papel, Pecas.cores.madeira, Pecas.cores.bronze
local ouro, vinho, creme = Pecas.cores.ouro, Pecas.cores.vinho, Pecas.cores.creme

-- Desenhos próprios. Uma linha por faixa, separadas por ponto. Cada par de letras é o
-- começo e o fim de um traço, de 0 a 61.
local LETRAS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local GLIFOS: { [string]: string } = {
	Capacete = "..Pa.Le.JUVg.HUVi.GUVk.EUVk.EUVm.DUVm.CUVn.BUVo.BUVo.AUVp.AUVp.AUVq.9UVq.9UVq.9UVq.9q.9FNckq.9DPamq.8DQZmq.8ESYlq.8GSXkq.8IQYhq.8q.9UWq.9QZq.9QZq.9QZq.9QZq.9FIKNQZcfhkq.9GHKMQZdeijq.AQZq.AGHLMQZdeijp.AFIKNQZcfhkp.AGHLMQZdeijp.BQZo.BGHKMQZdeiko.CFIKNQZcfhko.CQZn.CQZm.DQam.ENcm.EKfl..",
	Peitoral = "....LNce.JOcg.IObi.APap.7QZs.6FGTWkkt.5EFkku.4EEllv.3DEUVlmw.3DEUVlmw.2DEUVkmw.2CFUVkmx.2CFUVknx.2CFUVknx.2CFUVknx.2CFUVkox.48FUVkrw.EGIUVhik.EGMUVdil.EKQUVZel.EPSUVXal.EUVm.EUVl.EUVl.EUVk.FUVk.Fk.Gj..Gj.Fk.Fk.Ek.El..EUWl.EUWm.DUWm.DUWm.CUWm.GUWj.SU..",
	["Calças"] = "..Em.ESYm.ESTWYm.ESYm.Em...EUWl.EUWl.ETWm.ETWm.DTWm.DTWm.DTWm.DTWm.DTWm.ETWm.ESWl.ESXl.ESXk.FSXk.FSYk.HQZi.ESXk.ESXl.EKNSWcfl.EKNSXcgk.FKMSXcfk.GRYk.GQZi.IOah.LMde.FHQSYZik.GLMRYeek.GRYk.GRYk.GRYj.GRYj.GRYj.GRYj.GQYj.GQYj.GQZj.GQZi..",
	Botas = "...Ig.Ig.Ig.Ig.Ig.Hg.Hh..Jf.Jf.Jf.Je.Je.Je.Jc.JU.OQSUYe.Ne.Je.Je.Je.Je.Je.JV..Qe.Ig.Ii.Im.Iq.Iu.Iv.Jv.Kv.Lu.Nr.Ql..Gw.Gw.Gw.GUWw.GU..",
	Espada = "...uv.su.qt.os.ms.kr.imoq.hlmq.gklp.fiko.ehjm.cgil.begk.adfi.Yceh.Xbcg.WZbe.VYad.TXYc.SWXb.DERUWa.BGQTVY.CHOSUX.CINQSW.CKMQRU.ET.FS.GQ.IP.HQ.GR.EKMS.DJNU.CIOV.8GPV.7FRV.6E.6E.7D.8C.....",
	Escudo = "..TW.QY.Nc.ITWh.8QZr.8MTWcr.8BQYor.8BMdor.8BDmor.8BDmor.8BDUWmor.8BDTWmor.8BDSXmor.8BDRYmor.8BDQUVZmor.8BEPTWamor.8CEOSXbmoq.9CENRYclnq.9CEMQYdlnq.9CELQaelnq.ACELPaekmq.ADFMQZdkmp.ADFNRYckmp.AEGOSYckmo.BEGOSWbjlo.CEGPTWaiko.CFHQUVZikn.CGIQYhkn.DGIRYhjm.EHJSXgim.EIKTWfil.FILUVehk.GJMdgj.GKNcfi.HLObei.IMPadh.JNQYcg.KOSXaf.MQUVZe.NSYc.OTWb.Qa.RY.TW..",
	Vida = "..EIgl.8QZr.5TWu.4v.4v.4v.5u.6t.7s.9q.Bo.El.Hi.Kf.Oc.RY..",
	["Fôlego"] = ".Ya.Wa.TZ.RZ.OY.MY.KX.In.Fk.Di.Sg.Rd.Qb.QY.PW.OU.OR.NO.",
	Dano = ".sw.mu.is.er.bp.Ym.Vj.Sg.BFPd.8IMa.BX.EU.FR.CU.8JNY.6GQW.7D..",
	Velocidade = "..6ITf.8KVh.AMXj.COZm.EQbo.GTdq.IVfs.KXhu.KXhu.IVfs.GTdq.EQbo.COZm.AMXj.8KVh.6ITf..",
	Defesa = ".QZ.8r.8TWr.8Elr.8Elr.8EQZlr.8ELelq.9FLekq.AGMdkq.AGMcjp.CIObio.CJQZgm.ELUWel.GNcj.IQZh.KUVe.Nc.RY.",
	["Crítico"] = "UV.TW.SX.SY.RY.QZ.Pa.Ob.Gj.6u.6u.Gj.Ob.Pa.QZ.RY.SY.SX.TW.UV",
	Moeda = ".Ih.Dm.Ap.7UVs.5SYu.4Oav.3MTWdw.2JQZgx.2GOcjx.2GOcjx.2JQZgx.3MTWdw.4Oav.5SYu.7UVs.Ap.Dm.Ih.",
}

local function quadro(pai: Instance, nome: string, cor: Color3): Frame
	local f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BorderSizePixel, f.Parent = nome, cor, 0, pai
	return f
end

local function traco(alvo: GuiObject, cor: Color3, espessura: number): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode, s.Color, s.Thickness, s.Parent = Enum.ApplyStrokeMode.Border, cor, espessura, alvo
	return s
end

local function sombrear(alvo: GuiObject, base: Color3)
	local luz = Instance.new("UIGradient")
	luz.Color, luz.Rotation, luz.Parent = ColorSequence.new(Color3.new(1, 1, 1), base), 90, alvo
end

local function escrever(pai: Instance, nome: string, conteudo: string, fonte: Enum.Font, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.Font, t.TextColor3 = nome, conteudo, fonte, cor
	t.BackgroundTransparency = 1
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = pai
	return t
end

local function losango(pai: Instance, posicao: UDim2, lado: number, cor: Color3): Frame
	local l = quadro(pai, "Losango", cor)
	l.AnchorPoint, l.Position, l.Size, l.Rotation = Vector2.new(0.5, 0.5), posicao, px(lado, lado), 45
	return l
end

-- Sombra de um lado só, que some para dentro.
local function borrar(pai: Instance, rotacao: number, posicao: UDim2, tamanho: UDim2, cor: Color3, forca: number)
	local f = quadro(pai, "Sombra", cor)
	f.Position, f.Size = posicao, tamanho
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = rotacao, NumberSequence.new(1 - forca, 1), f
end
local function envelhecer(pai: Instance, cor: Color3, forca: number, largura: number)
	borrar(pai, 0, UDim2.new(), UDim2.new(0, largura, 1, 0), cor, forca)
	borrar(pai, 180, UDim2.new(1, -largura, 0, 0), UDim2.new(0, largura, 1, 0), cor, forca)
	borrar(pai, 90, UDim2.new(), UDim2.new(1, 0, 0, largura), cor, forca)
	borrar(pai, 270, UDim2.new(0, 0, 1, -largura), UDim2.new(1, 0, 0, largura), cor, forca)
end

-- Fita de tecido com o nome do painel, pregada na moldura de cima.
local function fita(caixa: Frame, conteudo: string, largura: number)
	local base = quadro(caixa, "Fita", vinho)
	base.BackgroundTransparency = 1
	base.AnchorPoint, base.Position, base.Size, base.ZIndex = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0, 7), px(largura, 34), 5
	for _, x in { 0, 1 } do
		local ponta = quadro(base, "Ponta", rgb(66, 22, 18))
		ponta.AnchorPoint, ponta.Position, ponta.Size = Vector2.new(0.5, 0), UDim2.new(x, 0, 0, 7), px(34, 30)
		traco(ponta, rgb(30, 12, 9), 1)
		losango(ponta, UDim2.new(x, if x == 0 then 7 else -7, 0.5, 0), 6, ouro)
	end
	local pano = quadro(base, "Pano", vinho)
	pano.Size, pano.ZIndex = UDim2.fromScale(1, 1), 2
	sombrear(pano, rgb(190, 170, 164))
	traco(pano, rgb(36, 14, 10), 1.5)
	for _, y in { 3, -4 } do
		local fio = quadro(pano, "Fio", ouro)
		fio.Position, fio.Size = UDim2.new(0, 0, if y > 0 then 0 else 1, y), UDim2.new(1, 0, 0, 1)
	end
	local nome = escrever(pano, "Nome", conteudo, Enum.Font.GrenzeGotisch, creme)
	nome.Size, nome.Position, nome.TextSize = UDim2.fromScale(1, 1), px(0, -1), 26
	nome.TextXAlignment = Enum.TextXAlignment.Center
	return base
end

-- Moldura das cartas: madeira, filete de ouro e cantoneiras, com ferragens e pergaminho gasto.
local sorte = Random.new(11)
local function painel(pai: Instance, nome: string): (Frame, Frame)
	local caixa = quadro(pai, nome, madeira)
	sombrear(caixa, rgb(176, 160, 150))
	traco(caixa, rgb(28, 16, 10), 2)
	local veio = quadro(caixa, "Veio", madeira)
	veio.BackgroundTransparency, veio.Position, veio.Size = 1, px(3, 3), UDim2.new(1, -6, 1, -6)
	traco(veio, rgb(112, 72, 44), 1)
	local folha = quadro(caixa, "Folha", papel)
	folha.Position, folha.Size = px(8, 8), UDim2.new(1, -16, 1, -16)
	sombrear(folha, rgb(214, 190, 158))
	traco(folha, rgb(38, 22, 14), 1.5)
	envelhecer(folha, rgb(94, 52, 24), 0.42, 26)
	for _ = 1, 22 do
		local fibra = quadro(folha, "Fibra", rgb(96, 62, 36))
		fibra.BackgroundTransparency = sorte:NextNumber(0.8, 0.92)
		fibra.Position = UDim2.fromScale(sorte:NextNumber(0.03, 0.95), sorte:NextNumber(0.03, 0.97))
		fibra.Size, fibra.Rotation = px(sorte:NextInteger(3, 9), 1), sorte:NextInteger(-12, 12)
	end
	local filete = quadro(folha, "Filete", papel)
	filete.BackgroundTransparency = 1
	filete.Position, filete.Size = px(5, 5), UDim2.new(1, -10, 1, -10)
	traco(filete, rgb(150, 104, 52), 1.5)
	for _, x in { 0, 1 } do
		-- Pino de ouro no meio de cada lado
		losango(caixa, UDim2.new(x, if x == 0 then 4 else -4, 0.5, 0), 7, ouro)
		for _, y in { 0, 1 } do
			local sx, sy = if x == 0 then 1 else -1, if y == 0 then 1 else -1
			-- Ferragem em L, com rebites
			for _, chapa in { { 40, 9 }, { 9, 40 } } do
				local f = quadro(caixa, "Ferragem", bronze)
				f.AnchorPoint, f.Position, f.Size, f.ZIndex = Vector2.new(x, y), UDim2.new(x, -sx, y, -sy), px(chapa[1], chapa[2]), 2
				sombrear(f, rgb(170, 160, 150))
				traco(f, rgb(40, 24, 16), 1)
				losango(f, UDim2.new(x, sx * (if chapa[1] > 9 then 33 else 4.5), y, sy * (if chapa[2] > 9 then 33 else 4.5)), 4, ouro)
			end
			-- Arabesco no canto do pergaminho
			local volta = losango(folha, UDim2.new(x, sx * 13, y, sy * 13), 6, rgb(150, 104, 52))
			volta.Name = "Arabesco"
			local canto = quadro(caixa, "Cantoneira", bronze)
			canto.AnchorPoint, canto.Position = Vector2.new(0.5, 0.5), UDim2.new(x, sx * 5, y, sy * 5)
			canto.Size, canto.Rotation, canto.ZIndex = px(19, 19), 45, 3
			traco(canto, rgb(40, 24, 16), 1.5)
			local cravo = quadro(canto, "Cravo", ouro)
			cravo.AnchorPoint, cravo.Position, cravo.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), px(9, 9)
			sombrear(cravo, rgb(190, 160, 130))
		end
	end
	return caixa, folha
end

-- Une os traços iguais de linhas vizinhas.
local function desenharGlifo(pai: Instance, nome: string, cor: Color3, transparencia: number, tamanho: number?): Frame
	local lado = tamanho or 0.7
	local selo = quadro(pai, "Selo", cor)
	selo.BackgroundTransparency = 1
	selo.AnchorPoint, selo.Position, selo.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(lado, lado)
	local linhas = string.split(GLIFOS[nome], ".")
	local anterior: { [string]: Frame } = {}
	for y, linha in linhas do
		local atual: { [string]: Frame } = {}
		for n = 1, #linha, 2 do
			local chave = linha:sub(n, n + 1)
			local bloco = anterior[chave]
			if bloco then
				bloco.Size += UDim2.fromScale(0, 1 / #linhas)
			else
				local de = (LETRAS:find(chave:sub(1, 1), 1, true) :: number) - 1
				local ate = (LETRAS:find(chave:sub(2, 2), 1, true) :: number) - 1
				bloco = quadro(selo, "Trama", cor)
				bloco.BackgroundTransparency = transparencia
				bloco.Position, bloco.Size = UDim2.fromScale(de / 61, (y - 1) / #linhas), UDim2.fromScale((ate - de) / 61, 1 / #linhas)
			end
			atual[chave] = bloco
		end
		anterior = atual
	end
	return selo
end

local function botaoVinho(pai: Instance, nome: string, conteudo: string): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Font, b.RichText = nome, conteudo, Enum.Font.GrenzeGotisch, true
	b.BackgroundColor3, b.TextColor3, b.BorderSizePixel = vinho, creme, 0
	local raio = Instance.new("UICorner")
	raio.CornerRadius, raio.Parent = UDim.new(0, 4), b
	local contorno = traco(b, ouro, 2)
	sombrear(b, rgb(190, 170, 164))
	local friso = quadro(b, "Friso", vinho)
	friso.BackgroundTransparency, friso.Position, friso.Size = 1, px(4, 4), UDim2.new(1, -8, 1, -8)
	traco(friso, ouro, 1).Transparency = 0.6
	b.MouseEnter:Connect(function() contorno.Color = rgb(255, 222, 150) end)
	b.MouseLeave:Connect(function() contorno.Color = ouro end)
	b.Parent = pai
	return b
end

-- Trilho escuro com enchimento. Devolve os dois.
local function barra(pai: Instance, nome: string, cor: Color3): (Frame, Frame)
	local trilho = quadro(pai, nome, rgb(48, 30, 20))
	traco(trilho, bronze, 1)
	local cheio = quadro(trilho, "Cheio", cor)
	cheio.Size = UDim2.fromScale(0, 1)
	sombrear(cheio, rgb(170, 150, 140))
	return trilho, cheio
end

-- Botão menor, de madeira com filete de ouro, para as ações do dia a dia.
local function botaoMadeira(pai: Instance, nome: string, conteudo: string): TextButton
	local b = botaoVinho(pai, nome, conteudo)
	b.BackgroundColor3 = madeira
	return b
end

-- Moldura leve, para o que fica sempre na tela.
local function moldura(pai: Instance, nome: string, fundo: Color3): (Frame, Frame)
	local caixa = quadro(pai, nome, madeira)
	sombrear(caixa, rgb(176, 160, 150))
	traco(caixa, rgb(28, 16, 10), 1.5)
	local folha = quadro(caixa, "Folha", fundo)
	folha.Position, folha.Size = px(5, 5), UDim2.new(1, -10, 1, -10)
	sombrear(folha, rgb(214, 196, 172))
	traco(folha, rgb(150, 104, 52), 1)
	envelhecer(folha, if fundo == papel then rgb(94, 52, 24) else rgb(10, 6, 4), 0.35, 12)
	for _, x in { 0, 1 } do
		for _, y in { 0, 1 } do
			local canto = losango(caixa, UDim2.new(x, if x == 0 then 3 else -3, y, if y == 0 then 3 else -3), 11, bronze)
			canto.ZIndex = 3
			traco(canto, rgb(40, 24, 16), 1)
			losango(canto, UDim2.fromScale(0.5, 0.5), 5, ouro).Rotation = 0
		end
	end
	return caixa, folha
end

-- Texto de botão com a tecla em letra simples, fácil de ler.
local function comTecla(conteudo: string, tecla: string, tamanho: number, quebra: boolean?): string
	return string.format('%s%s<font face="Merriweather" size="%d">[%s]</font>', conteudo, if quebra then "\n" else " ", tamanho, tecla)
end

-- Onda e estrelas que saem de um ponto da tela, para festejar.
local function faiscar(pai: Instance, posicao: UDim2, cor: Color3, quantas: number, longe: number)
	if GuiService.ReducedMotionEnabled then return end
	local function luz(textura: string, lado: number, tom: Color3): ImageLabel
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency, i.Image, i.ImageColor3 = 1, "rbxasset://textures/particles/" .. textura, tom
		i.AnchorPoint, i.Position, i.Size, i.ZIndex = Vector2.new(0.5, 0.5), posicao, px(lado, lado), 8
		i.Parent = pai
		return i
	end
	local saida = TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local onda = luz("explosion01_shockwave_main.dds", 30, rgb(255, 222, 150))
	TweenService:Create(onda, saida, { Size = px(longe * 2.6, longe * 2.6), ImageTransparency = 1 }):Play()
	task.delay(0.7, onda.Destroy, onda)
	for n = 1, quantas do
		local f = luz("sparkles_main.dds", math.random(18, 34), if n % 2 == 0 then rgb(255, 222, 150) else cor)
		local a, d = (n + math.random() * 0.5) / quantas * math.pi * 2, longe * (0.6 + math.random() * 0.6)
		TweenService:Create(f, saida, { Position = posicao + px(math.cos(a) * d, math.sin(a) * d), Size = px(3, 3), ImageTransparency = 1 }):Play()
		task.delay(0.7, f.Destroy, f)
	end
end

Pecas.comTecla, Pecas.faiscar = comTecla, faiscar
Pecas.glifos = GLIFOS
Pecas.quadro, Pecas.traco, Pecas.sombrear, Pecas.escrever, Pecas.losango = quadro, traco, sombrear, escrever, losango
Pecas.envelhecer, Pecas.fita, Pecas.painel, Pecas.desenharGlifo = envelhecer, fita, painel, desenharGlifo
Pecas.botaoVinho, Pecas.botaoMadeira, Pecas.barra, Pecas.moldura = botaoVinho, botaoMadeira, barra, moldura

return Pecas
