--!strict
-- Conversa com o vigia e com o povo da vila: retrato, falas curtas e respostas.
-- Só apresenta e pede. O servidor confere a distância e decide aceite e recompensa.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia"))

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local pedido = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Conversa") :: RemoteEvent
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local cores, escrever, quadro = Pecas.cores, Pecas.escrever, Pecas.quadro
local RONDA, CARGA, CHEFE = Catalogo.missoes.vigilia, Catalogo.missoes.carga, Catalogo.missoes.chefe
local ABERTA = "ConversaAberta" -- atributo lido pelas outras telas
local LETRAS_POR_SEGUNDO = 55
local DISTANCIA = 11

type Opcao = { texto: string, faz: () -> () }
type Fala = { texto: string, opcoes: { Opcao }, paga: string? }

local tela = Instance.new("ScreenGui")
tela.Name = "Conversa"
tela.ResetOnSpawn = false
tela.DisplayOrder = 12
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Enabled = false

local caixa, folha = Pecas.painel(tela, "Fala")
caixa.AnchorPoint = Vector2.new(0.5, 1)
local fita = Pecas.fita(caixa, "Vigia do cais", 176)
local retrato = quadro(folha, "Retrato", rgb(62, 50, 44))
Pecas.sombrear(retrato, rgb(120, 104, 96))
Pecas.traco(retrato, cores.ouro, 2)
local janela = Instance.new("ViewportFrame")
janela.Name = "Rosto"
janela.BackgroundTransparency, janela.Size = 1, UDim2.fromScale(1, 1)
janela.Ambient, janela.LightColor = rgb(150, 138, 128), rgb(255, 236, 208)
janela.Parent = retrato
Pecas.envelhecer(retrato, rgb(10, 6, 4), 0.5, 14)
local fala = escrever(folha, "Texto", "", Enum.Font.Garamond, cores.tinta)
fala.TextWrapped, fala.TextYAlignment = true, Enum.TextYAlignment.Top
-- Tocar no pergaminho mostra a fala inteira.
local adiantar = Instance.new("TextButton")
adiantar.Name, adiantar.Text, adiantar.BackgroundTransparency, adiantar.Selectable = "Adiantar", "", 1, false
adiantar.AutoButtonColor, adiantar.Size, adiantar.ZIndex = false, UDim2.fromScale(1, 1), 0
adiantar.Parent = folha

local paga = quadro(folha, "Recompensa", cores.papel)
paga.BackgroundTransparency = 1
-- O prêmio de cada missão, na ordem em que aparece.
type Ganho = { icone: Frame, texto: TextLabel }
local premios: { [string]: { Ganho } } = {}
for id, missao in { vigilia = RONDA, carga = CARGA, chefe = CHEFE } do
	local item = missao.entrega.item and Catalogo.itens[missao.entrega.item]
	local ganhos: { Ganho } = {}
	for _, dados in {
		{ "Moeda", tostring(missao.entrega.moedas) .. " moedas", rgb(158, 106, 32) },
		if item then { item.espaco, item.nome, rgb(104, 62, 36) } else {},
		{ "Crítico", tostring(missao.entrega.xp) .. " de experiência", rgb(150, 36, 30) },
	} do
		if not dados[1] then continue end
		local icone = quadro(paga, "Icone", cores.papel)
		icone.BackgroundTransparency = 1
		Pecas.desenharGlifo(icone, dados[1] :: string, dados[3] :: Color3, 0, 1)
		table.insert(ganhos, { icone = icone, texto = escrever(paga, "Ganho", dados[2] :: string, Enum.Font.Garamond, cores.tinta) })
	end
	premios[id] = ganhos
end

local botoes = { Pecas.botaoVinho(folha, "Primeira", ""), Pecas.botaoMadeira(folha, "Segunda", "") }
for n, b in botoes do b.SelectionOrder = n end

local function por(o: GuiObject, x: number, y: number, l: number, a: number)
	o.Position, o.Size = px(math.round(x), math.round(y)), px(math.round(l), math.round(a))
end

