--!strict
-- Inventário: a sala das velas, o personagem no centro e painéis de pergaminho.
-- Só apresentação e pedido. O servidor decide o que cada um tem e equipa.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local rede = ReplicatedStorage:WaitForChild("Vigilia")
local equipamento = rede:WaitForChild("Equipamento") :: RemoteEvent
local vitrine = rede:WaitForChild("Vitrine")
local v, cf, rgb, px = Vector3.new, CFrame.new, Color3.fromRGB, UDim2.fromOffset
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local ABERTO = "MochilaVigiliaAberta" -- atributo lido pelas outras telas
local papel, madeira, bronze = rgb(206, 180, 136), rgb(70, 42, 27), rgb(112, 86, 58)
local ouro, tinta, vinho, creme = rgb(206, 168, 98), rgb(58, 34, 20), rgb(96, 34, 26), rgb(250, 226, 178)
local couro, tintaFraca = rgb(52, 36, 26), rgb(112, 80, 54)
local melhor, pior = rgb(38, 98, 48), rgb(156, 32, 26)
local RARIDADE: { [string]: Color3 } = {
	Inicial = rgb(150, 124, 96), Comum = rgb(86, 142, 70), Raro = rgb(56, 116, 196), ["Épico"] = rgb(152, 70, 190),
}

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

-- Espaços do personagem. "espaco" é o nome usado na ficha da peça.
local ESPACOS = {
	{ nome = "Capacete", espaco = "Capacete", glifo = "Capacete" },
	{ nome = "Peitoral", espaco = "Peitoral", glifo = "Peitoral" },
	{ nome = "Calças", espaco = "Calças", glifo = "Calças" },
	{ nome = "Botas", espaco = "Botas", glifo = "Botas" },
	{ nome = "Arma", espaco = "arma", glifo = "Espada" },
	{ nome = "Escudo", espaco = "escudo", glifo = "Escudo" },
}

local tela = Instance.new("ScreenGui")
tela.Name = "Inventario"
tela.ResetOnSpawn = false
tela.DisplayOrder = 20
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Enabled = false
-- Cobre a tela inteira, inclusive a faixa do topo, na passagem entre o mundo e a sala.
local cobertura = Instance.new("ScreenGui")
cobertura.Name = "PassagemDoInventario"
cobertura.ResetOnSpawn = false
cobertura.DisplayOrder = 21
cobertura.ScreenInsets = Enum.ScreenInsets.None
cobertura.Enabled = false
local cortina = Instance.new("Frame")
cortina.Size = UDim2.fromScale(1, 1)
cortina.BackgroundColor3 = rgb(8, 6, 5)
cortina.BorderSizePixel = 0
cortina.Parent = cobertura

-- PEÇAS DE INTERFACE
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
local function painel(nome: string): (Frame, Frame)
	local caixa = quadro(tela, nome, madeira)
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

-- Um par de botas de couro para a amostra.
local function montarBotas(): Model
	local modelo = Instance.new("Model")
	local pele, escuro = rgb(122, 74, 44), rgb(52, 34, 24)
	local function parte(tamanho: Vector3, pose: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.CFrame, b.Color, b.Material = true, tamanho, pose, cor, material
		if forma then b.Shape = forma end
		b.Parent = modelo
	end
	for _, pe in { cf(-0.62, 0, 0.1) * giro(0, 9, 0), cf(0.62, 0, -0.1) * giro(0, -9, 0) } do
		local emPe = giro(0, 0, 90)
		parte(v(1.5, 0.92, 0.92), pe * cf(0, 0.95, 0.35) * emPe, pele, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.42, 1.12, 1.12), pe * cf(0, 1.62, 0.35) * emPe, rgb(150, 98, 60), Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.14, 1.0, 1.0), pe * cf(0, 0.72, 0.35) * emPe, escuro, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.9, 0.5, 1.1), pe * cf(0, 0.1, -0.1), pele, Enum.Material.Leather)
		parte(v(0.5, 0.9, 0.9), pe * cf(0, 0.1, -0.62) * emPe, pele, Enum.Material.Leather, Enum.PartType.Cylinder)
		parte(v(0.9, 0.42, 0.5), pe * cf(0, 0.5, -0.28), pele, Enum.Material.Leather, Enum.PartType.Wedge)
		parte(v(0.98, 0.16, 1.3), pe * cf(0, -0.22, 0.12), escuro, Enum.Material.Wood)
		parte(v(0.16, 0.98, 0.98), pe * cf(0, -0.22, -0.6) * emPe, escuro, Enum.Material.Wood, Enum.PartType.Cylinder)
		parte(v(0.3, 0.3, 0.1), pe * cf(0, 0.72, -0.16), ouro, Enum.Material.Metal)
	end
	return modelo
end

-- A peça em 3D dentro de um quadro. Devolve a função que a gira.
local function retratar(pai: GuiObject, id: string): ((number) -> ())?
	local item = Catalogo.itens[id]
	local molde = if item.tipo == "Botas" then montarBotas() else vitrine:FindFirstChild(id)
	if not molde or not molde:IsA("Model") then
		desenharGlifo(pai, if GLIFOS[item.tipo] then item.tipo else "Espada", ouro, 0)
		return nil
	end
	local janela = Instance.new("ViewportFrame")
	janela.Name = "Peca"
	janela.BackgroundTransparency, janela.Size = 1, UDim2.fromScale(1, 1)
	janela.Ambient, janela.LightColor, janela.LightDirection = rgb(150, 138, 128), rgb(255, 236, 206), v(-0.6, -0.8, -1)
	local modelo = molde:Clone()
	if item.tipo ~= "Botas" then modelo:PivotTo(CFrame.identity) end
	-- Beam não aparece em ViewportFrame. A corda do arco vira uma peça fina.
	for _, corda in modelo:GetDescendants() do
		if not corda:IsA("Beam") or not corda.Attachment0 or not corda.Attachment1 then continue end
		local a, b = corda.Attachment0.WorldPosition, corda.Attachment1.WorldPosition
		local fio = Instance.new("Part")
		fio.Anchored, fio.Color, fio.Material = true, rgb(226, 212, 180), Enum.Material.SmoothPlastic
		fio.Size, fio.CFrame = v(0.06, 0.06, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b)
		fio.Parent = modelo
	end
	local caixa, tamanho = modelo:GetBoundingBox()
	local centro = modelo:GetPivot():PointToObjectSpace(caixa.Position)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	local deitada = item.espaco == "arma"
	local inclina = if deitada then -38 else 0
	local extensao = if deitada then tamanho.Y * 0.88 else math.max(tamanho.X, tamanho.Y) * 1.2
	camera.CFrame = cf(0, 0, extensao / 2 / math.tan(math.rad(10)))
	camera.Parent = janela
	janela.CurrentCamera = camera
	local frente = if item.tipo == "Escudo" then 180 elseif item.tipo == "Arco" then 90 elseif item.tipo == "Botas" then 150 else 0
	local function girar(angulo: number)
		modelo:PivotTo(giro(if item.tipo == "Botas" then 14 else 0, 0, inclina) * giro(0, frente + angulo, 0) * cf(-centro))
	end
	girar(if item.tipo == "Escudo" then 14 else 0)
	modelo.Parent = janela
	janela.Parent = pai
	return girar
end

