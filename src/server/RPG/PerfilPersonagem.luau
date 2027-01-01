--!strict
local Travessias = require(script.Parent.Travessias)
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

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
	raca: string?, -- nada até o primeiro giro
	giros: number,
	redefinicoes: number, -- quantas vezes ainda pode refazer a árvore
	aparencia: { [string]: string }, -- uma opção de cada lista de Catalogo.aparencia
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
		giros = Catalogo.giros,
		redefinicoes = Catalogo.redefinicoes,
		aparencia = Catalogo.aparenciaInicial(),
	}
end

-- Escolha única das cartas. Entrega as peças iniciais, já equipadas.
function PerfilPersonagem.escolherArma(dados: Dados, tipo: unknown): boolean
	if dados.armaInicial or typeof(tipo) ~= "string" then return false end
	local pecas = Catalogo.iniciais[tipo]
	if not pecas then return false end
	dados.armaInicial = tipo
	for espaco, id in pecas do
		dados.inventario[id] = 1
		dados.equipamentos[espaco] = id
	end
	return true
end

return PerfilPersonagem
