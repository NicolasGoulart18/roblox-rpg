--!strict
-- O que o jogador pode usar nos lugares do mapa: sentar, comer, dormir, bater na bigorna, acender o farol, beber da fonte, trocar de classe, pescar e abrir baús.
-- Cada ponto é um ProximityPrompt com a etiqueta UsoVigilia e o atributo Uso. O servidor confere e paga.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Casas = require(script.Parent.Casas)
local Pesca = require(script.Parent.Pesca)
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)

local Lugares = {}
local ETIQUETA = "UsoVigilia"
local FOLGA = 3
local SONO = 3.2 -- segundos deitado, com a tela escura
local CALMA = 6 -- segundos sem levar dano antes de comer ou dormir
local REGRAS = Catalogo.lugares

-- "perfil" chega quando o progresso carrega. As esperas ficam nele, para trocar de servidor não zerar nada.
type Perfil = PerfilPersonagem.Dados
type Estado = { perfil: Perfil, ocupadoAte: number, golpes: number, feridoEm: number }
type Uso = (jogador: Player, estado: Estado, personagem: Model, humanoide: Humanoid, raiz: BasePart, prompt: ProximityPrompt) -> ()

function Lugares.iniciar(rede: Instance, premiar: (Player, number) -> boolean, animar: (Model, string, number, number) -> (),
	cobrar: (Player, number) -> number, lutar: Casas.Luta, trocarClasse: (Player, unknown) -> (boolean, string?),
	perfilDe: (Player) -> Perfil?, reter: (Player, number) -> (),
	provar: (Player, Model, Vector3, { [string]: any }, ({ [string]: any }) -> (), (boolean, string?) -> ()) -> boolean,
	graduar: (Player, string, number) -> boolean, contar: (Player, string) -> ())
	local aviso = Instance.new("RemoteEvent")
	aviso.Name = "Lugar"
	aviso.Parent = rede
	-- O jogador confirma a troca de classe na janela. O servidor confere de novo o pedestal.
	local pedidoDeClasse = Instance.new("RemoteEvent")
	pedidoDeClasse.Name = "Classe"
	pedidoDeClasse.Parent = rede
	local pedestais: { [string]: ProximityPrompt } = {}
	local fonte: BasePart? = nil
	local provando: Player? = nil -- o santuário recebe uma prova por vez
	local perdeuEm: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any -- dá a vez a quem espera
	local sorte = Random.new()
	local casas = Casas.iniciar(aviso, premiar, cobrar, lutar, reter)
	local pesca = Pesca.iniciar(aviso, premiar, sorte, contar)
	local estados: { [Player]: Estado } = {}

	-- Quanto falta para usar de novo. Zero quando já pode.
	local function falta(estado: Estado, chave: string): number
		return math.max(0, (estado.perfil.esperas[chave] or 0) - workspace:GetServerTimeNow())
	end
	local function descansar(estado: Estado, chave: string, segundos: number)
		estado.perfil.esperas[chave] = workspace:GetServerTimeNow() + segundos
	end
	local function chaveDe(prompt: ProximityPrompt): string
		local chave = prompt:GetAttribute("Chave")
		return if typeof(chave) == "string" then chave else tostring(prompt:GetAttribute("Uso"))
	end
	local function recusar(jogador: Player, prompt: ProximityPrompt, motivo: string, segundos: number?)
		aviso:FireClient(jogador, "Recusa", prompt, { motivo = motivo, segundos = segundos })
	end

	local function emLuta(estado: Estado): boolean
		return os.clock() - estado.feridoEm < CALMA
	end
	local camas: { [Instance]: number } = {} -- até quando cada cama está ocupada

	local USOS: { [string]: Uso } = {}

	function USOS.Sentar(_, _, _, humanoide, _, prompt)
		local assento = prompt.Parent
		if assento and assento:IsA("Seat") and not assento.Occupant and not humanoide.Sit then assento:Sit(humanoide) end
	end

	function USOS.Comer(jogador, estado, _, humanoide, _, prompt)
		local resta = falta(estado, "Comer")
		if resta > 0 then recusar(jogador, prompt, "Comer", resta) return end
		if humanoide.Health >= humanoide.MaxHealth then recusar(jogador, prompt, "Cheio") return end
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		descansar(estado, "Comer", REGRAS.comer.espera)
		humanoide.Health = humanoide.MaxHealth
		aviso:FireClient(jogador, "Comer", prompt, { espera = REGRAS.comer.espera })
	end

	function USOS.Dormir(jogador, estado, personagem, humanoide, raiz, prompt)
		local resta = (tonumber(jogador:GetAttribute("DescansadoAte")) or 0) - workspace:GetServerTimeNow()
		if resta > 0 then recusar(jogador, prompt, "Dormir", resta) return end
		local cama = prompt.Parent
		if not cama or not cama:IsA("BasePart") or humanoide.Sit or raiz.Anchored then return end
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		if (camas[cama] or 0) > os.clock() then recusar(jogador, prompt, "Ocupada") return end
		camas[cama] = os.clock() + SONO
		estado.ocupadoAte = os.clock() + SONO + 0.5
		local volta = raiz.CFrame
		raiz.Anchored = true
		-- O ponto da cama olha para a cabeceira. O corpo deita de costas, com a cabeça para lá.
		personagem:PivotTo(cama.CFrame * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.pi / 2, 0, 0))
		aviso:FireClient(jogador, "Dormir", prompt, { tempo = SONO, dura = REGRAS.dormir.dura })
		task.delay(SONO, function()
			-- Quem morreu dormindo fica com a queda do combate.
			if jogador.Character ~= personagem or not raiz.Parent or humanoide.Health <= 0 then return end
			local ferido = emLuta(estado)
			personagem:PivotTo(volta)
			raiz.Anchored = false
			if ferido then recusar(jogador, prompt, "Luta") return end
			humanoide.Health = humanoide.MaxHealth
			jogador:SetAttribute("DescansadoAte", workspace:GetServerTimeNow() + REGRAS.dormir.dura)
		end)
	end

	function USOS.Bigorna(jogador, estado, personagem, humanoide, _, prompt)
		local resta = falta(estado, "Bigorna")
		if resta > 0 then recusar(jogador, prompt, "Bigorna", resta) return end
		if humanoide.Sit then return end
		estado.ocupadoAte = os.clock() + 0.75
		estado.golpes += 1
		local golpe = estado.golpes
		animar(personagem, "Martelo", 0.32, 0.71)
		if golpe >= REGRAS.bigorna.golpes then
			estado.golpes = 0
			descansar(estado, "Bigorna", REGRAS.bigorna.espera)
		end
		task.delay(0.32, function()
			aviso:FireAllClients("Martelada", prompt, { golpe = golpe, golpes = REGRAS.bigorna.golpes })
			if golpe >= REGRAS.bigorna.golpes and premiar(jogador, REGRAS.bigorna.moedas) then
				aviso:FireClient(jogador, "Pagamento", prompt, { moedas = REGRAS.bigorna.moedas })
				contar(jogador, "bigorna")
			end
		end)
	end

	function USOS.Bau(jogador, estado, _, _, _, prompt)
		local chave = chaveDe(prompt)
		local resta = falta(estado, chave)
		if resta > 0 then recusar(jogador, prompt, "Bau", resta) return end
		local moedas = sorte:NextInteger(REGRAS.bau.moedas[1], REGRAS.bau.moedas[2])
		if not premiar(jogador, moedas) then return end
		descansar(estado, chave, REGRAS.bau.espera)
		aviso:FireClient(jogador, "Bau", prompt, { moedas = moedas, espera = REGRAS.bau.espera })
	end

	function USOS.Espelho(jogador, estado, _, _, _, prompt)
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		aviso:FireClient(jogador, "Espelho", prompt)
	end

	-- No pedestal da própria classe fica a prova do próximo grau. Devolve o motivo quando não há prova.
	local function provaDe(jogador: Player, perfil: Perfil): (number?, string?, number?)
		local grau, motivo = PerfilPersonagem.proximoGrau(perfil)
		if not grau then
			local regra = Catalogo.graus[PerfilPersonagem.grau(perfil) + 1]
			return nil, motivo, if regra then regra.nivel else nil
		end
		if provando then return nil, "ProvaOcupada", nil end
		local espera = (perdeuEm[jogador] or -99) + 8 - os.clock()
		if espera > 0 then return nil, "ProvaDescanso", math.ceil(espera) end
		return grau, nil, nil
	end

	-- Só abre a janela. Quem troca e cobra é o pedido confirmado, mais abaixo.
	function USOS.Classe(jogador, estado, _, humanoide, _, prompt)
		if humanoide.Sit then return end
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		if provando == jogador then return end
		if jogador:GetAttribute("Classe") == prompt:GetAttribute("Classe") then
			local grau, motivo, nivel = provaDe(jogador, estado.perfil)
			if grau then aviso:FireClient(jogador, "Prova", prompt, { grau = grau }) else recusar(jogador, prompt, motivo or "MesmaClasse", nivel) end
			return
		end
		aviso:FireClient(jogador, "Classe", prompt, { classe = prompt:GetAttribute("Classe") })
	end

	-- A chama é uma só para todos. Enquanto brilha, ninguém acende nem recebe de novo.
	function USOS.Farol(jogador, estado, personagem, humanoide, _, prompt)
		local chama = prompt.Parent
		if not chama or humanoide.Sit then return end
		local resta = (tonumber(chama:GetAttribute("AcesaAte")) or 0) - workspace:GetServerTimeNow()
		if resta > 0 then recusar(jogador, prompt, "Farol", resta) return end
		-- A espera também é do jogador: em outro servidor a chama estaria apagada.
		resta = falta(estado, "Farol")
		if resta > 0 then recusar(jogador, prompt, "Farol", resta) return end
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		estado.ocupadoAte = os.clock() + 1
		descansar(estado, "Farol", REGRAS.farol.dura)
		chama:SetAttribute("AcesaAte", workspace:GetServerTimeNow() + REGRAS.farol.dura)
		animar(personagem, "Receber", 0.2, 0.9)
		local pagou = premiar(jogador, REGRAS.farol.moedas)
		aviso:FireClient(jogador, "Farol", prompt, { moedas = if pagou then REGRAS.farol.moedas else 0, dura = REGRAS.farol.dura })
	end

	function USOS.Fonte(jogador, estado, personagem, humanoide, _, prompt)
		local resta = (tonumber(jogador:GetAttribute("AbencoadoAte")) or 0) - workspace:GetServerTimeNow()
		if resta > 0 then recusar(jogador, prompt, "Fonte", resta) return end
		if humanoide.Sit then return end
		if emLuta(estado) or provando == jogador then recusar(jogador, prompt, "Luta") return end
		estado.ocupadoAte = os.clock() + 1
		jogador:SetAttribute("AbencoadoAte", workspace:GetServerTimeNow() + REGRAS.fonte.dura)
		humanoide.Health = humanoide.MaxHealth
		animar(personagem, "Receber", 0.2, 0.9)
		aviso:FireClient(jogador, "Fonte", prompt, { dano = REGRAS.fonte.dano, dura = REGRAS.fonte.dura })
	end

	-- O mesmo botão lança e puxa a linha.
	function USOS.Pescar(jogador, estado, personagem, humanoide, raiz, prompt)
		if humanoide.Sit then return end
		estado.ocupadoAte = os.clock() + 0.4
		local motivo, resta = pesca.usar(jogador, estado.perfil, prompt, humanoide, raiz, emLuta(estado))
		if motivo then recusar(jogador, prompt, motivo, resta) return end
		animar(personagem, "Receber", 0.2, 0.7)
	end

	function USOS.Gaveta(jogador, estado, personagem, humanoide, raiz, prompt)
		local chave = chaveDe(prompt)
		local resta = falta(estado, chave)
		if resta > 0 then recusar(jogador, prompt, "Gaveta", resta) return end
		if humanoide.Sit then return end
		local pode, motivo = casas.podeRevirar(prompt, raiz.Position)
		if not pode then
			if motivo then recusar(jogador, prompt, motivo) end
			return
		end
		descansar(estado, chave, REGRAS.gaveta.espera)
		estado.ocupadoAte = os.clock() + REGRAS.gaveta.tempo
		animar(personagem, "Receber", 0.2, REGRAS.gaveta.tempo + 0.3)
		casas.revirar(jogador, prompt, function() return sorte:NextNumber() end)
	end

	local function ligar(prompt: Instance)
		if not prompt:IsA("ProximityPrompt") then return end
		local uso = USOS[tostring(prompt:GetAttribute("Uso"))]
		local parte = prompt.Parent
		if not uso or not parte or not parte:IsA("BasePart") then
			warn("Ponto de uso sem função: " .. prompt:GetFullName())
			return
		end
		local classe = prompt:GetAttribute("Classe")
		if typeof(classe) == "string" and Catalogo.classe(classe) then pedestais[classe] = prompt end
		if uso == USOS.Fonte then fonte = parte end
		if parte:IsA("Seat") then
			parte:GetPropertyChangedSignal("Occupant"):Connect(function() prompt.Enabled = parte.Occupant == nil end)
		end
		prompt.Triggered:Connect(function(jogador)
			local estado, personagem = estados[jogador], jogador.Character
			local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if not estado or not personagem or not humanoide or humanoide.Health <= 0 or not raiz or not raiz:IsA("BasePart")
				or os.clock() < estado.ocupadoAte or not jogador:GetAttribute("ArmaInicial")
				or (raiz.Position - parte.Position).Magnitude > prompt.MaxActivationDistance + FOLGA then return end
			local perfil = perfilDe(jogador)
			if not perfil then return end
			estado.perfil = perfil
			uso(jogador, estado, personagem, humanoide, raiz, prompt)
		end)
	end

	local function comecarProva(jogador: Player, perfil: Perfil, prompt: ProximityPrompt)
		local grau, motivo, nivel = provaDe(jogador, perfil)
		local classe, centro = perfil.classe, fonte
		if not grau or not classe or not centro then recusar(jogador, prompt, motivo or "MesmaClasse", nivel) return end
		local lugar = centro:FindFirstAncestor("Santuário da Vigília")
		if not lugar or not lugar:IsA("Model") then return end
		local regra, moedas = Catalogo.provaDoGrau(classe, grau), Catalogo.graus[grau].moedas
		if not regra then return end
		-- Alvo e tocha só contam para quem atira.
		if regra.total and not Catalogo.serveNaClasse(classe, jogador:GetAttribute("Arma")) then recusar(jogador, prompt, "ArmaDaProva") return end
		-- O meio do pátio é o da água. O ponto de beber fica na beira.
		local agua = lugar:FindFirstChild("Água")
		local meio = if agua and agua:IsA("BasePart") then Vector3.new(agua.Position.X, centro.Position.Y, agua.Position.Z) else centro.Position
		provando = jogador
		local comecou = provar(jogador, lugar, meio, regra, function(passo)
			passo.grau, passo.ondas, passo.total, passo.tipo = grau, if regra.ondas then #regra.ondas else nil, regra.total, regra.tipo
			aviso:FireClient(jogador, "PassoDaProva", prompt, passo)
		end, function(venceu, porque)
			provando = nil
			if venceu and graduar(jogador, classe, grau) then
				aviso:FireClient(jogador, "GrauNovo", prompt, { classe = classe, grau = grau, moedas = moedas })
			elseif jogador.Parent then
				perdeuEm[jogador] = os.clock()
				aviso:FireClient(jogador, "ProvaPerdida", prompt, { motivo = porque })
			end
		end)
		if not comecou then provando = nil end
	end

	pedidoDeClasse.OnServerEvent:Connect(function(jogador: Player, id: unknown)
		local prompt = if typeof(id) == "string" then pedestais[id] else nil
		local parte = prompt and prompt.Parent
		local estado, personagem = estados[jogador], jogador.Character
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if not prompt or not parte or not parte:IsA("BasePart") or not estado or not humanoide or humanoide.Health <= 0 or humanoide.Sit
			or not raiz or not raiz:IsA("BasePart") or os.clock() < estado.ocupadoAte
			or (raiz.Position - parte.Position).Magnitude > prompt.MaxActivationDistance + FOLGA then return end
		estado.ocupadoAte = os.clock() + 1
		if emLuta(estado) then recusar(jogador, prompt, "Luta") return end
		if provando == jogador then return end
		local perfil = perfilDe(jogador)
		if perfil and perfil.classe == id then
			comecarProva(jogador, perfil, prompt)
			return
		end
		local ferido = estado.feridoEm
		local trocou, motivo = trocarClasse(jogador, id)
		-- A vida máxima pode baixar com a troca. Isso não conta como briga.
		if trocou then task.delay(0.1, function() estado.feridoEm = ferido end) end
		if trocou then aviso:FireClient(jogador, "ClasseTrocada", prompt, { classe = id })
		elseif motivo then recusar(jogador, prompt, motivo) end
	end)

	local function entrar(jogador: Player)
		estados[jogador] = { perfil = PerfilPersonagem.novo(), ocupadoAte = 0, golpes = 0, feridoEm = -math.huge }
		local function vigiar(personagem: Model)
			local humanoide = personagem:WaitForChild("Humanoid", 10)
			if not humanoide or not humanoide:IsA("Humanoid") then return end
			local vida = humanoide.Health
			humanoide.HealthChanged:Connect(function(nova)
				local estado = estados[jogador]
				if nova < vida and estado then estado.feridoEm = os.clock() end
				vida = nova
			end)
		end
		jogador.CharacterAdded:Connect(vigiar)
		if jogador.Character then task.spawn(vigiar, jogador.Character) end
	end
	Players.PlayerAdded:Connect(entrar)
	Players.PlayerRemoving:Connect(function(jogador)
		estados[jogador] = nil
		pesca.sair(jogador)
	end)
	for _, jogador in Players:GetPlayers() do entrar(jogador) end
	CollectionService:GetInstanceAddedSignal(ETIQUETA):Connect(ligar)
	for _, prompt in CollectionService:GetTagged(ETIQUETA) do ligar(prompt) end
end

return Lugares
