-- Execute no servidor, em RPG, com os módulos Pesca e Catalogo.
return function(Pesca, C)
	local r = C.lugares.pesca
	local soma, media = 0, 0
	for _, peixe in r.peixes do
		assert(peixe.chance > 0 and peixe.moedas > 0 and peixe.moedas % 1 == 0)
		soma += peixe.chance
		media += peixe.chance * peixe.moedas
	end
	assert(math.abs(soma - 1) < 1e-9, "As chances somam 1")
	-- Pescar não pode render mais por minuto do que as missões.
	assert(media * r.cardume <= 15 and r.espera >= 300, "Pesca pagando demais")
	assert(Pesca.sortear(0) == 1 and Pesca.sortear(0.999999) == #r.peixes)
	local vezes, gerador = table.create(#r.peixes, 0), Random.new(5)
	for _ = 1, 6000 do vezes[Pesca.sortear(gerador:NextNumber())] += 1 end
	for i, peixe in r.peixes do assert(math.abs(vezes[i] / 6000 - peixe.chance) < 0.03, "Chance fora do combinado") end
	assert(Pesca.julgar(9.99, 10) == "Cedo" and Pesca.julgar(10, 10) == "Pegou")
	assert(Pesca.julgar(10 + r.janela, 10) == "Pegou" and Pesca.julgar(10.01 + r.janela, 10) == "Tarde")
	return "Pesca: ok"
end
