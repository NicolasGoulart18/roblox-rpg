--!strict
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local equipamento = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Equipamento") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "ProgressoVigilia"
gui.ResetOnSpawn = false
gui.DisplayOrder = 4
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local carvao = Color3.fromRGB(17, 31, 39)
local bronze = Color3.fromRGB(182, 141, 78)
local pergaminho = Color3.fromRGB(248, 233, 204)
local cinza = Color3.fromRGB(196, 196, 174)
local ouro = Color3.fromRGB(233, 190, 113)
local verde = Color3.fromRGB(178, 59, 56)
local azul = Color3.fromRGB(114, 211, 224)

local function relevo(painel: GuiObject)
	local luz = Instance.new("UIGradient")
	luz.Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromRGB(160, 183, 185))
	luz.Rotation = 90
	luz.Parent = painel
end

local function contorno(painel: GuiObject)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 7)
	canto.Parent = painel
	local linha = Instance.new("UIStroke")
	linha.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linha.Color = bronze
	linha.Transparency = 0.22
	linha.Parent = painel
	relevo(painel)
end

local function texto(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2, fonte: number, cor: Color3, negrito: boolean): TextLabel
	local linha = Instance.new("TextLabel")
	linha.Name = nome
	linha.Size = tamanho
	linha.Position = posicao
	linha.BackgroundTransparency = 1
	linha.Font = if negrito then Enum.Font.GothamBold else Enum.Font.GothamMedium
	linha.TextSize = fonte
	linha.TextColor3 = cor
	linha.TextXAlignment = Enum.TextXAlignment.Left
	linha.Text = ""
	linha.Parent = pai
	return linha
end