local atual: Fala? = nil
local function arrumar()
	local tam = tela.AbsoluteSize
	if tam.X < 10 or tam.Y < 10 then return end
	local emPe = tam.X < 560
	local compacto = emPe or tam.Y < 480
	local largura = if emPe then tam.X - 16 elseif compacto then math.min(tam.X - 24, 640) else math.min(tam.X - 40, 800)
	local altura = if emPe then 242 elseif compacto then 178 else 232
	caixa.Position, caixa.Size = UDim2.new(0.5, 0, 1, if compacto then -10 else -34), px(largura, altura)
	local dentroX, dentroY = largura - 16, altura - 16
	local foto = if emPe then 92 elseif compacto then 128 else 180
	local borda = if compacto then 16 else 18
	por(retrato, borda, borda, foto, foto)
	local x = borda + foto + (if compacto then 14 else 22)
	local util = dentroX - x - borda
	local topo = if compacto then 18 else 24
	fala.TextSize = if emPe then 20 elseif compacto then 20 else 27
	local botaoAlto = if compacto then 40 else 46
	local yBotao = dentroY - botaoAlto - (if compacto then 12 else 15)
	local linhaPaga = if compacto then 20 else 26
	local yPaga = yBotao - linhaPaga - (if compacto then 5 else 9)
	por(fala, x, topo, util, (if atual and atual.paga then yPaga else yBotao) - topo - 4)
	por(paga, if emPe then borda else x, yPaga, if emPe then dentroX - borda * 2 else util, linhaPaga)
	local lado = if compacto then 14 else 19
	for id, ganhos in premios do
		local passo = 0
		for _, g in ganhos do
			g.icone.Visible, g.texto.Visible = atual ~= nil and atual.paga == id, atual ~= nil and atual.paga == id
			g.texto.TextSize = if compacto then 16 else 21
			por(g.icone, passo, (linhaPaga - lado) / 2, lado, lado)
			local largo = g.texto.TextBounds.X
			por(g.texto, passo + lado + 5, 0, largo + 4, linhaPaga)
			passo += lado + 5 + largo + (if compacto then 13 else 22)
		end
	end
	local larguraBotao = if emPe then (dentroX - borda * 2 - 10) / 2 elseif compacto then 150 else 188
	local direita = dentroX - borda
	for n, b in botoes do
		-- A resposta principal fica na ponta direita.
		por(b, direita - larguraBotao * n - 10 * (n - 1), yBotao, larguraBotao, botaoAlto)
		b.TextSize = if compacto then 22 else 27
	end
	local escala = fita:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Scale, escala.Parent = if compacto then 0.8 else 1, fita
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

local som: ((string) -> ())? = nil
local digitacao = 0
local completa = true
local function completar()
	digitacao += 1
	completa = true
	fala.MaxVisibleGraphemes = -1
end

local function rotular()
	local f = atual
	if not f then return end
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	for n, b in botoes do
		local o = f.opcoes[n]
		b.Visible = o ~= nil
		if o then b.Text = if teclado then Pecas.comTecla(o.texto, if n == 1 then "E" else "Q", 16) else o.texto end
	end
end

local function dizer(f: Fala)
	atual = f
	fala.Text, fala.MaxVisibleGraphemes = f.texto, 0
	paga.Visible = f.paga ~= nil
	arrumar()
	rotular()
	if som then som("Toque") end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = botoes[1] end
	digitacao += 1
	completa = false
	local vez = digitacao
	task.spawn(function()
		local total, inicio = utf8.len(f.texto) or #f.texto, os.clock()
		while digitacao == vez do
			local n = math.floor((os.clock() - inicio) * LETRAS_POR_SEGUNDO)
			if n >= total then completar() return end
			fala.MaxVisibleGraphemes = n
			task.wait()
		end
	end)
end

-- ABRIR E FECHAR
local restaurar: (() -> ())? = nil
local conexoes: { RBXScriptConnection } = {}
local function fechar()
	local voltar = restaurar
	if not voltar then return end
	restaurar, atual = nil, nil
	for _, c in conexoes do c:Disconnect() end
	table.clear(conexoes)
	completar()
	voltar()
	playerGui:SetAttribute(ABERTA, false)
end

-- FALAS
local comecar: () -> ()
local NUMEROS = { "um", "dois", "três", "quatro", "cinco" }
local function porExtenso(n: number): string
	return NUMEROS[n] or tostring(n)
end
local function restantes(n: number, nome: string): string
	return if n == 1 then string.format("Falta um %s.", nome) else string.format("Faltam %s %ss.", porExtenso(n), nome)
end

