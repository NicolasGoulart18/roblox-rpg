--!strict
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Combate = {}
local FOLEGO_MAXIMO = 100
local ALCANCE = 6.8
local ALCANCE_INIMIGO = 6.2
local RAIO_DO_ENCONTRO = 11
local VIDA_SAQUEADOR = 60
local RECUPERACAO = 16
local RETORNO_SAQUEADOR = 9

type Lutador = {
	personagem: Model,
	folego: number,
	ultimoPedido: number,
	proximaAcao: number,
	guardaAte: number,
	esquivaAte: number,
	recuperarApos: number,
}

type Inimigo = {
	modelo: Model,
	humanoide: Humanoid,
	raiz: BasePart,
	aviso: BillboardGui,
	contorno: Highlight,
	contribuicoes: { [Player]: Model },
	alvo: Player?,
	impacto: number,
	proximoGolpe: number,
	ultimaPresenca: number,
}

local POSICAO_ESPADA = CFrame.new(0, -0.32, -0.15) * CFrame.Angles(math.rad(-72), 0, 0)

local function montarEspada(personagem: Model): Motor6D?
	local mao = personagem:FindFirstChild("RightHand") or personagem:FindFirstChild("Right Arm")
	if not mao or not mao:IsA("BasePart") then
		return nil
	end

	local arma = Instance.new("Model")
	arma.Name = "Espada de guarda"
	local function peca(nome: string, tamanho: Vector3, altura: number, material: Enum.Material, cor: Color3): Part
		local parte = Instance.new("Part")
		parte.Name = nome
		parte.Size = tamanho
		parte.CFrame = mao.CFrame * POSICAO_ESPADA * CFrame.new(0, altura, 0)
		parte.Material = material
		parte.Color = cor
		parte.Massless = true
		parte.CanCollide = false
		parte.CanTouch = false
		parte.CanQuery = false
		parte.Parent = arma
		return parte
	end

	local cabo = peca("Cabo de couro", Vector3.new(0.23, 0.63, 0.23), 0, Enum.Material.Fabric, Color3.fromRGB(66, 43, 28))
	local guarda = peca("Guarda de bronze", Vector3.new(0.93, 0.15, 0.26), 0.36, Enum.Material.Metal, Color3.fromRGB(149, 105, 54))
	local lamina = peca("Lâmina", Vector3.new(0.43, 2.24, 0.13), 1.53, Enum.Material.Metal, Color3.fromRGB(189, 199, 203))
	for _, parte in { guarda, lamina } do
		local junta = Instance.new("WeldConstraint")
		junta.Part0 = cabo
		junta.Part1 = parte
		junta.Parent = parte
	end
	local empunhadura = Instance.new("Motor6D")
	empunhadura.Name = "Empunhadura da espada"
	empunhadura.Part0 = mao
	empunhadura.Part1 = cabo
	empunhadura.C0 = POSICAO_ESPADA
	empunhadura.Parent = cabo
	arma.Parent = personagem
	return empunhadura
end

local function moverEspada(personagem: Model, defesa: boolean)
	local espada = personagem:FindFirstChild("Espada de guarda")
	local junta = espada and espada:FindFirstChild("Empunhadura da espada", true)
	if not junta or not junta:IsA("Motor6D") then
		return
	end
	local pose = if defesa then CFrame.Angles(math.rad(48), 0, math.rad(40)) else CFrame.Angles(0, math.rad(-88), math.rad(-28))
	TweenService:Create(junta, TweenInfo.new(0.11), { C0 = POSICAO_ESPADA * pose }):Play()
	task.delay(if defesa then 0.72 else 0.14, function()
		if junta.Parent then
			TweenService:Create(junta, TweenInfo.new(0.16), { C0 = POSICAO_ESPADA }):Play()
		end
	end)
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

