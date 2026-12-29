--!strict
local Players = game:GetService("Players")
local Trajes = require(script.Parent.Trajes)

local Combate = {}
local FOLEGO_MAXIMO = 100
local ALCANCE = 5.55
local ALCANCE_INIMIGO = 6.2
local RAIO_DO_ENCONTRO = 11
local DISTANCIA_DE_COMBATE = 4.1
local DISTANCIA_MINIMA = 3.25
local VIDA_SAQUEADOR = 60
local RECUPERACAO = 16
local RETORNO_SAQUEADOR = 9
-- Marcos em segundos, relativos à autorização do servidor.
local COMBO = {
	{ nome = "Talho", contato = 0.19, duracao = 0.49, dano = 18 },
	{ nome = "Revés", contato = 0.21, duracao = 0.53, dano = 19 },
	{ nome = "Martelo", contato = 0.32, duracao = 0.71, dano = 25 },
}
local JANELA_COMBO = 0.72 -- após recuperar a postura
local GUARDA = 0.95
local AVISO_SAQUEADOR = 0.87

type Lutador = {
	personagem: Model,
	folego: number,
	ultimoPedido: number,
	proximaAcao: number,
	guardaAte: number,
	esquivaAte: number,
	recuperarApos: number,
	combo: number,
}

type Inimigo = {
	modelo: Model,
	humanoide: Humanoid,
	raiz: BasePart,
	aviso: BillboardGui,
	contorno: Highlight,
	contribuicoes: { [Player]: Model },
	atacando: boolean,
	proximoGolpe: number,
	ultimaPresenca: number,
}

type Zona = {
	localidade: Model,
	centro: CFrame,
	inimigo: Inimigo?,
	novoApos: number,
}

local function montarEspada(personagem: Model)
	local r6 = personagem:FindFirstChild("Right Arm") ~= nil
	local pose = CFrame.new(0, if r6 then -0.76 else -0.12, -0.15)
		* CFrame.Angles(math.rad(-68), 0, math.rad(-14))
	Trajes.espada(personagem, pose)
end

local function bonus(jogador: Player, nome: string): number
	local valor = jogador:GetAttribute(nome)
	return if typeof(valor) == "number" then valor else 0
end

local function horizontal(vetor: Vector3): Vector3
	return Vector3.new(vetor.X, 0, vetor.Z)
end

local function noEncontro(posicao: Vector3, centro: Vector3, raio: number): boolean
	return horizontal(posicao - centro).Magnitude <= raio and math.abs(posicao.Y - centro.Y) < 7
end

local function parametros(excluir: { Instance }): RaycastParams
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = excluir
	filtro.RespectCanCollide = true
	return filtro
end

local function emVista(de: BasePart, para: BasePart): boolean
	local filtro = parametros({ de.Parent :: Instance, para.Parent :: Instance })
	return workspace:Raycast(de.Position, para.Position - de.Position, filtro) == nil
end

local function deFrente(raiz: BasePart, alvo: Vector3, minimo: number?): boolean
	local deslocamento = horizontal(alvo - raiz.Position)
	return deslocamento.Magnitude < 0.3 or horizontal(raiz.CFrame.LookVector):Dot(deslocamento.Unit) > (minimo or 0.06)
end

local function vivo(personagem: Model?): (Humanoid?, BasePart?)
	if personagem then
		local humanoide = personagem:FindFirstChildOfClass("Humanoid")
		local raiz = personagem:FindFirstChild("HumanoidRootPart")
		if humanoide and humanoide.Health > 0 and raiz and raiz:IsA("BasePart") then
			return humanoide, raiz
		end
	end
	return nil, nil
end

local function recuar(personagem: Model, humanoide: Humanoid, raiz: BasePart, outro: BasePart?): boolean
	if humanoide.FloorMaterial == Enum.Material.Air then
		return false
	end

	local origem = raiz.Position
	local direcao = if outro and (outro.Position - origem).Magnitude < 9
		then horizontal(origem - outro.Position) else -horizontal(raiz.CFrame.LookVector)
	if direcao.Magnitude < 0.15 then
		return false
	end
	local filtro = parametros({ personagem })
	local percurso = direcao.Unit * 4.6
	local colisao = workspace:Blockcast(CFrame.new(origem), Vector3.new(2.3, 2.75, 2.3), percurso, filtro)
	if colisao then
		percurso = direcao.Unit * math.max(0, colisao.Distance - 0.35)
	end
	if percurso.Magnitude < 1.2 then
		return false
	end
	local chao = workspace:Raycast(origem, Vector3.new(0, -6, 0), filtro)
	local destino = workspace:Raycast(origem + percurso, Vector3.new(0, -6, 0), filtro)
	if not chao or not destino or destino.Material == Enum.Material.Water or math.abs(destino.Position.Y - chao.Position.Y) > 1.45 then
		return false
	end

	-- A origem, o trecho livre e o ponto de chegada são medidos no servidor.
	personagem:PivotTo(personagem:GetPivot() + percurso + Vector3.new(0, destino.Position.Y - chao.Position.Y, 0))
	return true
