--!strict
local Equipamentos = require(script.Parent.Equipamentos)
local Travessias = require(script.Parent.Travessias)

local Missao = {}
Missao.BOTAS = "botas_couro"
Missao.DEFESA_BOTAS = Equipamentos.itens.botas_couro.defesa

export type Perfil = {
	progresso: { xp: number, nivel: number, liberadas: number, vitorias: { [number]: boolean } },
	moedas: number,
	missao: "Disponivel" | "EmCurso" | "ParaEntregar" | "Concluida",
	inventario: { [string]: boolean },
	botasEquipadas: string?,
}

function Missao.novo(): Perfil
	return {
		progresso = Travessias.novo(),
		moedas = 0,
		missao = "Disponivel",
		inventario = {},
		botasEquipadas = nil,
	}
end

function Missao.falar(perfil: Perfil): boolean
	if perfil.missao == "Disponivel" then
		perfil.missao = "EmCurso"
		return true
	end
	if perfil.missao ~= "ParaEntregar" then
		return false
	end
	perfil.missao = "Concluida"
	Travessias.adicionarXP(perfil.progresso, 45)
	perfil.moedas += 15
	perfil.inventario[Missao.BOTAS] = true
	return true
end

function Missao.derrotar(perfil: Perfil): boolean
	if perfil.missao ~= "EmCurso" then
		return false
	end
	perfil.missao = "ParaEntregar"
	Travessias.adicionarXP(perfil.progresso, 10)
	perfil.moedas += 5
	return true
end

function Missao.equipar(perfil: Perfil, id: string, equipar: boolean): boolean
	if id ~= Missao.BOTAS or not perfil.inventario[id] then
		return false
	end
	local destino = if equipar then id else nil
	if perfil.botasEquipadas == destino then
		return false
	end
	perfil.botasEquipadas = destino
	return true
end

function Missao.defesa(perfil: Perfil): number
	return if perfil.botasEquipadas == Missao.BOTAS then Missao.DEFESA_BOTAS else 0
end

return Missao