local function botao(nome: string, pai: Instance, tamanho: UDim2, posicao: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Name = nome
	b.Size = tamanho
	b.Position = posicao
	b.BackgroundColor3 = carvao
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = pergaminho
	b.TextSize = 14
	b.Parent = pai
	contorno(b)
	return b
end

local missao = Instance.new("Frame")
missao.Name = "Missao"
missao.Position = UDim2.fromOffset(12, 52)
missao.Size = UDim2.new(0.67, 0, 0, 155)
missao.BackgroundColor3 = carvao
missao.BackgroundTransparency = 0.13
missao.Parent = gui
contorno(missao)
local tamanhoMaximo = Instance.new("UISizeConstraint")
tamanhoMaximo.MaxSize = Vector2.new(300, 155)
tamanhoMaximo.Parent = missao

local retrato = Instance.new("ImageLabel")
retrato.Name = "Retrato"
retrato.Size = UDim2.fromOffset(43, 54)
retrato.Position = UDim2.fromOffset(9, 9)
retrato.BackgroundColor3 = Color3.fromRGB(53, 55, 44)
retrato.ScaleType = Enum.ScaleType.Fit
retrato.Parent = missao
contorno(retrato)

if jogador.UserId > 0 then
	task.spawn(function()
		local ok, imagem = pcall(function()
			return Players:GetUserThumbnailAsync(jogador.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and typeof(imagem) == "string" then retrato.Image = imagem end
	end)
end

local nivelVisivel = texto("Nivel", missao, UDim2.new(1, -67, 0, 18), UDim2.fromOffset(57, 6), 13, pergaminho, true)

local function medidor(nome: string, deslocamento: number, cor: Color3): (Frame, TextLabel)
	local faixa = Instance.new("Frame")
	faixa.Name = nome
	faixa.Position = UDim2.fromOffset(57, deslocamento)
	faixa.Size = UDim2.new(1, -67, 0, 17)
	faixa.BackgroundColor3 = Color3.fromRGB(23, 26, 23)
	faixa.BorderSizePixel = 0
	faixa.ClipsDescendants = true
	faixa.Parent = missao

	local cheio = Instance.new("Frame")
	cheio.Name = "Preenchimento"
	cheio.Size = UDim2.fromScale(0, 1)
	cheio.BackgroundColor3 = cor
	cheio.BorderSizePixel = 0
	cheio.Parent = faixa
	relevo(cheio)
	contorno(faixa)
	local valor = texto("Valor", faixa, UDim2.new(1, -8, 1, 0), UDim2.fromOffset(4, 0), 12, pergaminho, true)
	valor.ZIndex = cheio.ZIndex + 1
	valor.TextStrokeTransparency = 0.65
	return cheio, valor
end

local barraVida, textoVida = medidor("Vida", 28, verde)
local barraXP, textoXP = medidor("Experiencia", 50, Color3.fromRGB(51, 121, 167))
local moedasVisiveis = texto("Moedas", missao, UDim2.new(0.47, 0, 0, 18), UDim2.fromOffset(9, 72), 12, ouro, true)
local diamantesVisiveis = texto("Diamantes", missao, UDim2.new(0.50, -9, 0, 18), UDim2.new(0.50, 0, 0, 72), 12, azul, true)
moedasVisiveis.TextTruncate = Enum.TextTruncate.AtEnd
diamantesVisiveis.TextTruncate = Enum.TextTruncate.AtEnd

local titulo = texto("Titulo", missao, UDim2.new(1, -18, 0, 20), UDim2.fromOffset(9, 92), 15, pergaminho, true)
titulo.Font = Enum.Font.Antique
titulo.TextSize = 19
titulo.TextColor3 = ouro
titulo.Text = "A ronda do cais"
local objetivo = texto("Objetivo", missao, UDim2.new(1, -18, 0, 39), UDim2.fromOffset(9, 113), 13, cinza, false)
objetivo.TextWrapped = true
objetivo.TextYAlignment = Enum.TextYAlignment.Top

local abrir = botao("AbrirMochila", gui, UDim2.fromOffset(105, 44), UDim2.new(1, -12, 0, 58))
abrir.AnchorPoint = Vector2.new(1, 0)
local larguraMochila = Instance.new("UISizeConstraint")
larguraMochila.MaxSize = Vector2.new(105, 44)
larguraMochila.Parent = abrir

local conversar = botao("Conversar", gui, UDim2.fromOffset(178, 44), UDim2.fromScale(0.5, 0.73))
conversar.AnchorPoint = Vector2.new(0.5, 0.5)
conversar.Visible = false

local function atualizarRotulos()
	conversar.Position = if gui.AbsoluteSize.Y < 360 then UDim2.new(0.5, 0, 1, -31) else UDim2.fromScale(0.5, 0.73)
	abrir.Size = UDim2.fromOffset(math.clamp(gui.AbsoluteSize.X * 0.33 - 28, 60, 105), 44)
	abrir.Position = if gui.AbsoluteSize.X >= 900 then UDim2.new(0.5, 109, 0, 58) else UDim2.new(1, -12, 0, 58)
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	abrir.Text = if teclado and abrir.AbsoluteSize.X >= 88 then "Mochila [B]" else "Mochila"
	conversar.Text = if teclado then "Falar com a vigia [E]" else "Falar com a vigia"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(atualizarRotulos)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
abrir:GetPropertyChangedSignal("AbsoluteSize"):Connect(atualizarRotulos)
atualizarRotulos()

local conversa: ProximityPrompt? = nil
ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Name == "Falar com a vigia" then
		conversa = prompt
		conversar.Visible = playerGui:GetAttribute("MochilaVigiliaAberta") ~= true
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt == conversa then
		conversa = nil
		conversar.Visible = false
	end
end)
conversar.Activated:Connect(function()
	local prompt = conversa
	if prompt then
		prompt:InputHoldBegin()
		task.defer(function() prompt:InputHoldEnd() end)
	end
end)

-- Ícones de Lorc · https://game-icons.net/1x1/lorc/ · CC BY 3.0
-- https://creativecommons.org/licenses/by/3.0/ · adaptados para 24 × 24 e recoloridos.
local glifos = {
	"000000000000F800007C00006E00007700003B80001DC0000EE00007700003B80001DC2000EC30007F60003FC0000CC0000CC00007C0000FE000387000103C00001C00001C000000", -- broadsword
	"00000000000400000E000016006038007870000CE00016C000330000758000EEC000DD6001BB2003A730074E300738000EF0000FE0001F80003F00003C0000780000600000000000", -- plain-dagger
	"000000003C00003F80003FC00003E0001CF0001F78001FB8019FDC016FDC00F7ECC0FBEEEF7DEEEFBE0EEFDE007FED0077F3807BF1C03DF0E01E70700F803807F81C01F80E007804", -- battle-axe
	"00000000000060000678007C383FFC387FE404FE0402F80C01700C0E800C0E60081F70081F38081E1C081C0E081C07081803C83803E83801F03000D830006031FF207F8000400000", -- high-shot
	"0000002000183FFFF83FF0083FF0083FF0083FF0083FF0083FF0083FF0083FF0083FF018301FF0101FF0101FF0101FE0081FE0081FE00C1FC0061F80031F00019E0000FC00001000", -- checked-shield
	"000000007F0003FFC007FFE007FFE0077FE0077FE007BFE0072000025F8000FF80007F80007F80007F80000F8000FF80007F80019F8007FF801FFF803FFF803FFF007FFF003FFF00", -- leather-boot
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

local fundoMochila = Instance.new("Frame")
fundoMochila.Name = "FundoMochila"
fundoMochila.Size = UDim2.fromScale(1, 1)
fundoMochila.BackgroundColor3 = Color3.fromRGB(12, 15, 13)
fundoMochila.BackgroundTransparency = 0.30
fundoMochila.BorderSizePixel = 0
fundoMochila.Active = true
fundoMochila.Visible = false
fundoMochila.Parent = gui

local inventario = Instance.new("Frame")
inventario.Name = "Mochila"
inventario.AnchorPoint = Vector2.new(0.5, 0.5)
inventario.Position = UDim2.fromScale(0.5, 0.51)
inventario.Size = UDim2.new(0.90, 0, 1, -20)
inventario.BackgroundColor3 = carvao
inventario.Active = true
inventario.Visible = false
inventario.Parent = fundoMochila
contorno(inventario)
local dimensoes = Instance.new("UISizeConstraint")
dimensoes.MaxSize = Vector2.new(510, 510)
dimensoes.Parent = inventario

local cabecalho = texto("Titulo", inventario, UDim2.new(1, -90, 0, 28), UDim2.fromOffset(15, 9), 19, pergaminho, true)
cabecalho.Text = "Arsenal da Vigília"
cabecalho.Font = Enum.Font.Antique
cabecalho.TextSize = 24
cabecalho.TextColor3 = ouro
local fechar = botao("Fechar", inventario, UDim2.fromOffset(68, 44), UDim2.new(1, -79, 0, 7))
fechar.Text = "Fechar"
fechar.TextSize = 12
local conteudo = Instance.new("ScrollingFrame")
conteudo.Name = "Conteudo"
conteudo.Position = UDim2.fromOffset(15, 56)
conteudo.Size = UDim2.new(1, -30, 1, -117)
conteudo.BackgroundTransparency = 1
conteudo.BorderSizePixel = 0
conteudo.CanvasSize = UDim2.fromOffset(0, 0)
conteudo.AutomaticCanvasSize = Enum.AutomaticSize.Y
conteudo.ScrollingDirection = Enum.ScrollingDirection.Y
conteudo.ScrollBarThickness = 4
conteudo.ScrollBarImageColor3 = bronze
conteudo.Parent = inventario

local defesa = texto("Defesa", inventario, UDim2.new(1, -25, 0, 22), UDim2.fromOffset(15, 39), 13, azul, true)
local resumo = texto("Conjunto", inventario, UDim2.new(1, -30, 0, 40), UDim2.new(0, 15, 1, -45), 13, pergaminho, true)
resumo.TextWrapped = true
resumo.TextXAlignment = Enum.TextXAlignment.Center
conteudo.Position = UDim2.fromOffset(11, 66)
conteudo.Size = UDim2.new(1, -22, 1, -114)
conteudo.ScrollBarThickness = 6
local GLIFO = { Espada = 1, Arco = 4, Machado = 3, Escudo = 5, Botas = 6 }
local ordem = {}
for id in catalogo.itens do table.insert(ordem, id) end
table.sort(ordem, function(a, b) return catalogo.itens[a].ordem < catalogo.itens[b].ordem end)
local lista = Instance.new("UIListLayout")
lista.Padding = UDim.new(0, 6)
lista.SortOrder = Enum.SortOrder.LayoutOrder
lista.Parent = conteudo
local margem = Instance.new("UIPadding")
margem.PaddingLeft, margem.PaddingTop, margem.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4)
margem.Parent = conteudo
local pecas = {}
local function emUso(id: string): boolean
	if id == "botas_couro" then return jogador:GetAttribute("BotasEquipadas") == true end
	return jogador:GetAttribute("ArmaItem") == id or jogador:GetAttribute("EscudoItem") == id
end

for n, id in ordem do
	local item = catalogo.itens[id]
	local linha = Instance.new("Frame")
	linha.Name = id
	linha.LayoutOrder = n
	linha.Visible = false
	linha.Size = UDim2.new(1, -16, 0, 58)
	linha.BackgroundColor3 = Color3.fromRGB(33, 51, 62)
	linha.Parent = conteudo
	contorno(linha)
	local medalha = Instance.new("Frame")
	medalha.Name = "Insígnia"
	medalha.Size = UDim2.fromOffset(37, 37)
	medalha.Position = UDim2.fromOffset(9, 10)
	medalha.BackgroundColor3 = carvao
	medalha.Parent = linha
	contorno(medalha)
	local nome = texto("Nome", linha, UDim2.new(1,-150,0,25), UDim2.fromOffset(53,5), 16, pergaminho, true)
	nome.Text = item.nome
	nome.TextTruncate = Enum.TextTruncate.AtEnd
	local estado = texto("Estado", linha, UDim2.new(1,-150,0,26), UDim2.fromOffset(53,28), 12, cinza, false)
	estado.TextWrapped = true
	local acao = botao("Acao", linha, UDim2.fromOffset(81,44), UDim2.new(1,-88,0,7))
	acao.TextSize = 13
	acao.Activated:Connect(function()
		if acao.Interactable then
			equipamento:FireServer(if emUso(id) then "Retirar" else "Equipar", id)
		end
	end)
	pecas[n] = { id = id, item = item, linha = linha, medalha = medalha, estado = estado, acao = acao }
end

local function descreverArma(id: string): string
	local status = catalogo.status(id)
	return if status then string.format("  ·  %s de dano  ·  %s golpes/s", catalogo.numero(status.dano), catalogo.numero(status.velocidade)) else ""
end

local function atualizarEquipamentos()
	local arma = jogador:GetAttribute("Arma")
	local escudo = jogador:GetAttribute("Escudo") == true
	local defesaBotas = jogador:GetAttribute("DefesaBotas") or 0
	local possui = {}
	for _, id in string.split(jogador:GetAttribute("Itens") or "", ",") do possui[id] = true end
	local emUsoAgora = {}
	-- Só aparece o que o jogador tem.
	for _, peca in pecas do
		local id, item = peca.id, peca.item
		peca.linha.Visible = possui[id] == true
		if not possui[id] then continue end
		local ativo = emUso(id)
		if ativo then table.insert(emUsoAgora, item.nome) end
		local conflito = (item.tipo == "Escudo" and arma == "Arco") or (item.tipo == "Arco" and escudo)
		local fixo = ativo and item.espaco == "arma"
		peca.linha.BackgroundColor3 = if ativo then Color3.fromRGB(34, 79, 74) else Color3.fromRGB(32, 50, 61)
		peca.estado.TextColor3 = if ativo then ouro else cinza
		peca.estado.Text = if conflito then (if escudo then "Retire o escudo" else "Troque o arco")
			else "◇ " .. item.raridade .. descreverArma(id) .. (if id == "botas_couro" then string.format("  ·  +%d Defesa", defesaBotas) else "")
		peca.acao.Text = if conflito then "Incompatível" elseif fixo then "Em uso" elseif ativo then "Retirar" else "Equipar"
		peca.acao.TextSize = if conflito then 11 else 13
		peca.acao.Interactable = not (conflito or fixo)
		peca.acao.BackgroundColor3 = if ativo or conflito then carvao else ouro
		peca.acao.TextColor3 = if ativo then ouro elseif conflito then cinza else carvao
	end
	resumo.Text = table.concat(emUsoAgora, "   ·   ")
end

local function exibirMochila(visivel: boolean)
	if playerGui:GetAttribute("EvolucaoAberta") or not playerGui:GetAttribute("EscolhaConcluida") then return end
	playerGui:SetAttribute("MochilaVigiliaAberta", visivel)
	if visivel then
		conteudo.CanvasPosition = Vector2.zero
		for _, peca in pecas do
			if not peca.medalha:FindFirstChild("Selo") then
				icone(peca.medalha, GLIFO[peca.item.tipo], UDim2.fromScale(0.5, 0.5), ouro)
			end
		end
	end
	fundoMochila.Visible = visivel
	inventario.Visible = visivel
	missao.Visible = not visivel
	abrir.Visible = not visivel
	conversar.Visible = conversa ~= nil and not visivel
end
local function sincronizarPainel()
	gui.Enabled = playerGui:GetAttribute("EvolucaoAberta") ~= true and playerGui:GetAttribute("EscolhaConcluida") == true
end
playerGui:GetAttributeChangedSignal("EvolucaoAberta"):Connect(sincronizarPainel)
playerGui:GetAttributeChangedSignal("EscolhaConcluida"):Connect(sincronizarPainel)
sincronizarPainel()

abrir.Activated:Connect(function() exibirMochila(not inventario.Visible) end)
fechar.Activated:Connect(function() exibirMochila(false) end)
local contexto = Instance.new("InputContext")
contexto.Name = "InventarioDaVigilia"
local atalho = Instance.new("InputAction")
atalho.Name = "Mochila"
local tecla = Instance.new("InputBinding")
tecla.KeyCode = Enum.KeyCode.B
tecla.Parent = atalho
atalho.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then exibirMochila(not inventario.Visible) end
end)
atalho.Parent = contexto
contexto.Parent = script

local objetivos = {
	Disponivel = "Fale com a vigia junto ao cais.",
	EmCurso = "Derrote o saqueador a oeste. Siga as pedras depois da vigia.",
	ParaEntregar = "Volte à vigia e receba sua recompensa.",
	Concluida = string.format("Vença o saqueador de novo para ganhar +%d XP por vitória.", catalogo.xpPatrulha),
}

local function apresentar()
	local xp = jogador:GetAttribute("XP") or 0
	local nivel = jogador:GetAttribute("Nivel") or 1
	local moedas = jogador:GetAttribute("Moedas") or 0
	local diamantes = jogador:GetAttribute("Diamantes") or 0
	local pontos = jogador:GetAttribute("Defesa") or 0
	nivelVisivel.Text = string.format("Nível %d", nivel)
	moedasVisiveis.Text = string.format("Moedas %d", moedas)
	diamantesVisiveis.Text = string.format("Diamantes %d", diamantes)
	local inicio = jogador:GetAttribute("XPInicioNivel")
	local proximo = jogador:GetAttribute("XPProximoNivel")
	if typeof(inicio) == "number" and typeof(proximo) == "number" and proximo > inicio then
		local faixa = proximo - inicio
		local ganho = math.clamp(xp - inicio, 0, faixa)
		barraXP.Size = UDim2.fromScale(ganho / faixa, 1)
		textoXP.Text = string.format("XP %d / %d", ganho, faixa)
	else
		barraXP.Size = UDim2.fromScale(0, 1)
		textoXP.Text = string.format("%d XP total", xp)
	end
	local estado = jogador:GetAttribute("MissaoVigilia")
	titulo.Text = if estado == "Concluida" then "Patrulha da costa" else "A ronda do cais"
	objetivo.Text = objetivos[if typeof(estado) == "string" then estado else "Disponivel"] or ""

	defesa.Text = string.format("Defesa   %d", pontos)
	atualizarEquipamentos()
end

for _, atributo in { "Arma", "ArmaItem", "Escudo", "EscudoItem", "Itens", "XP", "Nivel", "XPInicioNivel", "XPProximoNivel", "Moedas", "Diamantes", "Defesa", "BotasDisponiveis", "BotasEquipadas", "DefesaBotas", "MissaoVigilia" } do
	jogador:GetAttributeChangedSignal(atributo):Connect(apresentar)
end

local conexoesVida: { RBXScriptConnection } = {}

local function acompanharVida(personagem: Model)
	for _, conexao in conexoesVida do conexao:Disconnect() end
	table.clear(conexoesVida)
	barraVida.Size = UDim2.fromScale(0, 1)
	textoVida.Text = "Vida …"
	local humanoide = personagem:WaitForChild("Humanoid", 5)
	if jogador.Character ~= personagem or not humanoide or not humanoide:IsA("Humanoid") then return end

	local function atualizarVida()
		local maxima = math.max(humanoide.MaxHealth, 0)
		local atual = math.clamp(humanoide.Health, 0, maxima)
		barraVida.Size = UDim2.fromScale(if maxima > 0 then atual / maxima else 0, 1)
		textoVida.Text = string.format("Vida %d / %d", math.ceil(atual), math.ceil(maxima))
	end

	table.insert(conexoesVida, humanoide.HealthChanged:Connect(atualizarVida))
	table.insert(conexoesVida, humanoide:GetPropertyChangedSignal("MaxHealth"):Connect(atualizarVida))
	atualizarVida()
end

textoVida.Text = "Vida …"
jogador.CharacterAdded:Connect(acompanharVida)
local personagem = jogador.Character
if personagem then task.spawn(acompanharVida, personagem) end
apresentar()
gui.Parent = playerGui
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
