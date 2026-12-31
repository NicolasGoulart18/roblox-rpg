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
export type Premio = { moedas: number, item: string?, raridade: string?, repetido: number? }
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
		if (perfil.inventario[id] or 0) > 0 then
			premio.repetido = faixa.repetido
		else
			perfil.inventario[id] = 1
		end
	end
	perfil.saldos.moedas += premio.moedas + (premio.repetido or 0)
	return premio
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