-- Pede ao servidor e só segue quando a missão muda de verdade.
local function pedir(resposta: string, missao: string, esperado: string, depois: Fala)
	pedido:FireServer(resposta)
	local vez, limite = restaurar, os.clock() + 2
	atual = nil
	for _, b in botoes do b.Visible = false end
	while restaurar == vez and jogador:GetAttribute(missao) ~= esperado and os.clock() < limite do task.wait() end
	if restaurar ~= vez then return end
	if jogador:GetAttribute(missao) == esperado then
		if som then som(if esperado == "Concluida" then "Aco" else "Papel") end
		dizer(depois)
	else
		dizer({ texto = "Como é? Chegue mais perto, meus ouvidos já não são os mesmos.", opcoes = { { texto = "De novo", faz = function() comecar() end }, { texto = "Sair", faz = fechar } } })
	end
end

local ate = { texto = "Até logo", faz = fechar }
local falas: { [string]: () -> Fala } = {
	Disponivel = function()
		return {
			texto = "Chegou em má hora. Bandidos tomaram a trilha da costa e nenhuma carga passa mais por lá.",
			opcoes = { { texto = "Continuar", faz = function()
				dizer({
					texto = string.format("Eu mesmo iria, se os joelhos deixassem. Vença %s deles e as botas boas que guardei são suas.", porExtenso(RONDA.alvo)),
					paga = "vigilia",
					opcoes = {
						{ texto = "Aceitar", faz = function()
							pedir("Aceitar", "MissaoVigilia", "EmCurso", { texto = "Assim é que se fala. Siga as pedras a oeste. E olho aberto: quando a lâmina brilhar, saia da frente.", opcoes = { ate } })
						end },
						{ texto = "Agora não", faz = fechar },
					},
				})
			end }, ate },
		}
	end,
	EmCurso = function()
		local faltam = RONDA.alvo - (tonumber(jogador:GetAttribute("BandidosVencidos")) or 0)
		return { texto = restantes(faltam, "bandido") .. " Eles rondam as pedras a oeste. Se faltar fôlego, recue e respire antes de voltar.", opcoes = { { texto = "Já vou", faz = fechar } } }
	end,
	ParaEntregar = function()
		return {
			texto = "Ouvi a correria daqui. Quem diria, a trilha está livre! Trato é trato: tome o que é seu.",
			paga = "vigilia",
			opcoes = { { texto = "Receber", faz = function()
				pedir("Entregar", "MissaoVigilia", "Concluida", { texto = "As botas estão na sua bolsa. Calce logo, antes que eu mude de ideia. E apareça, serviço aqui não falta.", opcoes = { ate } })
			end } },
		}
	end,
}
-- O pedido em curso e a troca por outro. Serve sempre que não há missão nova.
local function falarDoPedido(antes: string): Fala
	local tarefa = Catalogo.pedido(jogador:GetAttribute("Pedido"))
	if not tarefa then return { texto = antes, opcoes = { ate } } end
	return {
		texto = string.format("%s Enquanto isso, meu pedido é este: %s Pago assim que terminar.", antes, string.lower(string.sub(tarefa.texto, 1, 1)) .. string.sub(tarefa.texto, 2)),
		opcoes = { { texto = "Já vou", faz = fechar }, { texto = "Tem outro?", faz = function()
			local anterior, vez, limite = jogador:GetAttribute("Pedido"), restaurar, os.clock() + 2
			pedido:FireServer("TrocarPedido")
			while restaurar == vez and jogador:GetAttribute("Pedido") == anterior and os.clock() < limite do task.wait() end
			if restaurar ~= vez then return end
			local novo = Catalogo.pedido(jogador:GetAttribute("Pedido"))
			if novo and novo.id ~= anterior then
				if som then som("Papel") end
				dizer({ texto = "Está bem, tenho este aqui. " .. novo.texto, opcoes = { { texto = "Já vou", faz = fechar } } })
			else
				dizer({ texto = "Calma, mal acabei de lhe dar um. Volte daqui a pouco.", opcoes = { ate } })
			end
		end } },
	}