type Celula = { botao: TextButton, miolo: Frame, borda: UIStroke, lacre: Frame, brilho: Frame, gema: Frame, id: string? }
local function celula(pai: Instance, nome: string): Celula
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.BackgroundColor3, b.BorderSizePixel = nome, "", couro, 0
	b.AutoButtonColor = false
	sombrear(b, rgb(150, 140, 132))
	local borda = traco(b, bronze, 1.5)
	-- Fundo cavado, com um losango gravado e a luz da raridade subindo de baixo
	envelhecer(b, rgb(10, 6, 4), 0.6, 9)
	local brilho = quadro(b, "Raridade", rgb(255, 255, 255))
	brilho.Position, brilho.Size, brilho.Visible = UDim2.fromScale(0, 0.35), UDim2.fromScale(1, 0.65), false
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = 270, NumberSequence.new(0.35, 1), brilho
	local gravado = quadro(b, "Gravado", couro)
	gravado.BackgroundTransparency, gravado.AnchorPoint, gravado.Rotation = 1, Vector2.new(0.5, 0.5), 45
	gravado.Position, gravado.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.3, 0.3)
	traco(gravado, bronze, 1).Transparency = 0.55
	local miolo = quadro(b, "Miolo", couro)
	miolo.BackgroundTransparency, miolo.Size, miolo.ZIndex = 1, UDim2.fromScale(1, 1), 2
	local friso = quadro(b, "Friso", couro)
	friso.BackgroundTransparency, friso.Position, friso.Size, friso.ZIndex = 1, px(3, 3), UDim2.new(1, -6, 1, -6), 2
	traco(friso, ouro, 1).Transparency = 0.72
	local gema = losango(b, UDim2.new(0.5, 0, 1, 0), 7, ouro)
	gema.Name, gema.Visible, gema.ZIndex = "Gema", false, 3
	traco(gema, rgb(28, 16, 10), 1)
	-- Lacre de cera: marca o que está em uso.
	local lacre = quadro(b, "EmUso", rgb(166, 34, 30))
	lacre.AnchorPoint, lacre.Position, lacre.Size = Vector2.new(0.5, 0.5), UDim2.new(1, -9, 0, 9), px(15, 15)
	lacre.Visible, lacre.ZIndex = false, 3
	local redondo = Instance.new("UICorner")
	redondo.CornerRadius, redondo.Parent = UDim.new(1, 0), lacre
	sombrear(lacre, rgb(150, 120, 120))
	traco(lacre, rgb(84, 14, 12), 1)
	losango(lacre, UDim2.fromScale(0.5, 0.5), 5, rgb(236, 176, 120))
	-- A célula cresce um pouco sob o mouse ou o controle.
	local escala = Instance.new("UIScale")
	escala.Parent = b
	local c: Celula = { botao = b, miolo = miolo, borda = borda, lacre = lacre, brilho = brilho, gema = gema }
	local function apontar(sobre: boolean)
		b.ZIndex = if sobre then 2 else 1
		TweenService:Create(escala, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = if sobre and c.id then 1.06 else 1 }):Play()
	end
	b.MouseEnter:Connect(function() apontar(true) end)
	b.MouseLeave:Connect(function() apontar(false) end)
	b.SelectionGained:Connect(function() apontar(true) end)
	b.SelectionLost:Connect(function() apontar(false) end)
	b.Parent = pai
	return c
end

local function botaoVinho(pai: Instance, nome: string, conteudo: string): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Font = nome, conteudo, Enum.Font.GrenzeGotisch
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

-- PAINÉIS
local caixaEquipe, folhaEquipe = painel("Equipamentos")
local caixaStatus, folhaStatus = painel("Status")
local caixaItens, folhaItens = painel("Itens")

local fitas = { fita(caixaEquipe, "Equipamento", 158), fita(caixaStatus, "Atributos", 138), fita(caixaItens, "Seus itens", 158) }

local titulo = escrever(tela, "Titulo", "Inventário", Enum.Font.GrenzeGotisch, rgb(243, 214, 158))
titulo.TextXAlignment, titulo.AnchorPoint = Enum.TextXAlignment.Center, Vector2.new(0.5, 0)
do
	local contorno = Instance.new("UIStroke")
	contorno.Color, contorno.Thickness, contorno.Transparency, contorno.Parent = rgb(20, 10, 6), 2, 0.35, titulo
end
-- Filetes que nascem do título para os dois lados
local floreios: { Frame } = {}
for _, lado in { -1, 1 } do
	local f = quadro(tela, "Floreio", ouro)
	f.AnchorPoint = Vector2.new(if lado < 0 then 1 else 0, 0.5)
	local fade = Instance.new("UIGradient")
	fade.Transparency, fade.Rotation, fade.Parent = NumberSequence.new(0, 1), if lado < 0 then 180 else 0, f
	local raiz = if lado < 0 then 1 else 0
	losango(f, UDim2.new(raiz, 0, 0.5, 0), 9, ouro)
	losango(f, UDim2.new(raiz, lado * 14, 0.5, 0), 5, ouro)
	table.insert(floreios, f)
end
-- Placa com o nome do jogador, presa ao pedestal
local placa = quadro(tela, "Placa", madeira)
placa.AnchorPoint = Vector2.new(0.5, 1)
sombrear(placa, rgb(170, 150, 140))
traco(placa, ouro, 1.5)
for _, x in { 0, 1 } do
	local pino = losango(placa, UDim2.fromScale(x, 0.5), 13, bronze)
	traco(pino, rgb(40, 24, 16), 1)
	losango(pino, UDim2.fromScale(0.5, 0.5), 6, ouro).Rotation = 0
end
local nomeJogador = escrever(placa, "Nome", jogador.DisplayName, Enum.Font.GrenzeGotisch, creme)
local oficio = escrever(placa, "Oficio", "", Enum.Font.Garamond, rgb(206, 176, 126))
for _, texto in { nomeJogador, oficio } do
	texto.TextXAlignment, texto.TextTruncate = Enum.TextXAlignment.Center, Enum.TextTruncate.AtEnd
end

local espacos: { Celula } = {}
local rotulos: { TextLabel } = {}
for n, dados in ESPACOS do
	local c = celula(folhaEquipe, dados.nome)
	c.botao.SelectionOrder = n
	espacos[n] = c
	local r = escrever(folhaEquipe, "Rotulo", dados.nome, Enum.Font.Garamond, tinta)
	r.TextXAlignment = Enum.TextXAlignment.Center
	rotulos[n] = r
end

-- Medalhão do nível e barra de experiência
local medalha = losango(folhaStatus, UDim2.new(), 34, vinho)
medalha.Name = "Medalhao"
sombrear(medalha, rgb(180, 160, 160))
traco(medalha, ouro, 2)
do
	local dentro = quadro(medalha, "Friso", vinho)
	dentro.BackgroundTransparency, dentro.Position, dentro.Size = 1, px(3, 3), UDim2.new(1, -6, 1, -6)
	traco(dentro, ouro, 1).Transparency = 0.55
end
local nivel = escrever(folhaStatus, "Nivel", "1", Enum.Font.GrenzeGotisch, creme)
nivel.TextXAlignment, nivel.ZIndex = Enum.TextXAlignment.Center, 3
local nomeNivel = escrever(folhaStatus, "NomeNivel", "Nível", Enum.Font.GrenzeGotisch, tinta)
local xp = escrever(folhaStatus, "XP", "", Enum.Font.Merriweather, tintaFraca)
xp.TextXAlignment = Enum.TextXAlignment.Right
local function barra(cor: Color3): (Frame, Frame)
	local trilho = quadro(folhaStatus, "Barra", rgb(48, 30, 20))
	traco(trilho, bronze, 1)
	local cheio = quadro(trilho, "Cheio", cor)
	cheio.Size = UDim2.fromScale(0, 1)
	sombrear(cheio, rgb(170, 150, 140))
	return trilho, cheio
