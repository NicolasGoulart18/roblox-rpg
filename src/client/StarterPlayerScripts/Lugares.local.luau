--!strict
-- Efeitos de quem usa os lugares do mapa: comer, dormir, bater na bigorna e abrir baús achados.
-- O servidor já conferiu e pagou. Aqui é só apresentação.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate"))
local Linha = require(script.Parent:WaitForChild("LinhaDePesca"))
local Janela = require(script.Parent:WaitForChild("JanelaDeClasse"))
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local aviso = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Lugar") :: RemoteEvent
local pedirClasse = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Classe") :: RemoteEvent
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever = Pecas.cores, Pecas.escrever
local VERDE = { claro = rgb(236, 255, 214), cor = rgb(120, 220, 96), fundo = rgb(34, 120, 52) }
local AZUL = { claro = rgb(226, 242, 255), cor = rgb(104, 164, 255), fundo = rgb(36, 60, 180) }
local BRASA = { claro = rgb(255, 240, 200), cor = rgb(255, 150, 50), fundo = rgb(200, 60, 16) }
local OURO = { claro = rgb(255, 246, 214), cor = rgb(255, 186, 70), fundo = rgb(190, 96, 20) }

-- RECADO NO ALTO DA TELA
local tela = Instance.new("ScreenGui")
tela.Name = "RecadoDoLugar"
tela.ResetOnSpawn = false
tela.DisplayOrder = 8
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local caixa, folha = Pecas.painel(tela, "Recado")
caixa.AnchorPoint, caixa.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14)
caixa.Visible = false -- a tela segue ligada, para a medida acompanhar o giro do aparelho
local escala = Instance.new("UIScale")
escala.Parent = caixa
local titulo = escrever(folha, "Titulo", "", Enum.Font.GrenzeGotisch, cores.vinho)
local texto = escrever(folha, "Texto", "", Enum.Font.Garamond, cores.tinta)
for _, t in { titulo, texto } do t.TextXAlignment = Enum.TextXAlignment.Center end
texto.TextWrapped = true
tela.Parent = playerGui

local vez = 0
local function recado(cabeca: string, corpo: string)
	vez += 1
	local minha = vez
	local compacto = tela.AbsoluteSize.X < 620 or tela.AbsoluteSize.Y < 480
	local largura = if compacto then 264 else 380
	caixa.Size = px(largura, if compacto then 88 else 112)
	-- Em tela estreita, sai de cima das barras de vida: vai para o lado livre ou para o meio.
	local espaco, barras = tela.AbsoluteSize.X, if compacto then 200 else 310
	if espaco < 10 or (espaco - largura) / 2 >= barras then
		caixa.Position = UDim2.new(0.5, 0, 0, 14)
	elseif tela.AbsoluteSize.Y < 480 then
		-- Celular deitado: cobre a missão por um instante, longe da bússola e dos botões de luta.
		caixa.Position = px(espaco - largura / 2 - 86, 4)
	elseif espaco - barras >= largura + 12 then
		caixa.Position = px((espaco + barras) / 2, 14)
	else
		caixa.Position = UDim2.fromScale(0.5, 0.45)
	end
	titulo.TextSize, texto.TextSize = if compacto then 25 else 34, if compacto then 16 else 21
	titulo.Position, titulo.Size = px(12, if compacto then 6 else 10), UDim2.new(1, -24, 0, if compacto then 28 else 38)
	texto.Position, texto.Size = px(14, if compacto then 34 else 48), UDim2.new(1, -28, 1, if compacto then -38 else -54)
	titulo.Text, texto.Text = cabeca, corpo
	escala.Scale = 0.6
	caixa.Visible = true
	TweenService:Create(escala, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(3.4, function()
		if vez == minha then caixa.Visible = false end
	end)
end

local function quanto(segundos: number): string
	if segundos < 60 then return string.format("%d segundos", math.max(1, math.ceil(segundos))) end
	local minutos = math.ceil(segundos / 60)
	return if minutos == 1 then "1 minuto" else minutos .. " minutos"
end

local function meuCorpo(): (Vector3?, BasePart?)
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if raiz and raiz:IsA("BasePart") then return raiz.Position, raiz end
	return nil, nil
end

-- CORTINA DO SONO
local noite = Instance.new("ScreenGui")
noite.Name, noite.ResetOnSpawn, noite.DisplayOrder, noite.IgnoreGuiInset, noite.Enabled = "Sono", false, 20, true, false
local escuro = Instance.new("Frame")
escuro.Size, escuro.BackgroundColor3, escuro.BorderSizePixel, escuro.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(6, 7, 16), 0, 1
escuro.Parent = noite
local sonho = escrever(escuro, "Sonho", "Dormindo...", Enum.Font.GrenzeGotisch, rgb(196, 208, 240))
sonho.AnchorPoint, sonho.Position, sonho.Size, sonho.TextSize = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), px(420, 70), 48
sonho.TextXAlignment, sonho.TextTransparency = Enum.TextXAlignment.Center, 1
noite.Parent = playerGui

