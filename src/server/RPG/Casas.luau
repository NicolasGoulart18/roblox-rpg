--!strict
-- Casas com dono: a rotina de quem mora nelas, o furto nas gavetas e o flagrante.
-- O servidor sorteia as moedas, decide se o dono viu e devolve o dinheiro a quem perde ou foge.
local CollectionService = game:GetService("CollectionService")
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Caminho = require(script.Parent.Caminho)

local Casas = {}
local REGRAS = Catalogo.lugares.gaveta
local ALCANCE_DA_VISAO = 22
local CONE = math.cos(math.rad(80))
local SUSTO = 1.1 -- entre o flagrante e o começo da luta
local PASSO = 6
-- Paradas da rotina, em ordem: nome do ponto e segundos em cada uma.
local ROTINA = { { "Fogo", 13 }, { "Quarto", 5 }, { "Fora", 15 } }

type Casa = {
	modelo: Model, dono: Model, humanoide: Humanoid, raiz: BasePart, andar: Caminho.Andar,
	centro: BasePart, pontos: { BasePart }, fala: ProximityPrompt,
	parada: number, esperaAte: number, ocupado: boolean,
	mexendo: Player?, -- um ladrão por vez
}
export type Resultado = "venceu" | "perdeu"
export type Luta = (dono: Model, centro: CFrame, jogador: Player, aoFim: (Resultado) -> ()) -> boolean

-- Moedas de uma gaveta. Os dois sorteios vão de 0 até menos de 1.
function Casas.sortear(sorteio: () -> number): number
	if sorteio() < REGRAS.vazia then return 0 end
	local menor, maior = REGRAS.moedas[1], REGRAS.moedas[2]
	return menor + math.floor(sorteio() * (maior - menor + 1))
end

