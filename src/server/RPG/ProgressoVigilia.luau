--!strict
local Players = game:GetService("Players")
local Salvamento = require(script.Parent.Salvamento)
local Trajes = require(script.Parent.Trajes)
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)
local Missao = require(script.Parent.MissaoVigilia)
local Travessias = require(script.Parent.Travessias)
local Evolucao = require(script.Parent.Evolucao)
local Racas = require(script.Parent.Racas)
local Insignias = require(script.Parent.Insignias)
local Aparencia = require(game:GetService("ReplicatedStorage"):WaitForChild("Aparencia"))
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Ajustes = require(game:GetService("ReplicatedStorage"):WaitForChild("AjustesDoJogo"))

local Progresso = {}
-- O jogador pode se mexer um pouco enquanto lê a conversa.
local FOLGA_DA_CONVERSA = 4
-- Esperas que a luta e os lugares deixam em atributos do jogador. Vão e voltam com o perfil.
local TEMPOS = { "EspecialAte", "SegundoAte", "DescansadoAte", "AbencoadoAte" }

-- De onde o menu inicial olha para o farol. Esse pedaço do mapa chega ao jogador junto com o do cais.
local MIRANTE = Vector3.new(336, 66, 120)

local function montarBotas(personagem: Model, equipadas: boolean)
	local anterior = personagem:FindFirstChild("Botas da Vigília")
	if anterior then anterior:Destroy() end
	if not equipadas then return end

	local modelo = Instance.new("Model")
	modelo.Name = "Botas da Vigília"
	local function peca(membro: BasePart, nome: string, tamanho: Vector3, offset: Vector3, cor: Color3, material: Enum.Material)
		local parte = Instance.new("Part")
		parte.Name = nome
		parte.Size = tamanho
		parte.CFrame = membro.CFrame * CFrame.new(offset)
		parte.Color = cor
		parte.Material = material
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		parte.Massless = true
		parte.Parent = modelo

		local junta = Instance.new("WeldConstraint")
		junta.Part0 = membro
		junta.Part1 = parte
		junta.Parent = parte
	end

	local couro = Color3.fromRGB(101, 58, 34)
	local sola = Color3.fromRGB(46, 32, 24)
	local fivela = Color3.fromRGB(183, 129, 62)
	for _, lado in { "Left", "Right" } do
		local pe = personagem:FindFirstChild(lado .. "Foot")
		local canela = personagem:FindFirstChild(lado .. "LowerLeg")
		local baseR6 = personagem:FindFirstChild(lado .. " Leg")
		if not pe or not pe:IsA("BasePart") then pe = baseR6 end
		if pe and pe:IsA("BasePart") then
			local tamanho = pe.Size
			local r6 = pe == baseR6
			local altura = if r6 then tamanho.Y * 0.38 else tamanho.Y + 0.13
			local y = (altura - tamanho.Y) / 2
			peca(pe, "Couro", Vector3.new(tamanho.X + 0.15, altura, tamanho.Z + 0.19),
				Vector3.new(0, y, -0.035), couro, Enum.Material.Fabric)
			peca(pe, "Sola", Vector3.new(tamanho.X + 0.18, 0.10, tamanho.Z + 0.22),
				Vector3.new(0, -tamanho.Y / 2, -0.035), sola, Enum.Material.Fabric)
			local faixa = if canela and canela:IsA("BasePart") then canela else pe
			local faixaY = if r6 then y + altura * 0.39 else -faixa.Size.Y * 0.3
			peca(faixa, "Faixa", Vector3.new(faixa.Size.X + 0.17, 0.18, faixa.Size.Z + 0.17),
				Vector3.new(0, faixaY, 0), sola, Enum.Material.Fabric)
			peca(faixa, "Fivela", Vector3.new(0.26, 0.17, 0.06),
				Vector3.new(0.13, faixaY, -faixa.Size.Z / 2 - 0.103), fivela, Enum.Material.Metal)
		end
	end
	modelo.Parent = personagem
end

