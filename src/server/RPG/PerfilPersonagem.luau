--!strict
local Travessias = require(script.Parent.Travessias)

local PerfilPersonagem = {}
PerfilPersonagem.VERSAO = 2

export type EstadoMissao = "Disponivel" | "EmCurso" | "ParaEntregar" | "Concluida"

export type Dados = {
	versao: number,
	progresso: { xp: number, nivel: number, liberadas: number, vitorias: { [number]: boolean } },
	atributos: { [string]: number },
	habilidades: { [string]: boolean },
	pontos: { atributos: number, habilidades: number, nivelCreditado: number },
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
		habilidades = {},
		pontos = { atributos = 0, habilidades = 0, nivelCreditado = 1 },
		saldos = { moedas = 0, diamantes = 0 },
		inventario = { Espada = 1, Adaga = 1, Machado = 1, Arco = 1, Escudo = 1 },
		equipamentos = { arma = "Espada" },
		missoes = { vigilia = "Disponivel" },
	}
end

return PerfilPersonagem