local tampas: { [Model]: boolean } = {}
local function girar(tampa: Model, fechada: CFrame, de: number, para: number, tempo: number)
	local inicio = os.clock()
	while tampa.Parent do
		local t = math.min(1, (os.clock() - inicio) / tempo)
		tampa:PivotTo(fechada * CFrame.Angles(math.rad(de + (para - de) * TweenService:GetValue(t, Enum.EasingStyle.Back, Enum.EasingDirection.Out)), 0, 0))
		if t >= 1 then return end
		RunService.PreRender:Wait()
	end
end

local ACOES: { [string]: (ponto: BasePart, prompt: ProximityPrompt, dados: any) -> () } = {}

local RECUSAS: { [string]: (number) -> (string, string) } = {
	Cheio = function() return "Barriga cheia", "Sua vida já está completa. Guarde o ensopado para depois da briga." end,
	Comer = function(s) return "A panela esvaziou", "Tem mais ensopado em " .. quanto(s) .. "." end,
	Dormir = function(s) return "Sem sono", "Você ainda está descansado por " .. quanto(s) .. "." end,
	Luta = function() return "Agora não", "Espere a briga acabar e tente de novo." end,
	Ocupada = function() return "Cama ocupada", "Alguém já está dormindo aqui." end,
	Bigorna = function(s) return "Serviço feito", "O ferreiro terá mais trabalho em " .. quanto(s) .. "." end,
	Gaveta = function(s) return "Já revirada", "Dê " .. quanto(s) .. " para o dono guardar mais alguma coisa." end,
	GavetaOcupada = function() return "Agora não", "Tem alguém mexendo nas coisas desta casa." end,
	Farol = function(s) return "A chama está forte", "Ela pede lenha de novo em " .. quanto(s) .. "." end,
	Fonte = function(s) return "Já abençoado", "A bênção da fonte ainda dura " .. quanto(s) .. "." end,
	Pescar = function(s) return "O cardume se foi", "Os peixes voltam em " .. quanto(s) .. "." end,
	VaraOcupada = function() return "Vara ocupada", "Alguém já está pescando aqui. Tente outra." end,
	MesmaClasse = function() return "Este já é o seu caminho", "Escolha outro pedestal para mudar de classe." end,
	FaltaNivel = function(n)
		local grau = (tonumber(jogador:GetAttribute("Grau")) or 1) + 1
		local classe = Catalogo.classe(jogador:GetAttribute("Classe"))
		return "Ainda não", string.format("%s: nível %d. Traz %s.", Catalogo.nomeDoGrau(classe.id, grau), n, Catalogo.premioDoGrau(classe, grau)[1])
	end,
	ProvaDescanso = function(s) return "Recupere o fôlego", "A prova abre de novo em " .. quanto(s) .. "." end,
	ArmaDaProva = function() return "Arma errada", "Esta prova pede a arma da sua classe." end,
	GrauMaximo = function() return "Você chegou ao topo", "Este caminho não tem mais o que ensinar." end,
	ProvaOcupada = function() return "Prova em andamento", "Outro aventureiro está lutando aqui. Espere a vez." end,
	SemMoedas = function() return "Faltam moedas", "A troca de classe custa " .. Catalogo.trocaDeClasse .. " moedas." end,
	Escondido = function(s) return "Mãos cheias", "Você já abriu muitos baús. Espere " .. quanto(s) .. "." end,
	Bau = function(s) return "Baú vazio", "Volte em " .. quanto(s) .. "." end,
}
function ACOES.Recusa(ponto, _, dados)
	local montar = RECUSAS[dados.motivo]
	if montar then recado(montar(dados.segundos or 0)) end
	Efeitos.som("Bloqueio", ponto.Position, 0.7)
