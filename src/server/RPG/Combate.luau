--!strict
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Trajes = require(script.Parent.Trajes)
local Caminho = require(script.Parent.Caminho)
local Marcos = require(script.Parent.Marcos)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Combate = {}
local FOLEGO_MAXIMO = 100
local RAIO_DO_ENCONTRO = 14
local DISTANCIA_ESQUIVA = 5.4
local DISTANCIA_ROLAMENTO = 8.2
local VELOCIDADE_DA_FLECHA = 105
local VELOCIDADE_DA_MAGIA, VELOCIDADE_DA_BOLA = 78, 52
-- Folga entre a linha da mira e o meio do corpo do inimigo.
local FOLGA_DA_MIRA, FOLGA_DO_CHEFE = 1.7, 2.4
local DISTANCIA_DE_COMBATE = 4.1
local DISTANCIA_MINIMA = 2.9
-- O Humanoid ignora destinos a menos de um passo. Dentro deste limite o inimigo já golpeia.
local DISTANCIA_DE_ATAQUE = 5.4
local RECUPERACAO = 16
-- Marcos em segundos, relativos à autorização do servidor, no ritmo de referência.
-- A força multiplica o dano da arma. A velocidade da arma estica ou encurta os marcos.
local COMBO = {
	{ nome = "Talho", contato = 0.19, duracao = 0.49, forca = 1 },
	{ nome = "Revés", contato = 0.21, duracao = 0.53, forca = 1 },
	{ nome = "Martelo", contato = 0.32, duracao = 0.71, forca = 1.4 },
}
local DESCANSO = Catalogo.lugares.dormir.folego -- fôlego a mais por segundo para quem dormiu
local SACADA = 6 -- segundos com a arma na mão depois de puxá-la em lugar de paz
local JANELA_COMBO = 0.72 -- após recuperar a postura
local PESADO = { nome = "Pesado", contato = 0.56, duracao = 1.07, forca = 2 }
local RIPOSTA = { nome = "Riposta", contato = 0.16, duracao = 0.51, forca = 1.6 }
local TIRO = { nome = "Disparo", contato = 0.42, duracao = 0.79, forca = 1 }
local TIRO_FORTE = { nome = "Disparo", contato = 0.75, duracao = 1.22, forca = 1.5 }
-- Magias do cajado.
local FEITICO = { nome = "Feitico", contato = 0.38, duracao = 0.84, forca = 1 }
local FEITICO_FORTE = { nome = "FeiticoForte", contato = 0.72, duracao = 1.26, forca = 1.5 }
-- Golpes especiais das classes. Dano, área e espera ficam em Catalogo.classes.
local INVESTIDA = { nome = "Investida", contato = 0.42, duracao = 0.95 }
local BOLA = { nome = "BolaDeFogo", contato = 0.72, duracao = 1.25 }
local CHUVA = { nome = "Chuva", contato = 0.62, duracao = 1.1 }
-- Segundo golpe, aprendido na primeira evolução. Os números ficam em "segundo", na classe.
local QUEBRA = { nome = "QuebraTerra", contato = 0.62, duracao = 1.2 }
local PERFURANTE = { nome = "Perfurante", contato = 0.8, duracao = 1.25 }
local RAIOS = { nome = "Raios", contato = 0.72, duracao = 1.25 }
local PASSO_DO_RAIO = 0.13 -- segundos entre um salto e outro
-- Golpes que contam como especiais nos pedidos do vigia.
local ESPECIAIS = { [INVESTIDA.nome] = true, [BOLA.nome] = true, [CHUVA.nome] = true, [QUEBRA.nome] = true, [PERFURANTE.nome] = true, [RAIOS.nome] = true }
-- Tempo médio de um golpe comum no ritmo de referência.
local MEDIA_COMBO = (COMBO[1].duracao + COMBO[2].duracao + COMBO[3].duracao) / #COMBO
local GUARDA = 0.95
local APARO = 0.28 -- guarda erguida até este tempo antes do contato
-- O cliente desenha no chão o mesmo setor que o servidor testa.
type Ataque = {
	nome: string, aviso: number, recuperacao: number, alcance: number, angulo: number, dano: number, pausa: number,
	forte: boolean, area: boolean,
	distancia: number?, -- até onde o golpe pode começar, quando é mais longe que o comum
	salto: number?, -- quanto o corpo avança no fim do aviso
	largura: number?, -- só da flecha: meia largura da linha de tiro
	trava: number?, -- só da flecha: quando a mira para de seguir o jogador e a linha aparece
}
local ATAQUES: { [string]: Ataque } = {
	Rapido = { nome = "Emboscada", aviso = 0.72, recuperacao = 0.42, alcance = 6.4, angulo = 52, dano = 14, pausa = 1, forte = false, area = false },
	Forte = { nome = "Esmagar", aviso = 1.15, recuperacao = 0.7, alcance = 8, angulo = 30, dano = 30, pausa = 1.6, forte = true, area = false },
	-- Só do chefe. O soco no chão atinge todos em volta e pode começar com o jogador mais longe.
	-- Os nomes são os das animações em PosturaChefe. O Varrer emenda na Volta.
	Varrer = { nome = "Varrer", aviso = 0.85, recuperacao = 0.6, alcance = 7.6, angulo = 60, dano = 14, pausa = 0.25, forte = false, area = false },
	Volta = { nome = "Volta", aviso = 0.75, recuperacao = 0.6, alcance = 7.6, angulo = 60, dano = 14, pausa = 1.1, forte = false, area = false },
	Rachar = { nome = "Rachar", aviso = 1.15, recuperacao = 1.1, alcance = 9.5, angulo = 32, dano = 28, pausa = 1.6, forte = true, area = false },
	Soco = { nome = "Soco", aviso = 1.7, recuperacao = 1.9, alcance = 15, angulo = 180, dano = 38, pausa = 2.3, forte = true, area = true, distancia = 11 },
	-- Só do arqueiro. Ele acompanha o jogador até "trava" e atira em linha reta.
	Flechada = { nome = "Disparo", aviso = 1.15, recuperacao = 0.5, alcance = 30, angulo = 3, dano = 12, pausa = 1.5, forte = false, area = false, distancia = 26, largura = 1.5, trava = 0.6 },
	-- Bichos da mata. Os nomes são os das animações em Bichos.luau, no cliente.
	Mordida = { nome = "Mordida", aviso = 0.6, recuperacao = 0.42, alcance = 6.2, angulo = 46, dano = 9, pausa = 1, forte = false, area = false },
	Bote = { nome = "Bote", aviso = 0.95, recuperacao = 0.6, alcance = 9.5, angulo = 24, dano = 15, pausa = 1.7, forte = false, area = false, distancia = 8.5, salto = 6 },
	Pulo = { nome = "Pulo", aviso = 0.8, recuperacao = 0.6, alcance = 6.6, angulo = 42, dano = 6, pausa = 1.3, forte = false, area = false, distancia = 6.5, salto = 3 },
	Esborracho = { nome = "Esborracho", aviso = 1.2, recuperacao = 0.9, alcance = 7, angulo = 180, dano = 12, pausa = 2, forte = true, area = true },
}
-- Cada inimigo repete a própria ordem de golpes.
local SEQUENCIAS: { [string]: { Ataque } } = {
	bandido = { ATAQUES.Rapido, ATAQUES.Rapido, ATAQUES.Forte },
	guarda = { ATAQUES.Rapido, ATAQUES.Rapido, ATAQUES.Forte },
	arqueiro = { ATAQUES.Flechada },
	chefe = { ATAQUES.Varrer, ATAQUES.Volta, ATAQUES.Rachar, ATAQUES.Varrer, ATAQUES.Volta, ATAQUES.Soco },
	lobo = { ATAQUES.Mordida, ATAQUES.Mordida, ATAQUES.Bote },
	slime = { ATAQUES.Pulo, ATAQUES.Pulo, ATAQUES.Esborracho },
	morador = { ATAQUES.Rapido, ATAQUES.Rapido, ATAQUES.Forte },
	guardiao = { ATAQUES.Rapido, ATAQUES.Rapido, ATAQUES.Forte },
	guardiao_forte = { ATAQUES.Rapido, ATAQUES.Rapido, ATAQUES.Forte },
	guardiao_anciao = { ATAQUES.Rapido, ATAQUES.Forte, ATAQUES.Rapido, ATAQUES.Soco },
	guardiao_mestre = { ATAQUES.Rapido, ATAQUES.Forte, ATAQUES.Rapido, ATAQUES.Soco },
}
local TEMPO_DO_SALTO = 0.28
-- Os bichos rondam um pedaço de mata em terreno inclinado. A folga de altura é maior que a dos pontos planos.
local RAIO_DOS_BICHOS, ALTURA_DOS_BICHOS = 22, 16
local ALTURA_COMUM = 7
local RAIO_DA_ARENA = 36
-- No posto do leste os três lutam juntos, mas só dois golpeiam ao mesmo tempo.
local RAIO_DO_POSTO, VAGAS_DO_GRUPO = 24, 2
local RETORNO_DO_GRUPO = 50 -- segundos; dá tempo de vencer os três antes de o primeiro voltar
local RECUO_DO_ARQUEIRO = 9 -- mais perto que isto, ele se afasta entre os tiros
-- Quem sai deste raio em volta da casa fugiu da briga.
local RAIO_DA_CASA = 26
local PRAZO_DA_BRIGA = 75 -- segundos; depois disso o ladrão perde
-- Provas do santuário: o pátio de pedra em volta da fonte. Mais longe que a fuga, a prova acaba.
local RAIO_DA_PROVA, FUGA_DA_PROVA = 24, 30
local RAIO_DA_FONTE = 6 -- a bacia mais o corpo do guardião
local ALTO_DEMAIS = 6
local PANCADA_NA_FONTE = 2.2 -- segundos entre as pancadas de cada guardião na fonte
local DESCANSO_DA_PROVA = 2.2 -- segundos entre uma onda e outra
local RUGIDO = { contato = 0.55, duracao = 1.7 }

type Lutador = {
	personagem: Model,
	folego: number,
	ultimoPedido: number,
	proximaAcao: number,
	sacadaAte: number, -- até quando a arma fica na mão dentro de um lugar de paz
	guardaAte: number,
	aparou: boolean,
	esquivaAte: number,
	recuperarApos: number,
	combo: number,
	ripostaAte: number,
	mira: Vector3?, -- ponto do mundo para onde o arqueiro aponta
	miraApos: number,
}

-- Guarda quem acertou e se a primeira missão já estava concluída naquele golpe.
type Contribuicao = { personagem: Model, patrulha: boolean, dano: number }

type Inimigo = {
	modelo: Model,
	humanoide: Humanoid,
	raiz: BasePart,
	aviso: BillboardGui,
	contorno: Highlight,
	contribuicoes: { [Player]: Contribuicao },
	atacando: boolean,
	golpe: number,
	sequencia: number,
	golpeForte: boolean,
	atordoadoAte: number,
	proximoGolpe: number,
	presoAte: number, -- o chefe não anda enquanto termina um movimento
	rugiu: boolean,
	ultimaPresenca: number,
	saltoAte: number,
	passeio: Vector3?, -- para onde o bicho caminha sem alvo
	passeioApos: number,
	temido: boolean?, -- raro: mais forte e com prêmio multiplicado
	finalDe: Player?, -- quem deu o golpe fatal com um golpe especial
	mirando: boolean?, -- o arqueiro ainda acompanha o alvo com o arco puxado
}

type Briga = { ladrao: Player, personagem: Model, andar: Caminho.Andar, ate: number, aoFim: ("venceu" | "perdeu") -> () }

type Zona = {
	tipo: string,
	localidade: Model,
	centro: CFrame,
	raio: number,
	casa: CFrame, -- onde nasce e para onde volta
	altura: number,
	inimigo: Inimigo?,
	novoApos: number,
	briga: Briga?, -- só nas casas: quem o dono flagrou
	dono: Player?, -- só nas provas: os guardiões existem na luta para um jogador
	cerco: (() -> ())?, -- na prova da fonte: o que cada pancada nela faz
	grupo: boolean?, -- divide as vagas de ataque com os vizinhos do mesmo lugar
}

local function bonus(jogador: Player, nome: string): number
	local valor = jogador:GetAttribute(nome)
	return if typeof(valor) == "number" then valor else 0
end

local function horizontal(vetor: Vector3): Vector3
	return Vector3.new(vetor.X, 0, vetor.Z)
end

local function noEncontro(posicao: Vector3, centro: Vector3, raio: number, altura: number): boolean
	return horizontal(posicao - centro).Magnitude <= raio and math.abs(posicao.Y - centro.Y) < altura
end

local function parametros(excluir: { Instance }): RaycastParams
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = excluir
	filtro.RespectCanCollide = true
	return filtro
end

