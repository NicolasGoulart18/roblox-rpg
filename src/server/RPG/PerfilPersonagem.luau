--!strict
local Travessias = require(script.Parent.Travessias)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Ajustes = require(game:GetService("ReplicatedStorage"):WaitForChild("AjustesDoJogo"))

local PerfilPersonagem = {}
PerfilPersonagem.VERSAO = 2

export type EstadoMissao = "Disponivel" | "EmCurso" | "ParaRecolher" | "ParaEntregar" | "Concluida"

export type Dados = {
	versao: number,
	progresso: { xp: number, nivel: number, liberadas: number, vitorias: { [number]: boolean } },
	atributos: { [string]: number },
	habilidades: { [string]: boolean },
	pontos: { atributos: number, habilidades: number, nivelCreditado: number },
	saldos: { moedas: number, diamantes: number },
	inventario: { [string]: number },
	armaInicial: string?,
	equipamentos: { [string]: string? },
	missoes: { vigilia: EstadoMissao, bandidos: number, carga: EstadoMissao, guardas: number, chefe: EstadoMissao },
	-- Baús ganhos e ainda fechados, baús já abertos e quantos seguidos vieram sem épico.
	chefe: { baus: number, abertos: number, semEpico: number },
	semSaque: number, -- vitórias seguidas sem cair arma
	classe: string?, -- nada até a escolha das cartas
	graus: { [string]: number }, -- grau em cada classe, de 2 em diante. Quem falta está no primeiro
	raca: string?, -- nada até o primeiro giro
	giros: number,
	redefinicoes: number, -- quantas vezes ainda pode refazer a árvore
	aparencia: { [string]: string }, -- uma opção de cada lista de Catalogo.aparencia
	esperas: { [string]: number }, -- até quando cada coisa descansa, na hora do servidor
	cardume: number, -- peixes já tirados do cardume atual
	premiado: number, -- último nível com o prêmio extra já entregue
	-- Pedido em curso, quanto já foi feito, qual foi o anterior e quantos já foram cumpridos.
	pedido: { id: string?, feitos: number, anterior: string?, cumpridos: number },
	ajustes: { [string]: Ajustes.Valor }, -- configurações que o jogador tirou do padrão
	desconhecidos: { [string]: number }, -- itens que esta versão do catálogo não tem. Voltam quando ele os tiver.
}

function PerfilPersonagem.novo(): Dados
	return {
		versao = PerfilPersonagem.VERSAO,
		progresso = Travessias.novo(),
		atributos = {},
		habilidades = {},
		pontos = { atributos = 0, habilidades = 0, nivelCreditado = 1 },
		saldos = { moedas = 0, diamantes = 0 },
		inventario = {},
		equipamentos = {},
		missoes = { vigilia = "Disponivel", bandidos = 0, carga = "Disponivel", guardas = 0, chefe = "Disponivel" },
		chefe = { baus = 0, abertos = 0, semEpico = 0 },
		semSaque = 0,
		graus = {},
		giros = Catalogo.giros,
		redefinicoes = Catalogo.redefinicoes,
		aparencia = Catalogo.aparenciaInicial(),
		esperas = {},
		cardume = 0,
		premiado = 1,
		pedido = { feitos = 0, cumpridos = 0 },
		ajustes = {},
		desconhecidos = {},
	}
end

