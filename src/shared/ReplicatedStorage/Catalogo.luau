-- Configuração experimental V0.2. O servidor mantém sua própria cópia.
local C = {
	porNivel = { atributos = 3, habilidades = 1 },
	-- Cada tipo de inimigo. A força multiplica o dano dos golpes. O XP vale depois da primeira missão.
	-- Retorno: segundos até outro ocupar o lugar.
	inimigos = {
		bandido = { nome = "Bandido", nivel = 1, vida = 30, forca = 1, xp = 45, retorno = 9 },
		guarda = { nome = "Guarda", nivel = 5, vida = 70, forca = 1.6, xp = 70, retorno = 25 },
		chefe = { nome = "Chefe dos bandidos", nivel = 10, vida = 260, forca = 1.9, xp = 200, retorno = 60, participacao = 0.1 },
		-- Bichos da mata. Dão pouco XP desde o começo, não contam para a missão e não largam moedas nem armas.
		-- "passeio" é o passo sem alvo e "corrida", o passo atrás do jogador.
		slime = { nome = "Slime", nivel = 1, vida = 22, forca = 1, xp = 6, retorno = 45, passeio = 4, bicho = { corrida = 10 } },
		lobo = { nome = "Lobo", nivel = 2, vida = 34, forca = 1, xp = 12, retorno = 60, passeio = 6, bicho = { corrida = 18 } },
		-- Dono de casa, só contra quem ele flagrou. Não morre, não dá XP e não larga nada.
		morador = { nome = "Dono da casa", nivel = 2, vida = 40, forca = 0.8, xp = 0, retorno = 0 },
	},
	-- Baú do chefe, um por vitória. As chances somam 0,62; no resto das vezes vêm só moedas.
	-- A primeira vitória sempre dá item, e a de número "garantia" sem épico dá um épico.
	-- "repetido" é quanto vale em moedas a peça de armadura que o jogador já tem. Arma repetida fica na bolsa.
	baus = {
		chefe = {
			moedas = { 15, 30 }, garantia = 60,
			sorteio = {
				{ raridade = "Épico", chance = 0.02, repetido = 200, itens = { "machado_chefe" } },
				{ raridade = "Raro", chance = 0.1, repetido = 60, itens = { "espada_saque", "arco_saque" } },
				{ raridade = "Comum", chance = 0.5, repetido = 20, itens = { "elmo_remendado", "calcas_couro" } },
			},
		},
		-- Baús escondidos no mapa. Um novo a cada "espera" segundos, até "maximo" fechados ao mesmo tempo.
		-- O primeiro jogador que abrir leva. "chance" sorteia o tipo e "item", a arma junto com as moedas.
		escondidos = {
			primeiro = 20, espera = 300, maximo = 3,
			tipos = {
				{ nome = "Bronze", chance = 0.8, moedas = { 10, 25 }, item = 0.06, raridade = "Comum", itens = { "sabre_bandido", "arco_caca" } },
				{ nome = "Prata", chance = 0.17, moedas = { 25, 45 }, item = 0.25, raridade = "Comum", itens = { "sabre_bandido", "arco_caca" } },
				{ nome = "Ouro", chance = 0.03, moedas = { 60, 100 }, item = 1, raridade = "Raro", itens = { "espada_saque", "arco_saque" } },
			},
		},
	},
	-- Armas que caem na luta. A cada "garantia" vitórias sem arma, a próxima vem certa.
	-- "preferida" é a chance de vir do tipo que o jogador está usando.
	saques = {
		chance = { bandido = 0.2, guarda = 0.4 }, garantia = 8, preferida = 0.65,
		itens = { Espada = "sabre_bandido", Arco = "arco_caca" },
	},
	-- O ferreiro junta três armas do mesmo tipo e raridade em uma da raridade seguinte.
	-- "duracao" é o tempo da cena, em segundos: ele atende uma pessoa por vez.
	forja = {
		quantas = 3, duracao = 8,
		receitas = { Comum = { para = "Raro", moedas = 30 }, Raro = { para = "Épico", moedas = 120 } },
		resultados = {
			Espada = { Raro = "espada_dobrada", ["Épico"] = "lamina_mestre" },
			Arco = { Raro = "arco_reforcado", ["Épico"] = "arco_mestre" },
		},
	},
	-- Quanto o jogador recebe por uma arma repetida.
	venda = { Comum = 20, Raro = 60, ["Épico"] = 200 },
	-- O que se usa nos lugares do mapa. Esperas em segundos, contadas por jogador.
	-- Dormir dá fôlego extra por segundo durante "dura".
	lugares = {
		comer = { espera = 45 },
		dormir = { dura = 300, folego = 6 },
		bigorna = { golpes = 3, moedas = 4, espera = 300 },
		bau = { moedas = { 5, 15 }, espera = 600 },
		-- Quem acende a chama do farol recebe do faroleiro. "dura" é quanto ela brilha para o mapa todo.
		farol = { moedas = 6, dura = 300 },
		-- Fonte do santuário: cura e dá "dano" por cento a mais por "dura". Só volta a servir quando a bênção acaba.
		fonte = { dano = 10, dura = 300 },
		-- Pesca no quebra-mar. "demora" é o tempo até a fisgada; "janela", quanto dura a chance de puxar;
		-- depois de "cardume" peixes, a vara descansa por "espera".
		pesca = {
			demora = { 3, 7 }, janela = 1.6, cardume = 3, espera = 300,
			peixes = {
				{ nome = "Sardinha", chance = 0.6, moedas = 2 },
				{ nome = "Robalo", chance = 0.32, moedas = 4 },
				{ nome = "Peixe dourado", chance = 0.08, moedas = 15 },
			},
		},
		-- Gavetas das casas com dono. "vazia" é a chance de não ter nada; "tempo", quanto leva para revirar;
		-- "testemunha", por quanto tempo depois o dono ainda flagra; "raiva", quanto ele fica sem falar.
		gaveta = { vazia = 0.3, moedas = { 1, 5 }, espera = 600, tempo = 0.9, testemunha = 3, raiva = 300 },
	},
	-- Quanto cada missão pede e paga. O servidor entrega; o cliente só mostra.
	missoes = {
		vigilia = { titulo = "Bandidos da costa", alvo = 3, vitoria = { xp = 20, moedas = 5 }, entrega = { xp = 140, moedas = 15, item = "botas_couro" } },
		-- Só abre depois da primeira e no nível pedido. Cada guarda vencido paga o XP dele.
		carga = { titulo = "A carga roubada", nivel = 5, alvo = 2, entrega = { xp = 160, moedas = 40, item = "colete_couro" } },
		chefe = { titulo = "O chefe dos bandidos", nivel = 10, alvo = 1, entrega = { xp = 300, moedas = 100 } },
	},
	-- Corrida do jogador. O teto vale para a soma de tudo: pontos, habilidades e o que vier depois.
	corrida = { base = 20, teto = 24 },
	atributos = {
		{ "Vitalidade", "+8 de vida máxima", "Vida", 8 },
		{ "Força", "+5% de dano", "DanoExtra", 5 },
		{ "Defesa", "−1 de dano recebido", "Armadura", 1, 11 },
		{ "Destreza", "+2% de crítico", "CriticoExtra", 2, 36 },
		{ "Resistência", "+5 de fôlego máximo", "FolegoExtra", 5 },
		{ "Inteligência", "+1 de fôlego por segundo", "RegenExtra", 1 },
		{ "Agilidade", "+0,25 de velocidade", "Passo", 0.25, 8 },
	},
	ramos = { "Guerreiro", "Guardião", "Explorador" },
	habilidades = {},
	-- Status de partida de cada tipo de arma: raridade Inicial, nível 1.
	-- Velocidade em golpes por segundo. Fôlego gasto por golpe comum.
	armas = {
		Espada = { dano = 5, velocidade = 1.7, alcance = 5.55, folego = 12 },
		Arco = { dano = 6, velocidade = 1.1, alcance = 28, folego = 12 },
		Machado = { dano = 8, velocidade = 1.1, alcance = 5.55, folego = 16 },
	},
	-- Quanto a raridade multiplica os status de partida.
	raridades = {
		Inicial = { dano = 1, velocidade = 1 },
		Comum = { dano = 1.2, velocidade = 1 },
		Raro = { dano = 1.5, velocidade = 1.05 },
		["Épico"] = { dano = 2, velocidade = 1.1 },
	},
	-- Cada nível da arma acima do primeiro soma esta fração do dano de partida.
	danoPorNivel = 0.1,
	-- Peças que o jogador pode ter. O tipo define golpes e animação; a peça, nome e aparência.
	itens = {
		espada_enferrujada = { nome = "Espada enferrujada", espaco = "arma", tipo = "Espada", raridade = "Inicial", nivel = 1, texto = "Gasta, mas ainda firme de perto.", ordem = 1 },
		arco_madeira = { nome = "Arco de madeira", espaco = "arma", tipo = "Arco", raridade = "Inicial", nivel = 1, texto = "Simples e leve. Acerta de longe.", ordem = 2 },
		escudo_velho = { nome = "Escudo velho", espaco = "escudo", tipo = "Escudo", raridade = "Inicial", bloqueio = 0.88, texto = "Lascado, mas segura o golpe.", ordem = 3 },
		botas_couro = { nome = "Botas de couro", espaco = "Botas", tipo = "Botas", raridade = "Comum", defesa = 4, texto = "Couro bom para estrada longa.", ordem = 4 },
		colete_couro = { nome = "Colete de couro", espaco = "Peitoral", tipo = "Colete", raridade = "Comum", defesa = 5, texto = "Tiras grossas, costura dobrada.", ordem = 5 },
		elmo_remendado = { nome = "Elmo remendado", espaco = "Capacete", tipo = "Elmo", raridade = "Comum", defesa = 3, texto = "Já salvou mais de uma cabeça.", ordem = 6 },
		calcas_couro = { nome = "Calças de couro", espaco = "Calças", tipo = "Calças", raridade = "Comum", defesa = 3, texto = "Joelhos firmes, faixas apertadas.", ordem = 7 },
		espada_saque = { nome = "Espada do saque", espaco = "arma", tipo = "Espada", raridade = "Raro", nivel = 5, texto = "Roubada de alguém importante.", ordem = 8 },
		arco_saque = { nome = "Arco do saque", espaco = "arma", tipo = "Arco", raridade = "Raro", nivel = 5, texto = "Madeira escura, ponta de aço.", ordem = 9 },
		machado_chefe = { nome = "Machado do chefe", espaco = "arma", tipo = "Machado", raridade = "Épico", nivel = 5, texto = "O dono anterior não vai pedir de volta.", ordem = 10 },
		-- Ainda sem origem no jogo: as três primeiras esperam as lojas e as outras, chefes futuros.
		espada_ferreiro = { nome = "Espada do ferreiro", espaco = "arma", tipo = "Espada", raridade = "Comum", nivel = 3, texto = "Aço honesto, sem enfeite.", ordem = 11 },
		alfanje_porto = { nome = "Alfanje do porto", espaco = "arma", tipo = "Espada", raridade = "Comum", nivel = 8, texto = "Feito para cortar corda e confusão.", ordem = 12 },
		espada_cavaleiro = { nome = "Espada do cavaleiro", espaco = "arma", tipo = "Espada", raridade = "Raro", nivel = 12, texto = "Longa, leve e bem cuidada.", ordem = 13 },
		lamina_mare = { nome = "Lâmina da maré", espaco = "arma", tipo = "Espada", raridade = "Épico", nivel = 15, texto = "Cada golpe soa como onda na pedra.", ordem = 14 },
		martelo_bronze = { nome = "Martelo de bronze", espaco = "arma", tipo = "Machado", raridade = "Épico", nivel = 20, texto = "Um golpe costuma bastar.", ordem = 15 },
		montante_brasas = { nome = "Montante das brasas", espaco = "arma", tipo = "Machado", raridade = "Épico", nivel = 25, texto = "Pesado, e nunca esfria.", ordem = 16 },
		-- Caem dos bandidos.
		sabre_bandido = { nome = "Sabre de bandido", espaco = "arma", tipo = "Espada", raridade = "Comum", nivel = 2, texto = "Torto, mas corta.", ordem = 17 },
		arco_caca = { nome = "Arco de caça", espaco = "arma", tipo = "Arco", raridade = "Comum", nivel = 2, texto = "Já errou muito coelho.", ordem = 18 },
		-- Só saem da forja.
		espada_dobrada = { nome = "Espada de aço dobrado", espaco = "arma", tipo = "Espada", raridade = "Raro", nivel = 5, texto = "Três lâminas viraram uma.", ordem = 19 },
		arco_reforcado = { nome = "Arco reforçado", espaco = "arma", tipo = "Arco", raridade = "Raro", nivel = 5, texto = "Mais firme a cada emenda.", ordem = 20 },
		lamina_mestre = { nome = "Lâmina do mestre", espaco = "arma", tipo = "Espada", raridade = "Épico", nivel = 8, texto = "O melhor trabalho do ferreiro.", ordem = 21 },
		arco_mestre = { nome = "Arco do mestre", espaco = "arma", tipo = "Arco", raridade = "Épico", nivel = 8, texto = "Canta quando a corda solta.", ordem = 22 },
	},
	-- O que cada carta entrega na primeira entrada.
	iniciais = {
		Espada = { arma = "espada_enferrujada", escudo = "escudo_velho" },
		Arco = { arma = "arco_madeira" },
	},
}

