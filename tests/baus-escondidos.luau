-- Execute no servidor, em RPG, com os módulos MissaoVigilia e Catalogo.
return function(Missao, C)
	local regras = C.baus.escondidos
	local soma = 0
	for _, tipo in regras.tipos do
		soma += tipo.chance
		assert(tipo.moedas[1] <= tipo.moedas[2] and tipo.item <= 1)
		for _, id in tipo.itens do
			assert(C.itens[id] and C.itens[id].espaco == "arma" and C.itens[id].raridade == tipo.raridade, id)
		end
	end
	assert(math.abs(soma - 1) < 1e-9, "As chances dos tipos devem somar 1")

	-- Fila de sorteios combinados.
	local function fila(...)
		local v, n = { ... }, 0
		return function()
			n += 1
			return assert(v[n], "Sorteio a mais")
		end
	end
	assert(Missao.tipoDeEscondido(fila(0)) == 1 and Missao.tipoDeEscondido(fila(0.79)) == 1)
	assert(Missao.tipoDeEscondido(fila(0.81)) == 2 and Missao.tipoDeEscondido(fila(0.98)) == 3)
	assert(Missao.tipoDeEscondido(fila(0.999999)) == 3)

	local p = Missao.novo()
	assert(not Missao.abrirEscondido(p, 1, fila(0, 0, 0)), "Sem arma escolhida não abre")
	p.armaInicial = "Espada"
	assert(not Missao.abrirEscondido(p, 9, fila(0, 0, 0)))
	assert(p.saldos.moedas == 0)

	-- Só moedas, no menor e no maior valor.
	local premio = Missao.abrirEscondido(p, 1, fila(0, 0.5))
	assert(premio.moedas == 10 and not premio.item and p.saldos.moedas == 10)
	premio = Missao.abrirEscondido(p, 1, fila(0.999999, 0.5))
	assert(premio.moedas == 25 and p.saldos.moedas == 35)

	-- Arma repetida soma na bolsa.
	Missao.abrirEscondido(p, 1, fila(0, 0, 0))
	premio = Missao.abrirEscondido(p, 1, fila(0, 0, 0))
	assert(premio.item == "sabre_bandido" and premio.total == 2 and p.inventario.sabre_bandido == 2)

	-- O de ouro sempre traz uma rara.
	premio = Missao.abrirEscondido(p, 3, fila(0.999999, 0.999999, 0.999999))
	assert(premio.moedas == 100 and premio.item == "cajado_saque" and premio.raridade == "Raro")
	return "Baús escondidos: ok"
end