end

function Combate.iniciar(
	controle: RemoteEvent,
	encontro: Model,
	modelo: Model,
	aoDerrotar: ((Player) -> ())?,
	lerDefesa: ((Player) -> number)?,
	podeContribuir: ((Player) -> boolean)?
)
	local lutadores: { [Player]: Lutador } = {}
	local zonas: { Zona } = {
		{ localidade = encontro, centro = (encontro:WaitForChild("Ponto do saqueador") :: BasePart).CFrame, novoApos = 0 },
	}
	local ilha = encontro.Parent
	local vigia = ilha and ilha:FindFirstChild("Vigia do cais")
	local trilha = ilha and ilha:FindFirstChild("Trilha do Farol")
	local postoSeguro = vigia and vigia:FindFirstChild("HumanoidRootPart")
	local nascimento = trilha and trilha:FindFirstChild("Nascimento da Vigília")
	local function emCombate(zona: Zona, posicao: Vector3, raio: number): boolean
		if not noEncontro(posicao, zona.centro.Position, raio) then return false end
		for _, pontoSeguro in { postoSeguro, nascimento } do
			if pontoSeguro and pontoSeguro:IsA("BasePart")
				and horizontal(posicao - pontoSeguro.Position).Magnitude < 11 then return false end
		end
		return true
	end
	local terras = ilha and ilha:FindFirstChild("Terras do Estuário")
	local campo = terras and terras:FindFirstChild("Acampamento dos saqueadores")
	local ponto = campo and campo:FindFirstChild("Ponto do saqueador")
	if campo and campo:IsA("Model") and ponto and ponto:IsA("BasePart") then
		table.insert(zonas, { localidade = campo, centro = ponto.CFrame, novoApos = 0 })
	end

	-- A ação trava em um único alvo. O contato revalida a mesma instância.
	local function maisProximo(posicao: Vector3): (Zona?, Inimigo?)
		local zona: Zona? = nil
		local alvo: Inimigo? = nil
		local distancia = math.huge
		for _, candidata in zonas do
			local npc = candidata.inimigo
			if npc and npc.humanoide.Health > 0 and npc.modelo.Parent then
				local d = (posicao - npc.raiz.Position).Magnitude
				if d < distancia then
					zona, alvo, distancia = candidata, npc, d
				end
			end
		end
		return zona, alvo
	end

	-- Um relógio para o aviso, a trajetória da lâmina e a amostra da hitbox.
	local function animar(personagem: Model, nome: string, contato: number, duracao: number, resolver: (() -> ())?)
		local inicio = workspace:GetServerTimeNow()
		controle:FireAllClients("Pose", personagem, nome, inicio, contato, duracao)
		if resolver then
			task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), resolver)
		end
	end

	local function prepararMorte(personagem: Model, humanoide: Humanoid)
		humanoide.BreakJointsOnDeath = false
		humanoide.Died:Once(function()
			local raiz = personagem:FindFirstChild("HumanoidRootPart")
			if raiz and raiz:IsA("BasePart") then
				raiz.Anchored = true
			end
			for _, parte in personagem:GetDescendants() do
				if parte:IsA("BasePart") then
					parte.CanCollide = false
				end
			end
			animar(personagem, "Queda", 0.57, 1.5, nil)
		end)
	end

	local function nascerSaqueador(zona: Zona, agora: number): Inimigo
		local novo = modelo:Clone()
		local raiz = novo:FindFirstChild("HumanoidRootPart") :: BasePart
		local humanoide = novo:FindFirstChildOfClass("Humanoid") :: Humanoid
		local aviso = novo:FindFirstChild("Aviso de golpe", true) :: BillboardGui
		local contorno = novo:FindFirstChildOfClass("Highlight") :: Highlight
		humanoide.MaxHealth = VIDA_SAQUEADOR
		humanoide.Health = VIDA_SAQUEADOR
		humanoide.WalkSpeed = 9
		prepararMorte(novo, humanoide)
		novo:PivotTo(zona.centro)
		montarEspada(novo)
		novo.Parent = zona.localidade
		raiz:SetNetworkOwner(nil)
		return {
			modelo = novo, humanoide = humanoide, raiz = raiz, aviso = aviso, contorno = contorno,
			contribuicoes = {}, atacando = false, proximoGolpe = agora + 1,
			ultimaPresenca = agora,
		}
	end

	local function prepararJogador(jogador: Player)
		local function prepararPersonagem(personagem: Model)
			local estado: Lutador = {
				personagem = personagem, folego = FOLEGO_MAXIMO + bonus(jogador, "FolegoExtra"), combo = 0, ultimoPedido = -1,
				proximaAcao = 0, guardaAte = 0, esquivaAte = 0, recuperarApos = 0,
			}
			lutadores[jogador] = estado
			jogador:SetAttribute("Folego", estado.folego)
			local humanoide = personagem:WaitForChild("Humanoid", 5)
			if not humanoide or not humanoide:IsA("Humanoid") then
				return
			end
			prepararMorte(personagem, humanoide)
			personagem:WaitForChild(if humanoide.RigType == Enum.HumanoidRigType.R15 then "RightHand" else "Right Arm", 5)
			if jogador.Character == personagem then
				montarEspada(personagem)
			end
		end

		jogador.CharacterAdded:Connect(prepararPersonagem)
		jogador.CharacterAppearanceLoaded:Connect(function(personagem)
			if jogador.Character == personagem then montarEspada(personagem) end
		end)
		if jogador.Character then
			task.spawn(prepararPersonagem, jogador.Character)
		end
	end

	Players.PlayerAdded:Connect(prepararJogador)
	Players.PlayerRemoving:Connect(function(jogador)
		lutadores[jogador] = nil
		for _, zona in zonas do
			local atual = zona.inimigo
			if atual then atual.contribuicoes[jogador] = nil end
		end
	end)
	for _, jogador in Players:GetPlayers() do
		prepararJogador(jogador)
	end

	controle.OnServerEvent:Connect(function(jogador: Player, pedido: unknown)
		if pedido ~= "Atacar" and pedido ~= "Defender" and pedido ~= "Esquivar" then
			return
		end
		local estado = lutadores[jogador]
		local humanoide, raiz = vivo(jogador.Character)
		if not estado or estado.personagem ~= jogador.Character or not humanoide or not raiz then
			return
		end
		local agora = os.clock()
		if agora - estado.ultimoPedido < 0.09 then
			return
		end
		estado.ultimoPedido = agora
		if agora < estado.proximaAcao then
			return
		end

		local custo = if pedido == "Atacar" then 12 elseif pedido == "Defender" then 14 else 20
		if estado.folego < custo then
			controle:FireClient(jogador, "Sem fôlego")
			return
		end
		local zona, atual = maisProximo(raiz.Position)
		if pedido == "Esquivar" and not recuar(estado.personagem, humanoide, raiz, if atual then atual.raiz else nil) then
			controle:FireClient(jogador, "Sem espaço para esquivar")
			return
		end
		estado.folego -= custo
		estado.recuperarApos = agora + 1.15
		jogador:SetAttribute("Folego", math.round(estado.folego))

		if pedido ~= "Atacar" then estado.combo = 0 end
		if pedido == "Defender" then
			estado.guardaAte = agora + GUARDA
			estado.proximaAcao = agora + 0.97
			animar(estado.personagem, "Guarda", GUARDA, GUARDA + 0.13, nil)
			controle:FireClient(jogador, "Guarda erguida")
		elseif pedido == "Esquivar" then
			local janela = math.min(0.68, 0.37 + bonus(jogador, "EsquivaExtra"))
			estado.esquivaAte = agora + janela
			estado.proximaAcao = agora + 0.72
			animar(estado.personagem, "Esquiva", janela, janela + 0.14, nil)
			controle:FireClient(jogador, "Esquiva")
		else
			estado.combo = if agora <= estado.proximaAcao + JANELA_COMBO then estado.combo % #COMBO + 1 else 1
			local golpe = COMBO[estado.combo]
			estado.proximaAcao = agora + golpe.duracao
			animar(estado.personagem, golpe.nome, golpe.contato, golpe.duracao, function()
				local _, raizContato = vivo(jogador.Character)
				if lutadores[jogador] ~= estado or jogador.Character ~= estado.personagem or not raizContato then
					return
				end
				if not zona or not atual or zona.inimigo ~= atual or atual.humanoide.Health <= 0
					or not emCombate(zona, raizContato.Position, RAIO_DO_ENCONTRO)
					or not emCombate(zona, atual.raiz.Position, RAIO_DO_ENCONTRO + 1)
					or (atual.raiz.Position - raizContato.Position).Magnitude > ALCANCE
					or not deFrente(raizContato, atual.raiz.Position, if golpe.nome == "Martelo" then 0.78 else 0.41)
					or not emVista(raizContato, atual.raiz) then
					controle:FireClient(jogador, "Golpe no vazio")
					return
				end
				local vidaAntes = atual.humanoide.Health
				local critico = math.random() < bonus(jogador, "CriticoExtra") / 100
				local dano = golpe.dano + bonus(jogador, "DanoExtra")
				atual.humanoide:TakeDamage(if critico then math.round(dano * 1.5) else dano)
				if atual.humanoide.Health >= vidaAntes then
					controle:FireClient(jogador, "Golpe sem efeito")
					return
				end
				-- A primeira ronda exige o saqueador da costa. O campo só vale para patrulhas.
				if (zona.localidade == encontro or jogador:GetAttribute("MissaoVigilia") == "Concluida")
					and (not podeContribuir or podeContribuir(jogador)) then
					atual.contribuicoes[jogador] = estado.personagem
				end
				if atual.humanoide.Health > 0 then
					animar(atual.modelo, "Recuo", 0.075, 0.29, nil)
				end
				local resumo = string.format("%s  •  %d%s", golpe.nome, vidaAntes - atual.humanoide.Health, if critico then " crítico" else "")
				controle:FireClient(jogador, resumo, "Acerto", atual.raiz.Position)
			end)
		end
	end)

	local function resolverGolpe(zona: Zona, atual: Inimigo, alvo: Player, personagemAlvo: Model?, agora: number)
		atual.aviso.Enabled = false
		atual.contorno.Enabled = false
		atual.atacando = false
		atual.proximoGolpe = agora + 1.3
		local estado = lutadores[alvo]
		local humanoide, raiz = vivo(alvo.Character)
		if not estado or estado.personagem ~= personagemAlvo or personagemAlvo ~= alvo.Character or not humanoide or not raiz
			or not emCombate(zona, raiz.Position, RAIO_DO_ENCONTRO)
			or not emCombate(zona, atual.raiz.Position, RAIO_DO_ENCONTRO + 1) then
			return
		end
		if agora < estado.esquivaAte then
			controle:FireClient(alvo, "Golpe esquivado")
			return
		end
		if (raiz.Position - atual.raiz.Position).Magnitude > ALCANCE_INIMIGO
			or not deFrente(atual.raiz, raiz.Position) or not emVista(atual.raiz, raiz) then
			return
		end
		local dano = math.max(1, 18 - (if lerDefesa then lerDefesa(alvo) else 0))
		local bloqueou = agora < estado.guardaAte and deFrente(raiz, atual.raiz.Position)
		if bloqueou then
			dano = math.max(0, math.ceil(dano * 0.25) - bonus(alvo, "BloqueioExtra"))
		end
		local vidaAntes = humanoide.Health
		humanoide:TakeDamage(dano)
		if humanoide.Health < vidaAntes or (bloqueou and dano == 0) then
			if humanoide.Health > 0 then
				animar(estado.personagem, if bloqueou then "Aparo" else "Recuo", 0.075, 0.29, nil)
			end
			controle:FireClient(alvo, if bloqueou then "Golpe bloqueado" else "Saqueador acertou",
				if bloqueou then "Bloqueio" else "Ferida", raiz.Position:Lerp(atual.raiz.Position, if bloqueou then 0.33 else 0))
		end
	end

	local function atualizarInimigo(zona: Zona, atual: Inimigo, agora: number)
		local centro = zona.centro
		if atual.humanoide.Health <= 0 then
			if aoDerrotar then
				for jogador, participante in atual.contribuicoes do
					local _, raiz = vivo(jogador.Character)
					if jogador.Character == participante and raiz and emCombate(zona, raiz.Position, RAIO_DO_ENCONTRO + 1) then
						aoDerrotar(jogador)
					end
				end
			end
			atual.aviso.Enabled = false
			atual.contorno.Enabled = false
			game:GetService("Debris"):AddItem(atual.modelo, 1.5)
			zona.inimigo = nil
			zona.novoApos = agora + RETORNO_SAQUEADOR
			return
		end

		local alvo: Player? = nil
		local raizAlvo: BasePart? = nil
		local maisPerto = math.huge
		for jogador in lutadores do
			local _, raiz = vivo(jogador.Character)
			if raiz and emCombate(zona, raiz.Position, RAIO_DO_ENCONTRO) then
				local distancia = (raiz.Position - atual.raiz.Position).Magnitude
				if distancia < maisPerto and emVista(atual.raiz, raiz) then
					alvo, raizAlvo, maisPerto = jogador, raiz, distancia
				end
			end
		end
		if not alvo or not raizAlvo or not emCombate(zona, atual.raiz.Position, RAIO_DO_ENCONTRO + 1) then
			atual.humanoide:MoveTo(centro.Position)
			if agora - atual.ultimaPresenca > 4 and atual.humanoide.Health < VIDA_SAQUEADOR then
				atual.humanoide.Health = VIDA_SAQUEADOR
				table.clear(atual.contribuicoes)
			end
			return
		end

		atual.ultimaPresenca = agora
		local separacao = horizontal(atual.raiz.Position - raizAlvo.Position)
		if (not atual.atacando and separacao.Magnitude > DISTANCIA_DE_COMBATE + 0.3)
			or separacao.Magnitude < DISTANCIA_MINIMA then
			local direcao = if separacao.Magnitude > 0.05 then separacao.Unit else -horizontal(raizAlvo.CFrame.LookVector).Unit
			local destino = raizAlvo.Position + direcao * DISTANCIA_DE_COMBATE
			local filtro = parametros({ atual.modelo, raizAlvo.Parent :: Model })
			local chao = workspace:Raycast(destino + Vector3.new(0, 2, 0), Vector3.new(0, -8, 0), filtro)
			if chao and chao.Material ~= Enum.Material.Water
				and emCombate(zona, destino, RAIO_DO_ENCONTRO) then
				atual.humanoide:MoveTo(chao.Position)
			else
				atual.humanoide:MoveTo(atual.raiz.Position)
			end
		else
			atual.humanoide:MoveTo(atual.raiz.Position)
			if not atual.atacando and agora >= atual.proximoGolpe then
				local direcao = horizontal(raizAlvo.Position - atual.raiz.Position)
				if direcao.Magnitude > 0.1 then
					atual.raiz.CFrame = CFrame.lookAt(atual.raiz.Position, atual.raiz.Position + direcao)
				end
				atual.atacando = true
				local alvoDoGolpe = alvo
				local personagemAlvo = alvoDoGolpe.Character
				atual.aviso.Enabled = true
				atual.contorno.Enabled = true
				animar(atual.modelo, "Emboscada", AVISO_SAQUEADOR, AVISO_SAQUEADOR + 0.42, function()
					if zona.inimigo == atual and atual.humanoide.Health > 0 and atual.modelo.Parent then
						resolverGolpe(zona, atual, alvoDoGolpe, personagemAlvo, os.clock())
					end
				end)
			end
		end
	end

	task.spawn(function()
		local anterior = os.clock()
		while encontro.Parent do
			task.wait(0.10)
			local agora = os.clock()
			local intervalo = agora - anterior
			anterior = agora
			for jogador, estado in lutadores do
				local maximo = FOLEGO_MAXIMO + bonus(jogador, "FolegoExtra")
				if estado.folego < maximo and agora >= estado.recuperarApos and vivo(estado.personagem) then
					estado.folego = math.min(maximo, estado.folego + intervalo * (RECUPERACAO + bonus(jogador, "RegenExtra")))
					jogador:SetAttribute("Folego", math.round(estado.folego))
				end
			end
			for _, zona in zonas do
				local atual = zona.inimigo
				if atual then
					atualizarInimigo(zona, atual, agora)
				elseif agora >= zona.novoApos and zona.localidade.Parent then
					zona.inimigo = nascerSaqueador(zona, agora)
				end
			end
		end
	end)
end

return Combate
