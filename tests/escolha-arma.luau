-- Execute no DataModel de servidor, em RPG, com o módulo PerfilPersonagem.
return function(Perfil)
	local novo = Perfil.novo()
	assert(next(novo.inventario) == nil and novo.equipamentos.arma == nil, "O perfil começa sem armas")
	for _, invalida in { "Machado", "Adaga", "Escudo", "", 1, false, {} } do
		assert(not Perfil.escolherArma(novo, invalida), "Só espada ou arco podem ser escolhidos")
	end
	assert(not Perfil.escolherArma(novo, nil) and next(novo.inventario) == nil)

	assert(Perfil.escolherArma(novo, "Espada") and novo.armaInicial == "Espada")
	assert(novo.equipamentos.arma == "Espada" and novo.equipamentos.escudo == "Escudo")
	assert(novo.inventario.Espada == 1 and novo.inventario.Escudo == 1 and not novo.inventario.Arco)
	assert(not Perfil.escolherArma(novo, "Arco") and not novo.inventario.Arco, "A escolha é única")

	local arqueiro = Perfil.novo()
	assert(Perfil.escolherArma(arqueiro, "Arco") and arqueiro.equipamentos.arma == "Arco")
	assert(not arqueiro.inventario.Escudo and arqueiro.equipamentos.escudo == nil, "O arco não leva escudo")
	return true
end