end
local trilhoXP, cheioXP = barra(rgb(214, 164, 72))

local STATUS = { "Vida", "Fôlego", "Dano", "Velocidade", "Defesa", "Crítico" }
local CORES: { [string]: Color3 } = {
	Vida = rgb(150, 36, 30), ["Fôlego"] = rgb(46, 98, 66), Dano = rgb(74, 62, 56),
	Velocidade = rgb(52, 84, 112), Defesa = rgb(112, 76, 36), ["Crítico"] = rgb(168, 112, 28),
}
local linhasStatus: { [string]: { icone: Frame, nome: TextLabel, valor: TextLabel, risco: Frame } } = {}
for _, nome in STATUS do
	local icone = quadro(folhaStatus, "Icone", papel)
	icone.BackgroundTransparency = 1
	desenharGlifo(icone, nome, CORES[nome], 0, 1)
	local rotulo = escrever(folhaStatus, nome, nome, Enum.Font.Garamond, tinta)
	local valor = escrever(folhaStatus, "Valor", "", Enum.Font.Merriweather, tinta)
	valor.TextXAlignment = Enum.TextXAlignment.Right
	local risco = quadro(folhaStatus, "Risco", bronze)
	risco.BackgroundTransparency = 0.55
	linhasStatus[nome] = { icone = icone, nome = rotulo, valor = valor, risco = risco }
end

local cabecalho = escrever(folhaItens, "Cabecalho", "Seus itens", Enum.Font.GrenzeGotisch, tinta)
local bolsa = escrever(folhaItens, "Moedas", "", Enum.Font.Merriweather, tintaFraca)
bolsa.TextXAlignment = Enum.TextXAlignment.Right
local moeda = quadro(folhaItens, "Moeda", papel)
moeda.BackgroundTransparency = 1
desenharGlifo(moeda, "Moeda", rgb(158, 106, 32), 0, 1)
local grade = Instance.new("ScrollingFrame")
grade.Name = "Grade"
grade.BackgroundTransparency, grade.BorderSizePixel = 1, 0
grade.CanvasSize, grade.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.Y
grade.ScrollingDirection, grade.ScrollBarThickness, grade.ScrollBarImageColor3 = Enum.ScrollingDirection.Y, 5, madeira
grade.Parent = folhaItens
local malha = Instance.new("UIGridLayout")
malha.SortOrder, malha.Parent = Enum.SortOrder.LayoutOrder, grade
do
	local margem = Instance.new("UIPadding")
	margem.PaddingLeft, margem.PaddingTop, margem.PaddingBottom, margem.Parent = UDim.new(0, 2), UDim.new(0, 2), UDim.new(0, 2), grade
end
local TOTAL = 20
local celulas: { Celula } = {}
for n = 1, TOTAL do
	local c = celula(grade, "Celula" .. n)
	c.botao.LayoutOrder, c.botao.SelectionOrder = n, 10 + n
	celulas[n] = c
end

local detalhe = quadro(folhaItens, "Detalhe", rgb(186, 156, 112))
sombrear(detalhe, rgb(224, 206, 182))
traco(detalhe, bronze, 1.5)
envelhecer(detalhe, rgb(94, 52, 24), 0.3, 14)
for _, x in { 0, 1 } do
	for _, y in { 0, 1 } do losango(detalhe, UDim2.fromScale(x, y), 8, bronze).ZIndex = 2 end
end
local amostra = quadro(detalhe, "Amostra", couro)
sombrear(amostra, rgb(150, 140, 132))
traco(amostra, ouro, 2)
envelhecer(amostra, rgb(10, 6, 4), 0.6, 14)
local halo = quadro(amostra, "Halo", rgb(255, 255, 255))
halo.Position, halo.Size = UDim2.fromScale(0, 0.3), UDim2.fromScale(1, 0.7)
do
	local fade = Instance.new("UIGradient")
	fade.Rotation, fade.Transparency, fade.Parent = 270, NumberSequence.new(0.35, 1), halo
end
local nomeItem = escrever(detalhe, "Nome", "", Enum.Font.GrenzeGotisch, tinta)
nomeItem.TextTruncate = Enum.TextTruncate.AtEnd
local tipoItem = escrever(detalhe, "Tipo", "", Enum.Font.Merriweather, tintaFraca)
local gemaItem = losango(detalhe, UDim2.new(), 8, ouro)
gemaItem.Name = "Gema"
traco(gemaItem, rgb(40, 24, 16), 1)
local frase = escrever(detalhe, "Frase", "", Enum.Font.Garamond, rgb(84, 52, 32))
frase.TextWrapped, frase.TextYAlignment = true, Enum.TextYAlignment.Center
local linhasItem: { { nome: TextLabel, valor: TextLabel } } = {}
for n = 1, 3 do
	local valor = escrever(detalhe, "Valor" .. n, "", Enum.Font.Merriweather, tinta)
	valor.RichText, valor.TextXAlignment = true, Enum.TextXAlignment.Right
	linhasItem[n] = { nome = escrever(detalhe, "Linha" .. n, "", Enum.Font.Garamond, tinta), valor = valor }
end
local aviso = escrever(detalhe, "Aviso", "", Enum.Font.Garamond, pior)
aviso.TextWrapped = true
local acao = botaoVinho(detalhe, "Acao", "Equipar")
acao.SelectionOrder = 60
local fechar = botaoVinho(tela, "Fechar", "×")
fechar.Font = Enum.Font.GothamBold
fechar.SelectionOrder, fechar.ZIndex = 61, 4
local centro = Instance.new("TextButton")
centro.Name, centro.Text, centro.BackgroundTransparency, centro.Selectable = "Girar", "", 1, false
centro.AutoButtonColor, centro.ZIndex = false, 0
centro.Parent = tela
local dica = escrever(tela, "Dica", "Arraste para girar", Enum.Font.Garamond, rgb(214, 186, 140))
dica.TextXAlignment, dica.AnchorPoint = Enum.TextXAlignment.Center, Vector2.new(0.5, 1)

-- DISPOSIÇÃO: computador, celular deitado e celular em pé
local regiao = Rect.new(0, 0, 1, 1)
local function por(o: GuiObject, x: number, y: number, l: number, a: number)
	o.Position, o.Size = px(math.round(x), math.round(y)), px(math.round(l), math.round(a))
end

