-- Configuração experimental V0.2. O servidor mantém sua própria cópia.
local C = {
	-- Pontos de cada nível até "rapido". Dali em diante os níveis se alternam: um dá atributo, o outro habilidade.
	porNivel = { atributos = 3, habilidades = 1, rapido = 30 },
	-- Prêmio extra de alguns níveis, pago uma vez. "arma" entrega a peça rara da classe.
	premios = {
		[5] = { moedas = 60 },
		[10] = { moedas = 80, giros = 1 },
		[15] = { moedas = 100, arma = true },
		[20] = { moedas = 150, giros = 1 },
		[25] = { moedas = 200, redefinicoes = 1 },
	},
	armasRaras = { Espada = "espada_saque", Arco = "arco_saque", Cajado = "cajado_saque" },
	-- Pedidos do vigia: um atrás do outro, sempre diferente do anterior. "valor" pesa o prêmio, que cresce com o nível.
	-- "espera" nomeia o descanso do lugar: enquanto ele corre, o pedido não sai.
	pedidos = {
		{ id = "bandido", titulo = "Estrada limpa", texto = "Vença bandidos na costa.", alvo = 4, nivel = 1, valor = 1 },
		{ id = "slime", titulo = "Gosma na trilha", texto = "Vença slimes na mata.", alvo = 3, nivel = 1, valor = 0.9 },
		{ id = "lobo", titulo = "Uivos na mata", texto = "Vença lobos na mata.", alvo = 3, nivel = 2, valor = 1 },
		{ id = "especial", titulo = "Mostre sua arte", texto = "Derrube inimigos com golpes especiais.", alvo = 3, nivel = 2, valor = 1.1 },
		{ id = "peixe", titulo = "Panela vazia", texto = "Pesque no quebra-mar, perto do cais.", alvo = 2, nivel = 1, valor = 0.8, espera = "Pescar" },
		{ id = "bigorna", titulo = "Braço emprestado", texto = "Ajude o ferreiro na bigorna.", alvo = 1, nivel = 1, valor = 0.6, espera = "Bigorna" },
		{ id = "guarda", titulo = "Guarda baixa", texto = "Vença guardas no acampamento ou no posto.", alvo = 3, nivel = 5, valor = 1.3 },
		{ id = "arqueiro", titulo = "Flechas caladas", texto = "Vença o arqueiro do posto do leste.", alvo = 1, nivel = 6, valor = 1.1 },
		{ id = "chefe", titulo = "Trono vazio", texto = "Vença o chefe na arena.", alvo = 1, nivel = 10, valor = 1.6 },
	},
	-- A cada "bonus" pedidos cumpridos, vem junto uma arma rara. "troca": segundos entre uma troca de pedido e outra.
	regraDosPedidos = { bonus = 5, troca = 30 },
	-- De vez em quando nasce um inimigo temido: maior, mais forte e com prêmio muito melhor.
	temido = { chance = 0.08, vida = 3, forca = 1.35, xp = 4, moedas = 5, escala = 1.16, tipos = { bandido = true, guarda = true, arqueiro = true, lobo = true, slime = true } },
	-- Cada tipo de inimigo. A força multiplica o dano dos golpes. O XP vale depois da primeira missão.
	-- Retorno: segundos até outro ocupar o lugar. Moedas: menor e maior valor de cada vitória.
	inimigos = {
		bandido = { nome = "Bandido", nivel = 1, vida = 30, forca = 1, xp = 45, moedas = { 1, 3 }, retorno = 9 },
		guarda = { nome = "Guarda", nivel = 5, vida = 70, forca = 1.6, xp = 70, moedas = { 3, 5 }, retorno = 25 },
		-- Atira de longe e recua de quem chega perto.
		arqueiro = { nome = "Arqueiro bandido", nivel = 6, vida = 48, forca = 1.5, xp = 75, moedas = { 3, 5 }, retorno = 50 },
		chefe = { nome = "Chefe dos bandidos", nivel = 10, vida = 260, forca = 1.9, xp = 200, moedas = { 10, 15 }, retorno = 60, participacao = 0.1 },
		-- Bichos da mata. Dão pouco XP desde o começo, não contam para a missão e não largam armas.
		-- "passeio" é o passo sem alvo e "corrida", o passo atrás do jogador.
		slime = { nome = "Slime", nivel = 1, vida = 22, forca = 1, xp = 6, moedas = { 1, 1 }, retorno = 45, passeio = 4, bicho = { corrida = 10 } },
		lobo = { nome = "Lobo", nivel = 2, vida = 34, forca = 1, xp = 12, moedas = { 1, 2 }, retorno = 60, passeio = 6, bicho = { corrida = 18 } },
		-- Só nas provas do santuário. Valem o grau, e não XP nem moedas.
		-- As dos níveis 100 em diante são estimativa: serão acertadas quando as outras ilhas existirem.
		guardiao = { nome = "Guardião de pedra", nivel = 30, vida = 130, forca = 2, xp = 0, retorno = 0 },
		guardiao_forte = { nome = "Guardião de pedra", nivel = 100, vida = 420, forca = 3.2, xp = 0, retorno = 0 },
		guardiao_anciao = { nome = "Guardião ancião", nivel = 110, vida = 1300, forca = 3.4, xp = 0, retorno = 0, escala = 1.3 },
		guardiao_mestre = { nome = "Guardião mestre", nivel = 350, vida = 4200, forca = 5, xp = 0, retorno = 0, escala = 1.45 },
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
				{ raridade = "Raro", chance = 0.1, repetido = 60, itens = { "espada_saque", "arco_saque", "cajado_saque" } },
				{ raridade = "Comum", chance = 0.5, repetido = 20, itens = { "elmo_remendado", "calcas_couro" } },
			},
		},
		-- Baús escondidos no mapa. Um novo a cada "espera" segundos, até "maximo" fechados ao mesmo tempo.
		-- O primeiro jogador que abrir leva. "chance" sorteia o tipo e "item", a arma junto com as moedas.
		escondidos = {
			primeiro = 20, espera = 300, maximo = 3,
			tipos = {
				{ nome = "Bronze", chance = 0.8, moedas = { 10, 25 }, item = 0.06, raridade = "Comum", itens = { "sabre_bandido", "arco_caca", "cajado_andarilho" } },
				{ nome = "Prata", chance = 0.17, moedas = { 25, 45 }, item = 0.25, raridade = "Comum", itens = { "sabre_bandido", "arco_caca", "cajado_andarilho" } },
				{ nome = "Ouro", chance = 0.03, moedas = { 60, 100 }, item = 1, raridade = "Raro", itens = { "espada_saque", "arco_saque", "cajado_saque" } },
			},
		},
	},
	-- Armas que caem na luta. A cada "garantia" vitórias sem arma, a próxima vem certa.
	-- "preferida" é a chance de vir do tipo que o jogador está usando.
	saques = {
		chance = { bandido = 0.2, guarda = 0.4, arqueiro = 0.4 }, garantia = 8, preferida = 0.65,
		ordem = { "Espada", "Arco", "Cajado" },
		itens = { Espada = "sabre_bandido", Arco = "arco_caca", Cajado = "cajado_andarilho" },
	},
	-- O ferreiro junta três armas do mesmo tipo e raridade em uma da raridade seguinte.
	-- "duracao" é o tempo da cena, em segundos: ele atende uma pessoa por vez.
	forja = {
		quantas = 3, duracao = 8,
		receitas = { Comum = { para = "Raro", moedas = 30 }, Raro = { para = "Épico", moedas = 120 } },
		resultados = {
			Espada = { Raro = "espada_dobrada", ["Épico"] = "lamina_mestre" },
			Arco = { Raro = "arco_reforcado", ["Épico"] = "arco_mestre" },
			Cajado = { Raro = "cajado_reforcado", ["Épico"] = "cajado_mestre" },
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
		{ "Força", "+5% de dano", "DanoExtra", 5, 40 },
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
	-- "longe" marca as que atiram: pedem mira e ocupam as duas mãos.
	armas = {
		Espada = { dano = 5, velocidade = 1.7, alcance = 5.55, folego = 12 },
		Arco = { dano = 6, velocidade = 1.1, alcance = 28, folego = 12, longe = true },
		Cajado = { dano = 7, velocidade = 0.95, alcance = 25, folego = 13, longe = true },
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
		-- Do mago. Um inicial, um que cai dos bandidos, um de baú e dois da forja.
		cajado_aprendiz = { nome = "Cajado de aprendiz", espaco = "arma", tipo = "Cajado", raridade = "Inicial", nivel = 1, texto = "Um galho, um cristal e boa vontade.", ordem = 23 },
		cajado_andarilho = { nome = "Cajado de andarilho", espaco = "arma", tipo = "Cajado", raridade = "Comum", nivel = 2, texto = "Também serve de bengala.", ordem = 24 },
		cajado_saque = { nome = "Cajado do saque", espaco = "arma", tipo = "Cajado", raridade = "Raro", nivel = 5, texto = "O cristal ainda zumbe.", ordem = 25 },
		cajado_reforcado = { nome = "Cajado reforçado", espaco = "arma", tipo = "Cajado", raridade = "Raro", nivel = 5, texto = "Aço no galho, luz no cristal.", ordem = 26 },
		cajado_mestre = { nome = "Cajado do mestre", espaco = "arma", tipo = "Cajado", raridade = "Épico", nivel = 8, texto = "O ar treme em volta dele.", ordem = 27 },
	},
	-- O que cada carta entrega na primeira entrada.
	iniciais = {
		Espada = { arma = "espada_enferrujada", escudo = "escudo_velho" },
		Arco = { arma = "arco_madeira" },
		Cajado = { arma = "cajado_aprendiz" },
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

-- Arco e cajado: atiram pela mira e não combinam com escudo.
function C.deLonge(tipo)
	local arma = C.armas[tipo or ""]
	return arma ~= nil and arma.longe == true
end

-- Número com vírgula, como o jogador lê.
function C.numero(valor)
	return (string.gsub(tostring(math.round(valor * 10) / 10), "%.", ","))
end

-- Como cada efeito aparece para o jogador. "base" soma ao que veio de pontos e habilidades;
-- "teto" é o limite da soma no servidor.
C.efeitos = {
	Vida = { nome = "Vida máxima", base = 100 },
	Armadura = { nome = "Defesa", atributo = "Defesa" },
	Passo = { nome = "Velocidade", base = C.corrida.base, teto = C.corrida.teto },
	DanoExtra = { nome = "Dano", sinal = "+", sufixo = "%" },
	FolegoExtra = { nome = "Fôlego máximo", base = 100 },
	CriticoExtra = { nome = "Chance de crítico", sufixo = "%", teto = 80 },
	RegenExtra = { nome = "Fôlego por segundo", base = 16 },
	EsquivaExtra = { nome = "Proteção na esquiva", sinal = "+", sufixo = " s" },
	BloqueioExtra = { nome = "Dano barrado na guarda", sinal = "+" },
	PesadoExtra = { nome = "Dano do botão Pesado", sinal = "+", sufixo = "%" },
	RipostaExtra = { nome = "Dano da riposta", sinal = "+", sufixo = "%" },
	CriticoForca = { nome = "Força do crítico", base = 50, sinal = "+", sufixo = "%" },
	ArcoExtra = { nome = "Dano com arco", sinal = "+", sufixo = "%" },
	CuraVitoria = { nome = "Vida por inimigo derrubado", sinal = "+" },
	EsquivaFolego = { nome = "Fôlego poupado na esquiva" },
	GuardaFolego = { nome = "Fôlego poupado na guarda" },
	AparoFolego = { nome = "Fôlego do aparo perfeito", base = 14, sinal = "+" },
}

-- Árvore de habilidades, da esquerda para a direita. Coluna e linha são a posição na tela.
-- Um nó abre quando qualquer vizinho dele já foi aprendido. INICIO vale sempre como aprendido.
-- Os efeitos de Passo e Crítico somam o que falta para o teto depois dos pontos de atributo.
C.INICIO = "inicio"
C.ligacoes = {}
local porId = {}
local vizinhos = { [C.INICIO] = {} }
local function no(ramo, id, coluna, linha, nome, descricao, efeito, valor, icone, custo)
	local h = {
		ramo = ramo, id = id, coluna = coluna, linha = linha, nome = nome, descricao = descricao,
		efeito = efeito, valor = valor, icone = icone, custo = custo or 1,
	}
	table.insert(C.habilidades, h)
	porId[id], vizinhos[id] = h, {}
end
local function ligar(a, ...)
	for _, b in { ... } do
		table.insert(C.ligacoes, { a, b })
		table.insert(vizinhos[a], b)
		table.insert(vizinhos[b], a)
	end
end

no(1, "g1", 1, 1, "Fio afiado", "+8% de dano em cada golpe.", "DanoExtra", 8, "broadsword")
no(1, "g5", 2, 0, "Mão pesada", "+15% de dano nos golpes do botão Pesado.", "PesadoExtra", 15, "Dano")
no(1, "g3", 2, 2, "Ritmo", "+3 de fôlego por segundo.", "RegenExtra", 3, "sword-wound")
no(1, "g6", 3, 1, "Golpe firme", "+8% de dano em cada golpe.", "DanoExtra", 8, "Espada")
no(1, "g2", 4, 0, "Precisão", "+4% de chance de crítico.", "CriticoExtra", 4, "archery-target")
no(1, "g7", 4, 2, "Contra-ataque", "+20% de dano na riposta, o golpe logo depois da defesa. Não vale com arco nem cajado.", "RipostaExtra", 20, "crossed-swords")
no(1, "g8", 5, 1, "Sangue quente", "O golpe que derruba um inimigo devolve 6 de vida.", "CuraVitoria", 6, "Vida")
no(1, "g9", 6, 0, "Olho clínico", "+4% de chance de crítico.", "CriticoExtra", 4, "Crítico")
no(1, "g10", 6, 2, "Fôlego de guerra", "+15 de fôlego máximo.", "FolegoExtra", 15, "Fôlego", 2)
no(1, "g11", 7, 1, "Ponto fraco", "O golpe crítico soma mais 25% de dano.", "CriticoForca", 25, "sword-wound", 2)
no(1, "g12", 8, 0, "Peso do aço", "+25% de dano nos golpes do botão Pesado.", "PesadoExtra", 25, "Dano", 2)
no(1, "g13", 8, 2, "Troco dobrado", "+30% de dano na riposta. Não vale com arco nem cajado.", "RipostaExtra", 30, "crossed-swords", 2)
no(1, "g4", 9, 1, "Aço real", "+25% de dano em cada golpe.", "DanoExtra", 25, "crown", 3)

no(2, "d1", 1, 4, "Couraça", "Reduz em 2 o dano recebido.", "Armadura", 2, "checked-shield")
no(2, "d5", 2, 3, "Punho firme", "Erguer a guarda gasta 4 a menos de fôlego.", "GuardaFolego", 4, "Escudo")
no(2, "d2", 2, 5, "Bastião", "+15 de vida máxima.", "Vida", 15, "castle")
no(2, "d6", 3, 4, "Casca grossa", "+15 de vida máxima.", "Vida", 15, "Vida")
no(2, "d3", 4, 3, "Aparo", "Reduz em 2 o dano na guarda.", "BloqueioExtra", 2, "crossed-swords")
no(2, "d7", 4, 5, "Respiração calma", "+3 de fôlego por segundo.", "RegenExtra", 3, "Fôlego")
no(2, "d8", 5, 4, "Juramento", "O golpe que derruba um inimigo devolve 8 de vida.", "CuraVitoria", 8, "gem-pendant")
no(2, "d9", 6, 3, "Aparo limpo", "O aparo perfeito devolve 10 a mais de fôlego. Não vale com arco nem cajado.", "AparoFolego", 10, "Escudo")
no(2, "d10", 6, 5, "Fôlego de pedra", "+15 de fôlego máximo.", "FolegoExtra", 15, "Fôlego", 2)
no(2, "d11", 7, 4, "Coração de carvalho", "+25 de vida máxima.", "Vida", 25, "heart-bottle", 2)
no(2, "d12", 8, 3, "Muralha", "Reduz em mais 2 o dano na guarda.", "BloqueioExtra", 2, "castle", 2)
no(2, "d13", 8, 5, "Guarda leve", "Erguer a guarda gasta 4 a menos de fôlego.", "GuardaFolego", 4, "Defesa", 2)
no(2, "d4", 9, 4, "Fortaleza", "+45 de vida máxima.", "Vida", 45, "checked-shield", 3)

no(3, "e1", 1, 7, "Marcha", "+1 de velocidade.", "Passo", 1, "wingfoot")
no(3, "e2", 2, 6, "Pulmão", "+15 de fôlego máximo.", "FolegoExtra", 15, "heart-bottle")
no(3, "e5", 2, 8, "Mão de arqueiro", "+10% de dano com arco.", "ArcoExtra", 10, "archery-target")
no(3, "e6", 3, 7, "Pés leves", "Esquivar e rolar gastam 4 a menos de fôlego.", "EsquivaFolego", 4, "Botas")
no(3, "e3", 4, 6, "Reflexo", "+0,05 s de proteção na esquiva.", "EsquivaExtra", 0.05, "lightning-storm")
no(3, "e7", 4, 8, "Corda tensa", "+10% de dano com arco.", "ArcoExtra", 10, "archery-target")
no(3, "e8", 5, 7, "Passo largo", "+1 de velocidade.", "Passo", 1, "Velocidade")
no(3, "e9", 6, 6, "Segundo fôlego", "+4 de fôlego por segundo.", "RegenExtra", 4, "Fôlego")
no(3, "e10", 6, 8, "Caçador", "O golpe que derruba um inimigo devolve 6 de vida.", "CuraVitoria", 6, "Vida", 2)
no(3, "e11", 7, 7, "Sombra", "+0,05 s de proteção na esquiva.", "EsquivaExtra", 0.05, "lightning-storm", 2)
no(3, "e12", 8, 6, "Corpo leve", "Esquivar e rolar gastam 4 a menos de fôlego.", "EsquivaFolego", 4, "Botas", 2)
no(3, "e13", 8, 8, "Flecha pesada", "+15% de dano com arco.", "ArcoExtra", 15, "Crítico", 2)
no(3, "e4", 9, 7, "Maré", "+8 de fôlego por segundo.", "RegenExtra", 8, "wave-crest", 3)

ligar(C.INICIO, "g1", "d1", "e1")
-- Cada ramo abre em dois caminhos e volta a se juntar.
for _, r in {
	{ "g1", "g5", "g3", "g6", "g2", "g7", "g8", "g9", "g10", "g11", "g12", "g13", "g4" },
	{ "d1", "d5", "d2", "d6", "d3", "d7", "d8", "d9", "d10", "d11", "d12", "d13", "d4" },
	{ "e1", "e2", "e5", "e6", "e3", "e7", "e8", "e9", "e10", "e11", "e12", "e13", "e4" },
} do
	for n = 1, 10, 3 do
		ligar(r[n], r[n + 1], r[n + 2])
		ligar(r[n + 1], r[n + 3])
		ligar(r[n + 2], r[n + 3])
	end
end
-- Pontes entre os ramos.
ligar("g3", "d5")
ligar("d2", "e2")
ligar("g7", "d3")
ligar("d7", "e3")
ligar("g10", "d9")
ligar("d10", "e9")
ligar("g13", "d12")
ligar("d13", "e12")
ligar("g4", "d4")
ligar("d4", "e4")

-- Raças sorteadas nos giros. As chances somam 100 e aparecem na tela.
-- Cada bônus usa os mesmos efeitos e limites dos atributos e habilidades.
C.giros = 5 -- de presente, uma vez por jogador
C.redefinicoes = 1 -- quantas vezes a árvore pode ser refeita de graça
C.racas = {
	{ id = "humano", nome = "Humano", carta = "rbxassetid://101905107393028", raridade = "Comum", chance = 24, frase = "Bom em tudo um pouco.", bonus = { Vida = 5, FolegoExtra = 5, DanoExtra = 3 } },
	{ id = "anao", nome = "Anão", carta = "rbxassetid://112481540588958", raridade = "Comum", chance = 18, frase = "Barba trançada e couro grosso.", bonus = { Vida = 20, BloqueioExtra = 1 } },
	{ id = "coelho", nome = "Coelho", carta = "rbxassetid://98962196239727", raridade = "Comum", chance = 18, frase = "Orelhas em pé, sempre pronto para saltar.", bonus = { FolegoExtra = 10, EsquivaFolego = 2 } },
	{ id = "elfo", nome = "Elfo", carta = "rbxassetid://94904164942952", raridade = "Raro", chance = 14, frase = "Orelhas pontudas e mira de caçador.", bonus = { ArcoExtra = 12, FolegoExtra = 10 } },
	{ id = "orc", nome = "Orc", carta = "rbxassetid://102698012484119", raridade = "Raro", chance = 14, frase = "Presas, pele verde e mão pesada.", bonus = { PesadoExtra = 12, Vida = 12 }, pele = Color3.fromRGB(96, 122, 70) },
	{ id = "lobo", nome = "Lobo", carta = "rbxassetid://105204578841813", raridade = "Épico", chance = 5, frase = "Cada vitória devolve um pouco de vida.", bonus = { DanoExtra = 8, CuraVitoria = 4 } },
	{ id = "raposa", nome = "Raposa", carta = "rbxassetid://84114765654030", raridade = "Épico", chance = 5, frase = "Espera o erro e responde.", bonus = { RipostaExtra = 15, RegenExtra = 3, DanoExtra = 4 } },
	{ id = "dragao", nome = "Dragão", carta = "rbxassetid://80903336482159", raridade = "Lendário", chance = 2, frase = "Chifres, cauda e sangue quente.", bonus = { DanoExtra = 10, Vida = 20, CriticoForca = 10 } },
}
C.versoDaCarta = "rbxassetid://94258779880807"

-- LOJA EM ROBUX. Itens e preços são proposta: nada é cobrado enquanto o item não tiver "produto".
-- "mostra" diz o que aparece no pedestal. "figura" é a posição na imagem C.itensDaLoja.
C.armario = "rbxassetid://82714290813913"
C.itensDaLoja = "rbxassetid://75101527272372"
C.loja = {
	{ id = "capa", nome = "Capa do Farol", preco = 79, mostra = "Capa", frase = "Lã azul, gola de pele e barra bordada a ouro. Muda só o visual." },
	{ id = "brasa", nome = "Arma em brasa", preco = 59, mostra = "Brasa", frase = "Sua arma acende e solta fagulhas. O dano continua o mesmo." },
	{ id = "corsario", nome = "Traje de Corsário", preco = 149, mostra = "Traje", frase = "Casaco longo, colete e chapéu de três pontas. Muda só o visual." },
	{ id = "cavalo", nome = "Cavalo", preco = 249, mostra = "Cavalo", frase = "Uma montaria só sua, para cruzar a ilha mais depressa." },
	{ id = "segundaRaca", nome = "Segunda raça", preco = 99, figura = 1, frase = "Guarde duas raças e troque entre elas quando quiser." },
	{ id = "refazer", nome = "Refazer a árvore", preco = 39, figura = 2, frase = "Devolve todos os pontos de habilidade para gastar de novo." },
	{ id = "giros", nome = "5 giros de raça", preco = 99, figura = 3, frase = "Cinco sorteios, com as mesmas chances da tela de raça. Jogando, você também ganha giros." },
	{ id = "apoiador", nome = "Apoiador", preco = 199, figura = 4, frase = "Uma coroa ao lado do seu nome. Não dá vantagem na luta." },
}
local racaPorId = {}
for _, r in C.racas do racaPorId[r.id] = r end
function C.raca(id)
	return if id then racaPorId[id] else nil
end

-- Classes, por escolha do jogador. Cada uma dá a arma inicial, uma vantagem sempre ativa e um golpe especial.
-- O golpe só sai com a arma da classe. Tempos em segundos; "forca" multiplica o dano da arma a cada acerto.
C.trocaDeClasse = 200 -- moedas, nos pedestais do santuário
C.classes = {
	{
		id = "guerreiro", nome = "Guerreiro", arma = "Espada", bonus = { Vida = 10 }, vantagem = "+10 de vida máxima",
		golpe = {
			nome = "Investida", curto = "Investida", texto = "Avança com o escudo e derruba quem estiver na frente.",
			falta = "A investida pede uma arma de perto",
			espera = 12, folego = 20, forca = 2.4, avanco = { 11, 7, 4 }, raio = 7.5, queda = 1.9,
		},
		segundo = {
			nome = "Quebra-Terra", curto = "Terra", texto = "Racha o chão e derruba todos em volta.",
			falta = "O Quebra-Terra pede uma arma de perto",
			espera = 20, folego = 25, forca = 2.8, raio = 10, queda = 2.2,
		},
	},
	{
		id = "arqueiro", nome = "Arqueiro", arma = "Arco", bonus = { ArcoExtra = 5 }, vantagem = "+5% de dano com arco",
		golpe = {
			nome = "Chuva de flechas", curto = "Chuva", texto = "Cobre uma área de flechas por quase dois segundos.",
			falta = "A chuva de flechas pede um arco",
			espera = 14, folego = 20, forca = 0.6, raio = 8, demora = 0.8, ondas = 5, intervalo = 0.35,
		},
		segundo = {
			nome = "Flecha Perfurante", curto = "Perfurar", texto = "Uma flecha só, que atravessa todos no caminho.",
			falta = "A Flecha Perfurante pede um arco",
			espera = 18, folego = 25, forca = 3.6, alcance = 40, largura = 2.6,
		},
	},
	{
		id = "mago", nome = "Mago", arma = "Cajado", bonus = { RegenExtra = 2 }, vantagem = "+2 de fôlego por segundo",
		golpe = {
			nome = "Bola de fogo", curto = "Fogo", texto = "Explode e fere todos em volta de onde cai.",
			falta = "A bola de fogo pede um cajado",
			espera = 12, folego = 20, forca = 2.6, raio = 7.5,
		},
		segundo = {
			nome = "Raios em Cadeia", curto = "Raios", texto = "Um raio que salta de inimigo em inimigo.",
			falta = "Os Raios em Cadeia pedem um cajado",
			espera = 20, folego = 25, forca = 2.4, saltos = 4, salto = 32,
		},
	},
}
local classePorId = {}
for _, c in C.classes do classePorId[c.id] = c end
function C.classe(id)
	return if typeof(id) == "string" then classePorId[id] else nil
end
-- Evoluções de cada classe. São raras: a primeira cabe nesta ilha e as outras esperam as próximas.
-- "dano" soma por cento a todo golpe; "golpe" multiplica os golpes da classe; "raio", a área; "vantagem", o bônus da classe.
-- Para subir é preciso o nível e vencer a prova no pedestal da classe, dentro do "tempo". "moedas" paga uma vez por classe.
-- "tipo" muda a prova: nada são ondas de guardiões; Fonte, ondas que atacam a fonte; Alvos e Tochas pedem pontaria.
C.grauDoSegundo = 2 -- evolução que ensina o segundo golpe
C.graus = {
	{ nivel = 1, dano = 0, golpe = 1, raio = 1, vantagem = 1 },
	{
		nivel = 30, dano = 10, golpe = 1.15, raio = 1.07, vantagem = 2, visual = "ombreiras de aço", moedas = 300,
		porClasse = {
			-- "fonte" é quanto ela aguenta; "dano", quanto cada guardião tira a cada pancada.
			guerreiro = { tipo = "Fonte", tempo = 180, fonte = 100, dano = 4, ondas = { { "guardiao", "guardiao" }, { "guardiao", "guardiao" }, { "guardiao", "guardiao", "guardiao" } } },
			-- "total" a acertar; "juntos", quantos de cada vez; "dura", segundos até sumir.
			arqueiro = { tipo = "Alvos", tempo = 45, total = 15, juntos = 2, dura = 4 },
			-- Todas acesas ao mesmo tempo. Cada uma se apaga depois de "dura".
			mago = { tipo = "Tochas", tempo = 45, total = 6, dura = 14 },
		},
	},
	{
		nivel = 100, dano = 20, golpe = 1.3, raio = 1.15, vantagem = 3, visual = "capa de batalha", moedas = 1000,
		prova = { tempo = 210, ondas = { { "guardiao_forte" }, { "guardiao_forte", "guardiao_forte" }, { "guardiao_anciao" } } },
	},
	{
		nivel = 200, dano = 35, golpe = 1.5, raio = 1.22, vantagem = 4, visual = "gola de pele", moedas = 2500,
		prova = { tempo = 240, ondas = { { "guardiao_forte", "guardiao_forte" }, { "guardiao_forte", "guardiao_forte", "guardiao_forte" }, { "guardiao_anciao", "guardiao_anciao" } } },
	},
	{
		nivel = 350, dano = 50, golpe = 1.7, raio = 1.3, vantagem = 5, visual = "armadura dourada", moedas = 6000,
		prova = { tempo = 300, ondas = { { "guardiao_anciao" }, { "guardiao_anciao", "guardiao_anciao" }, { "guardiao_mestre" } } },
	},
}
C.nomesDosGraus = {
	guerreiro = { "Lâmina Cega", "Lâmina de Ferro", "Quebra-Escudos", "Punho de Aço", "Lobo de Guerra" },
	arqueiro = { "Mão Trêmula", "Passo Leve", "Flecha Negra", "Sombra da Mata", "Morte Silenciosa" },
	mago = { "Faísca", "Brasa", "Chama Viva", "Tempestade", "Senhor das Chamas" },
}
function C.nomeDoGrau(id, grau)
	local nomes = C.nomesDosGraus[id or ""]
	return if nomes then nomes[math.clamp(grau, 1, #nomes)] else ""
end
function C.provaDoGrau(id, grau)
	local regra = C.graus[grau]
	return if regra then regra.prova or (regra.porClasse and regra.porClasse[id or ""]) else nil
end
-- A vantagem da classe como o jogador lê, já no grau pedido.
function C.vantagem(classe, grau)
	return (string.gsub(classe.vantagem, "%d+", function(n) return C.numero(tonumber(n) * C.graus[grau].vantagem) end))
end
-- Tudo o que a evolução dá, para a janela da prova e a festa.
function C.premioDoGrau(classe, grau)
	local regra, partes = C.graus[grau], {}
	if grau == C.grauDoSegundo then table.insert(partes, "novo golpe " .. classe.segundo.nome) end
	table.insert(partes, "+" .. regra.dano .. "% de dano em tudo")
	table.insert(partes, C.vantagem(classe, grau))
	return partes
end

-- Total de pontos que um nível já deu, desde o primeiro.
local custoDaArvore = 0
for _, h in C.habilidades do custoDaArvore += h.custo end
function C.pontosAte(nivel)
	local regra, ganhos = C.porNivel, nivel - 1
	local cheios = math.min(ganhos, regra.rapido - 1)
	local resto = ganhos - cheios
	local habilidades = cheios * regra.habilidades + resto // 2
	-- Com a árvore completa, o nível que daria habilidade dá atributo.
	local sobra = math.max(0, habilidades - custoDaArvore)
	return cheios * regra.atributos + (resto + 1) // 2 + sobra, habilidades - sobra
end
-- Prêmio extra de um nível, ou nil. Depois da tabela, um a cada dez níveis.
function C.premioDoNivel(nivel)
	if C.premios[nivel] then return C.premios[nivel] end
	if nivel <= C.porNivel.rapido or nivel % 10 ~= 0 then return nil end
	return { moedas = nivel * 10, giros = if nivel % 50 == 0 then 1 else nil }
end
function C.textoDoPremio(premio, classe)
	local partes = {}
	if premio.arma then
		local dona = C.classe(classe)
		table.insert(partes, C.itens[C.armasRaras[if dona then dona.arma else "Espada"]].nome)
	end
	if premio.giros then table.insert(partes, "+1 giro de raça") end
	if premio.redefinicoes then table.insert(partes, "refazer a árvore de graça") end
	table.insert(partes, premio.moedas .. " moedas")
	return table.concat(partes, ", ")
end
function C.proximoPremio(nivel)
	repeat nivel += 1 until C.premioDoNivel(nivel)
	return nivel, C.premioDoNivel(nivel)
end
local pedidoPorId = {}
for _, p in C.pedidos do pedidoPorId[p.id] = p end
function C.pedido(id)
	return if typeof(id) == "string" then pedidoPorId[id] else nil
end
-- O guerreiro luta com qualquer arma de perto.
function C.serveNaClasse(id, tipo)
	if id == "arqueiro" then return tipo == "Arco" end
	if id == "mago" then return tipo == "Cajado" end
	return id == "guerreiro" and tipo ~= nil and not C.deLonge(tipo)
end

-- Aparência: só visual, de graça e sem limite de trocas. "avatar" mantém o que a pessoa já usa no Roblox.
-- Cabelos, barbas e rostos são malhas e desenhos próprios, na pasta "Aparência da Vigília".
local tom = Color3.fromRGB
C.aparencia = {
	cabelo = {
		{ id = "avatar", nome = "Do meu avatar" }, { id = "Curto", nome = "Curto" }, { id = "Baguncado", nome = "Bagunçado" },
		{ id = "Comprido", nome = "Comprido" }, { id = "Rabo", nome = "Rabo de cavalo" }, { id = "Tranca", nome = "Trança longa" },
		{ id = "Coque", nome = "Coque trançado" }, { id = "Guerreiro", nome = "Trança de guerra" }, { id = "Cacheado", nome = "Cacheado" },
		{ id = "careca", nome = "Careca" },
	},
	corCabelo = {
		{ id = "castanho", nome = "Castanho", cor = tom(92, 58, 36) }, { id = "preto", nome = "Preto", cor = tom(34, 29, 31) },
		{ id = "mel", nome = "Mel", cor = tom(150, 98, 50) }, { id = "loiro", nome = "Loiro", cor = tom(214, 172, 98) },
		{ id = "ruivo", nome = "Ruivo", cor = tom(172, 74, 32) }, { id = "vinho", nome = "Vinho", cor = tom(104, 32, 38) },
		{ id = "grisalho", nome = "Grisalho", cor = tom(140, 138, 136) }, { id = "branco", nome = "Branco", cor = tom(226, 222, 212) },
	},
	pele = {
		{ id = "avatar", nome = "Do meu avatar" },
		{ id = "porcelana", nome = "Porcelana", cor = tom(246, 220, 200) }, { id = "clara", nome = "Clara", cor = tom(232, 194, 164) },
		{ id = "dourada", nome = "Dourada", cor = tom(216, 168, 124) }, { id = "oliva", nome = "Oliva", cor = tom(188, 142, 100) },
		{ id = "morena", nome = "Morena", cor = tom(160, 110, 74) }, { id = "canela", nome = "Canela", cor = tom(130, 84, 56) },
		{ id = "escura", nome = "Escura", cor = tom(98, 62, 44) }, { id = "ebano", nome = "Ébano", cor = tom(68, 44, 34) },
	},
	rosto = {
		{ id = "avatar", nome = "Do meu avatar" }, { id = "Sereno", nome = "Sereno" }, { id = "Decidido", nome = "Decidido" },
		{ id = "Gentil", nome = "Gentil" }, { id = "Marcado", nome = "Marcado" },
	},
	barba = {
		{ id = "nenhuma", nome = "Sem barba" }, { id = "Bigode", nome = "Bigode" }, { id = "Cavanhaque", nome = "Cavanhaque" },
		{ id = "Cheia", nome = "Cheia" }, { id = "Longa", nome = "Longa trançada" },
	},
	-- "cor" vai no manto e na gola. "sombra" vai no gibão e nas mangas.
	roupa = {
		{ id = "mar", nome = "Verde do mar", cor = tom(16, 126, 122), sombra = tom(13, 65, 73) },
		{ id = "vinho", nome = "Vinho", cor = tom(134, 36, 44), sombra = tom(70, 26, 34) },
		{ id = "noite", nome = "Azul da noite", cor = tom(40, 72, 138), sombra = tom(26, 38, 72) },
		{ id = "floresta", nome = "Floresta", cor = tom(66, 108, 50), sombra = tom(38, 58, 34) },
		{ id = "trigo", nome = "Trigo", cor = tom(198, 144, 52), sombra = tom(98, 66, 34) },
		{ id = "ameixa", nome = "Ameixa", cor = tom(106, 54, 120), sombra = tom(56, 32, 66) },
		{ id = "carvao", nome = "Carvão", cor = tom(66, 64, 68), sombra = tom(34, 33, 37) },
		{ id = "linho", nome = "Linho", cor = tom(206, 192, 162), sombra = tom(120, 102, 78) },
	},
}
C.camposAparencia = { "cabelo", "corCabelo", "rosto", "barba", "pele", "roupa" }
local opcaoPorId = {}
for campo, lista in C.aparencia do
	opcaoPorId[campo] = {}
	for _, o in lista do opcaoPorId[campo][o.id] = o end
end
function C.opcaoAparencia(campo, id)
	return opcaoPorId[campo][id]
end
-- O primeiro de cada lista: o personagem como chegou.
function C.aparenciaInicial()
	local nova = {}
	for _, campo in C.camposAparencia do nova[campo] = C.aparencia[campo][1].id end
	return nova
end
-- Copia só os campos conhecidos. Um valor fora das listas recusa o pedido inteiro.
function C.conferirAparencia(pedido)
	if typeof(pedido) ~= "table" then return nil end
	local limpa = {}
	for _, campo in C.camposAparencia do
		local id = pedido[campo]
		if typeof(id) ~= "string" or not opcaoPorId[campo][id] then return nil end
		limpa[campo] = id
	end
	return limpa
end

function C.habilidade(id)
	return porId[id]
end

-- "aprendida" responde se o jogador já tem o nó.
function C.aberta(id, aprendida)
	for _, outro in vizinhos[id] or {} do
		if outro == C.INICIO or aprendida(outro) then return true end
	end
	return false
end

return C
