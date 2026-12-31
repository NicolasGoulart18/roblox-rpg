-- Execute no DataModel de servidor, em RPG, ao lado de MissaoVigilia.
return function(Missao, Travessias)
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
	assert(a.progresso.xp == 200 and a.progresso.nivel == 3 and a.saldos.moedas == 30 and a.inventario[botas] == 1)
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
	Travessias.adicionarXP(c.progresso, 400)
	assert(c.progresso.nivel == 5 and not Missao.aceitarCarga(c), "A segunda missão exige a primeira")
	c.missoes.vigilia = "Concluida"
	assert(Missao.aceitarCarga(c) and not Missao.aceitarCarga(c))
	assert(not Missao.recolherCarga(c) and not Missao.entregarCarga(c))
	assert(Missao.derrotarGuarda(c) and c.missoes.carga == "EmCurso" and not Missao.recolherCarga(c))
	assert(Missao.derrotarGuarda(c) and c.missoes.carga == "ParaRecolher" and not Missao.derrotarGuarda(c))
	assert(not Missao.entregarCarga(c) and Missao.recolherCarga(c) and not Missao.recolherCarga(c))
	assert(Missao.entregarCarga(c) and not Missao.entregarCarga(c) and not Missao.aceitarCarga(c))
	assert(c.progresso.xp == 560 and c.saldos.moedas == 40 and c.inventario.colete_couro == 1)
	assert(Missao.equipar(c, "colete_couro", true) and c.equipamentos.Peitoral == "colete_couro" and Missao.defesa(c) == 5)
	c.inventario[botas] = 1
	assert(Missao.equipar(c, botas, true) and Missao.defesa(c) == 9 and Missao.equipar(c, botas, false))
	assert(not Missao.equipar(c, "espada_enferrujada", true) and Missao.equipar(c, "colete_couro", false) and Missao.defesa(c) == 0)

	Travessias.adicionarXP(a.progresso, 100)
	assert(a.progresso.nivel == 4 and a.progresso.xp == 300)
	xpInicioNivel, xpProximoNivel = Travessias.limitesXP(a.progresso.nivel)
	assert(xpInicioNivel == 300 and xpProximoNivel == 400)
	return true
end