end
local falasCarga: { [string]: () -> Fala } = {
	Disponivel = function()
		if (tonumber(jogador:GetAttribute("Nivel")) or 1) < CARGA.nivel then
			return falarDoPedido(string.format("Tenho serviço mais pesado, mas só no nível %d.", CARGA.nivel))
		end
		return {
			texto = "Agora sim, tem braço para isto. Os bandidos levaram um caixote da vila para o acampamento deles, além das ruínas.",
			opcoes = { { texto = "Continuar", faz = function()
				dizer({
					texto = string.format("Vença %s guardas, pegue o caixote e traga de volta. Tenho um colete de couro que vai servir em você.", porExtenso(CARGA.alvo)),
					paga = "carga",
					opcoes = {
						{ texto = "Aceitar", faz = function()
							pedir("AceitarCarga", "MissaoCarga", "EmCurso", { texto = "Eles batem mais forte que os da costa. Enfrente um de cada vez e não largue o escudo à toa.", opcoes = { ate } })
						end },
						{ texto = "Agora não", faz = fechar },
					},
				})
			end }, ate },
		}
	end,
	EmCurso = function()
		local faltam = CARGA.alvo - (tonumber(jogador:GetAttribute("GuardasVencidos")) or 0)
		return { texto = restantes(faltam, "guarda") .. " O acampamento fica além das ruínas, entre duas torres de madeira.", opcoes = { { texto = "Já vou", faz = fechar } } }
	end,
	ParaRecolher = function()
		return { texto = "Venceu os guardas e voltou de mãos vazias? O caixote está lá, perto da carroça. Vá antes que cheguem outros.", opcoes = { { texto = "Já vou", faz = fechar } } }
	end,
	ParaEntregar = function()
		return {
			texto = "Esse é o caixote! E inteiro, ainda por cima. Ponha aqui no chão e tome o que combinamos.",
			paga = "carga",
			opcoes = { { texto = "Entregar", faz = function()
				pedir("EntregarCarga", "MissaoCarga", "Concluida", { texto = "O colete está na sua bolsa. Vista antes da próxima briga, que couro guardado não protege ninguém.", opcoes = { ate } })
			end } },
		}
	end,
}
local falasChefe: { [string]: () -> Fala } = {
	Disponivel = function()
		if (tonumber(jogador:GetAttribute("Nivel")) or 1) < CHEFE.nivel then
			return falarDoPedido(string.format("O chefe deles é outra história. Volte no nível %d.", CHEFE.nivel))
		end
		return {
			texto = "Está na hora de cortar o mal pela raiz. O chefe deles fez de uma ruína a sua arena, a oeste do acampamento.",
			opcoes = { { texto = "Continuar", faz = function()
				dizer({
					texto = "Derrube o homem e eu pago bem. O baú dele fica ao lado do trono, e o que sair de lá é seu.",
					paga = "chefe",
					opcoes = {
						{ texto = "Aceitar", faz = function()
							pedir("AceitarChefe", "MissaoChefe", "EmCurso", { texto = "Quando ele rugir e saltar, corra para fora do círculo. O chão inteiro vai junto com aquele punho.", opcoes = { ate } })
						end },
						{ texto = "Agora não", faz = fechar },
					},
				})
			end }, ate },
		}
	end,
	EmCurso = function()
		return { texto = "O chefe ainda está de pé. Bata logo depois do soco, que é quando ele demora a levantar.", opcoes = { { texto = "Já vou", faz = fechar } } }
	end,
	ParaEntregar = function()
		return {
			texto = "Ouvi o tombo daqui! Então ele caiu mesmo. A vila inteira vai dormir melhor esta noite.",
			paga = "chefe",
			opcoes = { { texto = "Receber", faz = function()
				pedir("EntregarChefe", "MissaoChefe", "Concluida", { texto = "Sempre aparece outro querendo o trono. Se quiser mais um baú, sabe onde fica a arena.", opcoes = { ate } })
			end } },
		}
	end,
	Concluida = function()
		return falarDoPedido("Bandido é como maré: sempre volta.")
	end,
}
-- Quem não dá missão só conversa. O nome vem do atributo Quem, no prompt.
local quem: string? = nil
local zanga: string? = nil
local PESSOAS: { [string]: () -> Fala } = {
	["Tecelão"] = function()
		return {
			texto = "Pode entrar e se aquecer. Só cuidado com o tear, que o fio embaraça.",
			opcoes = { { texto = "Mora aqui há muito?", faz = function()
				dizer({ texto = "Desde que o cais tinha uma tábua só. Guardo umas moedinhas para a velhice. E não, não digo onde.", opcoes = { ate } })
			end }, ate },
		}
	end,
	Pescador = function()
		return {
			texto = "A maré hoje está braba. Melhor ficar perto do fogo.",
			opcoes = { { texto = "Alguma dica?", faz = function()
				dizer({ texto = "Escute a mata antes de entrar nela. Lobo avisa. Slime, não.", opcoes = { ate } })
			end }, { texto = "Onde dá peixe?", faz = function()
				dizer({ texto = "Na ponta do quebra-mar, depois da escada de pedra. Deixei três varas armadas. Só puxe quando a boia afundar. E dizem que há um peixe dourado por lá.", opcoes = { ate } })
			end }, ate },
		}
	end,
	Lenhador = function()
		return {
			texto = "Se a ponte ranger, é normal. Fui eu que cortei a madeira.",
			opcoes = { { texto = "Isso me acalma.", faz = function()
				dizer({ texto = "Que bom! Agora, uma coisa: na minha casa, visita não mexe em gaveta.", opcoes = { ate } })
			end }, ate },
		}
	end,
	Faroleiro = function()
		return {
			texto = "Suba com calma, que são cinquenta e dois degraus. Meus joelhos já contaram cada um.",
			opcoes = { { texto = "Posso ajudar?", faz = function()
				dizer({
					texto = string.format("A chama anda fraca. Acenda o braseiro lá em cima e eu pago %d moedas. A luz alcança a ilha inteira.", Catalogo.lugares.farol.moedas),
					opcoes = { { texto = "Vou subir", faz = fechar } },
				})
			end }, ate },
		}
	end,
	Estalajadeiro = function()
		return {
			texto = "Entre, entre! Aqui tem fogo aceso, comida quente e cama limpa.",
			opcoes = { { texto = "O que tem?", faz = function()
				dizer({
					texto = "O ensopado do balcão é por conta da casa e cura qualquer arranhão. As camas ficam lá em cima: quem dorme bem recupera o fôlego mais rápido.",
					opcoes = { { texto = "Que mais?", faz = function()
						dizer({ texto = "Um hóspede jurou que esqueceu um baú num dos quartos. Eu nunca achei. Se achar, é seu.", opcoes = { ate } })
					end }, ate },
				})
			end }, ate },
		}
	end,
	Ferreiro = function()
		return {
			texto = "Cuidado com as faíscas! Traga três armas iguais em tipo e raridade e eu bato até virar uma melhor.",
			opcoes = {
				{ texto = "Juntar armas", faz = function()
					fechar()
					playerGui:SetAttribute("ForjaAberta", true)
				end },
				{ texto = "Posso ajudar?", faz = function()
					dizer({ texto = string.format("A bigorna está aí. %d marteladas bem dadas e eu pago pelo serviço.", Catalogo.lugares.bigorna.golpes), opcoes = { { texto = "Vamos lá", faz = fechar } } })
				end },
			},
		}
	end,
}
comecar = function()
	-- Quem foi roubado e levou a melhor fica um tempo sem conversa.
	local ateQuando = if zanga then jogador:GetAttribute(zanga) else nil
	if typeof(ateQuando) == "number" and ateQuando > workspace:GetServerTimeNow() then
		dizer({ texto = "Com você eu não falo. Eu vi o que fez na minha gaveta.", opcoes = { ate } })
		return
	end
	local pessoa = quem and PESSOAS[quem]
	if pessoa then dizer(pessoa()) return end
	local fase, lista = jogador:GetAttribute("MissaoVigilia"), falas
	if fase == "Concluida" then fase, lista = jogador:GetAttribute("MissaoCarga"), falasCarga end
	if fase == "Concluida" and lista == falasCarga then fase, lista = jogador:GetAttribute("MissaoChefe"), falasChefe end
	local montar = lista[if typeof(fase) == "string" then fase else "Disponivel"]
	if montar then dizer(montar()) else fechar() end
