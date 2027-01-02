--!strict
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)
local Travessias = require(script.Parent.Travessias)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Missao = {}
Missao.BOTAS = "botas_couro"
local RONDA = Catalogo.missoes.vigilia
local CARGA = Catalogo.missoes.carga
local CHEFE = Catalogo.missoes.chefe
local BAU = Catalogo.baus.chefe

export type Perfil = PerfilPersonagem.Dados

function Missao.novo(): Perfil
	return PerfilPersonagem.novo()
end

function Missao.aceitar(perfil: Perfil): boolean
	if perfil.missoes.vigilia ~= "Disponivel" then
		return false
	end
	perfil.missoes.vigilia = "EmCurso"
	perfil.missoes.bandidos = 0
	return true
end

function Missao.entregar(perfil: Perfil): boolean
	if perfil.missoes.vigilia ~= "ParaEntregar" then
		return false
	end
	perfil.missoes.vigilia = "Concluida"
	Travessias.adicionarXP(perfil.progresso, RONDA.entrega.xp)
	perfil.saldos.moedas += RONDA.entrega.moedas
	perfil.inventario[RONDA.entrega.item] = 1
	return true
end

function Missao.derrotar(perfil: Perfil): boolean
	if perfil.missoes.vigilia ~= "EmCurso" then
		return false
	end
	perfil.missoes.bandidos += 1
	if perfil.missoes.bandidos >= RONDA.alvo then
		perfil.missoes.vigilia = "ParaEntregar"
	end
	Travessias.adicionarXP(perfil.progresso, RONDA.vitoria.xp)
	perfil.saldos.moedas += RONDA.vitoria.moedas
	return true
end

-- Vitória que não conta para a ronda: sempre rende experiência e moedas.
-- Antes de entregar a ronda, gente armada vale a mesma experiência dos bandidos dela.
-- "temido" é o inimigo raro: mesmo lugar, prêmio multiplicado.
function Missao.vencer(perfil: Perfil, inimigo: string, sortear: () -> number, temido: boolean?)
	local ficha = Catalogo.inimigos[inimigo]
	local patrulha = perfil.missoes.vigilia == "Concluida"
	local xp = if patrulha or ficha.bicho then ficha.xp else math.min(ficha.xp, RONDA.vitoria.xp)
	Travessias.adicionarXP(perfil.progresso, xp * (if temido then Catalogo.temido.xp else 1))
	if ficha.moedas then
		local menor, maior = ficha.moedas[1], ficha.moedas[2]
		perfil.saldos.moedas += (menor + math.floor(sortear() * (maior - menor + 1))) * (if temido then Catalogo.temido.moedas else 1)
	end
	if not patrulha then return end
	if inimigo == "guarda" then Missao.derrotarGuarda(perfil) end
	if inimigo == "chefe" then Missao.derrotarChefe(perfil) end
end

-- PEDIDOS DO VIGIA: depois da primeira missão há sempre um em curso. Cumprido, paga na hora e dá lugar a outro.
local REGRA = Catalogo.regraDosPedidos
-- Cresce com o custo do nível, para valer a pena do começo ao fim.
function Missao.premioDoPedido(perfil: Perfil): (number, number)
	local regra = Catalogo.pedido(perfil.pedido.id)
	if not regra then return 0, 0 end
	local nivel = perfil.progresso.nivel
	local inicio, fim = Travessias.limitesXP(nivel)
	return math.round(regra.valor * (50 + 0.3 * (fim - inicio)) / 5) * 5, math.round(regra.valor * (15 + math.min(nivel, 100)))
end