function Casas.iniciar(aviso: RemoteEvent, premiar: (Player, number) -> boolean, cobrar: (Player, number) -> number, lutar: Luta,
	reter: (Player, number) -> ())
	local casas: { [Model]: Casa } = {}

	local function corpo(jogador: Player): (Model?, BasePart?)
		local personagem = jogador.Character
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if humanoide and humanoide.Health > 0 and raiz and raiz:IsA("BasePart") then return personagem, raiz end
		return nil, nil
	end

	local function dentro(casa: Casa, posicao: Vector3): boolean
		local p = casa.centro.CFrame:PointToObjectSpace(posicao)
		return math.abs(p.X) < 7.8 and math.abs(p.Z) < 8.8 and math.abs(p.Y) < 7
	end

	local function viu(casa: Casa, personagem: Model, raiz: BasePart): boolean
		local ate = raiz.Position - casa.raiz.Position
		if ate.Magnitude > ALCANCE_DA_VISAO then return false end
		local rumo = ate * Vector3.new(1, 0, 1)
		if rumo.Magnitude > 2 and casa.raiz.CFrame.LookVector:Dot(rumo.Unit) < CONE then return false end
		local filtro = RaycastParams.new()
		filtro.FilterDescendantsInstances = { casa.dono, personagem }
		filtro.RespectCanCollide = true
		-- De cabeça a cabeça: mesa e cama não escondem ninguém.
		local olhos = Vector3.new(0, 1.5, 0)
		return workspace:Raycast(casa.raiz.Position + olhos, ate, filtro) == nil
	end

	local function flagrar(casa: Casa, jogador: Player, prompt: ProximityPrompt, moedas: number, paga: boolean)
		casa.ocupado = true
		-- Até a briga acabar, estas moedas não são salvas. Sair do jogo conta como perder.
		if paga then reter(jogador, moedas) end
		casa.fala.Enabled = false
		casa.humanoide:MoveTo(casa.raiz.Position)
		local _, raiz = corpo(jogador)
		if raiz then
			local rumo = (raiz.Position - casa.raiz.Position) * Vector3.new(1, 0, 1)
			if rumo.Magnitude > 0.1 then casa.raiz.CFrame = CFrame.lookAlong(casa.raiz.Position, rumo) end
		end
		aviso:FireClient(jogador, "Flagrante", prompt, { nome = casa.dono.Name })
		local function terminar(resultado: Resultado)
			-- Libera a casa primeiro: nada depois daqui pode deixá-la presa.
			casa.esperaAte = os.clock() + (if resultado == "venceu" then 5 else 2)
			casa.humanoide.WalkSpeed = PASSO
			casa.fala.Enabled = true
			casa.ocupado = false
			if paga then reter(jogador, -moedas) end
			if resultado == "venceu" then
				-- Flagrado antes de a gaveta abrir, o vencedor leva só o que havia nela.
				local achou = not paga and moedas > 0 and premiar(jogador, moedas)
				aviso:FireClient(jogador, "Rendicao", prompt, { nome = casa.dono.Name, moedas = moedas, achou = achou })
			else
				local devolvidas = if paga then cobrar(jogador, moedas) else 0
				local zanga = casa.fala:GetAttribute("Zanga")
				if typeof(zanga) == "string" and jogador.Parent then
					jogador:SetAttribute(zanga, workspace:GetServerTimeNow() + REGRAS.raiva)
				end
				aviso:FireClient(jogador, "Devolucao", prompt, { nome = casa.dono.Name, moedas = devolvidas, raiva = REGRAS.raiva })
			end
		end
		task.delay(SUSTO, function()
			if not lutar(casa.dono, casa.centro.CFrame, jogador, terminar) then terminar("perdeu") end
		end)
	end

	local modulo = {}

	-- A gaveta só abre para quem está dentro da casa. Durante a briga, ninguém mexe nela.
	function modulo.podeRevirar(prompt: ProximityPrompt, posicao: Vector3): (boolean, string?)
		local modelo = prompt:FindFirstAncestor("Cômoda")
		local casa = modelo and casas[modelo.Parent :: Model]
		if not casa or not dentro(casa, posicao) then return false, nil end
		if casa.ocupado or casa.mexendo then return false, "GavetaOcupada" end
		return true, nil
	end

	-- Revira por um instante, paga e fica de olho até o prazo da testemunha acabar.
	local function revirar(casa: Casa, jogador: Player, prompt: ProximityPrompt, sorteio: () -> number)
		local personagem = jogador.Character
		local inicio = os.clock()
		local moedas, aberta = Casas.sortear(sorteio), false
		aviso:FireClient(jogador, "Revirar", prompt, { tempo = REGRAS.tempo })
		while os.clock() - inicio < REGRAS.tempo + REGRAS.testemunha do
			local atual, raiz = corpo(jogador)
			if atual ~= personagem or not atual or not raiz then return end
			if not casa.ocupado and viu(casa, atual, raiz) then
				flagrar(casa, jogador, prompt, moedas, aberta)
				return
			end
			if not aberta and os.clock() - inicio >= REGRAS.tempo then
				-- Quem se afastou antes de a gaveta abrir sai de mãos vazias.
				if not dentro(casa, raiz.Position) then return end
				aberta = true
				if moedas > 0 and not premiar(jogador, moedas) then moedas = 0 end
				aviso:FireClient(jogador, "Gaveta", prompt, { moedas = moedas })
			end
			-- Fora da casa o ladrão já escapou.
			if aberta and not dentro(casa, raiz.Position) then return end
			task.wait(0.1)
		end
	end

	function modulo.revirar(jogador: Player, prompt: ProximityPrompt, sorteio: () -> number)
		local casa = casas[(prompt:FindFirstAncestor("Cômoda") :: Instance).Parent :: Model]
		casa.mexendo = jogador
		local certo, erro = pcall(revirar, casa, jogador, prompt, sorteio)
		casa.mexendo = nil
		if not certo then warn("Gaveta: " .. tostring(erro)) end
	end

	local function animar(humanoide: Humanoid)
		local animador = humanoide:FindFirstChildOfClass("Animator") or Instance.new("Animator")
		animador.Parent = humanoide
		local function faixa(id: string, prioridade: Enum.AnimationPriority): AnimationTrack
			local a = Instance.new("Animation")
			a.AnimationId = id
			local f = animador:LoadAnimation(a)
			f.Looped, f.Priority = true, prioridade
			return f
		end
		local parado = faixa("rbxassetid://507766388", Enum.AnimationPriority.Idle)
		local andando = faixa("rbxassetid://507777826", Enum.AnimationPriority.Movement)
		parado:Play()
		humanoide.Running:Connect(function(velocidade)
			if velocidade > 0.8 then
				if not andando.IsPlaying then andando:Play(0.2) end
				andando:AdjustSpeed(velocidade / 9)
			else
				andando:Stop(0.25)
			end
		end)
	end

	local function abrir(modelo: Instance)
		local rotina, comoda = modelo:FindFirstChild("Rotina"), modelo:FindFirstChild("Cômoda")
		local centro = rotina and rotina:FindFirstChild("Centro")
		local dono: Model? = nil
		for _, m in modelo:GetChildren() do
			if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then dono = m end
		end
		local humanoide = dono and dono:FindFirstChildOfClass("Humanoid")
		local raiz = dono and dono:FindFirstChild("HumanoidRootPart")
		local fala = raiz and raiz:FindFirstChild("Conversar")
		if not modelo:IsA("Model") or not rotina or not comoda or not centro or not centro:IsA("BasePart") or not dono
			or not humanoide or not raiz or not raiz:IsA("BasePart") or not fala or not fala:IsA("ProximityPrompt") then
			warn("Casa com dono incompleta: " .. modelo:GetFullName())
			return
		end
		local pontos = {}
		for _, parada in ROTINA do
			local p = rotina:FindFirstChild(parada[1] :: string)
			if not p or not p:IsA("BasePart") then warn("Ponto da rotina ausente em " .. modelo:GetFullName()) return end
			table.insert(pontos, p)
		end
		humanoide.WalkSpeed = PASSO
		humanoide.BreakJointsOnDeath = false
		-- O dono se rende antes de morrer, em qualquer situação.
		humanoide:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		humanoide:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		raiz.Anchored = false
		raiz:SetNetworkOwner(nil)
		animar(humanoide)
		local casa: Casa = {
			modelo = modelo, dono = dono, humanoide = humanoide, raiz = raiz, andar = Caminho.novo(humanoide, raiz),
			centro = centro, pontos = pontos, fala = fala, parada = 1, esperaAte = 0, ocupado = false,
		}
		casas[modelo] = casa
		if not dentro(casa, raiz.Position) then dono:PivotTo(pontos[1].CFrame) end
		task.spawn(function()
			-- As casas não começam a rotina juntas.
			task.wait(math.random() * 6)
			local chegou = false
			while dono.Parent and modelo.Parent do
				task.wait(0.15)
				if casa.ocupado then
					chegou = false
					continue
				end
				local agora = os.clock()
				if agora < casa.esperaAte then continue end
				if chegou then
					chegou = false
					casa.parada = casa.parada % #ROTINA + 1
				end
				local ponto = pontos[casa.parada]
				if casa.andar(ponto.Position, agora) then
					chegou = true
					casa.esperaAte = agora + (ROTINA[casa.parada][2] :: number) * (0.8 + math.random() * 0.5)
					raiz.CFrame = CFrame.lookAlong(raiz.Position, ponto.CFrame.LookVector * Vector3.new(1, 0, 1))
				end
			end
		end)
	end
	for _, modelo in CollectionService:GetTagged("CasaComDono") do abrir(modelo) end
	return modulo
end

return Casas