local function emVista(de: BasePart, para: BasePart, ignorar: { Instance }?): boolean
	local excluir = if ignorar then table.clone(ignorar) else {}
	table.insert(excluir, de.Parent :: Instance)
	table.insert(excluir, para.Parent :: Instance)
	local filtro = parametros(excluir)
	return workspace:Raycast(de.Position, para.Position - de.Position, filtro) == nil
end

local function deFrente(raiz: BasePart, alvo: Vector3, minimo: number?): boolean
	local deslocamento = horizontal(alvo - raiz.Position)
	return deslocamento.Magnitude < 0.3 or horizontal(raiz.CFrame.LookVector):Dot(deslocamento.Unit) > (minimo or 0.06)
end

local function noSetor(origem: CFrame, alvo: Vector3, ataque: Ataque): boolean
	local deslocamento = horizontal(alvo - origem.Position)
	-- A flecha sobe e desce com a mira; a lâmina, não.
	if deslocamento.Magnitude > ataque.alcance or math.abs(alvo.Y - origem.Position.Y) > (if ataque.largura then 9 else 5) then return false end
	if ataque.largura then
		local frente = horizontal(origem.LookVector).Unit
		local avanco = deslocamento:Dot(frente)
		return avanco > 0 and (deslocamento - frente * avanco).Magnitude <= ataque.largura
	end
	return ataque.area or deslocamento.Magnitude < 1
		or horizontal(origem.LookVector).Unit:Dot(deslocamento.Unit) >= math.cos(math.rad(ataque.angulo))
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

-- Direção pedida pelo cliente. Só o rumo horizontal é aproveitado, sempre unitário.
local function rumo(valor: unknown): Vector3?
	if typeof(valor) ~= "Vector3" then return nil end
	local plano = horizontal(valor)
	local tamanho = plano.Magnitude
	if tamanho ~= tamanho or tamanho < 0.1 or tamanho > 100 then return nil end
	return plano.Unit
end

-- Ponto de mira pedido pelo cliente. Só serve de direção; alcance e acerto são medidos aqui.
local function pontoValido(valor: unknown, de: Vector3): Vector3?
	if typeof(valor) ~= "Vector3" then return nil end
	local distancia = (valor - de).Magnitude
	if distancia ~= distancia or distancia < 0.5 or distancia > 600 then return nil end
	return valor
end

-- Mede o trecho livre no servidor. O cliente apenas percorre o caminho autorizado.
local function trajeto(personagem: Model, humanoide: Humanoid, raiz: BasePart, direcao: Vector3, distancia: number): Vector3?
	if humanoide.FloorMaterial == Enum.Material.Air then return nil end
	local origem = raiz.Position
	local filtro = parametros({ personagem })
	local percurso = direcao * distancia
	local colisao = workspace:Blockcast(CFrame.new(origem), Vector3.new(2.3, 2.75, 2.3), percurso, filtro)
	if colisao then percurso = direcao * math.max(0, colisao.Distance - 0.35) end
	if percurso.Magnitude < 1.2 then return nil end
	local chao = workspace:Raycast(origem, Vector3.new(0, -6, 0), filtro)
	local destino = workspace:Raycast(origem + percurso, Vector3.new(0, -6, 0), filtro)
	if not chao or not destino or destino.Material == Enum.Material.Water or math.abs(destino.Position.Y - chao.Position.Y) > 2.4 then
		return nil
	end
	return percurso
end