end

function ACOES.Comer(ponto, prompt, dados)
	local onde, raiz = meuCorpo()
	if onde and raiz then
		Efeitos.som("Tchim", onde, 1.15)
		Brilhos.espirais(onde - Vector3.new(0, 2.6, 0), VERDE, 3, 2, 4.4, 1.5)
		Brilhos.aneis(onde - Vector3.new(0, 2.8, 0), VERDE, 6, 2)
		Brilhos.centelhas(onde, VERDE, 22, 0.6, 1.2)
		Brilhos.lampada(onde, VERDE.cor, 12, 1.4, 1.4)
	end
	recado("Vida cheia!", "O ensopado da casa curou você.")
	-- O caldo some da tigela até a panela encher de novo.
	prompt.Enabled = false
	local mostra = ponto.Parent and ponto.Parent:FindFirstChild("Caldo")
	local vapor = mostra and mostra:FindFirstChildOfClass("ParticleEmitter")
	if mostra and mostra:IsA("BasePart") then mostra.LocalTransparencyModifier = 1 end
	if vapor then vapor.Enabled = false end
	task.delay(dados.espera, function()
		prompt.Enabled = true
		if mostra and mostra:IsA("BasePart") then mostra.LocalTransparencyModifier = 0 end
		if vapor then vapor.Enabled = true end
	end)
end

