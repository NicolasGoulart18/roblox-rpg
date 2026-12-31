return function(rpg)
	local E = require(rpg.Evolucao)
	local T = require(rpg.Travessias)
	local p = require(rpg.PerfilPersonagem).novo()
	local C = require(game.ReplicatedStorage.Catalogo)
	assert(not E.gastar(p, "Atributo", "Força"))
	T.adicionarXP(p.progresso, 100)
	E.creditar(p)
	E.creditar(p)
	assert(p.pontos.atributos == 3 and p.pontos.habilidades == 1)
	assert(not E.gastar(p, "Habilidade", "g2"))
	assert(not E.gastar(p, "Atributo", {}))
	assert(not E.gastar(p, "Atributo", "Moedas"))
	for i = 1, 3 do assert(E.gastar(p, "Atributo", "Vitalidade")) end
	assert(not E.gastar(p, "Atributo", "Vitalidade") and E.bonus(p).Vida == 24)
	T.adicionarXP(p.progresso, 1100)
	E.creditar(p)
	for _, a in C.atributos do
		local antes = E.bonus(p)[a[3]]
		assert(E.gastar(p, "Atributo", a[1]) and E.bonus(p)[a[3]] > antes)
	end
	for _, h in C.habilidades do
		local antes = E.bonus(p)[h.efeito]
		assert(E.gastar(p, "Habilidade", h.id) and E.bonus(p)[h.efeito] > antes)
		assert(not E.gastar(p, "Habilidade", h.id))
	end
	assert(p.pontos.habilidades == 0)
	local q = require(rpg.PerfilPersonagem).novo()
	T.adicionarXP(q.progresso, 2200)
	E.creditar(q)
	for _, a in C.atributos do
		if not a[5] then continue end
		for _ = 1, a[5] do assert(E.gastar(q, "Atributo", a[1])) end
		assert(not E.gastar(q, "Atributo", a[1]))
	end
	assert(E.bonus(q).Passo == 2 and E.bonus(q).CriticoExtra == 72)
	for _, id in {"g1","g2","e1"} do assert(E.gastar(q, "Habilidade", id)) end
	assert(E.bonus(q).Passo == 4 and C.corrida.base + E.bonus(q).Passo == C.corrida.teto and E.bonus(q).CriticoExtra == 80)
	return true
end
