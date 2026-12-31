--!strict
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)
local Travessias = require(script.Parent.Travessias)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Missao = {}
Missao.BOTAS = "botas_couro"
local RONDA = Catalogo.missoes.vigilia
local CARGA = Catalogo.missoes.carga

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