local chegadas: { Tween } = {}
local function arrumar()
	for _, t in chegadas do t:Cancel() end
	table.clear(chegadas)
	local tam = tela.AbsoluteSize
	if tam.X < 10 or tam.Y < 10 then return end
	local emPe = tam.Y > tam.X
	local L, A = tam.X, tam.Y
	local compacto = emPe or A < 520
	local deitado = compacto and not emPe
	local margem = if compacto then 8 else 18
	local borda = 14 -- moldura e filete dentro da folha
	local cimo = if compacto then borda else 26 -- espaço da fita
	for _, f in fitas do f.Visible = not compacto end

	-- Equipamento
	local colunas = if emPe then 1 elseif deitado then 3 else 2
	local filas = #ESPACOS / colunas
	local lado = math.floor(if emPe then math.clamp((A * 0.5 - 70) / 6, 38, 58) elseif deitado then 44 else math.clamp(A * 0.113, 54, 88))
	local vao = if compacto then 5 else 8
	local rotulo = if compacto then 0 else 20
	local larguraEquipe = colunas * lado + (colunas - 1) * vao + borda * 2 + 16
	if not compacto then larguraEquipe = math.max(larguraEquipe, 236) end
	local alturaEquipe = filas * (lado + rotulo) + (filas - 1) * vao + cimo + borda + 16

	-- Atributos
	local linha = math.floor(if deitado then math.clamp((A - alturaEquipe - 94) / 6, 13, 18) elseif emPe then 19 else math.clamp(A * 0.034, 20, 27))
	local alturaNivel = if deitado then 28 elseif emPe then 40 else 48
	local alturaStatus = alturaNivel + #STATUS * linha + cimo + borda + 14
	local folga = if deitado then 6 else 20
	local sobra = larguraEquipe - 16 - colunas * lado - (colunas - 1) * vao
	local topo = if emPe then 50 else math.max(margem, (A - alturaEquipe - alturaStatus - folga) / 2 + (if compacto then 0 else 5))
	por(caixaEquipe, margem, topo, larguraEquipe, alturaEquipe)
	for n, c in espacos do
		local coluna, fila = (n - 1) % colunas, (n - 1) // colunas
		local x, y = sobra / 2 + coluna * (lado + vao), cimo + fila * (lado + rotulo + vao)
		por(c.botao, x, y, lado, lado)
		por(rotulos[n], x - 6, y + lado + 3, lado + 12, 18)
		rotulos[n].TextSize, rotulos[n].Visible = 18, not compacto
	end

	local larguraStatus = if emPe then 142 else larguraEquipe
	if emPe then
		por(caixaStatus, L - margem - larguraStatus, topo, larguraStatus, alturaStatus)
	else
		por(caixaStatus, margem, topo + alturaEquipe + folga, larguraStatus, alturaStatus)
	end
	local dentroStatus = larguraStatus - 16 - borda * 2
	local gema = if deitado then 17 elseif emPe then 21 else 29
	local meia = gema * 0.71 + 2
	local meioY = cimo + alturaNivel / 2 - 3
	medalha.Position, medalha.Size = px(borda + meia, meioY), px(gema, gema)
	por(nivel, borda, meioY - 16, meia * 2, 32)
	nivel.TextSize = if deitado then 18 elseif emPe then 22 else 32
	local xBarra, larguraBarra = borda + meia * 2 + 8, dentroStatus - meia * 2 - 8
	por(nomeNivel, xBarra, meioY - (if deitado then 13 else 17), larguraBarra, if deitado then 14 else 18)
	por(xp, xBarra, meioY - (if deitado then 13 else 17), larguraBarra, if deitado then 14 else 18)
	nomeNivel.TextSize, xp.TextSize = if compacto then 15 else 24, if compacto then 9 else 12
	nomeNivel.Visible = not emPe
	por(trilhoXP, xBarra, meioY + 5, larguraBarra, if compacto then 5 else 8)
	for n, nome in STATUS do
		local s = linhasStatus[nome]
		local y = cimo + alturaNivel + (n - 1) * linha
		local icone = if compacto then 11 else 16
		por(s.icone, borda + 1, y + (linha - icone) / 2, icone, icone)
		por(s.nome, borda + icone + 7, y, dentroStatus, linha)
		por(s.valor, borda, y, dentroStatus, linha)
		por(s.risco, borda, y + linha - 1, dentroStatus, 1)
		s.risco.Visible = n < #STATUS
		s.nome.TextSize, s.valor.TextSize = if compacto then 14 else math.min(22, linha * 0.86), if compacto then 10 else math.clamp(linha * 0.6, 12, 16)
	end

	-- Itens
	local larguraItens = if emPe then L - margem * 2 else math.clamp(L * 0.33, 272, 440)
	local topoItens = if emPe then math.max(topo + alturaEquipe + 8, A * 0.54) else margem
	local alturaItens = if emPe then A - topoItens - margem else math.min(A - margem * 2, 720)
	local dentro = larguraItens - 16 - borda * 2
	local cabeca = if compacto then 22 else 28
	local moedaLado = if compacto then 12 else 17
	por(cabecalho, borda, cimo - 4, dentro * 0.6, cabeca)
	local fimMoedas = dentro - (if compacto then 30 else 28)
	por(bolsa, borda, cimo - 4, fimMoedas - moedaLado - 6, cabeca)
	por(moeda, borda + fimMoedas - moedaLado, cimo - 4 + (cabeca - moedaLado) / 2, moedaLado, moedaLado)
	cabecalho.TextSize, bolsa.TextSize = if compacto then 18 else 22, if compacto then 12 else 15
	local alturaDetalhe = if compacto then 116 else 212
	local porFila = if dentro > 300 then 5 else 4
	local passo = if compacto then 6 else 9
	local quadradinho = math.floor((dentro - 14 - passo * (porFila - 1)) / porFila)
	local livre = alturaItens - 16 - cimo - borda - cabeca - alturaDetalhe - 12
	local alturaGrade = math.min(livre, TOTAL / porFila * (quadradinho + passo) - passo + 10)
	alturaItens -= livre - alturaGrade
	if not emPe then topoItens = (A - alturaItens) / 2 + (if compacto then 0 else 5) end
	por(caixaItens, L - margem - larguraItens, topoItens, larguraItens, alturaItens)
	por(grade, borda, cimo + cabeca, dentro, alturaGrade)
	malha.CellSize, malha.CellPadding = px(quadradinho, quadradinho), px(passo, passo)
	por(detalhe, borda, cimo + cabeca + alturaGrade + 8, dentro, alturaDetalhe)

	-- Ficha da peça escolhida. No celular o botão fica debaixo da amostra.
	local foto = if compacto then 66 else 112
	local coluna = if compacto then 78 else foto
	por(amostra, 9 + (coluna - foto) / 2, 9, foto, foto)
	local recuoTexto = if compacto then 18 else 21
	local x, util = coluna + recuoTexto, dentro - coluna - recuoTexto - 9
	por(nomeItem, x, 4, util, if compacto then 20 else 32)
	por(tipoItem, x + 15, if compacto then 24 else 37, util - 15, if compacto then 13 else 18)
	gemaItem.Position = px(x + 5, if compacto then 30 else 46)
	nomeItem.TextSize, tipoItem.TextSize = if compacto then 20 else 30, if compacto then 11 else 13
	local alto = if compacto then 15 else 22
	for n, l in linhasItem do
		local y = (if compacto then 40 else 59) + (n - 1) * alto
		por(l.nome, x, y, util, alto)
		por(l.valor, x, y, util, alto)
		l.nome.TextSize, l.valor.TextSize = if compacto then 15 else 21, if compacto then 11 else 14
	end
	frase.Visible, frase.TextSize = not compacto, 19
	por(frase, 10, foto + 13, dentro - 20, 24)
	local botaoAlto = if compacto then 30 else 44
	local larguraAcao = if compacto then coluna else 164
	por(acao, if compacto then 9 else dentro - larguraAcao - 9, alturaDetalhe - botaoAlto - (if compacto then 6 else 9), larguraAcao, botaoAlto)
	acao.TextSize = if compacto then 20 else 29
	if compacto then
		por(aviso, x, 86, util, 26)
	else
		por(aviso, 10, alturaDetalhe - botaoAlto - 9, dentro - larguraAcao - 28, botaoAlto)
	end
	aviso.TextSize = if compacto then 13 else 19

	por(fechar, L - margem - 38, topoItens - 2, 40, 40)
	fechar.TextSize = 28

	local esquerda = margem + larguraEquipe
	local direita = if emPe then L - margem - larguraStatus else L - margem - larguraItens
	local chao = if emPe then topoItens else A
	local meio = (esquerda + direita) / 2
	regiao = Rect.new(esquerda, if compacto then 34 else 74, direita, chao - (if deitado then 44 elseif emPe then 52 else 78))
	por(centro, esquerda, 0, direita - esquerda, chao)
	titulo.TextSize = if emPe then 40 elseif compacto then 32 else 64
	titulo.Position, titulo.Size = px(if emPe then L / 2 else meio, if compacto then 2 else 8), px(if emPe then L else direita - esquerda, if compacto then 36 else 62)
	for n, f in floreios do
		local desvio = titulo.TextSize * 2.15 + 22
		local comprimento = math.min(170, (if emPe then L else direita - esquerda) / 2 - desvio - 10)
		f.Visible = comprimento > 24
		f.Position = px((if emPe then L / 2 else meio) + (if n == 1 then -desvio else desvio), if compacto then 22 else 42)
		f.Size = px(comprimento, 2)
	end
	local larguraPlaca = math.min(if compacto then 128 else 250, direita - esquerda - 20)
	placa.Position, placa.Size = px(meio, chao - (if compacto then 17 else 26)), px(larguraPlaca, if compacto then 24 else 48)
	por(nomeJogador, 8, if compacto then 0 else 1, larguraPlaca - 16, if compacto then 23 else 28)
	por(oficio, 8, 27, larguraPlaca - 16, 18)
	nomeJogador.TextSize, oficio.TextSize, oficio.Visible = if compacto then 18 else 28, 17, not compacto
	dica.Position, dica.Size = px(meio, chao - 1), px(direita - esquerda, if compacto then 15 else 22)
	dica.TextSize = if compacto then 13 else 18
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

