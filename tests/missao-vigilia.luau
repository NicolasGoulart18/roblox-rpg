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
	assert(Missao.falar(a) and a.missoes.vigilia == "EmCurso")
	assert(not Missao.falar(a), "Entrega antes da derrota foi aceita")
	assert(Missao.derrotar(a) and a.missoes.vigilia == "ParaEntregar")
	assert(a.progresso.xp == 10 and a.saldos.moedas == 5)
	assert(not Missao.derrotar(a), "Derrota contada duas vezes")

	assert(Missao.falar(a) and a.missoes.vigilia == "Concluida")
	assert(not Missao.falar(a), "Entrega duplicada")
	assert(a.progresso.xp == 55 and a.saldos.moedas == 20 and a.inventario[botas] == 1)
	assert(a.saldos.diamantes == 0 and b.saldos.diamantes == 0, "A missão não concede diamantes")
	assert(b.progresso.xp == 0 and b.saldos.moedas == 0 and not b.inventario[botas], "Perfis não são independentes")

	assert(not Missao.equipar(a, "outro_item", true))
	assert(Missao.equipar(a, botas, true) and Missao.estaComBotas(a) and Missao.defesa(a) == 4)
	assert(not Missao.estaComBotas(b) and Missao.defesa(b) == 0)
	assert(not Missao.equipar(a, botas, true) and Missao.defesa(a) == 4)
	assert(Missao.equipar(a, botas, false) and not Missao.estaComBotas(a) and Missao.defesa(a) == 0)
	assert(not Missao.equipar(a, botas, false) and a.inventario[botas] == 1)

	Travessias.adicionarXP(a.progresso, 45)
	assert(a.progresso.nivel == 2 and a.progresso.xp == 100)
	xpInicioNivel, xpProximoNivel = Travessias.limitesXP(a.progresso.nivel)
	assert(xpInicioNivel == 100 and xpProximoNivel == 200)
	return true
end
