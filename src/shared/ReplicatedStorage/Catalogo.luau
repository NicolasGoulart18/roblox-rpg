-- Configuração experimental V0.2. O servidor mantém sua própria cópia.
local C = {
	porNivel = { atributos = 3, habilidades = 1 },
	xpPatrulha = 45,
	atributos = {
		{ "Vitalidade", "+8 de vida máxima", "Vida", 8 },
		{ "Força", "+1 de dano com espada", "DanoExtra", 1 },
		{ "Defesa", "−1 de dano recebido", "Armadura", 1, 11 },
		{ "Destreza", "+2% de crítico", "CriticoExtra", 2, 36 },
		{ "Resistência", "+5 de fôlego máximo", "FolegoExtra", 5 },
		{ "Inteligência", "+1 de fôlego por segundo", "RegenExtra", 1 },
		{ "Agilidade", "+0,5 de velocidade", "Passo", 0.5, 16 },
	},
	ramos = { "Guerreiro", "Guardião", "Explorador" },
	habilidades = {},
	-- Peças que o jogador pode ter. O tipo define golpes e animação; a peça, nome e aparência.
	itens = {
		espada_enferrujada = { nome = "Espada enferrujada", espaco = "arma", tipo = "Espada", raridade = "Inicial", ordem = 1 },
		arco_madeira = { nome = "Arco de madeira", espaco = "arma", tipo = "Arco", raridade = "Inicial", ordem = 2 },
		escudo_velho = { nome = "Escudo velho", espaco = "escudo", tipo = "Escudo", raridade = "Inicial", ordem = 3 },
		botas_couro = { nome = "Botas de couro", espaco = "Botas", tipo = "Botas", raridade = "Comum", ordem = 4 },
	},
	-- O que cada carta entrega na primeira entrada.
	iniciais = {
		Espada = { arma = "espada_enferrujada", escudo = "escudo_velho" },
		Arco = { arma = "arco_madeira" },
	},
}

local function no(ramo, id, nome, descricao, anterior, efeito, valor)
	table.insert(C.habilidades, {
		ramo = ramo, id = id, nome = nome, descricao = descricao,
		anterior = anterior, custo = 1, efeito = efeito, valor = valor,
	})
end

no(1, "g1", "Fio afiado", "+3 de dano em cada golpe.", nil, "DanoExtra", 3)
no(1, "g2", "Precisão", "+8% de chance de crítico.", "g1", "CriticoExtra", 8)
no(1, "g3", "Ritmo", "+4 de fôlego por segundo.", "g2", "RegenExtra", 4)
no(1, "g4", "Aço real", "+6 de dano com a espada.", "g3", "DanoExtra", 6)
no(2, "d1", "Couraça", "Reduz o dano recebido em 2.", nil, "Armadura", 2)
no(2, "d2", "Bastião", "+20 de vida máxima.", "d1", "Vida", 20)
no(2, "d3", "Aparo", "Reduz em 2 o dano na guarda.", "d2", "BloqueioExtra", 2)
no(2, "d4", "Fortaleza", "+36 de vida máxima.", "d3", "Vida", 36)
no(3, "e1", "Marcha", "+2 de velocidade ao caminhar.", nil, "Passo", 2)
no(3, "e2", "Pulmão", "+20 de fôlego máximo.", "e1", "FolegoExtra", 20)
no(3, "e3", "Reflexo", "+0,08 s de proteção na esquiva.", "e2", "EsquivaExtra", 0.08)
no(3, "e4", "Maré", "+8 de fôlego por segundo.", "e3", "RegenExtra", 8)

return C