function Combate.iniciar(
	controle: RemoteEvent,
	encontro: Model,
	modelos: { Model },
	aoDerrotar: ((Player, string, Vector3, { temido: boolean, especial: boolean }) -> (number, number))?,
	lerDefesa: ((Player) -> number)?,
	podeContribuir: ((Player) -> boolean)?,
	chefe: Model?,
	bichos: { [string]: Model }?
)
	local lutadores: { [Player]: Lutador } = {}
	local zonas: { Zona } = {}
	local function abrirZona(tipo: string, localidade: Model, centro: CFrame, raio: number?, casa: CFrame?, altura: number?)
		table.insert(zonas, { tipo = tipo, localidade = localidade, centro = centro, raio = raio or RAIO_DO_ENCONTRO, casa = casa or centro, altura = altura or ALTURA_COMUM, novoApos = 0 })
	end
	abrirZona("bandido", encontro, (encontro:WaitForChild("Ponto do saqueador") :: BasePart).CFrame)
	-- Os outros bandidos da costa. Cada ponto cuida de um.
	for _, extra in encontro:GetChildren() do
		if extra:IsA("BasePart") and extra.Name == "Ponto do bandido" then
			abrirZona("bandido", encontro, extra.CFrame)
		end
	end
	local ilha = encontro.Parent
	local vigia = ilha and ilha:FindFirstChild("Vigia do cais")
	local trilha = ilha and ilha:FindFirstChild("Trilha do Farol")
	local postoSeguro = vigia and vigia:FindFirstChild("HumanoidRootPart")
	local nascimento = trilha and trilha:FindFirstChild("Nascimento da Vigília")
	local function emCombate(zona: Zona, posicao: Vector3, raio: number): boolean
		if not noEncontro(posicao, zona.centro.Position, raio, zona.altura) then return false end
		for _, pontoSeguro in { postoSeguro, nascimento } do
			if pontoSeguro and pontoSeguro:IsA("BasePart")
				and horizontal(posicao - pontoSeguro.Position).Magnitude < 11 then return false end
		end
		return true
	end
	local terras = ilha and ilha:FindFirstChild("Terras do Estuário")
	local campo = terras and terras:FindFirstChild("Acampamento dos saqueadores")
	if campo and campo:IsA("Model") then
		for _, ponto in campo:GetChildren() do
			if ponto:IsA("BasePart") and (ponto.Name == "Ponto do saqueador" or ponto.Name == "Ponto do guarda") then
				abrirZona("guarda", campo, ponto.CFrame)
			end
		end
	end
	-- Posto do leste: dois guardas e um arqueiro dividem o mesmo território.
	local posto = ilha and ilha:FindFirstChild("Posto do leste")
	local meioDoPosto = posto and posto:FindFirstChild("Centro do posto")
	if posto and posto:IsA("Model") and meioDoPosto and meioDoPosto:IsA("BasePart") then
		for _, ponto in posto:GetChildren() do
			local tipo = if ponto.Name == "Ponto do guarda" then "guarda" elseif ponto.Name == "Ponto do arqueiro" then "arqueiro" else nil
			if tipo and ponto:IsA("BasePart") then
				abrirZona(tipo, posto, meioDoPosto.CFrame, RAIO_DO_POSTO, ponto.CFrame)
				zonas[#zonas].grupo = true
			end
		end
	end
	-- A luta do chefe vale na arena inteira. Ele espera diante do trono.
	local arena = ilha and ilha:FindFirstChild("Arena do chefe")
	local meio = arena and arena:FindFirstChild("Centro da arena")
	local trono = arena and arena:FindFirstChild("Ponto do chefe")
	if chefe and arena and arena:IsA("Model") and meio and meio:IsA("BasePart") and trono and trono:IsA("BasePart") then
		abrirZona("chefe", arena, meio.CFrame, RAIO_DA_ARENA, trono.CFrame)
	end
	-- Cada ponto da mata cuida de um bicho. O atributo Tipo diz qual.
	local mata = ilha and ilha:FindFirstChild("Bichos da mata")
	if bichos and mata and mata:IsA("Model") then
		for _, ponto in mata:GetChildren() do
			local tipo = ponto:GetAttribute("Tipo")
			if ponto:IsA("BasePart") and typeof(tipo) == "string" and bichos[tipo] and SEQUENCIAS[tipo] then
				abrirZona(tipo, mata, ponto.CFrame, RAIO_DOS_BICHOS, nil, ALTURA_DOS_BICHOS)
			end
		end
	end

	-- O dono da casa só existe na luta para quem ele flagrou.
	local function podeFerir(jogador: Player, zona: Zona): boolean
		if zona.dono then
			-- De cima de uma coluna o guardião não alcança, então também não apanha.
			local _, raiz = vivo(jogador.Character)
			return zona.dono == jogador and raiz ~= nil and raiz.Position.Y < zona.centro.Position.Y + ALTO_DEMAIS
		end
		return zona.tipo ~= "morador" or (zona.briga ~= nil and zona.briga.ladrao == jogador)
	end

	-- A ação trava em um único alvo. O contato revalida a mesma instância.
	local function maisProximo(jogador: Player, posicao: Vector3): (Zona?, Inimigo?)
		local zona: Zona? = nil
		local alvo: Inimigo? = nil
		local distancia = math.huge
		for _, candidata in zonas do
			local npc = candidata.inimigo
			if npc and npc.humanoide.Health > 0 and npc.modelo.Parent and podeFerir(jogador, candidata) then
				local d = (posicao - npc.raiz.Position).Magnitude
				if d < distancia then
					zona, alvo, distancia = candidata, npc, d
				end
			end
		end
		return zona, alvo
	end

	-- Primeiro inimigo vivo na linha da mira, até a distância dada.
	local function naMira(jogador: Player, saida: Vector3, direcao: Vector3, distancia: number): (Zona?, Inimigo?)
		local zona: Zona?, alvo: Inimigo? = nil, nil
		local perto = distancia
		for _, candidata in zonas do
			local npc = candidata.inimigo
			if npc and npc.humanoide.Health > 0 and npc.modelo.Parent and podeFerir(jogador, candidata) then
				local ate = npc.raiz.Position + Vector3.new(0, 0.3, 0) - saida
				local avanco = ate:Dot(direcao)
				local folga = if candidata.tipo == "chefe" then FOLGA_DO_CHEFE else FOLGA_DA_MIRA
				if avanco > 0 and avanco < perto and (ate - direcao * avanco).Magnitude <= folga then
					zona, alvo, perto = candidata, npc, avanco
				end
			end
		end
		return zona, alvo
	end

	-- Alvos e tochas da prova em curso, para quem luta de longe.
	local marcosDe: { [Player]: Marcos.Marcos } = {}

	-- De onde sai a flecha ou a magia e para onde vai. Consome a mira pedida pelo cliente.
	local function linhaDeTiro(estado: Lutador, corpo: BasePart): (Vector3, Vector3)
		local saida, olhar = corpo.Position + Vector3.new(0, 0.7, 0), corpo.CFrame.LookVector
		local direcao = (olhar - Vector3.new(0, 0.08, 0)).Unit
		local mira = estado.mira
		estado.mira = nil
		if mira and (mira - saida).Magnitude > 0.5 then
			local pedida = (mira - saida).Unit
			-- O corpo leva um instante para virar, mas ninguém atira pelas costas.
			if horizontal(pedida).Magnitude < 0.3 or horizontal(pedida).Unit:Dot(horizontal(olhar).Unit) > -0.2 then direcao = pedida end
		end
		return saida, direcao
	end

	-- Um relógio para o aviso, a trajetória da lâmina e a amostra da hitbox.
	local function animar(personagem: Model, nome: string, contato: number, duracao: number, resolver: (() -> ())?, dados: any?)
		local inicio = workspace:GetServerTimeNow()
		controle:FireAllClients("Pose", personagem, nome, inicio, contato, duracao, dados)
		if resolver then
			task.delay(math.max(0, inicio + contato - workspace:GetServerTimeNow()), resolver)
		end
	end

	local function cancelarGolpe(atual: Inimigo)
		atual.golpe += 1
		atual.atacando, atual.mirando = false, false
		atual.aviso.Enabled = false
		atual.contorno.Enabled = false
		controle:FireAllClients("Cancelar", atual.modelo)
	end

	-- Fim da briga na casa: guarda a arma, deixa de ser alvo e volta à rotina.
	local function encerrarBriga(zona: Zona, atual: Inimigo, resultado: "venceu" | "perdeu")
		local briga = zona.briga
		if not briga then return end
		zona.briga, zona.inimigo = nil, nil
		cancelarGolpe(atual)
		atual.modelo:RemoveTag("InimigoVigilia")
		local arma = atual.modelo:FindFirstChild("Espada de guarda")
		if arma then arma:Destroy() end
		atual.humanoide:MoveTo(atual.raiz.Position)
		atual.humanoide.Health = atual.humanoide.MaxHealth
		if resultado == "venceu" then animar(atual.modelo, "Rendido", 0.25, 4, nil) end
		briga.aoFim(resultado)
	end

	local function atordoar(atual: Inimigo, tempo: number)
		local agora = os.clock()
		cancelarGolpe(atual)
		atual.atordoadoAte = agora + tempo
		atual.proximoGolpe = agora + tempo + 0.35
		animar(atual.modelo, "Tonto", 0.12, tempo, nil)
	end

	local function emPatrulha(jogador: Player): boolean
		return jogador:GetAttribute("MissaoVigilia") == "Concluida"
	end

	-- Roda no golpe fatal, para a vitória valer mesmo que o jogador caia logo depois.
	-- Esvazia a lista antes de pagar, então cada bandido paga uma única vez.
	local function creditarVitoria(zona: Zona, atual: Inimigo)
		local participantes = atual.contribuicoes
		atual.contribuicoes = {}
		if not aoDerrotar then return end
		for jogador, participante in participantes do
			local _, raiz = vivo(jogador.Character)
			-- Onde há participação mínima, quem ajudou recebe mesmo que tenha caído antes do fim.
			local ficha = Catalogo.inimigos[zona.tipo]
			local parte = ficha.participacao
			local presente = jogador.Character == participante.personagem and raiz
				and (emCombate(zona, raiz.Position, zona.raio + 1) or atual.finalDe == jogador)
			if (ficha.bicho or participante.patrulha == emPatrulha(jogador)) and (parte or presente) then
				-- A folga cobre o arredondamento da vida.
				if parte and participante.dano < parte * atual.humanoide.MaxHealth - 0.01 then
					controle:FireClient(jogador, "Você ajudou pouco nesta luta • sem prêmio")
					continue
				end
				local xp, moedas = aoDerrotar(jogador, zona.tipo, atual.raiz.Position, { temido = atual.temido == true, especial = atual.finalDe == jogador })
				-- Só apresentação. O crédito já foi feito no perfil.
				controle:FireClient(jogador, "Recompensa", atual.raiz.Position, {
					xp = xp, moedas = moedas,
				})
			end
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
			-- O motor solta as juntas articuladas na morte. Mantê-las segura o corpo para a queda.
			task.defer(function()
				for _, junta in personagem:GetDescendants() do
					if junta:IsA("AnimationConstraint") then junta.Enabled = true end
				end
			end)
			animar(personagem, "Queda", 0.57, 1.5, nil)
		end)
	end

	-- Estátua viva: o boneco perde roupa e rosto e vira pedra, com os olhos acesos.
	local function petrificar(modelo: Model)
		for _, d in modelo:GetDescendants() do
			if d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") or d:IsA("Decal") or d:IsA("SurfaceAppearance") then
				d:Destroy()
			elseif d:IsA("SpecialMesh") then
				d.TextureId = ""
			end
		end
		for _, d in modelo:GetDescendants() do
			if not d:IsA("BasePart") then continue end
			if d:IsA("MeshPart") then d.TextureID = "" end
			local tom = 96 + (#d.Name * 7) % 26
			d.Material, d.Color, d.Reflectance = Enum.Material.Slate, Color3.fromRGB(tom, tom + 3, tom + 4), 0
		end
		local cabeca = modelo:FindFirstChild("Head")
		if not cabeca or not cabeca:IsA("BasePart") then return end
		for _, lado in { -1, 1 } do
			local olho = Instance.new("Part")
			olho.Name, olho.Shape, olho.Size = "Olho", Enum.PartType.Ball, Vector3.one * 0.17
			olho.Material, olho.Color = Enum.Material.Neon, Color3.fromRGB(120, 205, 255)
			olho.CanCollide, olho.CanTouch, olho.CanQuery, olho.Massless, olho.CastShadow = false, false, false, true, false
			olho.CFrame = cabeca.CFrame * CFrame.new(lado * 0.2, 0.08, -cabeca.Size.Z / 2)
			local junta = Instance.new("WeldConstraint")
			junta.Part0, junta.Part1, junta.Parent = cabeca, olho, olho
			olho.Parent = modelo
		end
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Brightness, luz.Parent = Color3.fromRGB(120, 205, 255), 9, 1, cabeca
	end

	-- De vez em quando o lugar traz um inimigo temido. Maior, mais duro, dourado e com prêmio melhor.
	local function temer(zona: Zona, modelo: Model, humanoide: Humanoid, raiz: BasePart): boolean
		local regra = Catalogo.temido
		if zona.dono or not regra.tipos[zona.tipo] or math.random() >= regra.chance then return false end
		humanoide.DisplayName = Catalogo.inimigos[zona.tipo].nome .. " temido"
		humanoide.MaxHealth *= regra.vida
		humanoide.Health = humanoide.MaxHealth
		modelo:SetAttribute("Temido", true)
		modelo:ScaleTo(modelo:GetScale() * regra.escala)
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Brightness, luz.Parent = Color3.fromRGB(255, 176, 60), 14, 1.6, raiz
		local brasas = Instance.new("ParticleEmitter")
		brasas.Texture, brasas.Color = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(Color3.fromRGB(255, 214, 120), Color3.fromRGB(255, 96, 30))
		brasas.LightEmission, brasas.LightInfluence, brasas.Rate = 1, 0, 16
		brasas.Lifetime, brasas.Speed, brasas.SpreadAngle = NumberRange.new(0.8, 1.5), NumberRange.new(1, 2.4), Vector2.new(50, 50)
		brasas.Acceleration, brasas.Size, brasas.Transparency = Vector3.new(0, 2, 0), NumberSequence.new(0.4, 0), NumberSequence.new(0.1, 1)
		brasas.Parent = raiz
		return true
	end

	-- Cada ponto tem sempre o mesmo bandido, com roupa própria.
	local function nascerBandido(zona: Zona, agora: number): Inimigo
		local ehChefe = zona.tipo == "chefe" and chefe ~= nil
		local molde = if ehChefe then chefe :: Model elseif zona.dono then modelos[1] else modelos[((table.find(zonas, zona) or 1) - 1) % #modelos + 1]
		local novo = molde:Clone()
		local ehArqueiro = zona.tipo == "arqueiro"
		novo.Name = if ehChefe then "Chefe" elseif ehArqueiro then "Arqueiro" elseif zona.dono then "Guardião" else "Bandido"
		local raiz = novo:FindFirstChild("HumanoidRootPart") :: BasePart
		local humanoide = novo:FindFirstChildOfClass("Humanoid") :: Humanoid
		local aviso = novo:FindFirstChild("Aviso de golpe", true) :: BillboardGui
		local contorno = novo:FindFirstChildOfClass("Highlight") :: Highlight
		local ficha = Catalogo.inimigos[zona.tipo]
		humanoide.DisplayName = ficha.nome
		humanoide.MaxHealth = ficha.vida
		humanoide.Health = ficha.vida
		novo:SetAttribute("Nivel", ficha.nivel)
		humanoide.WalkSpeed = if ehChefe then 13 else 9
		prepararMorte(novo, humanoide)
		-- Encostado em outro corpo, o boneco o escalava como escada e subia sem parar.
		humanoide:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		Trajes.equipar(novo, if ehChefe then "Machado" elseif ehArqueiro then "Arco" else "Espada", false)
		-- Depois de armar, para a arma crescer junto com o corpo.
		local escala = molde:GetAttribute("Escala")
		if zona.dono then
			petrificar(novo)
			escala = (ficha :: any).escala
			novo:SetAttribute("Ladrao", zona.dono.UserId)
		end
		if typeof(escala) == "number" then novo:ScaleTo(escala) end
		local temido = temer(zona, novo, humanoide, raiz)
		novo:PivotTo(if temido then zona.casa + Vector3.new(0, 0.5, 0) else zona.casa)
		-- A mira do arco usa o território para avisar quando é preciso chegar mais perto.
		novo:SetAttribute("Territorio", zona.centro.Position)
		novo:SetAttribute("RaioDoTerritorio", zona.raio)
		novo:AddTag("InimigoVigilia")
		novo.Parent = zona.localidade
		raiz:SetNetworkOwner(nil)
		return {
			modelo = novo, humanoide = humanoide, raiz = raiz, aviso = aviso, contorno = contorno,
			contribuicoes = {}, atacando = false, golpe = 0, sequencia = 0, golpeForte = false, atordoadoAte = 0, proximoGolpe = agora + 1, presoAte = 0, rugiu = not ehChefe,
			ultimaPresenca = agora, saltoAte = 0, passeioApos = 0, temido = temido,
		}
	end

	local function nascerBicho(zona: Zona, agora: number): Inimigo
		local novo = (bichos :: { [string]: Model })[zona.tipo]:Clone()
		local ficha = Catalogo.inimigos[zona.tipo]
		local raiz = novo:FindFirstChild("HumanoidRootPart") :: BasePart
		local humanoide = novo:FindFirstChildOfClass("Humanoid") :: Humanoid
		novo.Name = ficha.nome
		humanoide.DisplayName = ficha.nome
		humanoide.MaxHealth, humanoide.Health = ficha.vida, ficha.vida
		humanoide.WalkSpeed = ficha.passeio
		novo:SetAttribute("Nivel", ficha.nivel)
		novo:SetAttribute("Bicho", zona.tipo)
		prepararMorte(novo, humanoide)
		humanoide:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		local temido = temer(zona, novo, humanoide, raiz)
		novo:PivotTo(zona.casa * CFrame.new(0, if temido then 0.4 else 0, 0) * CFrame.Angles(0, math.random() * math.pi * 2, 0))
		-- A mira do arco usa o território para avisar quando é preciso chegar mais perto.
		novo:SetAttribute("Territorio", zona.centro.Position)
		novo:SetAttribute("RaioDoTerritorio", zona.raio)
		novo:AddTag("InimigoVigilia")
		novo.Parent = zona.localidade
		raiz:SetNetworkOwner(nil)
		return {
			modelo = novo, humanoide = humanoide, raiz = raiz, aviso = novo:FindFirstChild("Aviso de golpe", true) :: BillboardGui,
			contorno = novo:FindFirstChildOfClass("Highlight") :: Highlight,
			contribuicoes = {}, atacando = false, golpe = 0, sequencia = math.random(0, 2), golpeForte = false, atordoadoAte = 0,
			proximoGolpe = agora + 1, presoAte = 0, rugiu = true, ultimaPresenca = agora, saltoAte = 0, passeioApos = agora + 2, temido = temido,
		}
	end

	-- Sem ninguém por perto, o bicho caminha até um ponto livre da própria mata, para e escolhe outro.
	local function passear(zona: Zona, atual: Inimigo, agora: number)
		local destino = atual.passeio
		if destino and (horizontal(destino - atual.raiz.Position).Magnitude < 2.5 or agora >= atual.passeioApos) then
			atual.passeio, destino = nil, nil
			atual.passeioApos = agora + 2 + math.random() * 5
			atual.humanoide:MoveTo(atual.raiz.Position)
		end
		if destino then
			atual.humanoide:MoveTo(destino)
			return
		end
		if agora < atual.passeioApos then return end
		atual.passeioApos = agora + 1
		local volta, longe = math.random() * math.pi * 2, zona.raio * (0.2 + math.random() * 0.45)
		local ponto = zona.centro.Position + Vector3.new(math.cos(volta) * longe, 0, math.sin(volta) * longe)
		local filtro = parametros({ atual.modelo })
		local chao = workspace:Raycast(ponto + Vector3.new(0, 14, 0), Vector3.new(0, -30, 0), filtro)
		if not chao or chao.Instance ~= workspace.Terrain or chao.Material == Enum.Material.Water or chao.Normal.Y < 0.75 then return end
		local rota = chao.Position + Vector3.new(0, 2, 0) - atual.raiz.Position
		if rota.Magnitude < 4 or workspace:Spherecast(atual.raiz.Position + Vector3.new(0, 0.6, 0), 1, rota, filtro) then return end
		atual.passeio, atual.passeioApos = chao.Position, agora + 9
	end

	local function vestirArma(jogador: Player, personagem: Model)
		if not jogador:GetAttribute("ArmaInicial") then return end
		Trajes.equipar(personagem, jogador:GetAttribute("Arma") or "Espada", jogador:GetAttribute("Escudo") == true,
			jogador:GetAttribute("ArmaItem"), jogador:GetAttribute("EscudoItem"))
	end

	-- Lugares de paz são caixas invisíveis com a etiqueta LugarCalmo, como a estalagem.
	local function emPaz(posicao: Vector3, folga: number): boolean
		for _, lugar in CollectionService:GetTagged("LugarCalmo") do
			if lugar:IsA("BasePart") then
				local p, meio = lugar.CFrame:PointToObjectSpace(posicao), lugar.Size / 2 + Vector3.one * folga
				if math.abs(p.X) < meio.X and math.abs(p.Y) < meio.Y and math.abs(p.Z) < meio.Z then return true end
			end
		end
		return false
	end

	-- Guarda a arma em lugar de paz ou ao sentar, e a devolve à mão na saída.
	local function ajustarArma(jogador: Player, estado: Lutador, agora: number)
		local personagem = estado.personagem
		local humanoide, raiz = vivo(personagem)
		if not humanoide or not raiz or agora < estado.proximaAcao or not jogador:GetAttribute("ArmaInicial") then return end
		-- Para sair é preciso passar um pouco da porta. Assim a arma não vai e volta na soleira.
		local antes = personagem:GetAttribute("ModoArma")
		local modo: string? = nil
		if raiz.Anchored then
			modo = "Nenhuma"
		elseif humanoide.Sit or (agora >= estado.sacadaAte and emPaz(raiz.Position, if antes then 3 else 0)) then
			modo = "Costas"
		end
		if modo == antes then return end
		if modo then estado.guardaAte, estado.ripostaAte = 0, 0 end
		personagem:SetAttribute("ModoArma", modo)
		-- Em pé, a mão vai ao ombro e a troca acontece quando ela chega lá.
		if humanoide.Sit or modo == "Nenhuma" or antes == "Nenhuma" then
			vestirArma(jogador, personagem)
		else
			estado.proximaAcao = agora + 0.5
			jogador:SetAttribute("OcupadoAte", workspace:GetServerTimeNow() + 0.5)
			animar(personagem, "Guardar", 0.26, 0.6, function()
				if personagem.Parent and jogador.Character == personagem then vestirArma(jogador, personagem) end
			end)
		end
	end

	local function prepararJogador(jogador: Player)
		local function prepararPersonagem(personagem: Model)
			local estado: Lutador = {
				personagem = personagem, folego = FOLEGO_MAXIMO + bonus(jogador, "FolegoExtra"), combo = 0, ultimoPedido = -1,
				proximaAcao = 0, guardaAte = 0, aparou = false, esquivaAte = 0, recuperarApos = 0, ripostaAte = 0, sacadaAte = 0, miraApos = 0,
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
				vestirArma(jogador, personagem)
			end
		end

		jogador.CharacterAdded:Connect(prepararPersonagem)
		jogador.CharacterAppearanceLoaded:Connect(function(personagem)
			if jogador.Character == personagem then vestirArma(jogador, personagem) end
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

	-- Um acerto já conferido: dano, crédito, reação do alvo e efeitos. Devolve se ele segue de pé na luta.
	type Golpe = { nome: string, forca: number }
	local function ferir(jogador: Player, estado: Lutador, status: { dano: number }, golpe: Golpe, arco: boolean, zona: Zona, atual: Inimigo, de: Vector3, area: boolean): boolean
		local vidaAntes = atual.humanoide.Health
		local critico = math.random() < bonus(jogador, "CriticoExtra") / 100
		-- DanoExtra é a porcentagem somada de Força e habilidades.
		-- A bênção da fonte do santuário soma enquanto durar.
		local bencao = if workspace:GetServerTimeNow() < bonus(jogador, "AbencoadoAte") then Catalogo.lugares.fonte.dano else 0
		local extra = bonus(jogador, "DanoExtra") + bencao
		if golpe == PESADO or golpe == TIRO_FORTE or golpe == FEITICO_FORTE then extra += bonus(jogador, "PesadoExtra") end
		if golpe == RIPOSTA then extra += bonus(jogador, "RipostaExtra") end
		if arco then extra += bonus(jogador, "ArcoExtra") end
		local dano = status.dano * golpe.forca * (1 + extra / 100)
		-- Cada evolução da classe multiplica tudo um pouco.
		dano *= 1 + Catalogo.graus[math.clamp(bonus(jogador, "Grau"), 1, #Catalogo.graus)].dano / 100
		if critico then dano *= 1.5 + bonus(jogador, "CriticoForca") / 100 end
		dano = math.round(dano * 10) / 10
		-- O dono da casa se rende com um fio de vida.
		local morador = zona.tipo == "morador"
		local rendeu = morador and dano >= vidaAntes - 1
		if rendeu then dano = math.max(0.1, vidaAntes - 1) end
		atual.humanoide:TakeDamage(dano)
		if atual.humanoide.Health >= vidaAntes then
			controle:FireClient(jogador, "Golpe sem efeito")
			return false
		end
		-- Quem apanhou de longe espera o jogador chegar antes de se curar.
		atual.ultimaPresenca = os.clock()
		if atual.humanoide.Health <= 0 and ESPECIAIS[golpe.nome] then atual.finalDe = jogador end
		-- Habilidades que devolvem vida a quem dá o golpe final, com ou sem missão.
		local cura = bonus(jogador, "CuraVitoria")
		if cura > 0 and atual.humanoide.Health <= 0 then
			local corpo = vivo(estado.personagem)
			if corpo then corpo.Health = math.min(corpo.MaxHealth, corpo.Health + cura) end
		end
		-- Toda vitória rende. O que cada uma paga é decidido no perfil.
		local patrulha = emPatrulha(jogador)
		local antes = atual.contribuicoes[jogador]
		if not morador and not zona.dono and (not podeContribuir or podeContribuir(jogador)) then
			atual.contribuicoes[jogador] = {
				personagem = estado.personagem, patrulha = patrulha,
				dano = (if antes then antes.dano else 0) + vidaAntes - math.max(0, atual.humanoide.Health),
			}
		end
		local pesado = golpe == PESADO or golpe == RIPOSTA
		local forte = pesado or golpe == TIRO_FORTE or golpe == FEITICO_FORTE or golpe.nome == "Martelo" or (ESPECIAIS[golpe.nome] and golpe.nome ~= CHUVA.nome)
		if atual.humanoide.Health > 0 and not rendeu then
			-- O golpe pesado e a riposta interrompem o ataque rápido. O forte continua.
			if pesado and atual.atacando and not atual.golpeForte then
				atordoar(atual, 0.9)
			else
				animar(atual.modelo, "Recuo", 0.075, if forte then 0.4 else 0.29, nil)
			end
			if forte and not atual.atacando and os.clock() >= atual.presoAte then
				local empurrao = horizontal(atual.raiz.Position - de)
				if empurrao.Magnitude > 0.1 then
					atual.raiz.AssemblyLinearVelocity += empurrao.Unit * 18
				end
			end
		end
		controle:FireAllClients("Impacto", "Acerto", atual.raiz.Position:Lerp(de, 0.2), {
			alvo = atual.modelo, autor = estado.personagem, forte = forte, critico = critico, dano = dano, area = area,
		})
		if rendeu then encerrarBriga(zona, atual, "venceu") elseif atual.humanoide.Health <= 0 then creditarVitoria(zona, atual) end
		return not rendeu and atual.humanoide.Health > 0
	end

	-- Todos os inimigos que o jogador pode ferir num círculo. O jogador precisa estar no mesmo território.
	local function naArea(jogador: Player, de: Vector3, centro: Vector3, raio: number, altura: number): { { zona: Zona, atual: Inimigo } }
		local lista, corpos = {}, {}
		for _, estado in lutadores do table.insert(corpos, estado.personagem) end
		for _, zona in zonas do
			if zona.inimigo then table.insert(corpos, zona.inimigo.modelo) end
		end
		local filtro = parametros(corpos)
		for _, zona in zonas do
			local atual = zona.inimigo
			if not atual or atual.humanoide.Health <= 0 or not atual.modelo.Parent or not podeFerir(jogador, zona) then continue end
			local onde = atual.raiz.Position
			if horizontal(onde - centro).Magnitude > raio or math.abs(onde.Y - centro.Y) > altura
				or not emCombate(zona, de, zona.raio) or not emCombate(zona, onde, zona.raio + 1)
				or workspace:Raycast(centro, onde - centro, filtro) then continue end
			table.insert(lista, { zona = zona, atual = atual })
		end
		return lista
	end

	-- Joga no chão e cancela o golpe. O chefe é pesado demais e só sente o dano.
	local function derrubar(zona: Zona, atual: Inimigo, de: Vector3, tempo: number)
		if zona.tipo == "chefe" then return end
		atordoar(atual, tempo)
		if not Catalogo.inimigos[zona.tipo].bicho then animar(atual.modelo, "Derrubado", 0.3, tempo, nil) end
		-- O corpo é lançado para trás. Parede, água ou barranco encurtam ou cancelam o voo.
		local empurrao = horizontal(atual.raiz.Position - de)
		local eixo = atual.raiz:FindFirstChild("RootAttachment")
		if empurrao.Magnitude < 0.1 or not eixo or not eixo:IsA("Attachment") then return end
		local voo = trajeto(atual.modelo, atual.humanoide, atual.raiz, empurrao.Unit, 5)
		-- Ninguém é jogado para fora do próprio território.
		if voo and not emCombate(zona, atual.raiz.Position + voo, zona.raio) then voo = nil end
		if not voo then return end
		local forca = Instance.new("LinearVelocity")
		forca.Attachment0, forca.RelativeTo = eixo, Enum.ActuatorRelativeTo.World
		forca.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		forca.PrimaryTangentAxis, forca.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
		forca.PlaneVelocity = Vector2.new(voo.X, voo.Z) / 0.22
		forca.MaxForce = atual.raiz.AssemblyMass * 900
		forca.Parent = atual.raiz
		game:GetService("Debris"):AddItem(forca, 0.22)
	end


	-- SEGUNDO GOLPE: o que a primeira evolução ensina. O pedido já passou por classe, arma, espera e fôlego.
	local function segundoGolpe(jogador: Player, estado: Lutador, raiz: BasePart, classe: any, status: any, item: unknown, frente: Vector3, direcaoPedida: unknown, agora: number)
		local regra = classe.segundo
		local numeroDoGrau = math.clamp(bonus(jogador, "Grau"), 1, #Catalogo.graus)
		local grau = Catalogo.graus[numeroDoGrau]
		jogador:SetAttribute("SegundoAte", workspace:GetServerTimeNow() + regra.espera)
		local function lutando(): BasePart?
			local _, corpo = vivo(jogador.Character)
			return if corpo and lutadores[jogador] == estado and jogador.Character == estado.personagem and jogador:GetAttribute("ArmaItem") == item
				and jogador:GetAttribute("Classe") == classe.id then corpo else nil
		end
		local marcos = if classe.id == "guerreiro" then QUEBRA elseif classe.id == "arqueiro" then PERFURANTE else RAIOS
		local golpe = { nome = marcos.nome, forca = regra.forca * grau.golpe }
		estado.proximaAcao = agora + marcos.duracao
		if classe.id == "guerreiro" then
			local raio = regra.raio * grau.raio
			animar(estado.personagem, marcos.nome, marcos.contato, marcos.duracao, function()
				local corpo = lutando()
				if not corpo then return end
				local onde = corpo.Position
				controle:FireAllClients("Segundo", estado.personagem, classe.id, { grau = numeroDoGrau, raio = raio })
				for _, alvo in naArea(jogador, onde, onde, raio, 5) do
					if ferir(jogador, estado, status, golpe, false, alvo.zona, alvo.atual, onde, true) then derrubar(alvo.zona, alvo.atual, onde, regra.queda) end
				end
			end, { grau = numeroDoGrau })
			return
		end
		estado.mira = pontoValido(direcaoPedida, raiz.Position)
		-- "perto" divide o território com o jogador. Os outros só apanham por tabela, depois de um alvo de perto:
		-- os inimigos ficam espalhados, e é esse o ganho do golpe. O chefe nunca apanha de fora da arena.
		local function valendo(corpo: BasePart): { { zona: Zona, atual: Inimigo, perto: boolean } }
			local lista, corpos = {}, {}
			for _, outra in zonas do
				if outra.inimigo then table.insert(corpos, outra.inimigo.modelo) end
			end
			for _, outro in lutadores do table.insert(corpos, outro.personagem) end
			for _, zona in zonas do
				local atual = zona.inimigo
				if atual and atual.humanoide.Health > 0 and atual.modelo.Parent and podeFerir(jogador, zona)
					and emCombate(zona, atual.raiz.Position, zona.raio + 1) and emVista(corpo, atual.raiz, corpos) then
					local perto = emCombate(zona, corpo.Position, zona.raio)
					if perto or zona.tipo ~= "chefe" then table.insert(lista, { zona = zona, atual = atual, perto = perto }) end
				end
			end
			return lista
		end
		animar(estado.personagem, marcos.nome, marcos.contato, marcos.duracao, function()
			local corpo = lutando()
			if not corpo then return end
			local saida, direcao = linhaDeTiro(estado, corpo)
			local marcosDaProva = marcosDe[jogador]
			if classe.id == "arqueiro" then
				-- Atravessa gente, mas para na parede.
				local corpos: { Instance } = {}
				for _, outro in lutadores do table.insert(corpos, outro.personagem) end
				for _, outra in zonas do
					if outra.inimigo then table.insert(corpos, outra.inimigo.modelo) end
				end
				local batida = workspace:Raycast(saida, direcao * regra.alcance, parametros(corpos))
				local longe = if batida then batida.Distance else regra.alcance
				local largura = regra.largura * grau.raio
				controle:FireAllClients("Segundo", estado.personagem, classe.id, { grau = numeroDoGrau, de = saida, ate = saida + direcao * longe })
				if marcosDaProva then
					local _, aoChegar = marcosDaProva:naLinha(saida, direcao, longe)
					if aoChegar then aoChegar() end
				end
				local naLinha, valeu = {}, false
				for _, alvo in valendo(corpo) do
					local ate = alvo.atual.raiz.Position - saida
					local avanco = ate:Dot(direcao)
					local folga = if alvo.zona.tipo == "chefe" then largura + 1 else largura
					if avanco > 0 and avanco <= longe + 1 and (ate - direcao * avanco).Magnitude <= folga then
						table.insert(naLinha, alvo)
						valeu = valeu or alvo.perto
					end
				end
				if not valeu then
					if #naLinha > 0 then controle:FireClient(jogador, "Longe demais • aproxime-se para acertar") end
					return
				end
				for _, alvo in naLinha do ferir(jogador, estado, status, golpe, true, alvo.zona, alvo.atual, saida, true) end
				return
			end
			-- Raios: começa em quem está na mira, ou no mais perto pela frente, e salta para o vizinho mais próximo.
			local livres = valendo(corpo)
			local _, primeiro = naMira(jogador, saida, direcao, status.alcance)
			local pontos: { Vector3 }, atingidos = {}, {}
			local onde = corpo.Position
			for salto = 1, regra.saltos do
				local melhor, perto = nil, if salto == 1 then status.alcance else regra.salto * grau.raio
				for n, alvo in livres do
					local posicao = alvo.atual.raiz.Position
					local d = (posicao - onde).Magnitude
					if salto == 1 then
						if not alvo.perto then continue end
						if alvo.atual == primeiro then d = 0 elseif not deFrente(corpo, posicao, 0.3) then continue end
					end
					if d <= perto then melhor, perto = n, d end
				end
				if not melhor then break end
				local alvo = table.remove(livres, melhor)
				onde = (alvo :: any).atual.raiz.Position
				table.insert(atingidos, alvo)
				table.insert(pontos, onde)
			end
			if #pontos == 0 then
				-- Sem ninguém por perto, o raio cai onde a mira aponta. Na prova, acende o que houver ali.
				local batida = workspace:Raycast(saida, direcao * status.alcance, parametros({ estado.personagem }))
				local queda = if batida then batida.Position else saida + direcao * status.alcance
				table.insert(pontos, queda)
				if marcosDaProva then
					marcosDaProva:noCirculo(queda, 5)
				else
					controle:FireClient(jogador, "Ninguém por perto • aproxime-se para acertar")
					jogador:SetAttribute("SegundoAte", workspace:GetServerTimeNow() + 3)
				end
			end
			controle:FireAllClients("Segundo", estado.personagem, classe.id, { grau = numeroDoGrau, de = saida, pontos = pontos, passo = PASSO_DO_RAIO })
			for n, alvo in atingidos :: { any } do
				task.delay((n - 1) * PASSO_DO_RAIO, function()
					if lutando() and alvo.zona.inimigo == alvo.atual and alvo.atual.humanoide.Health > 0 then
						ferir(jogador, estado, status, golpe, false, alvo.zona, alvo.atual, saida, true)
					end
				end)
			end
		end, { alto = false })
	end

	controle.OnServerEvent:Connect(function(jogador: Player, pedido: unknown, direcaoPedida: unknown, frentePedida: unknown)
		-- Enquanto a corda está puxada, o cliente atualiza para onde aponta.
		if pedido == "Mirar" then
			local arqueiro = lutadores[jogador]
			local agora = os.clock()
			if not arqueiro or arqueiro.personagem ~= jogador.Character or agora < arqueiro.miraApos then return end
			local _, corpo = vivo(arqueiro.personagem)
			if not corpo then return end
			arqueiro.miraApos = agora + 0.04
			arqueiro.mira = pontoValido(direcaoPedida, corpo.Position)
			return
		end
		if pedido ~= "Atacar" and pedido ~= "Defender" and pedido ~= "Esquivar" and pedido ~= "Pesado" and pedido ~= "Rolar" and pedido ~= "Especial" and pedido ~= "Segundo" then
			return
		end
		if not jogador:GetAttribute("ArmaInicial") then return end
		local estado = lutadores[jogador]
		local humanoide, raiz = vivo(jogador.Character)
		if not estado or estado.personagem ~= jogador.Character or not humanoide or not raiz then
			return
		end
		-- Sentado ou deitado não luta.
		if humanoide.Sit or raiz.Anchored then return end
		local agora = os.clock()
		if agora - estado.ultimoPedido < 0.09 then
			return
		end
		estado.ultimoPedido = agora
		if agora < estado.proximaAcao then
			return
		end

		-- Com a arma guardada, o primeiro pedido de luta só a puxa.
		if pedido == "Atacar" or pedido == "Pesado" or pedido == "Defender" or pedido == "Especial" or pedido == "Segundo" then
			estado.sacadaAte = agora + SACADA
			if estado.personagem:GetAttribute("ModoArma") then
				ajustarArma(jogador, estado, agora)
				return
			end
		end

		local arma = jogador:GetAttribute("Arma") or "Espada"
		local item = jogador:GetAttribute("ArmaItem")
		local status = Catalogo.status(item)
		if not status then return end
		local arco = arma == "Arco"
		-- Arco e cajado atiram pela mira. Só o arco ganha os bônus de arco.
		local longe = Catalogo.deLonge(arma)
		local riposta = pedido == "Atacar" and agora < estado.ripostaAte and not longe
		local classe = Catalogo.classe(jogador:GetAttribute("Classe"))
		local daClasse = if not classe then nil elseif pedido == "Especial" then classe.golpe elseif pedido == "Segundo" then classe.segundo else nil
		if pedido == "Especial" or pedido == "Segundo" then
			if not classe or not daClasse then return end
			if pedido == "Segundo" and bonus(jogador, "Grau") < Catalogo.grauDoSegundo then return end
			if not Catalogo.serveNaClasse(classe.id, arma) then
				controle:FireClient(jogador, daClasse.falta)
				return
			end
			if workspace:GetServerTimeNow() < bonus(jogador, pedido .. "Ate") then return end
		end
		local custo = if daClasse then daClasse.folego elseif pedido == "Pesado" then 26 elseif pedido == "Rolar" then 28 - bonus(jogador, "EsquivaFolego")
			elseif pedido == "Esquivar" then 20 - bonus(jogador, "EsquivaFolego")
			elseif pedido == "Defender" then 14 - bonus(jogador, "GuardaFolego")
			else status.folego
		if estado.folego < custo then
			controle:FireClient(jogador, "Sem fôlego")
			return
		end
		local zona, atual = maisProximo(jogador, raiz.Position)
		local evadir = pedido == "Esquivar" or pedido == "Rolar"
		local percurso: Vector3? = nil
		local frente = rumo(frentePedida) or rumo(raiz.CFrame.LookVector) or Vector3.zAxis
		if evadir then
			-- Sem direção, a esquiva recua e o rolamento avança.
			local rolar = pedido == "Rolar"
			local distancia = if rolar then DISTANCIA_ROLAMENTO else DISTANCIA_ESQUIVA
			local direcao = rumo(direcaoPedida)
			percurso = trajeto(estado.personagem, humanoide, raiz, direcao or (if rolar then frente else -frente), distancia)
			if not percurso and not direcao and rolar then
				percurso = trajeto(estado.personagem, humanoide, raiz, -frente, distancia)
			end
			if not percurso then
				controle:FireClient(jogador, "Sem espaço para esquivar")
				return
			end
		end
		estado.folego -= custo
		estado.recuperarApos = agora + 1.15
		jogador:SetAttribute("Folego", math.round(estado.folego))

		estado.ripostaAte = 0
		estado.guardaAte = 0
		if pedido ~= "Atacar" or longe or riposta then estado.combo = 0 end
		if pedido == "Defender" then
			estado.guardaAte = agora + GUARDA
			estado.aparou = false
			estado.proximaAcao = agora + 0.97
			animar(estado.personagem, "Guarda", GUARDA, GUARDA + 0.13, nil)
			controle:FireClient(jogador, "Guarda erguida")
		elseif evadir then
			local rolar = pedido == "Rolar"
			local janela = math.min(0.68, (if rolar then 0.5 else 0.37) + bonus(jogador, "EsquivaExtra"))
			estado.esquivaAte = agora + janela
			estado.proximaAcao = agora + (if rolar then 0.93 else 0.72)
			local nome = if rolar then "Rolamento" else "Esquiva"
			animar(estado.personagem, nome, janela, if rolar then 0.76 else 0.54, nil,
				{ percurso = percurso, frente = frente, tempo = if rolar then 0.52 else 0.3 })
			controle:FireClient(jogador, nome)
		elseif pedido == "Especial" and classe then
			local regra = classe.golpe
			-- Grau maior: mesmo golpe, mais dano e área maior.
			local numeroDoGrau = math.clamp(bonus(jogador, "Grau"), 1, #Catalogo.graus)
			local grau = Catalogo.graus[numeroDoGrau]
			local raio = regra.raio * grau.raio
			jogador:SetAttribute("EspecialAte", workspace:GetServerTimeNow() + regra.espera)
			local function lutando(): BasePart?
				local _, corpo = vivo(jogador.Character)
				return if corpo and lutadores[jogador] == estado and jogador.Character == estado.personagem and jogador:GetAttribute("ArmaItem") == item
					and jogador:GetAttribute("Classe") == classe.id then corpo else nil
			end
			if classe.id == "guerreiro" then
				local direcao = rumo(direcaoPedida) or frente
				-- Parede, água ou degrau encurtam o avanço. Sem espaço, o golpe sai no lugar.
				local avanco: Vector3? = nil
				for _, distancia in regra.avanco do
					avanco = trajeto(estado.personagem, humanoide, raiz, direcao, distancia)
					if avanco then break end
				end
				estado.proximaAcao = agora + INVESTIDA.duracao
				local golpe = { nome = INVESTIDA.nome, forca = regra.forca * grau.golpe }
				animar(estado.personagem, INVESTIDA.nome, INVESTIDA.contato, INVESTIDA.duracao, function()
					local corpo = lutando()
					if not corpo then return end
					local onde = corpo.Position
					for _, alvo in naArea(jogador, onde, onde, raio, 5) do
						-- Quem está colado apanha de qualquer lado; os outros, só pela frente.
						local perto = horizontal(alvo.atual.raiz.Position - onde).Magnitude < 3
						if (perto or deFrente(corpo, alvo.atual.raiz.Position, 0.25)) and ferir(jogador, estado, status, golpe, false, alvo.zona, alvo.atual, onde, false) then
							derrubar(alvo.zona, alvo.atual, onde, regra.queda)
						end
					end
				end, { percurso = avanco or direcao * 0.3, frente = direcao, tempo = INVESTIDA.contato - 0.06, grau = numeroDoGrau })
			else
				estado.mira = pontoValido(direcaoPedida, raiz.Position)
				-- Chuva de flechas ou bola de fogo: o centro sai da mesma mira.
				local bola = classe.id == "mago"
				local marcos = if bola then BOLA else CHUVA
				estado.proximaAcao = agora + marcos.duracao
				local golpe = { nome = marcos.nome, forca = regra.forca * grau.golpe }
				animar(estado.personagem, if bola then BOLA.nome else "Disparo", marcos.contato, marcos.duracao, function()
					local corpo = lutando()
					if not corpo then return end
					local saida, direcao = linhaDeTiro(estado, corpo)
					local _, alvo = naMira(jogador, saida, direcao, status.alcance)
					local centro = saida + direcao * status.alcance
					local corpos: { Instance } = {}
					for _, outro in lutadores do table.insert(corpos, outro.personagem) end
					for _, outra in zonas do
						if outra.inimigo then table.insert(corpos, outra.inimigo.modelo) end
					end
					local filtro = parametros(corpos)
					-- Companheiro ou outro inimigo no caminho não tapa: o golpe passa por cima.
					if alvo and not workspace:Raycast(saida, alvo.raiz.Position - saida, filtro) then
						centro = alvo.raiz.Position
					else
						local batida = workspace:Raycast(saida, centro - saida, filtro)
						if batida then centro = batida.Position + batida.Normal end
					end
					local chao = workspace:Raycast(centro + Vector3.new(0, 1, 0), Vector3.new(0, -60, 0), filtro)
					if chao then centro = chao.Position end
					local function marcar()
						local marcos = marcosDe[jogador]
						if marcos and lutando() then marcos:noCirculo(centro, raio) end
					end
					-- De fora do território ninguém fere. Avisa e devolve quase toda a espera.
					local valeu = true
					for _, outra in zonas do
						local npc = outra.inimigo
						if npc and npc.humanoide.Health > 0 and podeFerir(jogador, outra) and horizontal(npc.raiz.Position - centro).Magnitude <= raio
							and math.abs(npc.raiz.Position.Y - centro.Y) < 9 and not emCombate(outra, corpo.Position, outra.raio) then
							if #naArea(jogador, corpo.Position, centro + Vector3.new(0, 3, 0), raio, 6) == 0 then
								valeu = false
								controle:FireClient(jogador, "Longe demais • aproxime-se para acertar")
								jogador:SetAttribute("EspecialAte", workspace:GetServerTimeNow() + 3)
							end
							break
						end
					end
					if bola then
						local tempo = math.max(0.15, (centro - saida).Magnitude / VELOCIDADE_DA_BOLA)
						controle:FireAllClients("BolaDeFogo", estado.personagem, centro, { tempo = tempo, raio = raio, grau = numeroDoGrau })
						if not valeu then return end
						task.delay(tempo, function()
							marcar()
							local agoraCorpo = lutando()
							if not agoraCorpo then return end
							for _, ferido in naArea(jogador, agoraCorpo.Position, centro + Vector3.new(0, 3, 0), raio, 6) do
								ferir(jogador, estado, status, golpe, false, ferido.zona, ferido.atual, centro, true)
							end
						end)
						return
					end
					controle:FireAllClients("Chuva", estado.personagem, centro, {
						grau = numeroDoGrau, raio = raio, demora = regra.demora, ondas = regra.ondas, intervalo = regra.intervalo,
					})
					if not valeu then return end
					for onda = 0, regra.ondas - 1 do
						task.delay(regra.demora + onda * regra.intervalo, function()
							marcar()
							local agoraCorpo = lutando()
							if not agoraCorpo then return end
							for _, ferido in naArea(jogador, agoraCorpo.Position, centro + Vector3.new(0, 3, 0), raio, 6) do
								ferir(jogador, estado, status, golpe, true, ferido.zona, ferido.atual, centro, true)
							end
						end)
					end
				end, { alto = not bola })
			end
		elseif pedido == "Segundo" and classe then
			segundoGolpe(jogador, estado, raiz, classe, status, item, frente, direcaoPedida, agora)
		else
			local golpe = PESADO
			if arco then
				golpe = if pedido == "Pesado" then TIRO_FORTE else TIRO
			elseif longe then
				golpe = if pedido == "Pesado" then FEITICO_FORTE else FEITICO
			elseif riposta then
				golpe = RIPOSTA
			elseif pedido == "Atacar" then
				estado.combo = if agora <= estado.proximaAcao + JANELA_COMBO then estado.combo % #COMBO + 1 else 1
				golpe = COMBO[estado.combo]
			end
			if longe then estado.mira = pontoValido(direcaoPedida, raiz.Position) end
			local ritmo = 1 / (status.velocidade * (if arco then TIRO.duracao elseif longe then FEITICO.duracao else MEDIA_COMBO))
			local alcance = status.alcance
			local cone = if longe then 0.89 elseif golpe.nome == "Martelo" or golpe == PESADO then 0.78 else 0.41
			estado.proximaAcao = agora + golpe.duracao * ritmo
			local function lutando(): BasePart?
				local _, raizContato = vivo(jogador.Character)
				if lutadores[jogador] ~= estado or jogador.Character ~= estado.personagem or not raizContato
					or jogador:GetAttribute("ArmaItem") ~= item then return nil end
				return raizContato
			end
			local function aoAlcance(raizContato: BasePart): boolean
				return zona ~= nil and atual ~= nil and zona.inimigo == atual and atual.humanoide.Health > 0
					and emCombate(zona, raizContato.Position, zona.raio)
					and emCombate(zona, atual.raiz.Position, zona.raio + 1)
					and (atual.raiz.Position - raizContato.Position).Magnitude <= alcance
					and deFrente(raizContato, atual.raiz.Position, cone)
					and emVista(raizContato, atual.raiz)
			end
			local function acertar(raizContato: BasePart)
				if zona and atual then ferir(jogador, estado, status, golpe, arco, zona, atual, raizContato.Position, false) end
			end
			animar(estado.personagem, golpe.nome, golpe.contato * ritmo, golpe.duracao * ritmo, function()
				local raizContato = lutando()
				if not raizContato then return end
				if not longe then
					if aoAlcance(raizContato) then acertar(raizContato) end
					return
				end
				-- A flecha ou a magia sempre sai. Só causa dano se o alvo era válido no disparo e segue vivo na chegada.
				local saida, direcao = linhaDeTiro(estado, raizContato)
				zona, atual = naMira(jogador, saida, direcao, alcance)
				local noAlvo = zona ~= nil and atual ~= nil and emCombate(zona, raizContato.Position, zona.raio)
					and emCombate(zona, atual.raiz.Position, zona.raio + 1) and emVista(raizContato, atual.raiz)
				local destino = saida + direcao * (if arco then 90 else alcance + 15)
				local cravar = false
				local marcos = marcosDe[jogador]
				local marco, aoChegar: (() -> ())? = nil, nil
				if marcos and not noAlvo and classe and Catalogo.serveNaClasse(classe.id, arma) then marco, aoChegar = marcos:naLinha(saida, direcao, alcance) end
				if marco then
					destino = marco
				elseif noAlvo and atual then
					destino = atual.raiz.Position + Vector3.new(0, 0.5, 0)
				else
					local batida = workspace:Raycast(saida, destino - saida, parametros({ estado.personagem }))
					if batida then
						destino = batida.Position
						cravar = batida.Material ~= Enum.Material.Water
						local dono = batida.Instance:FindFirstAncestorOfClass("Model")
						local ladrao = dono and dono:GetAttribute("Ladrao")
						if dono and dono:HasTag("InimigoVigilia") and (not ladrao or ladrao == jogador.UserId) then
							controle:FireClient(jogador, "Longe demais • aproxime-se para acertar")
						end
					end
				end
				local tempo = (destino - saida).Magnitude / (if arco then VELOCIDADE_DA_FLECHA else VELOCIDADE_DA_MAGIA)
				controle:FireAllClients("Flecha", estado.personagem, destino, {
					tempo = tempo, cravar = cravar, alvo = if noAlvo and atual then atual.modelo else nil,
					magia = not arco, forte = golpe == FEITICO_FORTE,
				})
				if aoChegar then
					local chegar = aoChegar
					task.delay(tempo, function()
						if lutando() then chegar() end
					end)
				end
				if noAlvo and atual then
					task.delay(tempo, function()
						local raizChegada = lutando()
						if raizChegada and zona and zona.inimigo == atual and atual.humanoide.Health > 0
							and emCombate(zona, atual.raiz.Position, zona.raio + 1) then acertar(raizChegada) end
					end)
				end
			end)
		end
		jogador:SetAttribute("OcupadoAte", workspace:GetServerTimeNow() + estado.proximaAcao - agora)
	end)

	-- Encerra o golpe mesmo que ninguém esteja mais lá para ser atingido.
	local function concluirGolpe(zona: Zona, atual: Inimigo, ataque: Ataque, agora: number)
		atual.aviso.Enabled = false
		atual.contorno.Enabled = false
		atual.atacando, atual.mirando = false, false
		atual.proximoGolpe = agora + ataque.pausa
		if zona.tipo == "chefe" then atual.presoAte = agora + math.min(ataque.recuperacao, ataque.pausa) end
	end

	local function resolverGolpe(zona: Zona, atual: Inimigo, ataque: Ataque, origem: CFrame, alvo: Player, personagemAlvo: Model?, agora: number)
		-- Quem só está de passagem no santuário não apanha da prova dos outros.
		if zona.dono and zona.dono ~= alvo then return end
		local estado = lutadores[alvo]
		local humanoide, raiz = vivo(alvo.Character)
		if not estado or estado.personagem ~= personagemAlvo or personagemAlvo ~= alvo.Character or not humanoide or not raiz
			or not emCombate(zona, raiz.Position, zona.raio)
			or not emCombate(zona, atual.raiz.Position, zona.raio + 1) then
			return
		end
		local function impacto(tipo: string, dano: number)
			controle:FireAllClients("Impacto", tipo, raiz.Position:Lerp(atual.raiz.Position, if tipo == "Ferida" then 0.1 else 0.33), {
				alvo = estado.personagem, autor = atual.modelo, dano = dano, forte = ataque.forte, critico = false,
			})
		end
		-- No soco, quem está longe não esquivou de nada.
		if ataque.area and horizontal(raiz.Position - origem.Position).Magnitude > ataque.alcance + 5 then return end
		-- No golpe em área, um jogador na frente não protege quem está atrás. Só o cenário protege.
		local outros: { Instance } = {}
		if ataque.area then
			for _, outro in lutadores do table.insert(outros, outro.personagem) end
		elseif ataque.largura then
			-- Os companheiros abrem caminho para a flecha.
			for _, outra in zonas do
				if outra.inimigo then table.insert(outros, outra.inimigo.modelo) end
			end
		end
		local atingido = noSetor(origem, raiz.Position, ataque) and emVista(atual.raiz, raiz, outros)
		if agora < estado.esquivaAte + (if atingido then 0 else 0.3) then
			impacto("Esquiva", 0)
			return
		end
		if not atingido then return end

		local dano = math.max(1, math.round(ataque.dano * Catalogo.inimigos[zona.tipo].forca * (if atual.temido then Catalogo.temido.forca else 1)) - (if lerDefesa then lerDefesa(alvo) else 0))
		local bloqueou = agora < estado.guardaAte and deFrente(raiz, atual.raiz.Position)
		local longe = Catalogo.deLonge(alvo:GetAttribute("Arma"))
		if bloqueou and not estado.aparou and not ataque.forte and not longe and agora - (estado.guardaAte - GUARDA) <= APARO then
			-- Aparo no tempo certo: sem dano, devolve o fôlego da guarda e abre a riposta.
			-- Só o primeiro golpe de cada guarda conta como aparo. Os seguintes são bloqueio comum.
			estado.aparou = true
			estado.folego = math.min(FOLEGO_MAXIMO + bonus(alvo, "FolegoExtra"), estado.folego + 14 + bonus(alvo, "AparoFolego"))
			alvo:SetAttribute("Folego", math.round(estado.folego))
			estado.ripostaAte = agora + 1.2
			estado.proximaAcao = agora + 0.09
			alvo:SetAttribute("OcupadoAte", workspace:GetServerTimeNow() + 0.09)
			animar(estado.personagem, "Aparo", 0.075, 0.29, nil)
			-- Flecha rebatida não deixa tonto quem atirou de longe.
			if not ataque.largura then atordoar(atual, 1.2) end
			impacto("Aparo", 0)
			controle:FireClient(alvo, "Aparo perfeito • ataque agora")
			return
		end
		if bloqueou then
			local escudo = Catalogo.itens[alvo:GetAttribute("EscudoItem")]
			local fator = if ataque.forte then 0.6 elseif escudo then 1 - escudo.bloqueio else 0.25
			dano = math.max(0, math.ceil(dano * fator) - bonus(alvo, "BloqueioExtra"))
			if ataque.forte then
				estado.guardaAte = 0
				estado.proximaAcao = agora + 0.5
			elseif not longe then
				estado.ripostaAte = math.max(estado.ripostaAte, agora + 0.8)
				estado.proximaAcao = agora + 0.09
			end
			alvo:SetAttribute("OcupadoAte", workspace:GetServerTimeNow() + math.max(0, estado.proximaAcao - agora))
		end
		local vidaAntes = humanoide.Health
		humanoide:TakeDamage(dano)
		if humanoide.Health < vidaAntes or (bloqueou and dano == 0) then
			local defendeu = bloqueou and not ataque.forte
			if humanoide.Health > 0 then
				animar(estado.personagem, if defendeu then "Aparo" else "Recuo", 0.075, if ataque.forte then 0.45 else 0.29, nil)
			end
			impacto(if defendeu then "Bloqueio" elseif bloqueou then "Quebra" else "Ferida", math.round(vidaAntes - humanoide.Health))
			if bloqueou and ataque.forte then
				controle:FireClient(alvo, "Guarda quebrada • esquive dos golpes fortes")
			elseif estado.ripostaAte > agora then
				controle:FireClient(alvo, "Bloqueado • ataque para ripostar")
			end
		end
	end

	-- A flecha sai na linha marcada e para no primeiro jogador ou no cenário.
	local function dispararFlecha(zona: Zona, atual: Inimigo, ataque: Ataque, origem: CFrame, alturaDoAlvo: number)
		local vitima: Player?, personagem: Model?, onde: Vector3?, perto = nil, nil, nil, math.huge
		for jogador, estado in lutadores do
			local _, raiz = vivo(jogador.Character)
			if raiz and jogador.Character == estado.personagem and noSetor(origem, raiz.Position, ataque) then
				local distancia = horizontal(raiz.Position - origem.Position).Magnitude
				if distancia < perto then vitima, personagem, onde, perto = jogador, estado.personagem, raiz.Position, distancia end
			end
		end
		local corpos: { Instance } = {}
		for _, estado in lutadores do table.insert(corpos, estado.personagem) end
		for _, outra in zonas do
			if outra.inimigo then table.insert(corpos, outra.inimigo.modelo) end
		end
		local saida = origem.Position + Vector3.new(0, 0.7, 0)
		local reto = origem.Position + horizontal(origem.LookVector).Unit * ataque.alcance
		local destino = onde or Vector3.new(reto.X, alturaDoAlvo - 1, reto.Z)
		local batida = workspace:Raycast(saida, destino - saida, parametros(corpos))
		if batida then destino, vitima = batida.Position, nil end
		local tempo = (destino - saida).Magnitude / VELOCIDADE_DA_FLECHA
		controle:FireAllClients("Flecha", atual.modelo, destino, { tempo = tempo, cravar = batida ~= nil and batida.Material ~= Enum.Material.Water })
		if not vitima then return end
		local quem: Player = vitima
		-- Quem sai da linha durante o voo ainda escapa.
		task.delay(tempo, function()
			if zona.inimigo == atual and atual.humanoide.Health > 0 and atual.modelo.Parent then
				resolverGolpe(zona, atual, ataque, origem, quem, personagem, os.clock())
			end
		end)
	end

	-- Entre os tiros, o arqueiro abre distância sem sair do posto nem dar as costas para uma parede.
	local function recuar(zona: Zona, atual: Inimigo, separacao: Vector3, corpoDoAlvo: Model)
		local fuga = if separacao.Magnitude > 0.05 then separacao.Unit else -horizontal(atual.raiz.CFrame.LookVector).Unit
		local corpos: { Instance } = { corpoDoAlvo }
		for _, outra in zonas do
			if outra.inimigo then table.insert(corpos, outra.inimigo.modelo) end
		end
		local filtro = parametros(corpos)
		for _, angulo in { 0, 45, -45, 90, -90 } do
			local passo = CFrame.Angles(0, math.rad(angulo), 0) * fuga * 6
			local destino = atual.raiz.Position + passo
			if emCombate(zona, destino, zona.raio - 2) and not workspace:Raycast(atual.raiz.Position - Vector3.new(0, 1, 0), passo, filtro) then
				local chao = workspace:Raycast(destino, Vector3.new(0, -7, 0), filtro)
				if chao and chao.Material ~= Enum.Material.Water then
					atual.humanoide:MoveTo(chao.Position)
					return
				end
			end
		end
		atual.humanoide:MoveTo(atual.raiz.Position)
	end

	-- No grupo, quem chega quando as vagas estão cheias espera a vez.
	local function temVaga(zona: Zona): boolean
		if not zona.grupo then return true end
		local ocupadas = 0
		for _, outra in zonas do
			if outra ~= zona and outra.localidade == zona.localidade and outra.inimigo and outra.inimigo.atacando then ocupadas += 1 end
		end
		return ocupadas < VAGAS_DO_GRUPO
	end

	-- No grupo, um companheiro na frente não tapa a visão.
	local function companheirosDe(zona: Zona): { Instance }?
		if not zona.grupo then return nil end
		local lista: { Instance } = {}
		for _, outra in zonas do
			if outra.inimigo and outra.localidade == zona.localidade then table.insert(lista, outra.inimigo.modelo) end
		end
		return lista
	end

	-- Na prova, a fonte fica no meio do pátio. Com ela na frente, o guardião anda em volta.
	local function contornar(centro: Vector3, de: Vector3, para: Vector3): Vector3
		local a, caminho = horizontal(de - centro), horizontal(para - de)
		if caminho.Magnitude < 0.5 or a.Magnitude < 1 then return para end
		local u = math.clamp(-a:Dot(caminho) / caminho:Dot(caminho), 0, 1)
		if u <= 0.02 or (a + caminho * u).Magnitude > RAIO_DA_FONTE then return para end
		local b = horizontal(para - centro)
		local lado = if a.X * b.Z - a.Z * b.X > 0 then -1 else 1
		local passo = CFrame.Angles(0, lado * 0.7, 0) * a.Unit * (RAIO_DA_FONTE + 1.5)
		return Vector3.new(centro.X + passo.X, de.Y, centro.Z + passo.Z)
	end

	local function atualizarInimigo(zona: Zona, atual: Inimigo, agora: number)
		local briga = zona.briga
		if zona.dono and not emCombate(zona, atual.raiz.Position, zona.raio + 2) then
			-- Jogado para fora do pátio, o guardião volta. Cair não conta como vitória.
			atual.raiz.AssemblyLinearVelocity = Vector3.zero
			atual.modelo:PivotTo(zona.casa)
		end
		if briga then
			local _, raiz = vivo(briga.ladrao.Character)
			local ficha = lutadores[briga.ladrao]
			if agora >= briga.ate or not raiz or not ficha or ficha.personagem ~= briga.personagem or not atual.modelo.Parent
				or not emCombate(zona, raiz.Position, zona.raio) or not emCombate(zona, atual.raiz.Position, zona.raio + 1) then
				encerrarBriga(zona, atual, "perdeu")
				return
			end
		end
		if atual.humanoide.Health <= 0 then
			creditarVitoria(zona, atual)
			cancelarGolpe(atual)
			controle:FireAllClients("Impacto", "Derrota", atual.raiz.Position, { alvo = atual.modelo, dano = 0, forte = true, critico = false })
			game:GetService("Debris"):AddItem(atual.modelo, if zona.tipo == "chefe" then 3.5 else 1.5)
			zona.inimigo = nil
			zona.novoApos = agora + (if zona.dono then math.huge elseif zona.grupo then RETORNO_DO_GRUPO else Catalogo.inimigos[zona.tipo].retorno)
			return
		end

		-- Na prova da fonte, o guardião inteiro só quer a fonte, mesmo com o jogador longe. Ferido, ele se vira para o jogador.
		local cerco = zona.cerco
		if cerco and not atual.atacando and atual.humanoide.Health >= atual.humanoide.MaxHealth then
			local meio = zona.centro.Position
			local fora = horizontal(atual.raiz.Position - meio)
			if fora.Magnitude > RAIO_DA_FONTE + 1.6 then
				atual.humanoide:MoveTo(Vector3.new(meio.X, atual.raiz.Position.Y, meio.Z) + fora.Unit * (RAIO_DA_FONTE + 0.4))
				return
			end
			atual.humanoide:MoveTo(atual.raiz.Position)
			if fora.Magnitude > 0.1 then atual.raiz.CFrame = atual.raiz.CFrame:Lerp(CFrame.lookAlong(atual.raiz.Position, -fora), 0.5) end
			if agora >= atual.proximoGolpe then
				atual.proximoGolpe = agora + PANCADA_NA_FONTE
				local pancada = ATAQUES.Rapido
				animar(atual.modelo, pancada.nome, pancada.aviso, pancada.aviso + pancada.recuperacao, function()
					if zona.inimigo == atual and atual.modelo.Parent and atual.humanoide.Health >= atual.humanoide.MaxHealth then cerco() end
				end)
			end
			return
		end
		local alvo: Player? = nil
		local raizAlvo: BasePart? = nil
		local maisPerto = math.huge
		local companheiros = companheirosDe(zona)
		for jogador in lutadores do
			local _, raiz = vivo(jogador.Character)
			if raiz and (not briga or briga.ladrao == jogador) and emCombate(zona, raiz.Position, zona.raio) then
				local distancia = (raiz.Position - atual.raiz.Position).Magnitude
				-- Dentro de casa, o dono sabe para onde o ladrão foi.
				if distancia < maisPerto and (not zona.dono or zona.dono == jogador) and (briga or zona.dono or emVista(atual.raiz, raiz, companheiros)) then
					alvo, raizAlvo, maisPerto = jogador, raiz, distancia
				end
			end
		end
		local bicho = Catalogo.inimigos[zona.tipo].bicho
		local caca = alvo ~= nil and emCombate(zona, atual.raiz.Position, zona.raio + 1)
		if bicho and agora >= atual.saltoAte then
			atual.humanoide.WalkSpeed = if caca then bicho.corrida else Catalogo.inimigos[zona.tipo].passeio
			atual.modelo:SetAttribute("Alerta", caca)
		end
		if not alvo or not raizAlvo or not caca then
			if (zona.tipo == "chefe" and (atual.atacando or agora < atual.presoAte)) or (zona.tipo == "arqueiro" and atual.atacando) then
				-- Termina o golpe no lugar antes de voltar ao trono ou ao posto.
				atual.humanoide:MoveTo(atual.raiz.Position)
			elseif bicho and emCombate(zona, atual.raiz.Position, zona.raio) then
				if not atual.atacando then passear(zona, atual, agora) end
			elseif zona.casa ~= zona.centro and horizontal(atual.raiz.Position - zona.casa.Position).Magnitude < 2 then
				-- O chefe espera de frente para a entrada.
				atual.humanoide:MoveTo(atual.raiz.Position)
				if not atual.atacando then
					atual.raiz.CFrame = atual.raiz.CFrame:Lerp(CFrame.lookAlong(atual.raiz.Position, zona.casa.LookVector), 0.3)
				end
			else
				atual.humanoide:MoveTo(zona.casa.Position)
			end
			if agora - atual.ultimaPresenca > 4 then
				atual.rugiu = zona.tipo ~= "chefe"
				if atual.humanoide.Health < atual.humanoide.MaxHealth then
					atual.humanoide.Health = atual.humanoide.MaxHealth
					table.clear(atual.contribuicoes)
				end
			end
			return
		end

		atual.ultimaPresenca = agora
		atual.passeio = nil
		if agora < atual.atordoadoAte then
			atual.humanoide:MoveTo(atual.raiz.Position)
			return
		end
		local separacao = horizontal(atual.raiz.Position - raizAlvo.Position)
		if not atual.rugiu then
			-- O chefe recebe quem entra na arena com um rugido, antes do primeiro golpe.
			atual.rugiu = true
			atual.presoAte = agora + RUGIDO.duracao - 0.2
			atual.proximoGolpe = agora + RUGIDO.duracao
			if separacao.Magnitude > 0.1 then atual.raiz.CFrame = CFrame.lookAlong(atual.raiz.Position, -separacao) end
			animar(atual.modelo, "Rugido", RUGIDO.contato, RUGIDO.duracao, nil)
		end
		if agora < atual.presoAte then
			atual.humanoide:MoveTo(atual.raiz.Position)
			return
		end
		local pronto = agora >= atual.proximoGolpe and temVaga(zona)
		local ordem = SEQUENCIAS[zona.tipo]
		local ataque = ordem[atual.sequencia % #ordem + 1]
		local distanciaDeAtaque = if pronto then ataque.distancia or DISTANCIA_DE_ATAQUE else DISTANCIA_DE_ATAQUE
		if ataque.largura and not atual.atacando and not pronto and separacao.Magnitude < RECUO_DO_ARQUEIRO then
			recuar(zona, atual, separacao, raizAlvo.Parent :: Model)
		elseif briga and not atual.atacando and (separacao.Magnitude > distanciaDeAtaque or not emVista(atual.raiz, raizAlvo)) then
			briga.andar(raizAlvo.Position, agora, true)
		elseif not atual.atacando and not (ataque.largura and separacao.Magnitude <= (ataque.distancia or 0)) and (separacao.Magnitude > distanciaDeAtaque
			or (separacao.Magnitude < DISTANCIA_MINIMA and not pronto)) then
			local direcao = if separacao.Magnitude > 0.05 then separacao.Unit else -horizontal(raizAlvo.CFrame.LookVector).Unit
			local destino = raizAlvo.Position + direcao * DISTANCIA_DE_COMBATE
			local filtro = parametros({ atual.modelo, raizAlvo.Parent :: Model })
			local chao = workspace:Raycast(destino + Vector3.new(0, 2, 0), Vector3.new(0, -8, 0), filtro)
			if chao and chao.Material ~= Enum.Material.Water
				and emCombate(zona, destino, zona.raio) then
				atual.humanoide:MoveTo(if zona.dono then contornar(zona.centro.Position, atual.raiz.Position, chao.Position) else chao.Position)
			else
				atual.humanoide:MoveTo(atual.raiz.Position)
			end
		else
			if agora >= atual.saltoAte then atual.humanoide:MoveTo(atual.raiz.Position) end
			local direcao = horizontal(raizAlvo.Position - atual.raiz.Position)
			if (atual.mirando or (not atual.atacando and not pronto)) and direcao.Magnitude > 0.1 then
				atual.raiz.CFrame = atual.raiz.CFrame:Lerp(CFrame.lookAlong(atual.raiz.Position, direcao), 0.5)
			elseif not atual.atacando and pronto then
				if direcao.Magnitude > 0.1 then
					atual.raiz.CFrame = CFrame.lookAt(atual.raiz.Position, atual.raiz.Position + direcao)
				end
				atual.atacando = true
				local alvoDoGolpe = alvo
				local personagemAlvo = alvoDoGolpe.Character
				atual.sequencia += 1
				atual.golpe += 1
				local golpe = atual.golpe
				local origem = atual.raiz.CFrame
				atual.golpeForte = ataque.forte
				local trava = ataque.trava
				if trava then
					atual.mirando = true
					animar(atual.modelo, ataque.nome, ataque.aviso, ataque.aviso + ataque.recuperacao, nil)
					task.delay(trava, function()
						if zona.inimigo ~= atual or atual.golpe ~= golpe or atual.humanoide.Health <= 0 or not atual.modelo.Parent then return end
						atual.mirando = false
						local _, corpo = vivo(personagemAlvo)
						-- Quem se escondeu a tempo não é seguido através da parede.
						if corpo and not emVista(atual.raiz, corpo, companheirosDe(zona)) then corpo = nil end
						local rumoDoTiro = if corpo then horizontal(corpo.Position - atual.raiz.Position) else Vector3.zero
						if rumoDoTiro.Magnitude > 0.1 then atual.raiz.CFrame = CFrame.lookAlong(atual.raiz.Position, rumoDoTiro) end
						local linha, altura = atual.raiz.CFrame, if corpo then corpo.Position.Y else atual.raiz.Position.Y
						controle:FireAllClients("Marca", atual.modelo, linha, workspace:GetServerTimeNow(), ataque.aviso - trava,
							{ alcance = ataque.alcance, angulo = ataque.angulo, forte = false, largura = ataque.largura })
						task.delay(ataque.aviso - trava, function()
							if zona.inimigo ~= atual or atual.golpe ~= golpe or atual.humanoide.Health <= 0 or not atual.modelo.Parent then return end
							concluirGolpe(zona, atual, ataque, os.clock())
							dispararFlecha(zona, atual, ataque, linha, altura)
						end)
					end)
					return
				end
				if ataque.salto then
					-- Avança no fim do aviso e para antes de atravessar o jogador.
					local avanco = math.min(ataque.salto, direcao.Magnitude - 2.6)
					task.delay(ataque.aviso - TEMPO_DO_SALTO, function()
						if avanco < 0.5 or zona.inimigo ~= atual or atual.golpe ~= golpe or atual.humanoide.Health <= 0 then return end
						atual.saltoAte = os.clock() + TEMPO_DO_SALTO
						atual.humanoide.WalkSpeed = avanco / TEMPO_DO_SALTO
						atual.humanoide:MoveTo(atual.raiz.Position + origem.LookVector * avanco)
					end)
				end
				atual.aviso.Enabled = ataque.forte
				atual.contorno.Enabled = ataque.forte
				controle:FireAllClients("Marca", atual.modelo, origem, workspace:GetServerTimeNow(), ataque.aviso,
					{ alcance = ataque.alcance, angulo = ataque.angulo, forte = ataque.forte })
				animar(atual.modelo, ataque.nome, ataque.aviso, ataque.aviso + ataque.recuperacao, function()
					if zona.inimigo == atual and atual.golpe == golpe and atual.humanoide.Health > 0 and atual.modelo.Parent then
						concluirGolpe(zona, atual, ataque, os.clock())
						if ataque.area then
							for jogador, estado in table.clone(lutadores) do
								resolverGolpe(zona, atual, ataque, origem, jogador, estado.personagem, os.clock())
							end
						else
							resolverGolpe(zona, atual, ataque, origem, alvoDoGolpe, personagemAlvo, os.clock())
						end
					end
				end)
			end
		end
	end

	-- Bicho não surge na frente do jogador.
	local function alguemPerto(posicao: Vector3): boolean
		for _, estado in lutadores do
			local _, raiz = vivo(estado.personagem)
			if raiz and (raiz.Position - posicao).Magnitude < 26 then return true end
		end
		return false
	end

	-- PROVAS
	type Prova = {
		jogador: Player, personagem: Model, lugar: Model, centro: Vector3, regra: { [string]: any }, onda: number, proxima: number?,
		ate: number, zonas: { Zona }, fonte: number?, marcos: Marcos.Marcos?,
		aoPasso: ({ [string]: any }) -> (), aoFim: (boolean, string?) -> (),
	}
	local provas: { [Player]: Prova } = {}

	local function contarPasso(prova: Prova, dados: { [string]: any })
		dados.resta, dados.fonte = prova.ate - os.clock(), prova.fonte
		prova.aoPasso(dados)
	end

	-- Alvos do posto e braseiros da arena servem de molde.
	local function moldeDe(tipo: string): Model?
		local lugar = ilha and ilha:FindFirstChild(if tipo == "Alvos" then "Posto do leste" else "Arena do chefe")
		for _, d in if lugar then lugar:GetDescendants() else {} do
			if d:IsA("Model") and d.Name == (if tipo == "Alvos" then "Alvo" else "Braseiro") then return d end
		end
		return nil
	end

	local function chamarOnda(prova: Prova, agora: number)
		prova.onda, prova.proxima = prova.onda + 1, nil
		table.clear(prova.zonas)
		local _, raiz = vivo(prova.personagem)
		local lado = if raiz then horizontal(raiz.Position - prova.centro) else Vector3.zAxis
		local base = math.atan2(lado.X, lado.Z)
		local quem = prova.regra.ondas[prova.onda]
		local filtro = parametros({ prova.personagem })
		for n, tipo in quem do
			-- Surgem dos dois lados do jogador, entre a fonte e os pedestais, sempre sobre o piso.
			local volta = base + (if n == 3 then math.pi elseif n % 2 == 1 then 1.5 else -1.5)
			local ponto = prova.centro + Vector3.new(math.sin(volta), 0, math.cos(volta)) * 8.5
			local chao = workspace:Raycast(ponto + Vector3.new(0, 2, 0), Vector3.new(0, -12, 0), filtro)
			local onde = (if chao then chao.Position else ponto - Vector3.new(0, 2.4, 0)) + Vector3.new(0, 3 * ((Catalogo.inimigos[tipo] :: any).escala or 1), 0)
			local zona: Zona = {
				tipo = tipo, localidade = prova.lugar, centro = CFrame.new(prova.centro), raio = RAIO_DA_PROVA, altura = ALTURA_COMUM,
				casa = CFrame.lookAt(onde, Vector3.new(prova.centro.X, onde.Y, prova.centro.Z)), novoApos = agora + 0.5 * n, dono = prova.jogador, grupo = true,
			}
			if prova.fonte then
				zona.cerco = function()
					if provas[prova.jogador] ~= prova or not prova.fonte then return end
					prova.fonte = math.max(0, prova.fonte - prova.regra.dano)
					contarPasso(prova, { pancada = true })
				end
			end
			table.insert(prova.zonas, zona)
			table.insert(zonas, zona)
		end
		contarPasso(prova, { onda = prova.onda })
	end

	local function encerrarProva(prova: Prova, venceu: boolean, motivo: string?)
		provas[prova.jogador] = nil
		marcosDe[prova.jogador] = nil
		if prova.marcos then prova.marcos:fim() end
		for _, zona in prova.zonas do
			local n = table.find(zonas, zona)
			if n then table.remove(zonas, n) end
			if zona.inimigo then
				cancelarGolpe(zona.inimigo)
				zona.inimigo.modelo:Destroy()
				zona.inimigo = nil
			end
		end
		prova.aoFim(venceu, motivo)
	end

	local function acompanharProva(prova: Prova, agora: number)
		local _, raiz = vivo(prova.personagem)
		if not prova.jogador.Parent or not raiz or prova.jogador.Character ~= prova.personagem then return encerrarProva(prova, false, "Caiu") end
		if horizontal(raiz.Position - prova.centro).Magnitude > FUGA_DA_PROVA then return encerrarProva(prova, false, "Saiu") end
		local marcos = prova.marcos
		if marcos then
			-- Sem inimigo por perto a arma voltaria às costas.
			local estado = lutadores[prova.jogador]
			if estado then estado.sacadaAte = agora + SACADA end
			if marcos:atualizar(agora, raiz.Position) then return encerrarProva(prova, true) end
			if agora >= prova.ate then encerrarProva(prova, false, "Tempo") end
			return
		end
		if prova.fonte and prova.fonte <= 0 then return encerrarProva(prova, false, "Fonte") end
		if prova.proxima then
			if agora >= prova.proxima then chamarOnda(prova, agora) end
			return
		end
		for _, zona in prova.zonas do
			if zona.inimigo or zona.novoApos < math.huge then
				if agora >= prova.ate then encerrarProva(prova, false, "Tempo") end
				return
			end
		end
		if prova.onda >= #prova.regra.ondas then return encerrarProva(prova, true) end
		prova.proxima = agora + DESCANSO_DA_PROVA
		for _, zona in prova.zonas do table.remove(zonas, table.find(zonas, zona)) end
		table.clear(prova.zonas)
	end

	task.spawn(function()
		local anterior = os.clock()
		while encontro.Parent do
			task.wait(0.10)
			local agora = os.clock()
			local intervalo = agora - anterior
			anterior = agora
			for jogador, estado in lutadores do
				ajustarArma(jogador, estado, agora)
				local maximo = FOLEGO_MAXIMO + bonus(jogador, "FolegoExtra")
				local descansado = workspace:GetServerTimeNow() < bonus(jogador, "DescansadoAte")
				if estado.folego < maximo and agora >= estado.recuperarApos and vivo(estado.personagem) then
					estado.folego = math.min(maximo, estado.folego + intervalo * (RECUPERACAO + bonus(jogador, "RegenExtra") + (if descansado then DESCANSO else 0)))
					jogador:SetAttribute("Folego", math.round(estado.folego))
				end
			end
			for _, zona in zonas do
				local atual = zona.inimigo
				if atual then
					atualizarInimigo(zona, atual, agora)
				elseif agora >= zona.novoApos and zona.localidade.Parent then
					local bicho = Catalogo.inimigos[zona.tipo].bicho
					if not bicho then
						zona.inimigo = nascerBandido(zona, agora)
					elseif not alguemPerto(zona.casa.Position) then
						zona.inimigo = nascerBicho(zona, agora)
					end
				end
			end
			-- Depois da lista de zonas, porque aqui ela muda.
			for _, prova in table.clone(provas) do acompanharProva(prova, agora) end
		end
	end)

	-- Uma briga por dono. O mesmo boneco do mapa vira adversário só de quem ele flagrou.
	local moradores: { [Model]: Zona } = {}
	return {
		provar = function(jogador: Player, lugar: Model, centro: Vector3, regra: { [string]: any }, aoPasso: ({ [string]: any }) -> (), aoFim: (boolean, string?) -> ()): boolean
			local _, raiz = vivo(jogador.Character)
			if provas[jogador] or not raiz or horizontal(raiz.Position - centro).Magnitude > RAIO_DA_PROVA then return false end
			local prova: Prova = {
				jogador = jogador, personagem = jogador.Character :: Model, lugar = lugar, centro = centro, regra = regra, onda = 0,
				proxima = os.clock() + 1.6, ate = os.clock() + regra.tempo, zonas = {}, aoPasso = aoPasso, aoFim = aoFim,
				fonte = regra.fonte,
			}
			if regra.total then
				local molde = moldeDe(regra.tipo)
				local marcos = if molde then Marcos.novo(jogador, lugar, centro, regra :: any, molde, function(feito, onde)
					contarPasso(prova, { feito = feito, onde = onde })
				end) else nil
				if not marcos then
					warn("Prova sem espaço ou sem molde: " .. regra.tipo)
					return false
				end
				prova.marcos, marcosDe[jogador] = marcos, marcos
			end
			provas[jogador] = prova
			return true
		end,
		enfrentar = function(dono: Model, centro: CFrame, jogador: Player, aoFim: ("venceu" | "perdeu") -> ()): boolean
			local humanoide, raiz = vivo(dono)
			local _, raizLadrao = vivo(jogador.Character)
			local estado = lutadores[jogador]
			local aviso, contorno = dono:FindFirstChild("Aviso de golpe", true), dono:FindFirstChildOfClass("Highlight")
			local zona = moradores[dono]
			if not humanoide or not raiz or not raizLadrao or not estado or not aviso or not aviso:IsA("BillboardGui") or not contorno
				or (zona and zona.briga) then return false end
			if not zona then
				zona = { tipo = "morador", localidade = dono.Parent :: Model, centro = centro, raio = RAIO_DA_CASA, casa = centro, altura = ALTURA_COMUM, novoApos = math.huge }
				moradores[dono] = zona
				table.insert(zonas, zona)
			end
			if not emCombate(zona, raizLadrao.Position, zona.raio) then return false end
			local ficha, agora = Catalogo.inimigos.morador, os.clock()
			humanoide.MaxHealth, humanoide.Health = ficha.vida, ficha.vida
			humanoide.WalkSpeed = 12
			dono:SetAttribute("Nivel", ficha.nivel)
			dono:SetAttribute("Territorio", centro.Position)
			dono:SetAttribute("RaioDoTerritorio", RAIO_DA_CASA)
			Trajes.equipar(dono, "Espada", false, "espada_enferrujada")
			-- Nos aparelhos dos outros, ele não vira alvo da mira nem do golpe.
			dono:SetAttribute("Ladrao", jogador.UserId)
			dono:AddTag("InimigoVigilia")
			zona.briga = { ladrao = jogador, personagem = estado.personagem, andar = Caminho.novo(humanoide, raiz), ate = agora + PRAZO_DA_BRIGA, aoFim = aoFim }
			zona.inimigo = {
				modelo = dono, humanoide = humanoide, raiz = raiz, aviso = aviso, contorno = contorno,
				contribuicoes = {}, atacando = false, golpe = 0, sequencia = 0, golpeForte = false, atordoadoAte = 0,
				proximoGolpe = agora + 0.6, presoAte = 0, rugiu = true, ultimaPresenca = agora, saltoAte = 0, passeioApos = 0,
			}
			return true
		end,
	}
end

return Combate