-- SALVAMENTO
local ESCALA_DE_XP = 2 -- sem esta marca, o perfil é do tempo em que todo nível custava 100
-- Cópia pronta para gravar. "retidas" são moedas em disputa: quem sai no meio de uma briga por furto não as leva.
function PerfilPersonagem.guardar(dados: Dados, agora: number, retidas: number?): { [string]: any }
	local esperas, vitorias = {}, {}
	for chave, ate in dados.esperas do
		if ate > agora then esperas[chave] = ate end
	end
	for ilha in dados.progresso.vitorias do table.insert(vitorias, ilha) end
	return {
		versao = dados.versao,
		xp = dados.progresso.xp, liberadas = dados.progresso.liberadas, vitorias = vitorias,
		atributos = table.clone(dados.atributos),
		habilidades = table.clone(dados.habilidades),
		moedas = math.max(0, dados.saldos.moedas - (retidas or 0)), diamantes = dados.saldos.diamantes,
		inventario = table.clone(dados.inventario), desconhecidos = table.clone(dados.desconhecidos),
		armaInicial = dados.armaInicial, classe = dados.classe, raca = dados.raca, graus = table.clone(dados.graus),
		escalaDeXP = ESCALA_DE_XP, premiado = dados.premiado, pedido = table.clone(dados.pedido),
		equipamentos = table.clone(dados.equipamentos),
		missoes = table.clone(dados.missoes), chefe = table.clone(dados.chefe),
		semSaque = dados.semSaque, giros = dados.giros, redefinicoes = dados.redefinicoes,
		aparencia = table.clone(dados.aparencia), esperas = esperas, cardume = dados.cardume,
		ajustes = table.clone(dados.ajustes),
	}
end

local LIMITE = 1e9
local DIA = 86400
local function inteiro(valor: unknown, padrao: number, maximo: number?): number
	if typeof(valor) ~= "number" or valor ~= valor then return padrao end
	return math.clamp(math.floor(valor), 0, maximo or LIMITE)
end
local function tabela(valor: unknown): { [any]: any }
	return if typeof(valor) == "table" then valor :: any else {}
end
local FASES: { [string]: { [string]: boolean } } = {
	vigilia = { Disponivel = true, EmCurso = true, ParaEntregar = true, Concluida = true },
	carga = { Disponivel = true, EmCurso = true, ParaRecolher = true, ParaEntregar = true, Concluida = true },
	chefe = { Disponivel = true, EmCurso = true, ParaEntregar = true, Concluida = true },
}

