-- Giros, chances, bônus das raças e a redefinição da árvore.
return function(rpg)
	local C = require(game:GetService("ReplicatedStorage").Catalogo)
	local E, R, P, T = require(rpg.Evolucao), require(rpg.Racas), require(rpg.PerfilPersonagem), require(rpg.Travessias)
	local soma = 0
	for _, r in C.racas do
		soma += r.chance
		for efeito, valor in r.bonus do assert(C.efeitos[efeito] and valor > 0, r.id) end
		-- O velocímetro e o crítico já chegam ao teto com pontos e árvore.
		assert(not r.bonus.Passo and not r.bonus.CriticoExtra, r.id)
	end
	assert(soma == 100)

	-- Percorrendo a sorte inteira, cada raça sai exatamente na chance escrita.
	local vezes = {}
	for n = 0, 9999 do
		local p = P.novo()
		local id = R.girar(p, n / 10000)
		vezes[id] = (vezes[id] or 0) + 1
	end
	for _, r in C.racas do assert(math.abs(vezes[r.id] / 100 - r.chance) < 0.02, r.id) end

	local p = P.novo()
	assert(p.giros == 5 and p.raca == nil and E.bonus(p).Vida == 0)
	assert(R.girar(p, 0) == "humano" and E.bonus(p).Vida == 5 and p.giros == 4)
	-- A raça nova substitui a anterior, sem somar as duas.
	assert(R.girar(p, 0.9999) == "dragao" and E.bonus(p).Vida == 20 and E.bonus(p).DanoExtra == 10)
	for _ = 1, 3 do assert(R.girar(p, 0.3)) end
	assert(p.giros == 0 and R.girar(p, 0.9999) == nil and p.raca == "anao")

	-- A árvore se refaz uma vez, devolve o que custou e não mexe nos atributos.
	T.adicionarXP(p.progresso, 2000)
	E.creditar(p)
	local cheio = p.pontos.habilidades
	assert(not E.redefinir(p) and p.redefinicoes == 1, "árvore vazia não gasta a redefinição")
	assert(E.gastar(p, "Atributo", "Força"))
	for _, id in { "g1", "g5", "g6", "g2", "g8", "g9", "g11" } do assert(E.gastar(p, "Habilidade", id)) end
	assert(p.pontos.habilidades == cheio - 8)
	assert(E.redefinir(p) and p.pontos.habilidades == cheio and next(p.habilidades) == nil and p.atributos["Força"] == 1)
	assert(E.gastar(p, "Habilidade", "e1") and not E.redefinir(p) and p.habilidades.e1)
	return "Raças: ok"
end
