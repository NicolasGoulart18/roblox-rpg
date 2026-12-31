-- Execute com o módulo ReplicatedStorage.Catalogo.
return function(C)
	local espada, arco = C.status("espada_enferrujada"), C.status("arco_madeira")
	assert(espada.dano == 5 and espada.velocidade == 1.7)
	assert(arco.dano == 6 and arco.velocidade == 1.1)
	assert(C.status("escudo_velho") == nil and C.status("botas_couro") == nil and C.status("inexistente") == nil)
	assert(C.numero(5) == "5" and C.numero(5.5) == "5,5" and C.numero(5.25) == "5,3")

	-- Toda arma nova supera a anterior, por raridade e por nível.
	for tipo in C.armas do
		local anterior = 0
		for _, raridade in { "Inicial", "Comum", "Raro", "Épico" } do
			local dano = C.calcular(tipo, raridade, 1).dano
			assert(dano > anterior)
			anterior = dano
			for nivel = 2, 30 do
				assert(C.calcular(tipo, raridade, nivel).dano > C.calcular(tipo, raridade, nivel - 1).dano)
			end
		end
	end
	assert(C.calcular("Espada", "Épico", 1).dano == 10)
	assert(C.calcular("Espada", "Lendário", 1) == nil and C.calcular("Lança", "Raro", 1) == nil)
	return true
end