-- Refaz o perfil a partir do que foi gravado. Campo ausente ou estragado volta ao valor de quem começa.
-- Nível e pontos livres são contas, não dados: mudar o custo de um nó ou tirá-lo devolve os pontos sozinho.
function PerfilPersonagem.restaurar(bruto: unknown, agora: number): Dados
	local p = PerfilPersonagem.novo()
	if typeof(bruto) ~= "table" then return p end
	local g = bruto :: any

	p.progresso.liberadas = math.clamp(inteiro(g.liberadas, 1), 1, #Travessias.ilhas)
	for _, ilha in tabela(g.vitorias) do
		if Travessias.ilhas[ilha] then p.progresso.vitorias[ilha] = true end
	end
	local xp = inteiro(g.xp, 0)
	Travessias.adicionarXP(p.progresso, if g.escalaDeXP == ESCALA_DE_XP then xp else Travessias.converterXP(xp))
	p.premiado = math.clamp(inteiro(g.premiado, 1), 1, p.progresso.nivel)

	local livres, livresDaArvore = Catalogo.pontosAte(p.progresso.nivel)
	local gastos = tabela(g.atributos)
	for _, a in Catalogo.atributos do
		local pontos = inteiro(gastos[a[1]], 0, a[5])
		if pontos > 0 then p.atributos[a[1]] = pontos end
		livres -= pontos
	end
	-- Gastou mais do que o nível dá, porque a regra mudou: devolve tudo para distribuir de novo.
	if livres < 0 then
		table.clear(p.atributos)
		livres = (Catalogo.pontosAte(p.progresso.nivel))
	end
	p.pontos.atributos = livres
	livres = livresDaArvore
	local aprendidas = tabela(g.habilidades)
	for _, h in Catalogo.habilidades do
		if aprendidas[h.id] == true then
			p.habilidades[h.id] = true
			livres -= h.custo
		end
	end
	if livres < 0 then
		table.clear(p.habilidades)
		livres = livresDaArvore
	end
	p.pontos.habilidades = livres
	p.pontos.nivelCreditado = p.progresso.nivel

	p.saldos.moedas, p.saldos.diamantes = inteiro(g.moedas, 0), inteiro(g.diamantes, 0)
	for _, lista in { tabela(g.inventario), tabela(g.desconhecidos) } do
		for id, quantas in lista do
			quantas = inteiro(quantas, 0)
			if typeof(id) ~= "string" or quantas < 1 then continue end
			local destino = if Catalogo.itens[id] then p.inventario else p.desconhecidos
			destino[id] = (destino[id] or 0) + quantas
		end
	end

	-- Sem as duas escolhas válidas, as cartas aparecem de novo. Os itens ficam.
	local classe = Catalogo.classe(g.classe)
	if classe and typeof(g.armaInicial) == "string" and Catalogo.iniciais[g.armaInicial] then
		p.classe, p.armaInicial = classe.id, g.armaInicial
		for espaco, id in tabela(g.equipamentos) do
			local item = Catalogo.itens[id]
			if item and item.espaco == espaco and (p.inventario[id] or 0) > 0 then p.equipamentos[espaco] = id end
		end
		if not p.equipamentos.arma then
			local id = Catalogo.iniciais[classe.arma].arma
			p.inventario[id] = math.max(1, p.inventario[id] or 0)
			p.equipamentos.arma = id
		end
		if Catalogo.deLonge(Catalogo.itens[p.equipamentos.arma].tipo) then p.equipamentos.escudo = nil end
	end

	-- Evolução pede nível: a ganha quando ela custava menos volta a ser disputada.
	for id, grau in tabela(g.graus) do
		local valor = inteiro(grau, 1, #Catalogo.graus)
		while valor > 1 and p.progresso.nivel < Catalogo.graus[valor].nivel do valor -= 1 end
		if Catalogo.classe(id) and valor > 1 then p.graus[id] = valor end
	end

	local missoes, fases = p.missoes :: any, tabela(g.missoes)
	for nome, aceitas in FASES do
		if aceitas[fases[nome]] then missoes[nome] = fases[nome] end
	end
	missoes.bandidos = inteiro(fases.bandidos, 0, Catalogo.missoes.vigilia.alvo)
	missoes.guardas = inteiro(fases.guardas, 0, Catalogo.missoes.carga.alvo)
	local pedido = tabela(g.pedido)
	local regra = Catalogo.pedido(pedido.id)
	p.pedido = {
		id = if regra then regra.id else nil, feitos = if regra then inteiro(pedido.feitos, 0, regra.alvo - 1) else 0,
		anterior = if Catalogo.pedido(pedido.anterior) then pedido.anterior else nil, cumpridos = inteiro(pedido.cumpridos, 0),
	}
	local chefe = tabela(g.chefe)
	p.chefe = { baus = inteiro(chefe.baus, 0), abertos = inteiro(chefe.abertos, 0), semEpico = inteiro(chefe.semEpico, 0) }
	p.semSaque = inteiro(g.semSaque, 0)

	p.giros, p.redefinicoes = inteiro(g.giros, Catalogo.giros), inteiro(g.redefinicoes, Catalogo.redefinicoes)
	if Catalogo.raca(g.raca) then p.raca = g.raca end
	local aparencia = tabela(g.aparencia)
	for _, campo in Catalogo.camposAparencia do
		local id = aparencia[campo]
		if typeof(id) == "string" and Catalogo.opcaoAparencia(campo, id) then p.aparencia[campo] = id end
	end

	for chave, ate in tabela(g.esperas) do
		if typeof(chave) == "string" and typeof(ate) == "number" and ate > agora then
			p.esperas[chave] = math.min(ate, agora + DIA)
		end
	end
	p.cardume = inteiro(g.cardume, 0, Catalogo.lugares.pesca.cardume - 1)
	p.ajustes = Ajustes.ler(g.ajustes)
	return p
end

-- Escolha única das cartas. Entrega as peças iniciais, já equipadas.
function PerfilPersonagem.escolherArma(dados: Dados, tipo: unknown): boolean
	if dados.armaInicial or typeof(tipo) ~= "string" then return false end
	local pecas = Catalogo.iniciais[tipo]
	if not pecas then return false end
	dados.armaInicial = tipo
	for espaco, id in pecas do
		dados.inventario[id] = math.max(1, dados.inventario[id] or 0)
		dados.equipamentos[espaco] = id
	end
	return true
end

function PerfilPersonagem.escolherClasse(dados: Dados, id: unknown): boolean
	local classe = Catalogo.classe(id)
	if dados.classe or not classe or not PerfilPersonagem.escolherArma(dados, classe.arma) then return false end
	dados.classe = classe.id
	return true
end

-- Grau na classe atual.
function PerfilPersonagem.grau(dados: Dados): number
	return if dados.classe then dados.graus[dados.classe] or 1 else 1
end

-- O grau que a próxima prova dá. Sem prova possível, devolve o motivo.
function PerfilPersonagem.proximoGrau(dados: Dados): (number?, string?)
	if not dados.classe then return nil, nil end
	local proximo = PerfilPersonagem.grau(dados) + 1
	local regra = Catalogo.graus[proximo]
	if not regra then return nil, "GrauMaximo" end
	if dados.progresso.nivel < regra.nivel then return nil, "FaltaNivel" end
	return proximo, nil
end

-- Prova vencida: sobe um grau na classe em que ela começou e paga uma vez.
function PerfilPersonagem.graduar(dados: Dados, classe: string, grau: number): boolean
	if dados.classe ~= classe or PerfilPersonagem.proximoGrau(dados) ~= grau then return false end
	dados.graus[classe] = grau
	dados.saldos.moedas += Catalogo.graus[grau].moedas
	return true
end

-- Troca paga no santuário. Nível, pontos, árvore e itens ficam. Devolve o motivo quando recusa.
function PerfilPersonagem.trocarClasse(dados: Dados, id: unknown): (boolean, string?)
	local classe = Catalogo.classe(id)
	if not dados.classe or not classe then return false, nil end
	if dados.classe == classe.id then return false, "MesmaClasse" end
	if dados.saldos.moedas < Catalogo.trocaDeClasse then return false, "SemMoedas" end
	dados.saldos.moedas -= Catalogo.trocaDeClasse
	dados.classe = classe.id
	local slots, bolsa = dados.equipamentos, dados.inventario
	local emUso = slots.arma and Catalogo.itens[slots.arma]
	local serve = emUso and Catalogo.serveNaClasse(classe.id, emUso.tipo)
	-- Quem não tem as peças da nova classe recebe as iniciais. Quem tem usa a melhor.
	local melhor, forca, escudo, bloqueio = nil, 0, nil, 0
	for peca, quantas in bolsa do
		local item, status = Catalogo.itens[peca], Catalogo.status(peca)
		if quantas < 1 or not item then continue end
		if status and Catalogo.serveNaClasse(classe.id, item.tipo) and status.dano * status.velocidade > forca then
			melhor, forca = peca, status.dano * status.velocidade
		elseif item.espaco == "escudo" and item.bloqueio > bloqueio then
			escudo, bloqueio = peca, item.bloqueio
		end
	end
	local iniciais = Catalogo.iniciais[classe.arma]
	if serve then
		melhor = slots.arma
	elseif not melhor then
		melhor = iniciais.arma
		bolsa[melhor] = 1
	end
	if iniciais.escudo and not escudo then
		escudo = iniciais.escudo
		bolsa[escudo] = 1
	end
	slots.arma = melhor
	slots.escudo = if iniciais.escudo then escudo else nil
	return true, nil
end

return PerfilPersonagem