function Progresso.iniciar(prompt: ProximityPrompt, equipamento: RemoteEvent, carga: Model, bau: Model?)
	local pedido = Instance.new("RemoteEvent")
	pedido.Name = "Evolucao"
	pedido.Parent = equipamento.Parent
	local conversa = Instance.new("RemoteEvent")
	conversa.Name = "Conversa"
	conversa.Parent = equipamento.Parent
	-- Só do servidor para o cliente: o que saiu do baú, para mostrar.
	local premioDoBau = Instance.new("RemoteEvent")
	premioDoBau.Name = "Bau"
	premioDoBau.Parent = equipamento.Parent
	-- Só do servidor para o cliente: a arma que caiu na luta.
	local saqueDaLuta = Instance.new("RemoteEvent")
	saqueDaLuta.Name = "Saque"
	saqueDaLuta.Parent = equipamento.Parent
	local aparencia = Instance.new("RemoteEvent")
	aparencia.Name = "Aparencia"
	aparencia.Parent = equipamento.Parent
	-- Só do servidor para o cliente: o pedido do vigia que acabou de ser pago.
	local pedidoPago = Instance.new("RemoteEvent")
	pedidoPago.Name = "PedidoPago"
	pedidoPago.Parent = equipamento.Parent
	-- Do menu inicial: o jogador mudou uma configuração ou quer entrar no mapa.
	local menu = Instance.new("RemoteEvent")
	menu.Name = "Menu"
	menu.Parent = equipamento.Parent
	local mirante = Instance.new("Part")
	mirante.Name, mirante.Position, mirante.Size, mirante.Transparency = "Mirante do menu", MIRANTE, Vector3.one, 1
	mirante.Anchored, mirante.CanCollide, mirante.CanTouch, mirante.CanQuery = true, false, false, false
	mirante.Parent = workspace
	local noMenu: { [Player]: boolean } = {}
	local mostrando: { [Player]: boolean } = {}
	local dados = Random.new()
	local function sortear(): number
		return dados:NextInteger(0, 999999) / 1000000
	end
	local ultimaCompra: { [Player]: number } = {}
	local perfis: { [Player]: Missao.Perfil } = {}
	local ultimoUso: { [Player]: number } = {}
	local ultimaTroca: { [Player]: number } = {}
	local ultimoGiro: { [Player]: number } = {}
	local ultimaAparencia: { [Player]: number } = {}
	local loja, guarda = Salvamento.loja()
	if not guarda then warn("Progresso só na memória: nada fica salvo depois deste teste.") end
	local cofre = Salvamento.novo(loja)
	local sessoes: { [Player]: Salvamento.Sessao } = {}
	local retidas: { [Player]: number } = {} -- moedas de furto em disputa
	local presentes: { [Player]: boolean } = {}
	local vigia = assert(prompt:FindFirstAncestorOfClass("Model"))
	local raizVigia = vigia:WaitForChild("HumanoidRootPart") :: BasePart

	local function publicar(jogador: Player, perfil: Missao.Perfil)
		-- Antes dos saldos: subir de nível pode render moedas, giro e arma.
		Evolucao.creditar(perfil)
		Missao.garantirPedido(perfil, workspace:GetServerTimeNow(), sortear)
		jogador:SetAttribute("Pedido", perfil.pedido.id)
		jogador:SetAttribute("PedidoFeitos", perfil.pedido.feitos)
		jogador:SetAttribute("PedidosCumpridos", perfil.pedido.cumpridos)
		local pedidoXP, pedidoMoedas = Missao.premioDoPedido(perfil)
		jogador:SetAttribute("PedidoXP", pedidoXP)
		jogador:SetAttribute("PedidoMoedas", pedidoMoedas)
		local xpInicioNivel, xpProximoNivel = Travessias.limitesXP(perfil.progresso.nivel)
		jogador:SetAttribute("XP", perfil.progresso.xp)
		jogador:SetAttribute("Nivel", perfil.progresso.nivel)
		jogador:SetAttribute("XPInicioNivel", xpInicioNivel)
		jogador:SetAttribute("XPProximoNivel", xpProximoNivel)
		jogador:SetAttribute("Moedas", perfil.saldos.moedas)
		jogador:SetAttribute("Diamantes", perfil.saldos.diamantes)
		jogador:SetAttribute("BotasDisponiveis", (perfil.inventario[Missao.BOTAS] or 0) > 0)
		jogador:SetAttribute("BotasEquipadas", Missao.estaComBotas(perfil))
		jogador:SetAttribute("PeitoralItem", perfil.equipamentos.Peitoral)
		jogador:SetAttribute("CapaceteItem", perfil.equipamentos.Capacete)
		jogador:SetAttribute("CalcasItem", perfil.equipamentos["Calças"])
		local slots = perfil.equipamentos
		local arma = slots.arma and Catalogo.itens[slots.arma]
		-- "Arma" é o tipo, usado na luta. "ArmaItem" é a peça em uso.
		jogador:SetAttribute("ArmaItem", slots.arma)
		jogador:SetAttribute("Arma", arma and arma.tipo)
		jogador:SetAttribute("EscudoItem", slots.escudo)
		jogador:SetAttribute("Escudo", slots.escudo ~= nil)
		jogador:SetAttribute("ArmaInicial", perfil.armaInicial)
		local estoque = {}
		for id, quantidade in perfil.inventario do
			if quantidade > 0 then
				table.insert(estoque, id .. ":" .. quantidade)
			end
		end
		table.sort(estoque)
		-- "Estoque" traz a quantidade de cada peça: id:quantidade.
		jogador:SetAttribute("Estoque", table.concat(estoque, ","))
		Evolucao.publicar(jogador, perfil)
		jogador:SetAttribute("Defesa", Missao.defesa(perfil) + Evolucao.bonus(perfil).Armadura)
		jogador:SetAttribute("BandidosVencidos", perfil.missoes.bandidos)
		jogador:SetAttribute("MissaoVigilia", perfil.missoes.vigilia)
		jogador:SetAttribute("GuardasVencidos", perfil.missoes.guardas)
		jogador:SetAttribute("MissaoCarga", perfil.missoes.carga)
		jogador:SetAttribute("MissaoChefe", perfil.missoes.chefe)
		-- Experiência total que libera o próximo serviço do vigia. Nada quando não falta nível.
		local missoes = perfil.missoes
		local servico = if missoes.carga == "Disponivel" then Catalogo.missoes.carga elseif missoes.chefe == "Disponivel" then Catalogo.missoes.chefe else nil
		jogador:SetAttribute("XPDoServico", if servico then (Travessias.limitesXP(servico.nivel)) else nil)
		-- Experiência total que abre a próxima prova de grau. Nada no último grau.
		local proximo = Catalogo.graus[PerfilPersonagem.grau(perfil) + 1]
		jogador:SetAttribute("XPDaProva", if proximo then (Travessias.limitesXP(proximo.nivel)) else nil)
		jogador:SetAttribute("XPDoGrauAtual", (Travessias.limitesXP(Catalogo.graus[PerfilPersonagem.grau(perfil)].nivel)))
		jogador:SetAttribute("FaltaEpico", Catalogo.baus.chefe.garantia - perfil.chefe.semEpico)
		jogador:SetAttribute("BausDoChefe", perfil.chefe.baus)
		for campo, id in perfil.aparencia do jogador:SetAttribute("Ap_" .. campo, id) end
	end

	-- Um feito que pode valer para o pedido do vigia. Devolve o que foi pago, se ele se completou.
	local function contar(jogador: Player, perfil: Missao.Perfil, feito: string): Missao.Pago?
		local pago = Missao.contarPedido(perfil, feito, workspace:GetServerTimeNow(), sortear)
		if not pago then return nil end
		-- Sai depois dos saldos, para a festa já anunciar o pedido seguinte.
		task.defer(function() if jogador.Parent then pedidoPago:FireClient(jogador, pago) end end)
		return pago
	end

	-- Aparência antes da raça: as orelhas usam o tom de pele já escolhido.
	local function vestirCorpo(personagem: Model, perfil: Missao.Perfil)
		Aparencia.vestir(personagem, perfil.aparencia, perfil.raca)
		Racas.vestir(personagem, perfil.raca)
	end

	local function vestirArmas(jogador: Player, personagem: Model)
		Trajes.equipar(personagem, jogador:GetAttribute("Arma"), jogador:GetAttribute("Escudo") == true,
			jogador:GetAttribute("ArmaItem"), jogador:GetAttribute("EscudoItem"))
	end

	-- Peças de armadura e a carga nas costas, conforme o perfil.
	local function vestirPecas(personagem: Model, perfil: Missao.Perfil)
		montarBotas(personagem, Missao.estaComBotas(perfil))
		Trajes.peitoral(personagem, perfil.equipamentos.Peitoral)
		Trajes.capacete(personagem, perfil.equipamentos.Capacete)
		Trajes.calcas(personagem, perfil.equipamentos["Calças"])
		Trajes.carregar(personagem, if perfil.missoes.carga == "ParaEntregar" then carga else nil)
		Insignias.vestir(personagem, perfil.classe, PerfilPersonagem.grau(perfil))
		Aparencia.esconder(personagem, perfil.aparencia)
	end

	-- Quem prefere não mostrar o nome some da vista dos outros também.
	local function mostrarNome(humanoide: Humanoid, perfil: Missao.Perfil)
		humanoide.DisplayDistanceType = if perfil.ajustes.nome == "nao" then Enum.HumanoidDisplayDistanceType.None else Enum.HumanoidDisplayDistanceType.Viewer
	end

	local function capturar(jogador: Player, perfil: Missao.Perfil): any
		for _, nome in TEMPOS do perfil.esperas[nome] = tonumber(jogador:GetAttribute(nome)) end
		return PerfilPersonagem.guardar(perfil, workspace:GetServerTimeNow(), retidas[jogador])
	end

	local function carregar(jogador: Player)
		if presentes[jogador] then return end
		presentes[jogador], noMenu[jogador] = true, true
		jogador:AddReplicationFocus(mirante)
		-- Sem perfil ou no menu, o personagem espera parado. Nada do jogo responde a ele.
		local function prender(personagem: Model)
			local raiz = personagem:WaitForChild("HumanoidRootPart", 10)
			if raiz and raiz:IsA("BasePart") and (not perfis[jogador] or noMenu[jogador]) then raiz.Anchored = true end
		end
		jogador.CharacterAdded:Connect(prender)
		if jogador.Character then task.spawn(prender, jogador.Character) end
		local sessao, salvo = cofre.entrar(jogador.UserId, function() return presentes[jogador] == true end, function(motivo)
			jogador:SetAttribute("Salvamento", motivo)
		end)
		if not sessao then return end
		local certo, perfil = pcall(PerfilPersonagem.restaurar, salvo, workspace:GetServerTimeNow())
		if not certo then
			-- Solta a trava sem tocar no que está guardado.
			warn("Perfil não pôde ser refeito: " .. tostring(perfil))
			task.spawn(cofre.sair, sessao, nil)
			jogador:Kick("Não conseguimos ler seu progresso. Nada foi apagado. Tente entrar de novo mais tarde.")
			return
		end
		perfis[jogador], sessoes[jogador] = perfil, sessao
		for _, nome in TEMPOS do jogador:SetAttribute(nome, perfil.esperas[nome]) end
		for _, regra in Ajustes.lista do
			local valor = perfil.ajustes[regra.id]
			jogador:SetAttribute("Aj_" .. regra.id, if valor == nil then regra.padrao else valor)
		end
		publicar(jogador, perfil)
		jogador:SetAttribute("Salvamento", "Certo")
		task.spawn(cofre.acompanhar, sessao, function() return capturar(jogador, perfil) end, function(certo: boolean)
			jogador:SetAttribute("Salvamento", if certo then "Certo" else "Falhando")
		end, function()
			-- Outro servidor assumiu este perfil. Seguir jogando aqui perderia tudo.
			perfis[jogador] = nil
			jogador:Kick("Seu personagem foi aberto em outro servidor. Entre de novo para continuar.")
		end)

		local function restaurarVisual(personagem: Model)
			local humanoide = personagem:WaitForChild("Humanoid", 5)
			if not humanoide or not humanoide:IsA("Humanoid") then return end
			mostrarNome(humanoide, perfil)
			-- Fica parado até sair do menu e escolher a arma nas cartas.
			local raiz = personagem:WaitForChild("HumanoidRootPart", 5)
			if raiz and raiz:IsA("BasePart") then raiz.Anchored = noMenu[jogador] == true or perfil.armaInicial == nil end
			local r6 = humanoide.RigType == Enum.HumanoidRigType.R6
			personagem:WaitForChild(if r6 then "Left Leg" else "LeftFoot", 5)
			personagem:WaitForChild(if r6 then "Right Leg" else "RightFoot", 5)
			personagem:WaitForChild(if r6 then "Torso" else "UpperTorso", 5)
			if jogador.Character ~= personagem then return end
			Evolucao.publicar(jogador, perfil)
			if perfil.armaInicial then vestirArmas(jogador, personagem) end
			vestirPecas(personagem, perfil)
			vestirCorpo(personagem, perfil)
		end
		jogador.CharacterAdded:Connect(restaurarVisual)
		-- O cabelo pode chegar depois do elmo.
		jogador.CharacterAppearanceLoaded:Connect(function(personagem)
			if jogador.Character ~= personagem then return end
			Trajes.capacete(personagem, perfil.equipamentos.Capacete)
			vestirCorpo(personagem, perfil)
		end)
		if jogador.Character then task.spawn(restaurarVisual, jogador.Character) end
		-- Por último: a tela de entrada só lê o perfil depois deste aviso.
		jogador:SetAttribute("PerfilPronto", true)
	end

	-- Copia o perfil na hora e grava em seguida. Depois daqui nada mais entra nele.
	local function despedir(jogador: Player)
		local perfil, sessao = perfis[jogador], sessoes[jogador]
		presentes[jogador], sessoes[jogador], perfis[jogador], noMenu[jogador] = nil, nil, nil, nil
		if perfil and sessao then
			local certo, copia = pcall(capturar, jogador, perfil)
			if not certo then warn("Perfil não pôde ser copiado: " .. tostring(copia)) end
			task.spawn(cofre.sair, sessao, if certo then copia else nil)
		end
		retidas[jogador] = nil
	end
	game:BindToClose(function()
		for jogador in table.clone(presentes) do despedir(jogador) end
		cofre.terminar(27)
	end)

	Players.PlayerAdded:Connect(carregar)
	Players.PlayerRemoving:Connect(function(jogador)
		despedir(jogador)
		ultimoUso[jogador] = nil
		ultimaTroca[jogador] = nil
		ultimaCompra[jogador] = nil
		ultimoGiro[jogador] = nil
		ultimaAparencia[jogador] = nil
		mostrando[jogador] = nil
	end)
	for _, jogador in Players:GetPlayers() do task.spawn(carregar, jogador) end

	local RESPOSTAS: { [string]: (Missao.Perfil) -> boolean } = {
		Aceitar = Missao.aceitar, Entregar = Missao.entregar,
		AceitarCarga = Missao.aceitarCarga, EntregarCarga = Missao.entregarCarga,
		AceitarChefe = Missao.aceitarChefe, EntregarChefe = Missao.entregarChefe,
		TrocarPedido = function(perfil) return Missao.trocarPedido(perfil, workspace:GetServerTimeNow(), sortear) end,
	}
	-- A janela de conversa abre no cliente. Aceitar e entregar só valem ao lado do vigia.
	conversa.OnServerEvent:Connect(function(jogador: Player, resposta: unknown)
		local responder = if typeof(resposta) == "string" then RESPOSTAS[resposta] else nil
		if not responder then return end
		local perfil = perfis[jogador]
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		local agora = os.clock()
		if not perfil or not personagem or not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0
			or agora - (ultimoUso[jogador] or -1) < 0.4 then
			return
		end
		ultimoUso[jogador] = agora
		local direcao = raizVigia.Position - raiz.Position
		if direcao.Magnitude > prompt.MaxActivationDistance + FOLGA_DA_CONVERSA then return end
		local filtro = RaycastParams.new()
		filtro.FilterType = Enum.RaycastFilterType.Exclude
		filtro.FilterDescendantsInstances = { personagem, vigia }
		filtro.RespectCanCollide = true
		if workspace:Raycast(raiz.Position, direcao, filtro) then return end

		if responder(perfil) then
			publicar(jogador, perfil)
			if resposta == "EntregarCarga" then vestirPecas(personagem, perfil) end
		end
	end)

	-- Cada jogador leva a própria carga. A do mapa continua lá para os outros.
	local pegar = carga:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	pegar.Triggered:Connect(function(jogador: Player)
		local perfil = perfis[jogador]
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if not perfil or not personagem or not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0
			or (raiz.Position - carga:GetPivot().Position).Magnitude > pegar.MaxActivationDistance + FOLGA_DA_CONVERSA then return end
		if Missao.recolherCarga(perfil) then
			vestirPecas(personagem, perfil)
			publicar(jogador, perfil)
		end
	end)

	-- O baú do mapa é um só, e cada jogador abre os que ganhou. O sorteio é feito aqui, na abertura.
	local abrir = bau and bau:FindFirstChildWhichIsA("ProximityPrompt", true)
	if bau and abrir then
		abrir.Triggered:Connect(function(jogador: Player)
			local perfil = perfis[jogador]
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
			if not perfil or not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0
				or (raiz.Position - bau:GetPivot().Position).Magnitude > abrir.MaxActivationDistance + FOLGA_DA_CONVERSA then return end
			local premio = Missao.abrirBau(perfil, sortear)
			if not premio then return end
			-- O prêmio vai antes dos saldos, para a tela começar a abrir antes de o baú sair da conta.
			premioDoBau:FireClient(jogador, premio)
			publicar(jogador, perfil)
		end)
	end

	equipamento.OnServerEvent:Connect(function(jogador: Player, acao: unknown, id: unknown)
		if (acao ~= "Equipar" and acao ~= "Retirar" and acao ~= "Escolher" and acao ~= "Vender") or typeof(id) ~= "string" or #id > 32 then return end
		local agora = os.clock()
		local perfil = perfis[jogador]
		local personagem = jogador.Character
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if not perfil or not personagem or not humanoide or humanoide.Health <= 0 or agora - (ultimaTroca[jogador] or -1) < 0.25 then
			return
		end
		-- Conta toda tentativa, inclusive as recusadas.
		ultimaTroca[jogador] = agora
		if acao == "Escolher" then
			if not PerfilPersonagem.escolherClasse(perfil, id) then return end
			publicar(jogador, perfil)
			vestirArmas(jogador, personagem)
			local raiz = personagem:FindFirstChild("HumanoidRootPart")
			if raiz and raiz:IsA("BasePart") then raiz.Anchored = false end
			return
		end
		if acao == "Vender" then
			if Missao.vender(perfil, id) then publicar(jogador, perfil) end
			return
		end
		if (perfil.inventario[id] or 0) < 1 then return end
		if workspace:GetServerTimeNow() < (jogador:GetAttribute("OcupadoAte") or 0) then return end
		local slots = perfil.equipamentos
		local item = Catalogo.itens[id]
		if not item then return end
		if item.defesa then
			if not Missao.equipar(perfil, id, acao == "Equipar") then return end
			vestirPecas(personagem, perfil)
		else
			local arma = slots.arma and Catalogo.itens[slots.arma]
			if item.espaco == "escudo" then
				if arma and Catalogo.deLonge(arma.tipo) then return end
				if acao == "Retirar" and slots.escudo ~= id then return end
				slots.escudo = if acao == "Equipar" then id else nil
			elseif item.espaco == "arma" then
				-- Sempre há uma arma em uso. Para mudar, basta equipar outra.
				if acao ~= "Equipar" then return end
				-- Arco e cajado ocupam as duas mãos e guardam o escudo.
				if Catalogo.deLonge(item.tipo) then slots.escudo = nil end
				slots.arma = id
			else
				return
			end
			publicar(jogador, perfil)
			vestirArmas(jogador, personagem)
			return
		end
		publicar(jogador, perfil)
	end)

	pedido.OnServerEvent:Connect(function(jogador: Player, tipo: unknown, id: unknown)
		local perfil = perfis[jogador]
		local agora = os.clock()
		if not perfil or agora - (ultimaCompra[jogador] or -1) < 0.1 then return end
		ultimaCompra[jogador] = agora
		local h = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return end
		if tipo == "Girar" then
			-- O intervalo cobre a animação e evita gastar dois giros num toque repetido.
			if agora - (ultimoGiro[jogador] or -9) < 2 then return end
			ultimoGiro[jogador] = agora
			if Racas.girar(perfil, sortear()) then
				publicar(jogador, perfil)
				vestirCorpo(jogador.Character :: Model, perfil)
			end
		elseif tipo == "Redefinir" then
			if Evolucao.redefinir(perfil) then publicar(jogador, perfil) end
		elseif Evolucao.gastar(perfil, tipo, id) then
			publicar(jogador, perfil)
		end
	end)

	-- Configurações são só preferência: nada aqui muda a luta nem o que se ganha.
	menu.OnServerEvent:Connect(function(jogador: Player, pedidoDoMenu: unknown)
		local perfil = perfis[jogador]
		if not perfil then return end
		local personagem = jogador.Character
		if pedidoDoMenu == "Jogar" then
			if not noMenu[jogador] then return end
			noMenu[jogador] = nil
			jogador:RemoveReplicationFocus(mirante)
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if perfil.armaInicial and raiz and raiz:IsA("BasePart") then raiz.Anchored = false end
			return
		end
		if typeof(pedidoDoMenu) ~= "table" then return end
		-- Pelo perfil na hora: quem sai logo depois de mudar não perde a escolha.
		for _, regra in Ajustes.lista do
			local valor = Ajustes.validar(regra.id, (pedidoDoMenu :: any)[regra.id])
			if valor ~= nil then perfil.ajustes[regra.id] = if valor == regra.padrao then nil else valor end
		end
		-- O que os outros veem muda no máximo a cada 0,3 s, sempre com a última escolha.
		if mostrando[jogador] then return end
		mostrando[jogador] = true
		task.delay(0.3, function()
			mostrando[jogador] = nil
			if perfis[jogador] ~= perfil then return end
			for _, regra in Ajustes.lista do
				local valor = perfil.ajustes[regra.id]
				jogador:SetAttribute("Aj_" .. regra.id, if valor == nil then regra.padrao else valor)
			end
			local corpo = jogador.Character
			local humanoide = corpo and corpo:FindFirstChildOfClass("Humanoid")
			if humanoide then mostrarNome(humanoide, perfil) end
		end)
	end)

	-- Só visual e de graça. O servidor aceita apenas o que está nas listas do catálogo.
	aparencia.OnServerEvent:Connect(function(jogador: Player, escolha: unknown)
		local perfil = perfis[jogador]
		local personagem = jogador.Character
		local agora = os.clock()
		if not perfil or not personagem or agora - (ultimaAparencia[jogador] or -1) < 0.5 then return end
		ultimaAparencia[jogador] = agora
		local nova = Catalogo.conferirAparencia(escolha)
		if not nova then return end
		perfil.aparencia = nova
		publicar(jogador, perfil)
		vestirCorpo(personagem, perfil)
	end)

	return {
		podeContribuir = function(jogador: Player): boolean
			local perfil = perfis[jogador]
			return perfil ~= nil and perfil.armaInicial ~= nil
		end,
		-- "como" diz se o inimigo era temido e se caiu com um golpe especial deste jogador.
		-- Devolve só o que a luta rendeu: o pedido pago tem a própria festa.
		derrotar = function(jogador: Player, tipo: string, onde: Vector3, como: { temido: boolean, especial: boolean }): (number, number)
			local perfil = perfis[jogador]
			if not perfil then return 0, 0 end
			local xp, moedas = perfil.progresso.xp, perfil.saldos.moedas
			-- Só bandido conta para a ronda, e ela paga o próprio prêmio. Bicho não larga arma.
			local daRonda = tipo == "bandido" and Missao.derrotar(perfil)
			if not daRonda or como.temido then Missao.vencer(perfil, tipo, sortear, como.temido) end
			xp, moedas = perfil.progresso.xp - xp, perfil.saldos.moedas - moedas
			local arma = Missao.sortearSaque(perfil, tipo, sortear, como.temido)
			-- Uma vitória vale para um pedido só, mesmo que o seguinte peça o mesmo inimigo.
			if not contar(jogador, perfil, tipo) and como.especial then contar(jogador, perfil, "especial") end
			publicar(jogador, perfil)
			if arma then saqueDaLuta:FireClient(jogador, arma, onde) end
			return xp, moedas
		end,
		-- Feito de fora da luta: peixe fisgado, serviço na bigorna.
		contar = function(jogador: Player, feito: string)
			local perfil = perfis[jogador]
			if not perfil then return end
			contar(jogador, perfil, feito)
			publicar(jogador, perfil)
		end,
		-- Troca feita na forja. O pedido já passou pela conferência de lugar.
		juntar = function(jogador: Player, ids: { string }): (string?, string?)
			local perfil = perfis[jogador]
			if not perfil then return nil, "Escolha" end
			local nova, motivo = Missao.juntar(perfil, ids)
			if nova then publicar(jogador, perfil) end
			return nova, motivo
		end,
		-- Troca paga no santuário. O lugar e a luta já foram conferidos em Lugares.
		trocarClasse = function(jogador: Player, id: unknown): (boolean, string?)
			local perfil, personagem = perfis[jogador], jogador.Character
			if not perfil or not personagem or workspace:GetServerTimeNow() < (jogador:GetAttribute("OcupadoAte") or 0) then return false, nil end
			local trocou, motivo = PerfilPersonagem.trocarClasse(perfil, id)
			if trocou then
				publicar(jogador, perfil)
				vestirArmas(jogador, personagem)
				Insignias.vestir(personagem, perfil.classe, PerfilPersonagem.grau(perfil))
			end
			return trocou, motivo
		end,
		-- Prova vencida no santuário. Confere de novo classe e nível antes de subir.
		graduar = function(jogador: Player, classe: string, grau: number): boolean
			local perfil, personagem = perfis[jogador], jogador.Character
			if not perfil or not PerfilPersonagem.graduar(perfil, classe, grau) then return false end
			publicar(jogador, perfil)
			if personagem then Insignias.vestir(personagem, classe, grau) end
			return true
		end,
		-- Moedas achadas ou ganhas nos lugares do mapa. O valor já vem decidido do servidor.
		premiar = function(jogador: Player, moedas: number): boolean
			local perfil = perfis[jogador]
			if not perfil or not perfil.armaInicial then return false end
			perfil.saldos.moedas += moedas
			publicar(jogador, perfil)
			return true
		end,
		-- Dinheiro devolvido ao dono da casa. Devolve quanto saiu da bolsa.
		cobrar = function(jogador: Player, moedas: number): number
			local perfil = perfis[jogador]
			if not perfil then return 0 end
			local saida = Missao.cobrar(perfil, moedas)
			if saida > 0 then publicar(jogador, perfil) end
			return saida
		end,
		-- Moedas de um furto flagrado. Valor negativo devolve ao dono do bolso.
		reter = function(jogador: Player, moedas: number)
			if perfis[jogador] then retidas[jogador] = math.max(0, (retidas[jogador] or 0) + moedas) end
		end,
		-- Ficha em uso, para as esperas dos lugares. Nada antes de carregar.
		perfil = function(jogador: Player): Missao.Perfil?
			return perfis[jogador]
		end,
		-- Baú achado no mapa. O lugar e a vez já foram conferidos em BausEscondidos.
		-- Sem prêmio, devolve quanto falta para este jogador poder abrir outro.
		abrirEscondido = function(jogador: Player, tipo: number): (Missao.Premio?, number?)
			local perfil = perfis[jogador]
			if not perfil or not perfil.armaInicial then return nil, nil end
			local resta = Missao.vezDoEscondido(perfil, workspace:GetServerTimeNow())
			if resta > 0 then return nil, resta end
			local premio = Missao.abrirEscondido(perfil, tipo, sortear)
			if premio then publicar(jogador, perfil) end
			return premio, nil
		end,
		defesa = function(jogador: Player): number
			local perfil = perfis[jogador]
			return if perfil then Missao.defesa(perfil) + Evolucao.bonus(perfil).Armadura else 0
		end,
	}
end

return Progresso
