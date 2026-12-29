--!strict
local Travessias = require(script.Parent.Travessias)

local PerfilPersonagem = {}
PerfilPersonagem.VERSAO = 1

export type EstadoMissao = "Disponivel" | "EmCurso" | "ParaEntregar" | "Concluida"

export type Dados = {
	versao: number,
	progresso: { xp: number, nivel: number, liberadas: number, vitorias: { [number]: boolean } },
	atributos: { [string]: number },
	saldos: { moedas: number, diamantes: number },
	inventario: { [string]: number },
	equipamentos: { [string]: string? },
	missoes: { vigilia: EstadoMissao },
}

function PerfilPersonagem.novo(): Dados
	return {
		versao = PerfilPersonagem.VERSAO,
		progresso = Travessias.novo(),
		atributos = {},
		saldos = { moedas = 0, diamantes = 0 },
		inventario = {},
		equipamentos = {},
		missoes = { vigilia = "Disponivel" },
	}
end

return PerfilPersonagem
