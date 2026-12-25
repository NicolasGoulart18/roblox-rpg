-- Execute no DataModel de servidor, em RPG, ao lado de MissaoVigilia.
return function(Missao, Travessias)
	local a = Missao.novo()
	local b = Missao.novo()
	local botas = Missao.BOTAS

	assert(not Missao.derrotar(a), "Derrota antes de aceitar não deve conceder progresso")
	assert(not Missao.equipar(a, botas, true), "As botas precisam estar no inventário")
	assert(Missao.falar(a) and a.missao == "EmCurso")
	assert(not Missao.falar(a), "Entrega antes da derrota foi aceita")
	assert(Missao.derrotar(a) and a.missao == "ParaEntregar")
	assert(a.progresso.xp == 10 and a.moedas == 5)
	assert(not Missao.derrotar(a), "Derrota contada duas vezes")

	assert(Missao.falar(a) and a.missao == "Concluida")
	assert(not Missao.falar(a), "Entrega duplicada")
	assert(a.progresso.xp == 55 and a.moedas == 20 and a.inventario[botas])
	assert(b.progresso.xp == 0 and b.moedas == 0 and not b.inventario[botas], "Perfis não são independentes")

	assert(not Missao.equipar(a, "outro_item", true))
	assert(Missao.equipar(a, botas, true) and Missao.defesa(a) == 4)
	assert(not Missao.equipar(a, botas, true) and Missao.defesa(a) == 4)
	assert(Missao.equipar(a, botas, false) and Missao.defesa(a) == 0)
	assert(not Missao.equipar(a, botas, false) and a.inventario[botas])

	Travessias.adicionarXP(a.progresso, 45)
	assert(a.progresso.nivel == 2 and a.progresso.xp == 100)
	return true
end