-- DADOS
local selecionado: string? = nil
local girarAmostra: ((number) -> ())? = nil
local ordem: { string } = {}
for id in Catalogo.itens do table.insert(ordem, id) end
table.sort(ordem, function(a, b) return Catalogo.itens[a].ordem < Catalogo.itens[b].ordem end)

local function numero(nome: string): number
	local valor = jogador:GetAttribute(nome)
	return if typeof(valor) == "number" then valor else 0
end

local OFICIOS: { [string]: string } = { Espada = "Caminho da espada", Arco = "Caminho do arco", Machado = "Caminho do machado" }
local function noEspaco(espaco: string): string?
	if espaco == "arma" then return jogador:GetAttribute("ArmaItem") :: string? end
	if espaco == "escudo" then return jogador:GetAttribute("EscudoItem") :: string? end
	if espaco == "Botas" and jogador:GetAttribute("BotasEquipadas") == true then return "botas_couro" end
	return nil
end

local function limpar(pai: Instance)
	for _, filho in pai:GetChildren() do
		if filho:IsA("ViewportFrame") or filho.Name == "Selo" then filho:Destroy() end
	end
end

-- Refaz o conteúdo da célula só quando a peça muda.
local function preencher(c: Celula, id: string?, vazio: string?)
	local chave = id or "-"
	if c.botao:GetAttribute("Peca") ~= chave then
		c.botao:SetAttribute("Peca", chave)
		limpar(c.miolo)
		if id then retratar(c.miolo, id) elseif vazio then desenharGlifo(c.miolo, vazio, rgb(150, 112, 72), 0.4) end
	end
	c.id = id
	local raridade = if id then Catalogo.itens[id].raridade else nil
	c.brilho.Visible, c.gema.Visible = id ~= nil, id ~= nil
	if raridade then c.brilho.BackgroundColor3, c.gema.BackgroundColor3 = RARIDADE[raridade], RARIDADE[raridade] end
	local gravado = c.botao:FindFirstChild("Gravado") :: Frame
	gravado.Visible = id == nil and vazio == nil
	local escolhida = id ~= nil and id == selecionado
	c.borda.Color, c.borda.Thickness = if escolhida then rgb(255, 214, 128) else bronze, if escolhida then 3 else 1.5
end

local function comparar(novo: number, atual: number?): string
	if not atual or math.abs(novo - atual) < 0.05 then return "" end
	local cor = if novo > atual then melhor else pior
	return string.format(' <font color="#%s">(%s%s)</font>', cor:ToHex(), if novo > atual then "+" else "−", Catalogo.numero(math.abs(novo - atual)))
end

local function mostrarFicha()
	local id = selecionado
	for _, l in linhasItem do l.nome.Text, l.valor.Text = "", "" end
	aviso.Text, frase.Text = "", ""
	halo.Visible, gemaItem.Visible = id ~= nil, id ~= nil
	acao.Visible = id ~= nil
	if amostra:GetAttribute("Peca") ~= (id or "-") then
		amostra:SetAttribute("Peca", id or "-")
		limpar(amostra)
		girarAmostra = if id then retratar(amostra, id) else nil
	end
	if not id then
		nomeItem.Text, tipoItem.Text = "Nenhuma peça", "Toque em um item"
		return
	end
	local item = Catalogo.itens[id]
	nomeItem.Text = item.nome
	tipoItem.Text = item.raridade .. (if item.nivel then "  ·  nível " .. item.nivel else "")
	frase.Text = item.texto or ""
	halo.BackgroundColor3, gemaItem.BackgroundColor3 = RARIDADE[item.raridade], RARIDADE[item.raridade]
	local usado = noEspaco(item.espaco)
	local emUso = usado == id
	local function linha(n: number, nome: string, valor: string)
		linhasItem[n].nome.Text, linhasItem[n].valor.Text = nome, valor
	end
	local status = Catalogo.status(id)
	if status then
		local atual = if usado and not emUso then Catalogo.status(usado) else nil
		linha(1, "Dano", Catalogo.numero(status.dano) .. comparar(status.dano, atual and atual.dano))
		linha(2, "Velocidade", Catalogo.numero(status.velocidade) .. " /s" .. comparar(status.velocidade, atual and atual.velocidade))
		linha(3, "Alcance", if status.alcance > 10 then "Longe" else "Perto")
	elseif item.bloqueio then
		linha(1, "Na guarda", string.format("segura %d%%", math.round(item.bloqueio * 100)))
	elseif item.espaco == "Botas" then
		linha(1, "Defesa", "+" .. numero("DefesaBotas"))
	end
	local arma = noEspaco("arma")
	local comArco = arma ~= nil and Catalogo.itens[arma].tipo == "Arco"
	local preso = false
	if item.espaco == "escudo" and comArco then
		aviso.Text, preso = "O arco ocupa as duas mãos", true
	elseif item.tipo == "Arco" and not emUso and noEspaco("escudo") then
		aviso.Text = "Vai guardar o escudo"
	end
	if emUso and item.espaco == "arma" then preso = true end
	acao.Text = if emUso and item.espaco == "arma" then "Em uso" elseif emUso then "Retirar" else "Equipar"
	acao.Interactable = not preso
	acao.BackgroundColor3 = if preso then rgb(92, 72, 56) else vinho
	acao.TextTransparency = if preso then 0.35 else 0
end