-- Status finais de uma arma. Uma arma nova só precisa de tipo, raridade e nível.
function C.calcular(tipo, raridade, nivel)
	local base, fator = C.armas[tipo], C.raridades[raridade]
	if not base or not fator then return nil end
	return {
		dano = math.round(base.dano * (1 + C.danoPorNivel * (nivel - 1)) * fator.dano * 10) / 10,
		velocidade = math.round(base.velocidade * fator.velocidade * 100) / 100,
		alcance = base.alcance,
		folego = base.folego,
	}
end

function C.status(id)
	local item = C.itens[id]
	return if item and item.espaco == "arma" then C.calcular(item.tipo, item.raridade, item.nivel) else nil
end

-- Número com vírgula, como o jogador lê.
function C.numero(valor)
	return (string.gsub(tostring(math.round(valor * 10) / 10), "%.", ","))
end

local function no(ramo, id, nome, descricao, anterior, efeito, valor)
	table.insert(C.habilidades, {
		ramo = ramo, id = id, nome = nome, descricao = descricao,
		anterior = anterior, custo = 1, efeito = efeito, valor = valor,
	})
end

no(1, "g1", "Fio afiado", "+15% de dano em cada golpe.", nil, "DanoExtra", 15)
no(1, "g2", "Precisão", "+8% de chance de crítico.", "g1", "CriticoExtra", 8)
no(1, "g3", "Ritmo", "+4 de fôlego por segundo.", "g2", "RegenExtra", 4)
no(1, "g4", "Aço real", "+30% de dano em cada golpe.", "g3", "DanoExtra", 30)
no(2, "d1", "Couraça", "Reduz o dano recebido em 2.", nil, "Armadura", 2)
no(2, "d2", "Bastião", "+20 de vida máxima.", "d1", "Vida", 20)
no(2, "d3", "Aparo", "Reduz em 2 o dano na guarda.", "d2", "BloqueioExtra", 2)
no(2, "d4", "Fortaleza", "+36 de vida máxima.", "d3", "Vida", 36)
no(3, "e1", "Marcha", "+2 de velocidade ao caminhar.", nil, "Passo", 2)
no(3, "e2", "Pulmão", "+20 de fôlego máximo.", "e1", "FolegoExtra", 20)
no(3, "e3", "Reflexo", "+0,08 s de proteção na esquiva.", "e2", "EsquivaExtra", 0.08)
no(3, "e4", "Maré", "+8 de fôlego por segundo.", "e3", "RegenExtra", 8)

return C
