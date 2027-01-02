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
	assert(not E.gastar(p, "Habilidade", "g2") and not E.gastar(p, "Habilidade", C.INICIO))
	assert(not E.gastar(p, "Atributo", {}))
	assert(not E.gastar(p, "Atributo", "Moedas"))
	for i = 1, 3 do assert(E.gastar(p, "Atributo", "Vitalidade")) end
	assert(not E.gastar(p, "Atributo", "Vitalidade") and E.bonus(p).Vida == 24)
	T.adicionarXP(p.progresso, 70000)
	E.creditar(p)
	for _, a in C.atributos do
		local antes = E.bonus(p)[a[3]]
		assert(E.gastar(p, "Atributo", a[1]) and E.bonus(p)[a[3]] > antes)
	end
	-- Um caminho só, passando por uma ponte entre ramos: o vizinho abre, o distante não.
	assert(E.gastar(p, "Habilidade", "g1") and not E.gastar(p, "Habilidade", "d5"))
	assert(E.gastar(p, "Habilidade", "g3") and E.gastar(p, "Habilidade", "d5") and not E.gastar(p, "Habilidade", "d4"))
	-- Todo nó se alcança a partir do começo, custa o que diz e melhora o efeito dele.
	local total, gasto, falta = 0, 0, {}
	for _, h in C.habilidades do
		total += h.custo
		assert(C.efeitos[h.efeito] and h.valor > 0)
		if p.habilidades[h.id] then gasto += h.custo else falta[h.id] = h end
	end
	local inicial = p.pontos.habilidades
	local avancou = true
	while avancou do
		avancou = false
		for id, h in falta do
			local antes, saldo = E.bonus(p)[h.efeito], p.pontos.habilidades
			if E.gastar(p, "Habilidade", id) then
				assert(E.bonus(p)[h.efeito] > antes and p.pontos.habilidades == saldo - h.custo)
				assert(not E.gastar(p, "Habilidade", id))
				falta[id], avancou = nil, true
			end
		end
	end
	assert(next(falta) == nil and #C.habilidades == 39 and p.pontos.habilidades == inicial - (total - gasto))
	-- Sem pontos para o custo, o nó não abre.
	local pobre = require(rpg.PerfilPersonagem).novo()
	for _, id in { "g1", "g5", "g6", "g2", "g8", "g9" } do pobre.habilidades[id] = true end
	pobre.pontos.habilidades = 1
	assert(not E.gastar(pobre, "Habilidade", "g11") and pobre.pontos.habilidades == 1)
	-- Gastos de fôlego nunca zeram.
	assert(E.bonus(p).GuardaFolego < 14 and E.bonus(p).EsquivaFolego < 20)
	local q = require(rpg.PerfilPersonagem).novo()
	T.adicionarXP(q.progresso, 70000)
	E.creditar(q)
	for _, a in C.atributos do
		if not a[5] then continue end
		for _ = 1, a[5] do assert(E.gastar(q, "Atributo", a[1])) end
		assert(not E.gastar(q, "Atributo", a[1]))
	end
	assert(E.bonus(q).Passo == 2 and E.bonus(q).CriticoExtra == 72)
	for _, id in { "g1", "g5", "g6", "g2", "g8", "g9", "e1", "e2", "e6", "e3", "e8" } do assert(E.gastar(q, "Habilidade", id)) end
	assert(E.bonus(q).Passo == 4 and C.corrida.base + E.bonus(q).Passo == C.corrida.teto and E.bonus(q).CriticoExtra == 80)
	-- Curva: cada nível custa mais que o anterior, e nível e limites sempre concordam.
	local custo = 0
	for nivel = 1, 400 do
		local inicio, fim = T.limitesXP(nivel)
		assert(fim - inicio > custo)
		custo = fim - inicio
		local r = T.novo()
		T.adicionarXP(r, inicio)
		assert(r.nivel == nivel)
		T.adicionarXP(r, custo - 1)
		assert(r.nivel == nivel)
		T.adicionarXP(r, 1)
		assert(r.nivel == nivel + 1)
	end
	-- Todo nível dá pelo menos um ponto, e nunca mais habilidade do que a árvore cabe.
	for nivel = 2, 400 do
		local a, h = C.pontosAte(nivel)
		local b, i = C.pontosAte(nivel - 1)
		assert(a >= b and h >= i and a + h > b + i and h <= total)
	end
	-- Prêmios dos níveis: pagos uma vez, e só depois da classe escolhida.
	local P = require(rpg.PerfilPersonagem)
	local z = P.novo()
	local giros, refazer = z.giros, z.redefinicoes
	T.adicionarXP(z.progresso, (T.limitesXP(30)))
	E.creditar(z)
	assert(z.saldos.moedas == 0 and z.premiado == 1 and z.pontos.habilidades == 29)
	assert(P.escolherClasse(z, "mago"))
	E.creditar(z)
	E.creditar(z)
	assert(z.saldos.moedas == 590 and z.giros == giros + 2 and z.redefinicoes == refazer + 1 and z.inventario.cajado_saque == 1 and z.premiado == 30)
	assert(C.premioDoNivel(30) == nil and C.premioDoNivel(40) and C.proximoPremio(1) == 5 and C.proximoPremio(25) == 40)
	return true
end