end

-- O rosto do vigia, copiado do personagem do mapa.
local function retratar(vigia: Model)
	janela:ClearAllChildren()
	vigia.Archivable = true
	local mundo = Instance.new("WorldModel")
	mundo.Parent = janela
	local copia = vigia:Clone()
	for _, d in copia:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("Light") or d:IsA("Sound") then d:Destroy() end
		if d:IsA("BasePart") then d.Anchored = true end
	end
	copia.Parent = mundo
	local cabeca = copia:FindFirstChild("Head")
	if not cabeca or not cabeca:IsA("BasePart") then return end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 26
	local alvo = cabeca.CFrame * CFrame.new(0, -0.12, 0)
	camera.CFrame = CFrame.lookAt((alvo * CFrame.new(-1.9, 0.25, -6.6)).Position, alvo.Position)
	-- A luz vem de quem olha, um pouco de cima.
	janela.LightDirection = (alvo.Position - camera.CFrame.Position).Unit + Vector3.new(0, -0.45, 0)
	camera.Parent = janela
	janela.CurrentCamera = camera
end

local function abrir(prompt: ProximityPrompt)
	local vigia = prompt:FindFirstAncestorOfClass("Model")
	local raizVigia = vigia and vigia:FindFirstChild("HumanoidRootPart")
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if restaurar or not vigia or not raizVigia or not raizVigia:IsA("BasePart") or not raiz or not raiz:IsA("BasePart")
		or not humanoide or humanoide.Health <= 0 or playerGui:GetAttribute("MochilaVigiliaAberta")
		or playerGui:GetAttribute("EvolucaoAberta") or playerGui:GetAttribute("AparenciaAberta") or playerGui:GetAttribute("AjustesAbertos") or playerGui:GetAttribute("LojaAberta") or not playerGui:GetAttribute("EscolhaConcluida") then return end
	som = som or Sala.sonoplastia(tela)
	local nome = prompt:GetAttribute("Quem")
	quem = if typeof(nome) == "string" then nome else nil
	local marca = prompt:GetAttribute("Zanga")
	zanga = if typeof(marca) == "string" then marca else nil
	local titulo = fita:FindFirstChild("Nome", true)
	if titulo and titulo:IsA("TextLabel") then titulo.Text = quem or "Vigia do cais" end
	retratar(vigia)
	local toque = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	ProximityPromptService.Enabled = false
	restaurar = function()
		tela.Enabled = false
		GuiService.TouchControlsEnabled = toque
		GuiService.SelectedObject = nil
		ProximityPromptService.Enabled = true
	end
	local vida = humanoide.Health
	table.insert(conexoes, humanoide.HealthChanged:Connect(function(nova)
		if nova < vida - 0.5 then fechar() end
		vida = nova
	end))
	table.insert(conexoes, jogador.CharacterRemoving:Connect(fechar))
	-- Andar para longe encerra a conversa.
	local vez = restaurar
	task.spawn(function()
		while restaurar == vez do
			if not raiz.Parent or (raiz.Position - raizVigia.Position).Magnitude > DISTANCIA then fechar() return end
			task.wait(0.15)
		end
	end)
	playerGui:SetAttribute(ABERTA, true)
	tela.Enabled = true
	comecar()
	if som then som("Papel") end
	-- Sobe da borda da tela. A posição fica livre para a disposição de cada aparelho.
	caixa.AnchorPoint = Vector2.new(0.5, 0.78)
	TweenService:Create(caixa, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { AnchorPoint = Vector2.new(0.5, 1) }):Play()
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, autor)
	if (prompt.Name == "Falar com a vigia" or prompt.Name == "Conversar") and autor == jogador then abrir(prompt) end
