-- Execute no servidor, em RPG, com os módulos MissaoVigilia e Catalogo.
return function(Missao, C)
	local p = Missao.novo()
	p.armaInicial, p.equipamentos.arma, p.inventario.espada_enferrujada = "Espada", "espada_enferrujada", 1
	local function bolsa(itens, moedas)
		p.inventario, p.saldos.moedas = itens, moedas
	end

	-- Três comuns do mesmo tipo viram uma rara, e as moedas saem uma vez.
	bolsa({ sabre_bandido = 2, espada_ferreiro = 1, arco_caca = 3 }, 30)
	local nova = Missao.juntar(p, { "sabre_bandido", "sabre_bandido", "espada_ferreiro" })
	assert(nova == "espada_dobrada" and p.inventario.espada_dobrada == 1 and p.saldos.moedas == 0)
	assert(not p.inventario.sabre_bandido and not p.inventario.espada_ferreiro and p.inventario.arco_caca == 3)

	-- Recusas não gastam nada.
	local function recusa(ids, motivo)
		local antes, moedas = table.clone(p.inventario), p.saldos.moedas
		local id, porque = Missao.juntar(p, ids)
		assert(not id and porque == motivo, "Devia recusar por " .. motivo)
		assert(p.saldos.moedas == moedas)
		for chave, n in antes do assert(p.inventario[chave] == n) end
	end
	recusa({ "arco_caca", "arco_caca", "arco_caca" }, "Moedas")
	p.saldos.moedas = 1000
	recusa({ "arco_caca", "arco_caca" }, "Escolha")
	recusa({ "arco_caca", "arco_caca", "espada_dobrada" }, "Escolha")
	recusa({ "arco_caca", "arco_caca", "nada" }, "Escolha")
	recusa({ "botas_couro", "botas_couro", "botas_couro" }, "Escolha")
	bolsa({ machado_chefe = 3, sabre_bandido = 2, espada_enferrujada = 3 }, 1000)
	recusa({ "machado_chefe", "machado_chefe", "machado_chefe" }, "Escolha")
	recusa({ "sabre_bandido", "sabre_bandido", "sabre_bandido" }, "Escolha")
	recusa({ "espada_enferrujada", "espada_enferrujada", "espada_enferrujada" }, "Escolha")

	-- A arma em uso não entra.
	bolsa({ sabre_bandido = 3 }, 1000)
	p.equipamentos.arma = "sabre_bandido"
	recusa({ "sabre_bandido", "sabre_bandido", "sabre_bandido" }, "Escolha")
	p.inventario.sabre_bandido = 4
	assert(Missao.juntar(p, { "sabre_bandido", "sabre_bandido", "sabre_bandido" }) == "espada_dobrada" and p.inventario.sabre_bandido == 1)

	-- Raras viram épicas, e épica nenhuma de chefe sai da forja.
	bolsa({ arco_saque = 1, arco_reforcado = 2 }, 120)
	assert(Missao.juntar(p, { "arco_saque", "arco_reforcado", "arco_reforcado" }) == "arco_mestre" and p.saldos.moedas == 0)
	for _, lista in C.forja.resultados do
		for raridade, id in lista do assert(C.itens[id].raridade == raridade and id ~= "machado_chefe") end
	end

	-- Venda: só repetida, e a última fica.
	bolsa({ sabre_bandido = 2, colete_couro = 2, espada_enferrujada = 2 }, 0)
	assert(Missao.vender(p, "sabre_bandido") and p.saldos.moedas == 20 and not Missao.vender(p, "sabre_bandido"))
	assert(not Missao.vender(p, "colete_couro") and not Missao.vender(p, "espada_enferrujada") and not Missao.vender(p, "nada"))
	-- Juntar nunca dá lucro na revenda.
	for de, receita in C.forja.receitas do
		assert(C.venda[receita.para] < C.venda[de] * C.forja.quantas + receita.moedas)
	end

	-- Saque: vem na garantia, do tipo em uso, e o chefe não solta arma.
	bolsa({}, 0)
	p.semSaque, p.equipamentos.arma = 0, "arco_madeira"
	for _ = 1, C.saques.garantia - 1 do assert(not Missao.sortearSaque(p, "bandido", function() return 0.999 end)) end
	local sorte = { 0.999, 0 }
	assert(Missao.sortearSaque(p, "bandido", function() return table.remove(sorte, 1) end) == "arco_caca" and p.semSaque == 0)
	-- Três cajados viram um melhor.
	local m = Missao.novo()
	m.armaInicial, m.saldos.moedas, m.inventario.cajado_andarilho, m.inventario.cajado_saque = "Cajado", 150, 3, 3
	assert(Missao.juntar(m, { "cajado_andarilho", "cajado_andarilho", "cajado_andarilho" }) == "cajado_reforcado")
	assert(Missao.juntar(m, { "cajado_saque", "cajado_saque", "cajado_saque" }) == "cajado_mestre" and m.saldos.moedas == 0)

	-- Fora do tipo em uso, as outras armas saem por igual. O machado conta como arma de perto.
	local function saque(arma, ...)
		local v, n = { ... }, 0
		p.semSaque, p.equipamentos.arma = 0, arma
		return Missao.sortearSaque(p, "bandido", function() n += 1 return v[n] end)
	end
	assert(saque("cajado_aprendiz", 0, 0) == "cajado_andarilho" and saque("machado_chefe", 0, 0) == "sabre_bandido")
	assert(saque("cajado_aprendiz", 0, 0.9, 0) == "sabre_bandido" and saque("cajado_aprendiz", 0, 0.9, 0.9) == "arco_caca")
	assert(saque("espada_enferrujada", 0, 0.9, 0.9999999) == "cajado_andarilho")
	-- Todo tipo que a forja melhora tem a rara e a épica no catálogo.
	for tipo, resultado in C.forja.resultados do
		for raridade, id in resultado do assert(C.itens[id].tipo == tipo and C.itens[id].raridade == raridade, id) end
	end
	assert(not Missao.sortearSaque(p, "chefe", function() return 0 end))
	return true
end
