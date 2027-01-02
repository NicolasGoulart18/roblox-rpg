-- Execute no DataModel de servidor, com os módulos MissaoVigilia, Travessias e PerfilPersonagem.
return function(Missao, Travessias, Perfil)
	local Catalogo = require(game:GetService("ReplicatedStorage").Catalogo)
	local a = Missao.novo()
	local b = Missao.novo()
	local botas = Missao.BOTAS

	assert(a.versao == 2 and a.saldos.diamantes == 0)
	local xpInicioNivel, xpProximoNivel = Travessias.limitesXP(a.progresso.nivel)
	assert(xpInicioNivel == 0 and xpProximoNivel == 100)
	assert(a.atributos ~= b.atributos and a.equipamentos ~= b.equipamentos and a.missoes ~= b.missoes)
	assert(a.progresso.vitorias ~= b.progresso.vitorias)
	assert(not Missao.derrotar(a), "Derrota antes de aceitar não deve conceder progresso")
	assert(not Missao.equipar(a, botas, true), "As botas precisam estar no inventário")
	assert(not Missao.entregar(a), "Entrega antes de aceitar")
	assert(Missao.aceitar(a) and a.missoes.vigilia == "EmCurso")
	assert(not Missao.aceitar(a), "Missão aceita duas vezes")
	for n = 1, 3 do
		assert(a.missoes.vigilia == "EmCurso" and not Missao.entregar(a), "Entrega antes do terceiro bandido")
		assert(Missao.derrotar(a) and a.missoes.bandidos == n)
		assert(a.progresso.xp == 20 * n and a.saldos.moedas == 5 * n)
	end
	assert(a.missoes.vigilia == "ParaEntregar")
	assert(not Missao.derrotar(a), "Derrota contada duas vezes")

	assert(Missao.entregar(a) and a.missoes.vigilia == "Concluida")
	assert(not Missao.entregar(a) and not Missao.aceitar(a), "Entrega duplicada")
	assert(a.progresso.xp == 200 and a.progresso.nivel == 2 and a.saldos.moedas == 30 and a.inventario[botas] == 1)
	assert(a.saldos.diamantes == 0 and b.saldos.diamantes == 0, "A missão não concede diamantes")
	assert(b.progresso.xp == 0 and b.saldos.moedas == 0 and not b.inventario[botas], "Perfis não são independentes")

	assert(not Missao.equipar(a, "outro_item", true))
	assert(Missao.equipar(a, botas, true) and Missao.estaComBotas(a) and Missao.defesa(a) == 4)
	assert(not Missao.estaComBotas(b) and Missao.defesa(b) == 0)
	assert(not Missao.equipar(a, botas, true) and Missao.defesa(a) == 4)
	assert(Missao.equipar(a, botas, false) and not Missao.estaComBotas(a) and Missao.defesa(a) == 0)
	assert(not Missao.equipar(a, botas, false) and a.inventario[botas] == 1)

	-- Segunda missão: só depois da primeira e no nível 5.
	assert(not Missao.aceitarCarga(a) and not Missao.derrotarGuarda(a) and not Missao.recolherCarga(a) and not Missao.entregarCarga(a))
	local c = Missao.novo()
	Travessias.adicionarXP(c.progresso, (Travessias.limitesXP(5)))
	assert(c.progresso.nivel == 5 and not Missao.aceitarCarga(c), "A segunda missão exige a primeira")
	c.missoes.vigilia = "Concluida"
	assert(Missao.aceitarCarga(c) and not Missao.aceitarCarga(c))
	assert(not Missao.recolherCarga(c) and not Missao.entregarCarga(c))
	assert(Missao.derrotarGuarda(c) and c.missoes.carga == "EmCurso" and not Missao.recolherCarga(c))
	assert(Missao.derrotarGuarda(c) and c.missoes.carga == "ParaRecolher" and not Missao.derrotarGuarda(c))
	assert(not Missao.entregarCarga(c) and Missao.recolherCarga(c) and not Missao.recolherCarga(c))
	assert(Missao.entregarCarga(c) and not Missao.entregarCarga(c) and not Missao.aceitarCarga(c))
	assert(c.progresso.xp == Travessias.limitesXP(5) + 160 and c.saldos.moedas == 40 and c.inventario.colete_couro == 1)

	-- Chefe: exige a carga e o nível 10. O baú vale mesmo sem a missão.
	assert(not Missao.aceitarChefe(c) and not Missao.entregarChefe(c), "Chefe antes do nível 10")
	assert(not Missao.abrirBau(c, function() return 0 end), "Baú sem vitória")
	Travessias.adicionarXP(c.progresso, 1000)
	assert(c.progresso.nivel >= 10 and Missao.aceitarChefe(c) and not Missao.aceitarChefe(c) and not Missao.entregarChefe(c))
	Missao.derrotarChefe(c)
	assert(c.missoes.chefe == "ParaEntregar" and c.chefe.baus == 1)
	assert(Missao.entregarChefe(c) and not Missao.entregarChefe(c) and c.missoes.chefe == "Concluida")
	-- Primeira vitória sempre dá item, mesmo com azar; depois o azar dá só moedas.
	local azar, moedas = function() return 0.999999 end, c.saldos.moedas
	local premio = Missao.abrirBau(c, azar)
	assert(premio.raridade == "Comum" and not premio.repetido and c.inventario[premio.item] == 1)
	assert(premio.moedas == 30 and c.saldos.moedas == moedas + 30 and c.chefe.baus == 0 and not Missao.abrirBau(c, azar))
	Missao.derrotarChefe(c)
	assert(not Missao.abrirBau(c, azar).item)
	-- Épico garantido no 60º baú sem épico, e a contagem recomeça.
	for n = 3, 59 do
		Missao.derrotarChefe(c)
		assert(not Missao.abrirBau(c, azar).item, "Item fora de hora no baú " .. n)
	end
	Missao.derrotarChefe(c)
	assert(Missao.abrirBau(c, azar).item == "machado_chefe" and c.chefe.semEpico == 0 and c.chefe.abertos == 60)
	-- Arma repetida fica na bolsa. Só armadura repetida vira moedas.
	moedas = c.saldos.moedas
	Missao.derrotarChefe(c)
	local outro = Missao.abrirBau(c, function() return 0 end)
	assert(outro.item == "machado_chefe" and not outro.repetido and outro.total == 2 and c.inventario.machado_chefe == 2)
	assert(c.saldos.moedas == moedas + 15 and c.chefe.semEpico == 0)
	assert(Missao.equipar(c, "colete_couro", true) and c.equipamentos.Peitoral == "colete_couro" and Missao.defesa(c) == 5)
	c.inventario[botas] = 1
	assert(Missao.equipar(c, botas, true) and Missao.defesa(c) == 9 and Missao.equipar(c, botas, false))
	assert(not Missao.equipar(c, "espada_enferrujada", true) and Missao.equipar(c, "colete_couro", false) and Missao.defesa(c) == 0)

	-- Toda vitória rende moedas, com ou sem missão. Antes da ronda, a experiência é a dela.
	local v = Missao.novo()
	local pouco, muito = function() return 0 end, function() return 0.999999 end
	Missao.vencer(v, "bandido", pouco)
	assert(v.saldos.moedas == 1 and v.progresso.xp == 20 and v.missoes.bandidos == 0 and v.missoes.vigilia == "Disponivel")
	Missao.vencer(v, "chefe", muito)
	assert(v.saldos.moedas == 16 and v.progresso.xp == 40 and v.chefe.baus == 0, "Chefe antes da ronda não dá baú")
	Missao.vencer(v, "lobo", muito)
	assert(v.saldos.moedas == 18 and v.progresso.xp == 52)
	v.missoes.vigilia, v.missoes.carga = "Concluida", "EmCurso"
	Missao.vencer(v, "guarda", muito)
	assert(v.saldos.moedas == 23 and v.progresso.xp == 122 and v.missoes.guardas == 1)
	Missao.vencer(v, "chefe", pouco)
	assert(v.saldos.moedas == 33 and v.progresso.xp == 322 and v.chefe.baus == 1)

	Travessias.adicionarXP(a.progresso, 100)
	assert(a.progresso.nivel == 3 and a.progresso.xp == 300)
	xpInicioNivel, xpProximoNivel = Travessias.limitesXP(a.progresso.nivel)
	assert(xpInicioNivel == 212 and xpProximoNivel == 336)

	-- Temido: mesmo inimigo, prêmio multiplicado e arma certa.
	local t = Missao.novo()
	t.missoes.vigilia = "Concluida"
	Missao.vencer(t, "bandido", pouco, true)
	assert(t.progresso.xp == 180 and t.saldos.moedas == 5)
	t.armaInicial = "Espada"
	assert(Missao.sortearSaque(t, "bandido", muito, true) and not Missao.sortearSaque(t, "lobo", pouco, true))

	-- Pedidos: só depois da ronda, pagos na hora, nunca o mesmo duas vezes seguidas.
	local sorte = Random.new(7)
	local function sorteio() return sorte:NextNumber() end
	local d = Missao.novo()
	assert(Perfil.escolherClasse(d, "guerreiro"))
	Missao.garantirPedido(d, 0, sorteio)
	assert(d.pedido.id == nil and not Missao.trocarPedido(d, 0, sorteio) and Missao.contarPedido(d, "bandido", 0, sorteio) == nil)
	d.missoes.vigilia = "Concluida"
	Missao.garantirPedido(d, 0, sorteio)
	local vistos, raras = {}, 0
	for n = 1, 60 do
		local id = d.pedido.id
		local regra = Catalogo.pedido(id)
		vistos[id] = true
		assert(d.progresso.nivel >= regra.nivel and d.pedido.feitos == 0)
		assert(Missao.contarPedido(d, "outro", 0, sorteio) == nil and d.pedido.feitos == 0)
		local xp, moedas = Missao.premioDoPedido(d)
		local xpAntes, moedasAntes, pago = d.progresso.xp, d.saldos.moedas, nil
		for vez = 1, regra.alvo do
			pago = Missao.contarPedido(d, id, 0, sorteio)
			assert((pago ~= nil) == (vez == regra.alvo))
		end
		assert(d.progresso.xp == xpAntes + xp and d.saldos.moedas == moedasAntes + moedas and xp > 0 and moedas > 0)
		assert(d.pedido.id ~= id and d.pedido.anterior == id and d.pedido.cumpridos == n)
		if pago.arma then raras += 1 end
	end
	assert(raras == 12 and d.inventario.espada_saque == 12)
	for _, p in Catalogo.pedidos do assert(vistos[p.id], "Pedido que nunca sai: " .. p.id) end
	-- Lugar descansando não vira pedido, e a troca tem intervalo.
	d.esperas.Pescar, d.esperas.Bigorna = 1e6, 1e6
	for n = 1, 60 do
		assert(Missao.trocarPedido(d, n * 100, sorteio) and not Missao.trocarPedido(d, n * 100 + 1, sorteio))
		assert(d.pedido.id ~= "peixe" and d.pedido.id ~= "bigorna")
	end
	return true
end
