--!strict
local Equipamentos = require(script.Parent.Equipamentos)
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)
local Travessias = require(script.Parent.Travessias)

local Missao = {}
Missao.BOTAS = "botas_couro"
Missao.DEFESA_BOTAS = Equipamentos.itens.botas_couro.defesa
local SLOT_BOTAS = Equipamentos.itens.botas_couro.slot

export type Perfil = PerfilPersonagem.Dados

function Missao.novo(): Perfil
	return PerfilPersonagem.novo()
end

function Missao.falar(perfil: Perfil): boolean
	if perfil.missoes.vigilia == "Disponivel" then
		perfil.missoes.vigilia = "EmCurso"
		return true
	end
	if perfil.missoes.vigilia ~= "ParaEntregar" then
		return false
	end
	perfil.missoes.vigilia = "Concluida"
	Travessias.adicionarXP(perfil.progresso, 45)
	perfil.saldos.moedas += 15
	perfil.inventario[Missao.BOTAS] = 1
	return true
end

function Missao.derrotar(perfil: Perfil): boolean
	if perfil.missoes.vigilia ~= "EmCurso" then
		return false
	end
	perfil.missoes.vigilia = "ParaEntregar"
	Travessias.adicionarXP(perfil.progresso, 10)
	perfil.saldos.moedas += 5
	return true
end

function Missao.equipar(perfil: Perfil, id: string, equipar: boolean): boolean
	if id ~= Missao.BOTAS or (perfil.inventario[id] or 0) < 1 then
		return false
	end
	local destino = if equipar then id else nil
	if perfil.equipamentos[SLOT_BOTAS] == destino then
		return false
	end
	perfil.equipamentos[SLOT_BOTAS] = destino
	return true
end

function Missao.estaComBotas(perfil: Perfil): boolean
	return perfil.equipamentos[SLOT_BOTAS] == Missao.BOTAS
end

function Missao.defesa(perfil: Perfil): number
	return if Missao.estaComBotas(perfil) then Missao.DEFESA_BOTAS else 0
end

return Missao
