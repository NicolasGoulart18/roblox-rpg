-- Execute no servidor, em RPG, com os módulos Casas, MissaoVigilia e Catalogo.
return function(Casas, Missao, C)
	local regra = C.lugares.gaveta
	assert(regra.espera == 600 and regra.moedas[1] == 1 and regra.moedas[2] == 5)
	local function fila(...)
		local v, n = { ... }, 0
		return function()
			n += 1
			return assert(v[n], "Sorteio a mais")
		end
	end
	assert(Casas.sortear(fila(0)) == 0 and Casas.sortear(fila(regra.vazia - 0.001)) == 0, "Gaveta vazia")
	assert(Casas.sortear(fila(regra.vazia, 0)) == 1 and Casas.sortear(fila(0.99, 0.999999)) == 5)
	local vazias, gerador = 0, Random.new(7)
	for _ = 1, 4000 do
		local m = Casas.sortear(function() return gerador:NextNumber() end)
		assert(m >= 0 and m <= 5 and m % 1 == 0)
		if m == 0 then vazias += 1 end
	end
	assert(math.abs(vazias / 4000 - regra.vazia) < 0.04, "Chance de gaveta vazia fora do combinado")

	local p = Missao.novo()
	p.saldos.moedas = 3
	assert(Missao.cobrar(p, 2) == 2 and p.saldos.moedas == 1)
	assert(Missao.cobrar(p, 5) == 1 and p.saldos.moedas == 0, "A bolsa não fica negativa")
	assert(Missao.cobrar(p, 5) == 0 and Missao.cobrar(p, -4) == 0 and Missao.cobrar(p, 0 / 0) == 0 and p.saldos.moedas == 0)

	local dono = C.inimigos.morador
	assert(dono.xp == 0 and not dono.bicho, "Vencer o dono não paga nada")
	return "Gavetas: ok"
end