local function deFrente(raiz: BasePart, alvo: Vector3): boolean
	local deslocamento = horizontal(alvo - raiz.Position)
	return deslocamento.Magnitude < 0.3 or horizontal(raiz.CFrame.LookVector):Dot(deslocamento.Unit) > 0.06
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
	local centro = (encontro:WaitForChild("Ponto do saqueador") :: BasePart).CFrame
	local lutadores: { [Player]: Lutador } = {}
	local inimigo: Inimigo? = nil
	local novoApos = 0

	local function nascerSaqueador(agora: number): Inimigo
		local novo = modelo:Clone()
		local raiz = novo:FindFirstChild("HumanoidRootPart") :: BasePart
		local humanoide = novo:FindFirstChildOfClass("Humanoid") :: Humanoid
		local aviso = novo:FindFirstChild("Aviso de golpe", true) :: BillboardGui
		local contorno = novo:FindFirstChildOfClass("Highlight") :: Highlight
		humanoide.MaxHealth = VIDA_SAQUEADOR
		humanoide.Health = VIDA_SAQUEADOR
		humanoide.WalkSpeed = 9
		novo:PivotTo(centro)
		montarEspada(novo)
		novo.Parent = encontro
		raiz:SetNetworkOwner(nil)
		return {
			modelo = novo, humanoide = humanoide, raiz = raiz, aviso = aviso, contorno = contorno,
			contribuicoes = {}, alvo = nil, impacto = 0, proximoGolpe = agora + 1,
			ultimaPresenca = agora,
		}
	end

	local function prepararJogador(jogador: Player)
		local function prepararPersonagem(personagem: Model)
			local estado: Lutador = {
				personagem = personagem, folego = FOLEGO_MAXIMO, ultimoPedido = -1,
				proximaAcao = 0, guardaAte = 0, esquivaAte = 0, recuperarApos = 0,
			}
			lutadores[jogador] = estado
			jogador:SetAttribute("Folego", estado.folego)
			local humanoide = personagem:WaitForChild("Humanoid", 5)
			if not humanoide or not humanoide:IsA("Humanoid") then
				return
			end
			personagem:WaitForChild(if humanoide.RigType == Enum.HumanoidRigType.R15 then "RightHand" else "Right Arm", 5)
			if jogador.Character == personagem then
				montarEspada(personagem)
			end
		end

		jogador.CharacterAdded:Connect(prepararPersonagem)
		if jogador.Character then
			task.spawn(prepararPersonagem, jogador.Character)
		end
	end

	Players.PlayerAdded:Connect(prepararJogador)
	Players.PlayerRemoving:Connect(function(jogador)
		lutadores[jogador] = nil
		local atual = inimigo
		if atual then atual.contribuicoes[jogador] = nil end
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
		local atual = inimigo
		if pedido == "Esquivar" and not recuar(estado.personagem, humanoide, raiz, if atual then atual.raiz else nil) then
			controle:FireClient(jogador, "Sem espaço para esquivar")
			return
		end
		estado.folego -= custo
		estado.recuperarApos = agora + 1.15
		jogador:SetAttribute("Folego", math.round(estado.folego))

		if pedido == "Defender" then
			estado.guardaAte = agora + 0.95
			estado.proximaAcao = agora + 0.97
			moverEspada(estado.personagem, true)
			controle:FireClient(jogador, "Guarda erguida")
		elseif pedido == "Esquivar" then
			estado.esquivaAte = agora + 0.37
			estado.proximaAcao = agora + 0.72
			controle:FireClient(jogador, "Esquiva")
		else
			estado.proximaAcao = agora + 0.65
			moverEspada(estado.personagem, false)
			if atual and atual.humanoide.Health > 0 and noEncontro(raiz.Position, centro.Position, RAIO_DO_ENCONTRO)
				and (atual.raiz.Position - raiz.Position).Magnitude <= ALCANCE
				and deFrente(raiz, atual.raiz.Position) and emVista(raiz, atual.raiz) then
				if not podeContribuir or podeContribuir(jogador) then
					atual.contribuicoes[jogador] = estado.personagem
				end
				atual.humanoide:TakeDamage(20)
				controle:FireClient(jogador, "Acertou o saqueador")
			else
				controle:FireClient(jogador, "Golpe no vazio")
			end
		end
	end)

	local function resolverGolpe(atual: Inimigo, agora: number)
		atual.aviso.Enabled = false
		atual.contorno.Enabled = false
		atual.impacto = 0
		atual.proximoGolpe = agora + 1.3
		moverEspada(atual.modelo, false)
		local alvo = atual.alvo
		if not alvo then return end
		local estado = lutadores[alvo]
		local humanoide, raiz = vivo(alvo.Character)
		if not estado or estado.personagem ~= alvo.Character or not humanoide or not raiz
			or not noEncontro(raiz.Position, centro.Position, RAIO_DO_ENCONTRO) then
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
		if agora < estado.guardaAte and deFrente(raiz, atual.raiz.Position) then
			dano = math.ceil(dano * 0.25)
			controle:FireClient(alvo, "Golpe bloqueado")
		else
			controle:FireClient(alvo, "Saqueador acertou")
		end
		humanoide:TakeDamage(dano)
	end

	local function atualizarInimigo(atual: Inimigo, agora: number)
		if atual.humanoide.Health <= 0 then
			if aoDerrotar then
				for jogador, participante in atual.contribuicoes do
					local _, raiz = vivo(jogador.Character)
					if jogador.Character == participante and raiz and noEncontro(raiz.Position, centro.Position, RAIO_DO_ENCONTRO + 1) then
						aoDerrotar(jogador)
					end
				end
			end
			atual.modelo:Destroy()
			inimigo = nil
			novoApos = agora + RETORNO_SAQUEADOR
			return
		end

		if atual.impacto > 0 then
			if agora >= atual.impacto then resolverGolpe(atual, agora) end
			return
		end

		local alvo: Player? = nil
		local raizAlvo: BasePart? = nil
		local maisPerto = math.huge
		for jogador in lutadores do
			local _, raiz = vivo(jogador.Character)
			if raiz and noEncontro(raiz.Position, centro.Position, RAIO_DO_ENCONTRO) then
				local distancia = (raiz.Position - atual.raiz.Position).Magnitude
				if distancia < maisPerto and emVista(atual.raiz, raiz) then
					alvo, raizAlvo, maisPerto = jogador, raiz, distancia
				end
			end
		end
		if not alvo or not raizAlvo or not noEncontro(atual.raiz.Position, centro.Position, RAIO_DO_ENCONTRO + 2) then
			atual.humanoide:MoveTo(centro.Position)
			if agora - atual.ultimaPresenca > 4 and atual.humanoide.Health < VIDA_SAQUEADOR then
				atual.humanoide.Health = VIDA_SAQUEADOR
				table.clear(atual.contribuicoes)
			end
			return
		end

		atual.ultimaPresenca = agora
		if maisPerto > 4.35 then
			atual.humanoide:MoveTo(raizAlvo.Position)
		else
			atual.humanoide:MoveTo(atual.raiz.Position)
			if agora >= atual.proximoGolpe then
				local direcao = horizontal(raizAlvo.Position - atual.raiz.Position)
				if direcao.Magnitude > 0.1 then
					atual.raiz.CFrame = CFrame.lookAt(atual.raiz.Position, atual.raiz.Position + direcao)
				end
				atual.alvo = alvo
				atual.impacto = agora + 0.87
				atual.aviso.Enabled = true
				atual.contorno.Enabled = true
				moverEspada(atual.modelo, true)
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
				if estado.folego < FOLEGO_MAXIMO and agora >= estado.recuperarApos and vivo(estado.personagem) then
					estado.folego = math.min(FOLEGO_MAXIMO, estado.folego + intervalo * RECUPERACAO)
					jogador:SetAttribute("Folego", math.round(estado.folego))
				end
			end
			local atual = inimigo
			if atual then
				atualizarInimigo(atual, agora)
			elseif agora >= novoApos then
				inimigo = nascerSaqueador(agora)
			end
		end
	end)
end

return Combate