local function atualizar()
	if not tela.Enabled then return end
	local possui: { [string]: boolean } = {}
	for _, id in string.split((jogador:GetAttribute("Itens") :: string?) or "", ",") do possui[id] = true end
	if selecionado and not possui[selecionado] then selecionado = nil end
	local n = 0
	for _, id in ordem do
		if not possui[id] or n >= TOTAL then continue end
		n += 1
		preencher(celulas[n], id)
		celulas[n].lacre.Visible = noEspaco(Catalogo.itens[id].espaco) == id
	end
	for vazia = n + 1, TOTAL do
		preencher(celulas[vazia], nil)
		celulas[vazia].lacre.Visible = false
	end
	for i, dados in ESPACOS do preencher(espacos[i], noEspaco(dados.espaco), dados.glifo) end

	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local arma = noEspaco("arma")
	local status = arma and Catalogo.status(arma)
	local ganho, faixa = numero("XP") - numero("XPInicioNivel"), numero("XPProximoNivel") - numero("XPInicioNivel")
	local valores = {
		Vida = if humanoide then string.format("%d / %d", math.ceil(humanoide.Health), math.ceil(humanoide.MaxHealth)) else "",
		["Fôlego"] = tostring(100 + numero("FolegoExtra")),
		-- Mesma conta do servidor: a arma e a porcentagem de Força e habilidades.
		Dano = if status then Catalogo.numero(status.dano * (1 + numero("DanoExtra") / 100)) else "0",
		Velocidade = if status then Catalogo.numero(status.velocidade) .. " /s" else "0",
		Defesa = tostring(numero("Defesa")),
		["Crítico"] = numero("CriticoExtra") .. "%",
	}
	for nome, texto in valores do linhasStatus[nome].valor.Text = texto end
	bolsa.Text = tostring(numero("Moedas"))
	cabecalho.Text = string.format("%d de %d espaços", n, TOTAL)
	nivel.Text, xp.Text = tostring(numero("Nivel")), string.format("%d / %d XP", ganho, faixa)
	cheioXP.Size = UDim2.fromScale(if faixa > 0 then math.clamp(ganho / faixa, 0, 1) else 1, 1)
	oficio.Text = if arma then OFICIOS[Catalogo.itens[arma].tipo] or "" else "Desarmado"
	mostrarFicha()
end

-- CENA
local cena: Model? = nil
local origem = Sala.ORIGEM
local ALTURA_DA_SALA = 110 -- acima do jogador
local boneco: Model? = nil
local som: ((string) -> ())? = nil
local pares: { { de: BasePart, para: BasePart } } = {}
local TOPO = -3.1 -- altura do pedestal
local angulo, alvoAngulo = 0, 0
local vestirApos = math.huge

-- Faíscas de ouro quando uma peça entra ou sai.
local faisca: ParticleEmitter? = nil
local chamas: { { luz: PointLight, forca: number, fase: number } } = {}

-- Uma peça da vitrine pendurada na parede.
local function pendurar(pai: Instance, id: string, tamanho: number, pose: CFrame)
	local molde = vitrine:FindFirstChild(id)
	if not molde or not molde:IsA("Model") then return end
	local m = molde:Clone()
	m:PivotTo(CFrame.identity)
	m:ScaleTo(tamanho)
	local caixa = m:GetBoundingBox()
	local meio = m:GetPivot():PointToObjectSpace(caixa.Position)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.CastShadow = false end
	end
	m:PivotTo(Sala.ORIGEM * pose * cf(-meio))
	m.Parent = pai
end

