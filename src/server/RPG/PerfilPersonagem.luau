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
	classe: string?, -- nada até a escolha das cartas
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

function PerfilPersonagem.escolherClasse(dados: Dados, id: unknown): boolean
	local classe = Catalogo.classe(id)
	if dados.classe or not classe or not PerfilPersonagem.escolherArma(dados, classe.arma) then return false end
	dados.classe = classe.id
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