end)

-- RESPOSTAS
local function responder(n: number)
	local f = atual
	local o = f and f.opcoes[n]
	if o then o.faz() end
end
for n, b in botoes do b.Activated:Connect(function() responder(n) end) end
adiantar.Activated:Connect(completar)

local contexto = Instance.new("InputContext")
contexto.Name = "ConversaComVigia"
contexto.Enabled = false
for nome, teclas in { Primeira = { Enum.KeyCode.E, Enum.KeyCode.Return }, Segunda = { Enum.KeyCode.Q, Enum.KeyCode.ButtonB } } do
	local acao = Instance.new("InputAction")
	acao.Name = nome
	for _, tecla in teclas do
		local ligacao = Instance.new("InputBinding")
		ligacao.KeyCode, ligacao.Parent = tecla, acao
	end
	acao.Pressed:Connect(function()
		if UserInputService:GetFocusedTextBox() then return end
		-- O primeiro toque mostra a fala inteira. O seguinte responde.
		if nome == "Primeira" and not completa then completar() else responder(if nome == "Primeira" then 1 else 2) end
	end)
	acao.Parent = contexto
end
contexto.Parent = script
playerGui:GetAttributeChangedSignal(ABERTA):Connect(function()
	local aberta = playerGui:GetAttribute(ABERTA) == true
	-- Espera soltar a tecla que abriu a conversa.
	if aberta then task.wait(0.2) end
	contexto.Enabled = playerGui:GetAttribute(ABERTA) == true
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rotular)
tela.Parent = playerGui