local function criarCena(): Model
	local nova = Instance.new("Model")
	nova.Name = "Sala do inventário"
	nova.WorldPivot = Sala.ORIGEM
	Sala.montar(nova, {})
	som = Sala.sonoplastia(nova)
	local peca, pedra = Sala.peca, rgb(74, 68, 64)
	local deitado = giro(0, 0, 90)
	peca(nova, "Pedestal", v(0.45, 5, 5), cf(0, TOPO - 0.225, 0) * deitado, pedra, Enum.Material.Slate, Enum.PartType.Cylinder)
	peca(nova, "Aro", v(0.16, 5.12, 5.12), cf(0, TOPO - 0.24, 0) * deitado, ouro, Enum.Material.Metal, Enum.PartType.Cylinder)
	peca(nova, "Pedestal", v(8, 4.3, 4.3), cf(0, TOPO - 4.4, 0) * deitado, rgb(52, 48, 47), Enum.Material.Slate, Enum.PartType.Cylinder)
	-- Estandarte com a rosa dos ventos da Vigília
	local pano = rgb(52, 17, 17)
	peca(nova, "Estandarte", v(5.6, 10.6, 0.12), cf(0, 1.4, -5.6), pano, Enum.Material.Fabric)
	peca(nova, "Ponta", v(3.96, 3.96, 0.12), cf(0, -3.9, -5.605) * giro(0, 0, 45), pano, Enum.Material.Fabric)
	peca(nova, "Haste", v(7, 0.24, 0.24), cf(0, 6.75, -5.5), bronze, Enum.Material.Metal, Enum.PartType.Cylinder)
	for _, x in { -2.55, 2.55 } do peca(nova, "Debrum", v(0.12, 10.6, 0.05), cf(x, 1.4, -5.52), ouro, Enum.Material.Metal) end
	for n = 0, 3 do
		local eixo = cf(0, 1.25, -5.5) * giro(0, 0, n * 90)
		peca(nova, "Agulha", v(0.12, 1.6, 0.05), eixo * cf(0, 0.8, 0), ouro, Enum.Material.Metal)
		peca(nova, "Agulha", v(0.42, 0.42, 0.05), eixo * cf(0, 1.78, 0) * giro(0, 0, 45), ouro, Enum.Material.Metal)
	end
	-- Bordado: anel em volta da rosa e losangos na barra do estandarte
	for n = 0, 23 do
		local volta = cf(0, 1.25, -5.5) * giro(0, 0, n * 15)
		peca(nova, "Bordado", v(0.47, 0.09, 0.05), volta * cf(0, 1.75, 0), ouro, Enum.Material.Metal)
		if n % 6 == 3 then peca(nova, "Agulha", v(0.09, 0.95, 0.05), volta * cf(0, 0.55, 0), ouro, Enum.Material.Metal) end
	end
	for _, x in { -2.2, 2.2 } do
		for y = -3, 6 do peca(nova, "Bordado", v(0.16, 0.16, 0.05), cf(x, y - 0.1, -5.52) * giro(0, 0, 45), ouro, Enum.Material.Metal) end
	end
	-- Paredes: espadas cruzadas sob o escudo e, do outro lado, arcos cruzados
	for _, x in { -6, 6 } do
		peca(nova, "Tabua", v(0.22, 3.5, 3.5), cf(x, 1.5, -5.95) * giro(0, 90, 0), rgb(44, 28, 20), Enum.Material.Wood, Enum.PartType.Cylinder)
		peca(nova, "Aro da tabua", v(0.16, 3.75, 3.75), cf(x, 1.5, -5.98) * giro(0, 90, 0), bronze, Enum.Material.Metal, Enum.PartType.Cylinder)
	end
	for _, lado in { -1, 1 } do
		pendurar(nova, "espada_enferrujada", 0.95, cf(-6, 1.5, -5.6 + lado * 0.05) * giro(0, 0, lado * 48))
		pendurar(nova, "arco_madeira", 0.8, cf(6, 1.5, -5.6 + lado * 0.05) * giro(0, 0, lado * 42) * giro(0, 90, 0))
	end
	pendurar(nova, "escudo_velho", 0.85, cf(-6, 1.5, -5.2) * giro(0, 180, 0))
	-- Mesa: livros à esquerda, arca de moedas à direita
	for n, livro in { { rgb(74, 24, 22), 4 }, { rgb(30, 54, 50), -9 }, { rgb(82, 58, 30), 13 } } do
		local pose = cf(-4.1, -5.12 + n * 0.3, -3) * giro(0, livro[2] :: number, 0)
		peca(nova, "Livro", v(1.5, 0.28, 1.05), pose, livro[1] :: Color3, Enum.Material.Leather)
		peca(nova, "Folhas", v(1.42, 0.2, 0.06), pose * cf(0, 0, 0.52), rgb(196, 176, 134), Enum.Material.SmoothPlastic)
		for _, x in { -0.45, 0.45 } do peca(nova, "Nervura", v(0.07, 0.3, 1.08), pose * cf(x, 0, 0), ouro, Enum.Material.Metal) end
	end
	local arca = cf(4.3, -4.55, -3.1) * giro(0, -12, 0)
	peca(nova, "Arca", v(1.7, 0.85, 1.05), arca, rgb(76, 46, 28), Enum.Material.WoodPlanks)
	local tampa = arca * cf(0, 0.72, -0.62) * giro(-24, 0, 0)
	peca(nova, "Tampa", v(1.7, 0.75, 0.3), tampa, rgb(76, 46, 28), Enum.Material.WoodPlanks)
	for _, x in { -0.78, 0, 0.78 } do
		peca(nova, "Cinta", v(0.14, 0.88, 1.1), arca * cf(x, 0, 0), bronze, Enum.Material.Metal)
		peca(nova, "Cinta", v(0.14, 0.78, 0.35), tampa * cf(x, 0, 0), bronze, Enum.Material.Metal)
	end
	peca(nova, "Fecho", v(0.3, 0.34, 0.1), arca * cf(0, 0.2, 0.56), ouro, Enum.Material.Metal)
	local dado = Random.new(5)
	for _ = 1, 26 do
		local onde = arca * cf(dado:NextNumber(-0.68, 0.68), 0.42 + dado:NextNumber(0, 0.13), dado:NextNumber(-0.35, 0.38))
		peca(nova, "Moeda", v(0.05, 0.27, 0.27), onde * giro(dado:NextNumber(-25, 25), 0, 90 + dado:NextNumber(-25, 25)), rgb(224, 172, 74), Enum.Material.Metal, Enum.PartType.Cylinder)
	end
	for _, x in { 3.25, 3.05, 5.45 } do
		peca(nova, "Moeda", v(0.05, 0.27, 0.27), cf(x, -4.95, -2.3 - x * 0.05) * deitado, rgb(224, 172, 74), Enum.Material.Metal, Enum.PartType.Cylinder)
	end
	for _, vela in { { -5.6, 1.9 }, { -6.3, 1.0 }, { 5.9, 2.2 }, { 6.6, 1.3 } } do Sala.vela(nova, vela[1], vela[2], -3) end
	-- Uma chama de cada lado basta para iluminar. Menos luzes, a sala acende mais rápido.
	local acesas = 0
	table.clear(chamas)
	for _, d in nova:GetDescendants() do
		if not d:IsA("PointLight") then continue end
		acesas += 1
		if acesas % 2 == 0 then
			d:Destroy()
		else
			d.Brightness, d.Range = 2, 14
			table.insert(chamas, { luz = d, forca = 2, fase = acesas })
		end
	end
	-- Poeira dourada no ar e faíscas ao trocar de peça
	local ar = peca(nova, "Ar da sala", v(13, 7, 5), cf(0, -0.5, -1.5), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	ar.Transparency = 1
	local poeira = Instance.new("ParticleEmitter")
	poeira.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	poeira.Color, poeira.LightEmission = ColorSequence.new(rgb(255, 206, 130)), 0.8
	poeira.Size, poeira.Rate, poeira.Lifetime = NumberSequence.new(0.07), 9, NumberRange.new(4, 7)
	poeira.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(1, 1) })
	poeira.Speed, poeira.Acceleration, poeira.SpreadAngle = NumberRange.new(0.1, 0.35), v(0.04, 0.03, 0), Vector2.new(180, 180)
	poeira.Parent = ar
	local volta = peca(nova, "Volta do personagem", v(3, 4.5, 2), cf(0, -0.8, 0.4), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	volta.Transparency = 1
	local brilho = poeira:Clone()
	brilho.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.26), NumberSequenceKeypoint.new(1, 0) })
	brilho.Transparency, brilho.Rate, brilho.Lifetime = NumberSequence.new(0, 1), 0, NumberRange.new(0.5, 1)
	brilho.Speed, brilho.Acceleration = NumberRange.new(0.4, 1.4), v(0, 1.6, 0)
	brilho.Parent = volta
	faisca = brilho
	-- Uma luz quente de frente e uma fria por trás, para recortar a silhueta
	for _, l in { { v(-5, 4.5, 8), rgb(255, 226, 188), 1.7 }, { v(4.5, 5, -4), rgb(150, 186, 255), 2.4 } } do
		local foco = peca(nova, "Luz do personagem", v(0.2, 0.2, 0.2), CFrame.lookAt(l[1] :: Vector3, v(0, -0.6, 0)), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
		foco.Transparency = 1
		local luz = Instance.new("SpotLight")
		luz.Face, luz.Angle, luz.Range = Enum.NormalId.Front, 50, 20
		luz.Color, luz.Brightness, luz.Parent = l[2] :: Color3, l[3] :: number, foco
	end
	return nova
end

-- Cópia do personagem sem juntas. A cada quadro ela repete a pose do original.
local function vestirBoneco()
	vestirApos = math.huge
	local personagem = jogador.Character
	if not cena or not personagem then return end
	local originais: { BasePart } = {}
	for _, d in personagem:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(originais, d)
			d:SetAttribute("Par", #originais)
		end
	end
	local podia = personagem.Archivable
	personagem.Archivable = true
	local novo = personagem:Clone()
	personagem.Archivable = podia
	for _, d in originais do d:SetAttribute("Par", nil) end
	table.clear(pares)
	for _, d in novo:GetDescendants() do
		if d:IsA("BasePart") then
			local original = originais[d:GetAttribute("Par") or 0]
			d:SetAttribute("Par", nil)
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			d.LocalTransparencyModifier = 0
			if original then table.insert(pares, { de = original, para = d }) end
		elseif d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint")
			or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then
			d:Destroy()
		end
	end
	local humanoide = novo:FindFirstChildOfClass("Humanoid")
	if humanoide then
		humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoide.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoide.EvaluateStateMachine = false
	end
	novo.Name = "Personagem na sala"
	if boneco then boneco:Destroy() end
	boneco = novo
	novo.Parent = cena
end

local CAMPO = 34
local function filmar(dt: number)
	local camera = workspace.CurrentCamera
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not camera then return end
	-- O personagem não anda enquanto a bolsa está aberta.
	jogador:Move(Vector3.zero)
	if os.clock() >= vestirApos then
		vestirBoneco()
		if faisca then faisca:Emit(36) end
	end
	local vista = camera.ViewportSize
	-- Enquadra o personagem no vão entre os painéis.
	local recuo = GuiService:GetGuiInset()
	local ponto = math.max(8, math.min(regiao.Height / 7.3, regiao.Width / 5.2)) -- pixels por stud
	local alto = vista.Y / ponto
	local distancia = alto / 2 / math.tan(math.rad(CAMPO / 2))
	local x = (vista.X / 2 - (regiao.Min.X + regiao.Width / 2 + tela.AbsolutePosition.X)) / ponto
	local y = ((regiao.Min.Y + regiao.Height / 2 + tela.AbsolutePosition.Y + recuo.Y) - vista.Y / 2) / ponto
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CAMPO
	camera.CFrame = origem * cf(x, y - 0.45, distancia)

	angulo += (alvoAngulo - angulo) * (1 - math.exp(-dt * 12))
	if raiz and raiz:IsA("BasePart") and humanoide then
		local perna = if humanoide.RigType == Enum.HumanoidRigType.R6 then 2 else 0
		local pe = humanoide.HipHeight + raiz.Size.Y / 2 + perna
		local base = origem * cf(0, TOPO + pe, 0) * giro(0, 180 + angulo, 0) * raiz.CFrame:Inverse()
		local partes, poses = table.create(#pares), table.create(#pares)
		for _, par in pares do
			table.insert(partes, par.para)
			table.insert(poses, base * par.de.CFrame)
		end
		workspace:BulkMoveTo(partes, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for _, c in chamas do
		c.luz.Brightness = c.forca * (1 + 0.1 * math.sin(os.clock() * 9 + c.fase) + 0.07 * math.sin(os.clock() * 23 + c.fase * 3))
	end
	if girarAmostra then girarAmostra(math.sin(os.clock() * 0.9) * 40) end
end

-- ABRIR E FECHAR
local conexoes: { RBXScriptConnection } = {}
local restaurar: (() -> ())? = nil

-- Os painéis chegam das beiradas.
local function chegar()
	for _, c in { caixaEquipe, caixaStatus, caixaItens } do
		local destino = c.Position
		c.Position = destino + px(if c == caixaItens then 60 else -60, 0)
		local t = TweenService:Create(c, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = destino })
		table.insert(chegadas, t)
		t:Play()
	end
end

local function clarear()
	cobertura.Enabled = true
	cortina.BackgroundTransparency = 0
	local t = TweenService:Create(cortina, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 })
	t.Completed:Once(function(estado)
		if estado == Enum.PlaybackState.Completed then cobertura.Enabled = false end
	end)
	t:Play()
end

local function fecharTela()
	local voltar = restaurar
	if not voltar then return end
	restaurar = nil
	for _, c in conexoes do c:Disconnect() end
	table.clear(conexoes)
	voltar()
	playerGui:SetAttribute(ABERTO, false)
	clarear()
end

local function abrirTela()
	if restaurar then return end
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local camera = workspace.CurrentCamera
	if not personagem or not humanoide or humanoide.Health <= 0 or not camera
		or playerGui:GetAttribute("EvolucaoAberta") or not playerGui:GetAttribute("EscolhaConcluida") then
		playerGui:SetAttribute(ABERTO, false)
		return
	end
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then return end
	-- Perto do jogador a luz já está calculada. Longe do mapa a sala abriria escura.
	local sala = cena or criarCena()
	cena = sala
	origem = cf(raiz.Position + v(0, ALTURA_DA_SALA, 0))
	sala:PivotTo(origem)
	sala.Parent = workspace
	angulo, alvoAngulo = 40, -16
	vestirBoneco()

	local campo, pose, toque = camera.FieldOfView, camera.CFrame, GuiService.TouchControlsEnabled
	local apagar = Sala.iluminar()
	-- As luzes da sala acendem aos poucos. Uma claridade geral cobre esse intervalo.
	local ambiente, exposicao = Lighting.Ambient, Lighting.ExposureCompensation
	Lighting.Ambient, Lighting.ExposureCompensation = rgb(255, 222, 190), 0.9
	local amanhecer = TweenService:Create(Lighting, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 1.1), { Ambient = ambiente, ExposureCompensation = exposicao })
	amanhecer:Play()
	local escondidos = {}
	for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
		if StarterGui:GetCoreGuiEnabled(tipo) then
			table.insert(escondidos, tipo)
			StarterGui:SetCoreGuiEnabled(tipo, false)
		end
	end
	GuiService.TouchControlsEnabled = false
	ProximityPromptService.Enabled = false
	restaurar = function()
		RunService:UnbindFromRenderStep("InventarioDaVigilia")
		amanhecer:Cancel()
		apagar()
		tela.Enabled = false
		GuiService.TouchControlsEnabled = toque
		GuiService.SelectedObject = nil
		ProximityPromptService.Enabled = true
		for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
		if boneco then boneco:Destroy() end
		boneco = nil
		table.clear(pares)
		sala.Parent = nil
		local atual = workspace.CurrentCamera
		atual.FieldOfView, atual.CFrame, atual.CameraType = campo, pose, Enum.CameraType.Custom
	end

	-- Apanhar ou morrer devolve o jogador à luta.
	local vida = humanoide.Health
	table.insert(conexoes, humanoide.HealthChanged:Connect(function(nova)
		if nova < vida - 0.5 then fecharTela() else atualizar() end
		vida = nova
	end))
	table.insert(conexoes, jogador.CharacterRemoving:Connect(fecharTela))
	local function mudou(d: Instance)
		if d:IsA("BasePart") or d:IsA("Model") then vestirApos = os.clock() + 0.12 end
	end
	table.insert(conexoes, personagem.DescendantAdded:Connect(mudou))
	table.insert(conexoes, personagem.DescendantRemoving:Connect(mudou))

	selecionado = noEspaco("arma")
	tela.Enabled = true
	arrumar()
	atualizar()
	grade.CanvasPosition = Vector2.zero
	RunService:BindToRenderStep("InventarioDaVigilia", Enum.RenderPriority.Camera.Value + 10, filmar)
	clarear()
	chegar()
	if som then som("Papel") end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = celulas[1].botao end
end

playerGui:GetAttributeChangedSignal(ABERTO):Connect(function()
	if playerGui:GetAttribute(ABERTO) then abrirTela() else fecharTela() end
end)

local function escolher(c: Celula)
	if not c.id then return end
	selecionado = c.id
	if som then som("Toque") end
	atualizar()
end
for _, grupo in { espacos, celulas } do
	for _, c in grupo do
		c.botao.Activated:Connect(function() escolher(c) end)
	end
end

acao.Activated:Connect(function()
	local id = selecionado
	if not id or not acao.Interactable then return end
	if som then som("Aco") end
	equipamento:FireServer(if noEspaco(Catalogo.itens[id].espaco) == id then "Retirar" else "Equipar", id)
end)
fechar.Activated:Connect(fecharTela)

-- Girar o personagem com mouse ou dedo
local arrasto: InputObject? = nil
local ultimoX = 0
centro.InputBegan:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.UserInputType == Enum.UserInputType.Touch then
		arrasto, ultimoX = entrada, entrada.Position.X
	end
end)
UserInputService.InputChanged:Connect(function(entrada)
	local inicio = arrasto
	if not inicio then return end
	local mesmoDedo = entrada == inicio
	if mesmoDedo or (inicio.UserInputType == Enum.UserInputType.MouseButton1 and entrada.UserInputType == Enum.UserInputType.MouseMovement) then
		alvoAngulo += (entrada.Position.X - ultimoX) * 0.6
		ultimoX = entrada.Position.X
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada == arrasto then arrasto = nil end
end)

local contexto = Instance.new("InputContext")
contexto.Name = "InventarioDaVigilia"
local atalho = Instance.new("InputAction")
atalho.Name = "Inventario"
local tecla = Instance.new("InputBinding")
tecla.KeyCode, tecla.Parent = Enum.KeyCode.B, atalho
atalho.Pressed:Connect(function()
	if UserInputService:GetFocusedTextBox() then return end
	playerGui:SetAttribute(ABERTO, playerGui:GetAttribute(ABERTO) ~= true)
end)
atalho.Parent, contexto.Parent = contexto, script

for _, nome in { "ArmaItem", "EscudoItem", "Itens", "BotasEquipadas", "DefesaBotas", "Nivel", "XP", "XPProximoNivel", "Moedas", "Defesa", "DanoExtra", "CriticoExtra", "FolegoExtra" } do
	jogador:GetAttributeChangedSignal(nome):Connect(atualizar)
end
tela.Parent, cobertura.Parent = playerGui, playerGui
