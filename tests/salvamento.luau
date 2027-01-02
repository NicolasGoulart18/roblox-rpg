-- Execute no servidor, com os módulos de RPG. Usa loja de mentira e relógio de mentira: não espera de verdade.
return function(rpg, C)
	local S, P, M, T = require(rpg.Salvamento), require(rpg.PerfilPersonagem), require(rpg.MissaoVigilia), require(rpg.Travessias)
	local E = require(rpg.Evolucao)
	local Http = game:GetService("HttpService")
	local hora = 1000
	local function relogio() return hora end
	local function dormir(s) hora += s end
	local function sim() return true end
	local function nada() end
	local function viaJson(p, agora) return P.restaurar(Http:JSONDecode(Http:JSONEncode(P.guardar(p, agora))), agora) end
	local function igual(a, b, onde)
		if typeof(a) ~= "table" then assert(a == b, onde .. ": " .. tostring(a) .. " / " .. tostring(b)) return end
		assert(typeof(b) == "table", onde)
		for k, v in a do igual(v, b[k], onde .. "." .. tostring(k)) end
		for k in b do assert(a[k] ~= nil, onde .. " tem a mais " .. tostring(k)) end
	end

	-- PERFIL: ida e volta
	igual(P.novo(), viaJson(P.novo(), 0), "novo")
	igual(P.novo(), P.restaurar(nil, 0), "nada guardado")
	local p = P.novo()
	assert(P.escolherClasse(p, "arqueiro"))
	T.adicionarXP(p.progresso, 80000)
	E.creditar(p)
	assert(E.gastar(p, "Atributo", C.atributos[1][1]))
	for _, h in C.habilidades do E.gastar(p, "Habilidade", h.id) end
	assert(next(p.habilidades))
	p.saldos.moedas, p.semSaque, p.raca, p.giros, p.redefinicoes, p.cardume = 77, 3, "elfo", 2, 0, 1
	p.inventario.sabre_bandido, p.inventario.botas_couro = 4, 1
	assert(M.equipar(p, "botas_couro", true))
	p.missoes = { vigilia = "Concluida", bandidos = 3, carga = "ParaEntregar", guardas = 2, chefe = "Disponivel" }
	p.chefe = { baus = 2, abertos = 5, semEpico = 4 }
	p.progresso.vitorias[1], p.progresso.liberadas = true, 2
	p.esperas = { Bigorna = 500 }
	p.graus = { arqueiro = 2, mago = 3 }
	p.pedido = { id = "lobo", feitos = 2, anterior = "peixe", cumpridos = 7 }
	p.desconhecidos = { espada_do_futuro = 2 }
	p.aparencia.cabelo = "Coque"
	igual(p, viaJson(p, 100), "cheio")
	-- Gravado quando todo nível custava 100: mantém o nível uma vez só. A evolução sem nível volta a ser disputada.
	local antigo = P.guardar(p, 0)
	antigo.escalaDeXP, antigo.xp, antigo.graus = nil, 1950, { arqueiro = 5 }
	local convertido = P.restaurar(antigo, 0)
	assert(convertido.progresso.nivel == 20 and convertido.graus.arqueiro == nil)
	local inicio, fim = T.limitesXP(20)
	assert(math.abs((convertido.progresso.xp - inicio) / (fim - inicio) - 0.5) < 0.01)
	assert(viaJson(convertido, 0).progresso.xp == convertido.progresso.xp)
	-- Gastou mais pontos do que o nível dá na regra nova: tudo volta, sem dívida escondida.
	antigo.xp, antigo.atributos = 3900, { ["Força"] = 40, Vitalidade = 77 }
	local devolvido = P.restaurar(antigo, 0)
	assert(devolvido.progresso.nivel == 40 and next(devolvido.atributos) == nil and devolvido.pontos.atributos == (C.pontosAte(40)))
	antigo.xp = 10000
	assert(P.restaurar(antigo, 0).graus.arqueiro == 3)
	assert(next(viaJson(p, 501).esperas) == nil, "Espera vencida não volta")
	assert(P.guardar(p, 0, 50).moedas == 27 and P.guardar(p, 0, 500).moedas == 0 and p.saldos.moedas == 77)

	-- PERFIL: dados estragados
	local ruim = P.restaurar({
		xp = 0 / 0, liberadas = 99, vitorias = { 9, "x" }, atributos = { [C.atributos[1][1]] = 50, Fama = 3 }, habilidades = { nada = true },
		moedas = -5, diamantes = "9", inventario = { sabre_bandido = -1, espada_do_futuro = 1, [3] = 2 }, equipamentos = { arma = "sabre_bandido", Botas = "botas_couro" },
		classe = "guerreiro", armaInicial = "Espada", missoes = { vigilia = "ParaRecolher", carga = 4, bandidos = 99 },
		giros = math.huge, raca = "fada", aparencia = { cabelo = "Azul", pele = "clara" }, esperas = { Bigorna = math.huge, [1] = 9 }, cardume = 50,
		graus = { guerreiro = 99, mago = 0 / 0, bruxa = 2, arqueiro = "2", [1] = 3 },
	}, 10)
	assert(ruim.progresso.xp == 0 and ruim.progresso.nivel == 1 and ruim.progresso.liberadas == #T.ilhas and not ruim.progresso.vitorias[9])
	assert(ruim.pontos.atributos == 0 and ruim.pontos.habilidades == 0 and not ruim.habilidades.nada and not ruim.atributos.Fama)
	assert(ruim.saldos.moedas == 0 and ruim.saldos.diamantes == 0 and ruim.desconhecidos.espada_do_futuro == 1)
	assert(ruim.equipamentos.arma == C.iniciais.Espada.arma and not ruim.equipamentos.Botas, "Só equipa o que tem")
	assert(ruim.missoes.vigilia == "Disponivel" and ruim.missoes.carga == "Disponivel" and ruim.missoes.bandidos == C.missoes.vigilia.alvo)
	assert(ruim.graus.bruxa == nil and ruim.graus[1] == nil and (ruim.graus.mago or 1) == 1 and (ruim.graus.guerreiro or 1) <= #C.graus)
	assert(ruim.raca == nil and ruim.aparencia.cabelo == "avatar" and ruim.aparencia.pele == "clara")
	assert(ruim.esperas.Bigorna == 10 + 86400 and ruim.cardume == C.lugares.pesca.cardume - 1)
	local semClasse = P.restaurar({ armaInicial = "Espada", inventario = { [C.iniciais.Espada.arma] = 3 } }, 0)
	assert(not semClasse.armaInicial and P.escolherClasse(semClasse, "guerreiro") and semClasse.inventario[C.iniciais.Espada.arma] == 3)
	-- Nó que saiu do jogo devolve os pontos.
	assert(P.restaurar({ xp = 500, pedido = { id = "nada", feitos = 9 }, premiado = 99, habilidades = { no_antigo = true } }, 0).pontos.habilidades == 5 * C.porNivel.habilidades)

	-- COFRE: dois servidores na mesma loja
	local loja = S.memoria()
	local a, b = S.novo(loja, relogio, dormir), S.novo(loja, relogio, dormir)
	local r, lido = a.abrir(1, "A")
	assert(r == "Certo" and lido == nil)
	assert(b.abrir(1, "B") == "Ocupado" and b.gravar(1, "B", { xp = 9 }, false) == "Perdeu")
	assert(a.gravar(1, "A", { xp = 1 }, false) == "Certo" and a.gravar(1, "A", { xp = 2 }, true) == "Certo")
	assert(a.gravar(1, "A", { xp = 2 }, true) == "Certo", "Repetir a despedida que já entrou não é erro")
	r, lido = b.abrir(1, "B")
	assert(r == "Certo" and lido.xp == 2)
	assert(a.gravar(1, "A", { xp = 1 }, false) == "Perdeu", "O servidor antigo não grava por cima")
	-- Servidor que caiu: a trava vence e o outro assume o que estava gravado.
	assert(a.abrir(1, "C") == "Ocupado")
	hora += S.TRAVA + 1
	r, lido = a.abrir(1, "C")
	assert(r == "Certo" and lido.xp == 2 and b.gravar(1, "B", { xp = 0 }, true) == "Perdeu")
	assert(b.abrir(2, "D") == "Certo", "Cada jogador tem a própria chave")

	-- ENTRADA: espera o outro servidor e solta a trava de quem desistiu
	local avisos = {}
	local sessao, perfil = b.entrar(1, sim, function(m) avisos[m] = true end)
	assert(sessao and perfil.xp == 2 and avisos.Ocupado, "Espera a trava vencer")
	b.sair(sessao, { xp = 3 })
	local vezes = 0
	assert(a.entrar(1, function() vezes += 1 return vezes < 2 end, nada) == nil)
	r, lido = b.abrir(1, "E")
	assert(r == "Certo" and lido.xp == 3, "Desistir na entrada não prende nem apaga o perfil")
	assert(b.gravar(1, "E", nil, true) == "Certo")

	-- FALHAS: antes e depois de a loja gravar
	local falhas, depois = 0, false
	local instavel = { UpdateAsync = function(_, chave, mudar)
		if falhas > 0 then
			falhas -= 1
			if depois then loja:UpdateAsync(chave, mudar) end
			error("fora do ar")
		end
		return loja:UpdateAsync(chave, mudar)
	end }
	local c = S.novo(instavel, relogio, dormir)
	for _, modo in { false, true } do
		falhas, depois = 2, modo
		sessao, perfil = c.entrar(1, sim, nada)
		assert(sessao and perfil.xp == 3, "A entrada insiste e nunca começa do zero")
		falhas = 3
		c.sair(sessao, { xp = 3 })
		r, lido = b.abrir(1, "F")
		assert(r == "Certo" and lido.xp == 3)
		assert(b.gravar(1, "F", nil, true) == "Certo")
	end

	-- VOLTA AO MESMO SERVIDOR com a loja fora do ar: vale a cópia da saída, mesmo com a trava vencida
	local d = S.novo(instavel, relogio, function() task.wait() end)
	falhas, depois = 0, false
	sessao = d.entrar(1, sim, nada)
	falhas = math.huge
	local volta, foi = nil, false
	task.spawn(function() d.sair(sessao, { xp = 4 }) foi = true end)
	task.spawn(function() local _, lidoNaVolta = d.entrar(1, sim, nada) volta = lidoNaVolta or false end)
	for _ = 1, 5 do task.wait() end
	assert(not foi and volta == nil, "As duas pontas insistem")
	hora += S.TRAVA + 1
	falhas = 0
	d.terminar(5)
	assert(foi and volta and volta.xp == 4, "A cópia mais nova entra antes")
	hora += S.TRAVA + 1

	-- SAÍDA durante uma gravação: a última cópia fica por cima
	local preso = false
	local lenta = { UpdateAsync = function(_, chave, mudar)
		while preso do task.wait() end
		return loja:UpdateAsync(chave, mudar)
	end }
	local f = S.novo(lenta, relogio, function() task.wait() end)
	sessao = f.entrar(1, sim, nada)
	preso = true
	task.spawn(f.acompanhar, sessao, function() return { xp = 50 } end, nada, nada)
	for _ = 1, 3 do task.wait() end
	assert(sessao.gravando)
	task.spawn(f.sair, sessao, { xp = 3 })
	task.wait()
	preso = false
	f.terminar(5)
	r, lido = b.abrir(1, "I")
	assert(r == "Certo" and lido.xp == 3, "A gravação antiga não passa por cima da despedida")
	assert(b.gravar(1, "I", nil, true) == "Certo")

	-- GRAVAÇÃO PERIÓDICA
	falhas, depois = 0, false
	sessao = c.entrar(1, sim, nada)
	local conta, estados, fora = 3, {}, false
	c.acompanhar(sessao, function()
		conta += 1
		if conta == 5 then falhas = 1 end
		if conta == 8 then
			hora += S.TRAVA + 1
			assert(b.abrir(1, "G") == "Certo")
		end
		return { xp = conta }
	end, function(certo) table.insert(estados, certo) end, function() fora = true end)
	assert(fora and sessao.fechada and estados[1] and estados[2] == false and estados[3] and #estados == 4, "Avisa a falha e percebe a troca de dono")
	c.sair(sessao, { xp = 99 })
	assert(b.gravar(1, "G", nil, true) == "Certo")
	r, lido = b.abrir(1, "H")
	assert(lido.xp == 7, "Quem perdeu a trava não grava mais")
	assert(b.gravar(1, "H", nil, true) == "Certo")

	-- DADOS DE OUTRA VERSÃO ou irreconhecíveis ficam intactos
	loja:UpdateAsync("User_7", function() return { versao = S.VERSAO + 1, perfil = { xp = 5 } } end)
	loja:UpdateAsync("User_8", function() return { 1, 2 } end)
	assert(a.abrir(7, "A") == "Novo" and a.abrir(8, "A") == "Estranho")
	loja:UpdateAsync("User_7", function(v) assert(v.perfil.xp == 5 and not v.trava) return nil end)

	-- BAÚS ESCONDIDOS: trocar de servidor não rende mais que o limite
	local regra, q = C.baus.escondidos, P.novo()
	for _ = 1, regra.maximo do assert(M.vezDoEscondido(q, 0) == 0) end
	assert(M.vezDoEscondido(q, 1) > 0 and M.vezDoEscondido(viaJson(q, 1), 1) > 0)
	assert(M.vezDoEscondido(q, regra.espera * regra.maximo) == 0)

	-- CONFIGURAÇÕES: o que mudou vai e volta. O que não serve cai no padrão
	local A = require(game:GetService("ReplicatedStorage").AjustesDoJogo)
	local conf = P.novo()
	assert(next(conf.ajustes) == nil and next(viaJson(conf, 1).ajustes) == nil)
	conf.ajustes = { volume = 40, tremor = "sem", nome = "nao" }
	local lidos = viaJson(conf, 1).ajustes
	assert(lidos.volume == 40 and lidos.tremor == "sem" and lidos.nome == "nao", "As escolhas voltam iguais")
	lidos = P.restaurar({ versao = P.VERSAO, ajustes = { volume = 1e9, musica = 0 / 0, efeitos = "alto", botoes = -5, tremor = "muito", camera = 52, outro = 1 } }, 1).ajustes
	assert(lidos.volume == nil and lidos.musica == nil and lidos.efeitos == nil and lidos.tremor == nil and lidos.camera == nil and lidos.outro == nil)
	assert(lidos.botoes == 80, "Fora do limite fica na ponta")
	assert(next(P.restaurar({ versao = P.VERSAO, ajustes = 7 }, 1).ajustes) == nil)
	for _, regra in A.lista do assert(A.validar(regra.id, regra.padrao) == regra.padrao, regra.id) end
	return "salvamento ok"
end
