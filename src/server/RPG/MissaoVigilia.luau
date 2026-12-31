--!strict
local Equipamentos = require(script.Parent.Equipamentos)
local PerfilPersonagem = require(script.Parent.PerfilPersonagem)
local Travessias = require(script.Parent.Travessias)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Missao = {}
Missao.BOTAS = "botas_couro"
Missao.DEFESA_BOTAS = Equipamentos.itens.botas_couro.defesa
local RONDA = Catalogo.missoes.vigilia
local SLOT_BOTAS = Equipamentos.itens.botas_couro.slot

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