local function trocar(perfil: Perfil, agora: number, sortear: () -> number)
	local atual, serve = perfil.pedido, {}
	for _, p in Catalogo.pedidos do
		if p.id == atual.id or p.id == atual.anterior or perfil.progresso.nivel < p.nivel
			or (p.espera and (perfil.esperas[p.espera] or 0) > agora) then continue end
		table.insert(serve, p)
	end
	local novo = serve[1 + math.floor(sortear() * #serve)] or Catalogo.pedidos[1]
	atual.anterior, atual.id, atual.feitos = atual.id, novo.id, 0
end

function Missao.garantirPedido(perfil: Perfil, agora: number, sortear: () -> number)
	if perfil.missoes.vigilia == "Concluida" and perfil.classe and not perfil.pedido.id then trocar(perfil, agora, sortear) end
end

-- Troca pedida em conversa com o vigia.
function Missao.trocarPedido(perfil: Perfil, agora: number, sortear: () -> number): boolean
	if not perfil.pedido.id or (perfil.esperas.TrocarPedido or 0) > agora then return false end
	perfil.esperas.TrocarPedido = agora + REGRA.troca
	trocar(perfil, agora, sortear)
	return true
end

-- Soma um feito. Devolve o que foi pago quando o pedido se completa.
export type Pago = { titulo: string, xp: number, moedas: number, arma: string? }
function Missao.contarPedido(perfil: Perfil, feito: string, agora: number, sortear: () -> number): Pago?
	local atual = perfil.pedido
	local regra = Catalogo.pedido(atual.id)
	if not regra or regra.id ~= feito then return nil end
	atual.feitos += 1
	if atual.feitos < regra.alvo then return nil end
	local xp, moedas = Missao.premioDoPedido(perfil)
	local pago: Pago = { titulo = regra.titulo, xp = xp, moedas = moedas }
	Travessias.adicionarXP(perfil.progresso, xp)
	perfil.saldos.moedas += moedas
	atual.cumpridos += 1
	local classe = Catalogo.classe(perfil.classe)
	if classe and atual.cumpridos % REGRA.bonus == 0 then
		local id = Catalogo.armasRaras[classe.arma]
		perfil.inventario[id] = (perfil.inventario[id] or 0) + 1
		pago.arma = id
	end
	trocar(perfil, agora, sortear)
	return pago
end

-- SEGUNDA MISSÃO: vencer os guardas, recolher a carga e voltar.
function Missao.aceitarCarga(perfil: Perfil): boolean
	local missoes = perfil.missoes
	if missoes.vigilia ~= "Concluida" or missoes.carga ~= "Disponivel" or perfil.progresso.nivel < CARGA.nivel then
		return false
	end
	missoes.carga = "EmCurso"
	missoes.guardas = 0
	return true
end

function Missao.derrotarGuarda(perfil: Perfil): boolean
	local missoes = perfil.missoes
	if missoes.carga ~= "EmCurso" then return false end
	missoes.guardas += 1
	if missoes.guardas >= CARGA.alvo then missoes.carga = "ParaRecolher" end
	return true
end

function Missao.recolherCarga(perfil: Perfil): boolean
	if perfil.missoes.carga ~= "ParaRecolher" then return false end
	perfil.missoes.carga = "ParaEntregar"
	return true
end

function Missao.entregarCarga(perfil: Perfil): boolean
	if perfil.missoes.carga ~= "ParaEntregar" then return false end
	perfil.missoes.carga = "Concluida"
	Travessias.adicionarXP(perfil.progresso, CARGA.entrega.xp)
	perfil.saldos.moedas += CARGA.entrega.moedas
	perfil.inventario[CARGA.entrega.item] = 1
	return true
end

-- TERCEIRA MISSÃO: vencer o chefe. A luta e o baú também valem fora da missão.
function Missao.aceitarChefe(perfil: Perfil): boolean
	local missoes = perfil.missoes
	if missoes.carga ~= "Concluida" or missoes.chefe ~= "Disponivel" or perfil.progresso.nivel < CHEFE.nivel then
		return false
	end
	missoes.chefe = "EmCurso"
	return true
end

function Missao.derrotarChefe(perfil: Perfil)
	perfil.chefe.baus += 1
	if perfil.missoes.chefe == "EmCurso" then perfil.missoes.chefe = "ParaEntregar" end
end

function Missao.entregarChefe(perfil: Perfil): boolean
	if perfil.missoes.chefe ~= "ParaEntregar" then return false end
	perfil.missoes.chefe = "Concluida"
	Travessias.adicionarXP(perfil.progresso, CHEFE.entrega.xp)
	perfil.saldos.moedas += CHEFE.entrega.moedas
	return true
end

-- Abre um baú ganho. "sortear" devolve um número de 0 até 1, sem incluir o 1.
export type Premio = { moedas: number, item: string?, raridade: string?, repetido: number?, total: number? }
function Missao.abrirBau(perfil: Perfil, sortear: () -> number): Premio?
	local conta = perfil.chefe
	if conta.baus < 1 then return nil end
	conta.baus -= 1
	conta.abertos += 1

	local faixa = nil
	local sorte = sortear()
	for _, f in BAU.sorteio do
		if sorte < f.chance then
			faixa = f
			break
		end
		sorte -= f.chance
	end
	local epico, comum = BAU.sorteio[1], BAU.sorteio[#BAU.sorteio]
	if conta.semEpico + 1 >= BAU.garantia then
		faixa = epico
	elseif not faixa and conta.abertos == 1 then
		faixa = comum
	end
	conta.semEpico = if faixa == epico then 0 else conta.semEpico + 1

	local menor, maior = BAU.moedas[1], BAU.moedas[2]
	local premio: Premio = { moedas = menor + math.floor(sortear() * (maior - menor + 1)) }
	if faixa then
		local id = faixa.itens[1 + math.floor(sortear() * #faixa.itens)]
		premio.item, premio.raridade = id, faixa.raridade
		local tem = perfil.inventario[id] or 0
		if tem > 0 and Catalogo.itens[id].espaco ~= "arma" then
			premio.repetido = faixa.repetido
		else
			perfil.inventario[id] = tem + 1
			premio.total = tem + 1
		end
	end
	perfil.saldos.moedas += premio.moedas + (premio.repetido or 0)
	return premio
end

-- Tipo de um baú escondido novo: posição em Catalogo.baus.escondidos.tipos.
local ESCONDIDOS = Catalogo.baus.escondidos.tipos
function Missao.tipoDeEscondido(sortear: () -> number): number
	local sorte = sortear()
	for n, tipo in ESCONDIDOS do
		if sorte < tipo.chance then return n end
		sorte -= tipo.chance
	end
	return 1
end

-- Trocar de servidor não pode render mais baús do que um servidor só esconde.
-- Devolve quantos segundos faltam, ou zero quando a vez foi usada agora.
function Missao.vezDoEscondido(perfil: Perfil, agora: number): number
	local regra = Catalogo.baus.escondidos
	local cedo = math.huge
	for n = 1, regra.maximo do
		local resta = (perfil.esperas["Escondido" .. n] or 0) - agora
		if resta <= 0 then
			perfil.esperas["Escondido" .. n] = agora + regra.espera * regra.maximo
			return 0
		end
		cedo = math.min(cedo, resta)
	end
	return cedo
end

-- Tira moedas sem deixar a bolsa negativa. Devolve quanto saiu.
function Missao.cobrar(perfil: Perfil, moedas: number): number
	if moedas ~= moedas or moedas <= 0 then return 0 end
	local saida = math.min(perfil.saldos.moedas, math.floor(moedas))
	perfil.saldos.moedas -= saida
	return saida
end

-- Prêmio de um baú escondido. Quem chama garante que cada baú só abre uma vez.
function Missao.abrirEscondido(perfil: Perfil, tipo: number, sortear: () -> number): Premio?
	local regra = ESCONDIDOS[tipo]
	if not regra or not perfil.armaInicial then return nil end
	local menor, maior = regra.moedas[1], regra.moedas[2]
	local premio: Premio = { moedas = menor + math.floor(sortear() * (maior - menor + 1)) }
	if sortear() < regra.item then
		local id = regra.itens[1 + math.floor(sortear() * #regra.itens)]
		local total = (perfil.inventario[id] or 0) + 1
		perfil.inventario[id] = total
		premio.item, premio.raridade, premio.total = id, regra.raridade, total
	end
	perfil.saldos.moedas += premio.moedas
	return premio
end

-- Arma que cai de um inimigo vencido, ou nil. Usa o mesmo tipo de sorteio do baú.
local SAQUES = Catalogo.saques
function Missao.sortearSaque(perfil: Perfil, inimigo: string, sortear: () -> number, temido: boolean?): string?
	local chance = SAQUES.chance[inimigo]
	if not chance or not perfil.armaInicial then return nil end
	if not temido and sortear() >= chance and perfil.semSaque + 1 < SAQUES.garantia then
		perfil.semSaque += 1
		return nil
	end
	perfil.semSaque = 0
	local arma = perfil.equipamentos.arma and Catalogo.itens[perfil.equipamentos.arma]
	local tipo = if arma and SAQUES.itens[arma.tipo] then arma.tipo else "Espada"
	if sortear() >= SAQUES.preferida then
		local outros = {}
		for _, outro in SAQUES.ordem do
			if outro ~= tipo then table.insert(outros, outro) end
		end
		tipo = outros[math.min(#outros, 1 + math.floor(sortear() * #outros))]
	end
	local id = SAQUES.itens[tipo]
	perfil.inventario[id] = (perfil.inventario[id] or 0) + 1
	return id
end

-- Quantas cópias podem sair da bolsa. A arma em uso fica.
function Missao.livres(perfil: Perfil, id: string): number
	return math.max(0, (perfil.inventario[id] or 0) - (if perfil.equipamentos.arma == id then 1 else 0))
end

local function tirar(perfil: Perfil, id: string)
	local resta = (perfil.inventario[id] or 0) - 1
	perfil.inventario[id] = if resta > 0 then resta else nil
end

-- Vende uma cópia repetida. A última de cada arma nunca é vendida.
function Missao.vender(perfil: Perfil, id: string): boolean
	local item = Catalogo.itens[id]
	local valor = item and item.espaco == "arma" and Catalogo.venda[item.raridade]
	if not valor or (perfil.inventario[id] or 0) < 2 then return false end
	tirar(perfil, id)
	perfil.saldos.moedas += valor
	return true
end

-- Junta as armas escolhidas. Devolve a peça nova, ou nil e o motivo, sem gastar nada.
function Missao.juntar(perfil: Perfil, ids: { string }): (string?, string?)
	local forja = Catalogo.forja
	if #ids ~= forja.quantas then return nil, "Escolha" end
	local primeira = Catalogo.itens[ids[1]]
	if not primeira or primeira.espaco ~= "arma" then return nil, "Escolha" end
	local receita = forja.receitas[primeira.raridade]
	local resultados = forja.resultados[primeira.tipo]
	local nova = receita and resultados and resultados[receita.para]
	if not nova then return nil, "Escolha" end
	local pedidas: { [string]: number } = {}
	for _, id in ids do
		local item = Catalogo.itens[id]
		if not item or item.tipo ~= primeira.tipo or item.raridade ~= primeira.raridade then return nil, "Escolha" end
		pedidas[id] = (pedidas[id] or 0) + 1
	end
	for id, quantas in pedidas do
		if Missao.livres(perfil, id) < quantas then return nil, "Escolha" end
	end
	if perfil.saldos.moedas < receita.moedas then return nil, "Moedas" end
	perfil.saldos.moedas -= receita.moedas
	for _, id in ids do tirar(perfil, id) end
	perfil.inventario[nova] = (perfil.inventario[nova] or 0) + 1
	return nova, nil
end

-- Peças de armadura: tudo o que tem defesa no catálogo.
function Missao.equipar(perfil: Perfil, id: string, equipar: boolean): boolean
	local item = Catalogo.itens[id]
	if not item or not item.defesa or (perfil.inventario[id] or 0) < 1 then
		return false
	end
	if (perfil.equipamentos[item.espaco] == id) == equipar then
		return false
	end
	perfil.equipamentos[item.espaco] = if equipar then id else nil
	return true
end

function Missao.estaComBotas(perfil: Perfil): boolean
	return perfil.equipamentos.Botas == Missao.BOTAS
end

function Missao.defesa(perfil: Perfil): number
	local total = 0
	for _, id in perfil.equipamentos do
		local item = id and Catalogo.itens[id]
		if item and item.defesa then total += item.defesa end
	end
	return total
end

return Missao