function ACOES.Dormir(_, _, dados)
	noite.Enabled = true
	TweenService:Create(escuro, TweenInfo.new(0.7, Enum.EasingStyle.Sine), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(sonho, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.5), { TextTransparency = 0.1 }):Play()
	task.wait(dados.tempo + 0.2)
	TweenService:Create(sonho, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	TweenService:Create(escuro, TweenInfo.new(0.9, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
	local descansou = (tonumber(jogador:GetAttribute("DescansadoAte")) or 0) > workspace:GetServerTimeNow()
	local onde = meuCorpo()
	if onde and descansou then
		Efeitos.som("Tchim", onde, 0.95)
		Efeitos.som("Sininhos", onde, 1.1)
		Brilhos.espirais(onde - Vector3.new(0, 2.6, 0), AZUL, 3, 2.2, 5, 2)
		Brilhos.aneis(onde - Vector3.new(0, 2.8, 0), AZUL, 7, 2)
		Brilhos.centelhas(onde, AZUL, 30, 0.7, 2)
		Brilhos.lampada(onde, AZUL.cor, 14, 1.5, 2)
	end
	if descansou then recado("Descansado!", "Vida cheia, e o fôlego volta mais rápido por " .. quanto(dados.dura) .. ".") end
	task.wait(0.95)
	noite.Enabled = false
end

function ACOES.Martelada(ponto, _, dados)
	local onde = ponto.Position
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - onde).Magnitude > 120 then return end
	local fim = dados.golpe >= dados.golpes
	Efeitos.som(if fim then "Aparo" else "Lamina", onde, 0.8 + 0.12 * dados.golpe)
	Brilhos.centelhas(onde, BRASA, if fim then 60 else 26, if fim then 1 else 0.7)
	Brilhos.lampada(onde + Vector3.yAxis, BRASA.cor, if fim then 16 else 10, if fim then 2.4 else 1.4, 0.5)
	local meu = meuCorpo()
	if meu and (meu - onde).Magnitude < 12 then Efeitos.tremer(if fim then 0.4 else 0.2) end
	if fim then
		Efeitos.som("Tchim", onde, 1)
		Brilhos.aneis(onde, BRASA, 6, 2)
	end
end

function ACOES.Pagamento(ponto, _, dados)
	Efeitos.recompensa(ponto.Position + Vector3.yAxis, { xp = 0, moedas = dados.moedas })
	recado("Bom trabalho!", "O ferreiro pagou " .. dados.moedas .. " moedas.")
end

function ACOES.Espelho()
	playerGui:SetAttribute("AparenciaAberta", true)
end

function ACOES.Classe(ponto, _, dados)
	Janela.abrir(dados.classe, ponto, function(id) pedirClasse:FireServer(id) end)
end

function ACOES.Prova(ponto, _, dados)
	local classe = jogador:GetAttribute("Classe")
	if typeof(classe) == "string" then Janela.abrir(classe, ponto, function(id) pedirClasse:FireServer(id) end, dados.grau) end
end

-- Placar da prova: onda e tempo que resta.
local placar = escrever(tela, "Placar", "", Enum.Font.GrenzeGotisch, OURO.claro)
placar.AnchorPoint, placar.Position, placar.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.2), px(320, 34)
placar.TextXAlignment, placar.TextStrokeTransparency, placar.Visible = Enum.TextXAlignment.Center, 0.2, false
local provaAte, andamento = 0, ""
-- No meio da luta os avisos de "Beber" e "Seguir" só atrapalham.
local function avisosDoSantuario(ligados: boolean)
	for _, prompt in CollectionService:GetTagged("UsoVigilia") do
		if prompt:IsA("ProximityPrompt") and prompt:FindFirstAncestor("Santuário da Vigília") then prompt.Enabled = ligados end
	end
end
local function fecharPlacar()
	placar.Visible = false
	placar:SetAttribute("Comecou", nil)
	avisosDoSantuario(true)
end
local function contarProva()
	placar.Visible = true
	while placar.Visible do
		local resta = math.max(0, math.ceil(provaAte - os.clock()))
		-- Em tela baixa o aviso ocupa o meio, então o placar sobe.
		placar.Position = if tela.AbsoluteSize.Y < 480 then UDim2.new(0.5, 0, 0, -24) else UDim2.fromScale(0.5, 0.2)
		placar.TextSize = if tela.AbsoluteSize.X < 620 or tela.AbsoluteSize.Y < 480 then 22 else 30
		placar.Text = string.format("%s  ·  %d:%02d", andamento, resta // 60, resta % 60)
		task.wait(0.2)
	end
end

local ondaDaProva = 0
local CHAMADAS: { [string]: string } = {
	Fonte = "Não deixe quebrarem a fonte!", Alvos = "Acerte os alvos antes que sumam.", Tochas = "Acenda todas antes que se apaguem.",
}
function ACOES.PassoDaProva(ponto, _, dados)
	provaAte = os.clock() + dados.resta
	avisosDoSantuario(false)
	local onde = meuCorpo() or ponto.Position
	if dados.total then
		andamento = string.format("%s %d de %d", dados.tipo, dados.feito, dados.total)
	else
		if dados.onda then ondaDaProva = dados.onda end
		andamento = string.format("Onda %d de %d", ondaDaProva, dados.ondas)
		if dados.fonte then andamento = string.format("Fonte %d%%  ·  %s", dados.fonte, andamento) end
	end
	if not placar.Visible then task.spawn(contarProva) end
	-- Cada acerto responde na hora: luz no lugar e um tom mais alto.
	if typeof(dados.onde) == "Vector3" then
		local tom = Brilhos.graus[dados.grau]
		Brilhos.centelhas(dados.onde, tom, 34, 0.9)
		Brilhos.halo(dados.onde, tom, 5, 0.5)
		Brilhos.lampada(dados.onde, tom.cor, 16, 1.8, 0.4)
		Efeitos.som("Tchim", dados.onde, 0.8 + 0.5 * dados.feito / dados.total)
		return
	end
	if dados.pancada then
		Efeitos.som("Bloqueio", ponto.Position, 0.6)
		Efeitos.poeira(ponto.Position, 6, 1)
		Efeitos.tremer(0.12)
		return
	end
	if dados.total and placar:GetAttribute("Comecou") then return end -- uma tocha se apagou
	placar:SetAttribute("Comecou", true)
	local ultima = dados.onda ~= nil and dados.ondas > 1 and dados.onda == dados.ondas
	Efeitos.som("Alerta", onde, if ultima then 0.6 else 0.8)
	Efeitos.tremer(if ultima then 0.5 else 0.25)
	if ultima then recado("Última onda!", if dados.fonte then "A fonte ainda precisa de você." else "Os guardiões mais antigos despertaram.")
	elseif (dados.onda or 1) == 1 then recado("A prova começou!", CHAMADAS[dados.tipo or ""] or "As estátuas do santuário acordaram.")
	else recado("Onda " .. dados.onda, "Mais guardiões se levantam.") end
end

local DERROTAS: { [string]: string } = {
	Caiu = "Você caiu. Recupere o fôlego e tente de novo.",
	Saiu = "Você saiu do santuário. Tente de novo quando quiser.",
	Fonte = "Os guardiões quebraram a fonte. Atraia todos logo no começo.",
	Tempo = "O tempo acabou. Tente de novo quando quiser.",
}
function ACOES.ProvaPerdida(ponto, _, dados)
	Efeitos.som("Bloqueio", meuCorpo() or ponto.Position, 0.6)
	recado("A prova não foi vencida", DERROTAS[dados.motivo or ""] or "Tente de novo quando quiser.")
end

-- A faixa com o prêmio é de Conquistas. Aqui fica a luz.
function ACOES.GrauNovo(ponto, _, dados)
	caixa.Visible = false -- a faixa do prêmio fica sozinha
	local onde = meuCorpo() or ponto.Position
	local pes, tom, mestre = onde - Vector3.new(0, 2.8, 0), Brilhos.graus[dados.grau], dados.grau >= 4
	for n = 1, if mestre then 3 else 1 do
		local volta = n * 2 * math.pi / 3
		Brilhos.relampago(pes + Vector3.new(math.cos(volta) * 9, 36, math.sin(volta) * 9), pes, tom, 0.18, 3)
	end
	Brilhos.clarao(tom, 0.5, 0.7)
	Brilhos.coluna(pes, tom, if mestre then 40 else 28, if mestre then 6 else 4.4, 3.2)
	Brilhos.espirais(pes, tom, if mestre then 5 else 3, 2.4, 6, 2.8)
	Brilhos.aneis(pes, tom, if mestre then 18 else 12, 4, 3.2)
	Brilhos.centelhas(onde, tom, if mestre then 110 else 70, 1.1, 2)
	Brilhos.lampada(onde, tom.cor, 26, 2, 3)
	Efeitos.som("Raio", onde)
	Efeitos.som("Sininhos", onde)
	task.delay(0.35, Efeitos.som, "Tchim", onde, 0.9)
	Efeitos.tremer(0.5)
end

function ACOES.ClasseTrocada(ponto, _, dados)
	local classe = Catalogo.classe(dados.classe)
	local onde = meuCorpo() or ponto.Position
	local tom = if dados.classe == "arqueiro" then VERDE elseif dados.classe == "mago" then AZUL else OURO
	Brilhos.clarao(tom, 0.45, 0.5)
	Brilhos.coluna(onde - Vector3.new(0, 2.8, 0), tom, 20, 3, 2.2)
	Brilhos.espirais(onde - Vector3.new(0, 2.6, 0), tom, 3, 2.2, 5, 1.8)
	Brilhos.aneis(onde - Vector3.new(0, 2.8, 0), tom, 9, 3)
	Brilhos.centelhas(onde, tom, 46, 0.9, 2)
	Efeitos.som("Tchim", onde, 0.95)
	Efeitos.som("Sininhos", onde, 1)
	Efeitos.som("Aparo", onde, 0.9, 0.6)
	Efeitos.tremer(0.3)
	if classe then recado("Agora você é " .. string.lower(classe.nome) .. "!", "Golpe especial: " .. classe.golpe.nome .. ".") end
end

function ACOES.Farol(ponto, _, dados)
	local onde = ponto.Position
	Brilhos.clarao(BRASA, 0.5, 0.5)
	Brilhos.coluna(onde, BRASA, 22, 3.4, 2.4)
	Brilhos.aneis(onde, BRASA, 14, 3)
	Brilhos.centelhas(onde, BRASA, 70, 1, 2)
	Efeitos.som("Tchim", onde, 0.8)
	Efeitos.tremer(0.35)
	if dados.moedas > 0 then Efeitos.recompensa(onde + Vector3.new(0, 1.5, 0), { xp = 0, moedas = dados.moedas }) end
	recado("O farol está aceso!", string.format("A luz corre a ilha por %s.%s", quanto(dados.dura), if dados.moedas > 0 then " O faroleiro pagou " .. dados.moedas .. " moedas." else ""))
end

function ACOES.Fonte(ponto, _, dados)
	local onde = meuCorpo() or ponto.Position
	Brilhos.clarao(AZUL, 0.4, 0.5)
	Brilhos.coluna(ponto.Position, AZUL, 20, 3, 2.4)
	Efeitos.som("Tchim", onde, 1.05)
	Efeitos.som("Sininhos", onde, 1)
	Brilhos.espirais(onde - Vector3.new(0, 2.6, 0), AZUL, 3, 2.2, 5, 2)
	Brilhos.aneis(onde - Vector3.new(0, 2.8, 0), AZUL, 8, 3)
	Brilhos.centelhas(onde, AZUL, 40, 0.8, 2)
	Brilhos.lampada(onde, AZUL.cor, 14, 1.6, 2)
	recado("Bênção da Vigília!", string.format("Vida cheia e %d%% mais dano por %s.", dados.dano, quanto(dados.dura)))
end

-- PESCA: todos veem a linha e a boia. Recado, tremor e moedas são só de quem pescou.
local function rotuloDaVara(prompt: ProximityPrompt, chamada: string)
	-- Apagar e acender faz o botão do centro ler o texto novo.
	prompt.Enabled = false
	prompt.ActionText = chamada
	task.delay(0.1, function() prompt.Enabled = true end)
end

function ACOES.LinhaNaAgua(ponto, prompt, dados)
	Linha.lancar(ponto)
	Efeitos.som("Flecha", ponto.Position, 0.7, 0.5)
	if dados.jogador ~= jogador then return end
	rotuloDaVara(prompt, "Puxar a linha")
	recado("Linha na água", "Espere a boia afundar e puxe na hora.")
end

function ACOES.Fisgada(ponto, _, dados)
	local boia = Linha.fisgar(ponto)
	Efeitos.som("Gosma", boia, 1.5)
	if dados.jogador ~= jogador then return end
	Efeitos.som("Alerta", ponto.Position, 1.5)
	Efeitos.tremer(0.2)
	recado("Fisgou!", "Puxe agora!")
end

local FUGAS: { [string]: { string } } = {
	Cedo = { "Cedo demais", "O peixe se assustou. Espere a boia afundar." },
	Tarde = { "Escapou!", "O peixe levou a isca. Tente de novo." },
}
local TONS = { AZUL, VERDE, OURO }
function ACOES.LinhaSolta(ponto, prompt, dados)
	local meu = dados.jogador == jogador
	local boia = Linha.recolher(ponto, dados.peixe)
	if meu then rotuloDaVara(prompt, "Lançar a linha") end
	if dados.motivo == "Pegou" then
		local peixe, tom = Catalogo.lugares.pesca.peixes[dados.peixe], TONS[dados.peixe]
		local raro = dados.peixe == #TONS
		Efeitos.som("Gosma", boia, 1.2)
		Brilhos.centelhas(boia + Vector3.yAxis, tom, if raro then 60 else 26, 0.9, 1.4)
		Brilhos.aneis(boia + Vector3.new(0, 0.3, 0), tom, if raro then 9 else 5, 2)
		if raro then Brilhos.coluna(boia, tom, 18, 2.6, 2.4) end
		if not meu then return end
		task.wait(0.55)
		local onde = (meuCorpo() or ponto.Position) + Vector3.new(0, 1.5, 0)
		Efeitos.som("Tchim", onde, if raro then 0.9 else 1.2)
		if raro then
			Efeitos.som("Sininhos", onde, 1)
			Brilhos.clarao(OURO, 0.4, 0.5)
			Efeitos.tremer(0.35)
		end
		if dados.moedas > 0 then Efeitos.recompensa(onde, { xp = 0, moedas = dados.moedas }) end
		recado(if raro then "Peixe dourado!" else peixe.nome .. "!", string.format("%s%s", if dados.moedas > 0 then dados.moedas .. " moedas para a sua bolsa." else "Bela pescaria.", if dados.acabou then " O cardume foi embora." else ""))
	elseif meu and FUGAS[dados.motivo] then
		Efeitos.som("Bloqueio", ponto.Position, 0.7)
		recado(FUGAS[dados.motivo][1], FUGAS[dados.motivo][2])
	end
end

function ACOES.Bau(ponto, prompt, dados)
	local bau = ponto:FindFirstAncestorOfClass("Model")
	local tampa = bau and bau:FindFirstChild("Tampa")
	if not bau or not tampa or not tampa:IsA("Model") or tampas[tampa] then return end
	tampas[tampa] = true
	prompt.Enabled = false
	local fechada = tampa:GetPivot()
	local boca = ponto.Position + Vector3.new(0, ponto.Size.Y * 0.3, 0)
	Efeitos.som("Bloqueio", boca, 0.6)
	task.wait(0.3)
	Efeitos.som("Quebra", boca, 1.2)
	Efeitos.som("Tchim", boca, 1.2)
	task.spawn(girar, tampa, fechada, 0, -78, 0.5)
	Brilhos.lampada(boca + Vector3.yAxis, OURO.cor, 12, 1.6, 2.6)
	Brilhos.coluna(boca - Vector3.new(0, 0.6, 0), OURO, 8, 1.6, 2)
	Brilhos.centelhas(boca, OURO, 34, 0.8, 1.6)
	Efeitos.recompensa(boca + Vector3.yAxis, { xp = 0, moedas = dados.moedas })
	recado("Você achou um baú!", dados.moedas .. " moedas para a sua bolsa.")
	task.wait(dados.espera - 0.3)
	girar(tampa, fechada, -78, 0, 0.4)
	prompt.Enabled = true
	tampas[tampa] = nil
end

-- GAVETAS: uma delas desliza, mostra o que tinha e fecha sozinha.
local gavetas: { [Instance]: boolean } = {}
function ACOES.Revirar(ponto)
	local comoda = ponto.Parent
	local gaveta = comoda and comoda:FindFirstChild("Gaveta " .. math.random(1, 3))
	if not comoda or not gaveta or not gaveta:IsA("BasePart") or gavetas[comoda] then return end
	gavetas[comoda] = true
	local fechada = gaveta.CFrame
	Efeitos.som("Cravar", ponto.Position, 0.7)
	-- A frente da cômoda é o lado em que fica o ponto de uso.
	local frente = ponto.CFrame.LookVector
	if frente:Dot(ponto.Position - fechada.Position) < 0 then frente = -frente end
	TweenService:Create(gaveta, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = fechada + frente * 0.85 }):Play()
	task.wait(4.5)
	if gaveta.Parent then
		TweenService:Create(gaveta, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { CFrame = fechada }):Play()
		task.wait(0.4)
	end
	gavetas[comoda] = nil
end

function ACOES.Gaveta(ponto, _, dados)
	local onde = ponto.Position + Vector3.new(0, 1.2, 0)
	if dados.moedas == 0 then
		Efeitos.som("Bloqueio", onde, 0.7)
		recado("Gaveta vazia", "Só meias velhas e poeira.")
		return
	end
	Efeitos.som("Tchim", onde, 1.25)
	Brilhos.centelhas(onde, OURO, 18, 0.5, 1.2)
	Efeitos.recompensa(onde, { xp = 0, moedas = dados.moedas })
	recado("Na surdina!", if dados.moedas == 1 then "1 moeda para a sua bolsa." else dados.moedas .. " moedas para a sua bolsa.")
end

function ACOES.Flagrante(ponto, _, dados)
	Efeitos.som("Alerta", ponto.Position, 1)
	Efeitos.tremer(0.35)
	recado("Pego no flagra!", "O " .. string.lower(dados.nome):gsub("Ã", "ã") .. " viu você. Lute ou fuja!")
end

function ACOES.Rendicao(ponto, _, dados)
	local onde = meuCorpo() or ponto.Position
	Efeitos.som("Tchim", onde, 0.9)
	Brilhos.aneis(onde - Vector3.new(0, 2.8, 0), OURO, 7, 2)
	if dados.achou then Efeitos.recompensa(ponto.Position + Vector3.new(0, 1.2, 0), { xp = 0, moedas = dados.moedas }) end
	recado("Ele se rendeu!", if dados.moedas > 0 then "O que você achou na gaveta é seu." else "Pena que a gaveta não deu nada.")
end

function ACOES.Devolucao(ponto, _, dados)
	Efeitos.som("Bloqueio", meuCorpo() or ponto.Position, 0.6)
	local sumiu = if dados.moedas == 0 then "" elseif dados.moedas == 1 then "A moeda voltou para o dono. " else "As " .. dados.moedas .. " moedas voltaram para o dono. "
	recado("O dono levou a melhor", sumiu .. "Ele não fala com você por " .. quanto(dados.raiva) .. ".")
end

-- Já sentado, os outros assentos param de chamar e sobra o que dá para fazer dali, como comer.
local function acompanhar(personagem: Model)
	local humanoide = personagem:WaitForChild("Humanoid", 10)
	if not humanoide or not humanoide:IsA("Humanoid") then return end
	local function trocar(sentado: boolean)
		for _, prompt in CollectionService:GetTagged("UsoVigilia") do
			local assento = prompt.Parent
			if prompt:IsA("ProximityPrompt") and assento and assento:IsA("Seat") then
				prompt.Enabled = not sentado and assento.Occupant == nil
			end
		end
	end
	humanoide.Seated:Connect(trocar)
	humanoide.Died:Connect(function() trocar(false) end)
	trocar(false)
end
jogador.CharacterAdded:Connect(acompanhar)

-- O pedestal da própria classe chama para a prova do próximo grau.
local function nomearPedestais()
	local grau = (tonumber(jogador:GetAttribute("Grau")) or 1) + 1
	local regra = Catalogo.graus[grau]
	for _, prompt in CollectionService:GetTagged("UsoVigilia") do
		local classe = Catalogo.classe(prompt:GetAttribute("Classe"))
		if classe and prompt:IsA("ProximityPrompt") then
			local minha = jogador:GetAttribute("Classe") == classe.id
			prompt.ActionText = if not minha then "Seguir como " .. string.lower(classe.nome) elseif regra then "Prova: " .. Catalogo.nomeDoGrau(classe.id, grau) else Catalogo.nomeDoGrau(classe.id, grau - 1)
		end
	end
end
for _, nome in { "Classe", "Grau" } do jogador:GetAttributeChangedSignal(nome):Connect(nomearPedestais) end
CollectionService:GetInstanceAddedSignal("UsoVigilia"):Connect(function() task.defer(nomearPedestais) end)
nomearPedestais()
if jogador.Character then task.spawn(acompanhar, jogador.Character) end

aviso.OnClientEvent:Connect(function(acao: string, prompt: Instance?, dados: any)
	-- O fim da prova vale mesmo com o santuário já fora deste aparelho.
	if acao == "GrauNovo" or acao == "ProvaPerdida" then fecharPlacar() end
	local fazer = ACOES[acao]
	local ponto = prompt and prompt.Parent
	-- O lugar pode não estar carregado neste aparelho.
	if fazer and prompt and prompt:IsA("ProximityPrompt") and ponto and ponto:IsA("BasePart") then fazer(ponto, prompt, dados) end
end)
