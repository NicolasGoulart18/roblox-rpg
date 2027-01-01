-- Execute no DataModel de servidor, em RPG, com o módulo PerfilPersonagem.
return function(Perfil)
	local novo = Perfil.novo()
	assert(next(novo.inventario) == nil and novo.equipamentos.arma == nil, "O perfil começa sem armas")
	for _, invalida in { "Machado", "Adaga", "Escudo", "espada_enferrujada", "", 1, false, {} } do
		assert(not Perfil.escolherArma(novo, invalida), "Só espada, arco ou cajado podem ser escolhidos")
	end
	assert(not Perfil.escolherArma(novo, nil) and next(novo.inventario) == nil)

	assert(Perfil.escolherArma(novo, "Espada") and novo.armaInicial == "Espada")
	assert(novo.equipamentos.arma == "espada_enferrujada" and novo.equipamentos.escudo == "escudo_velho")
	assert(novo.inventario.espada_enferrujada == 1 and novo.inventario.escudo_velho == 1)
	assert(not Perfil.escolherArma(novo, "Arco") and not novo.inventario.arco_madeira, "A escolha é única")

	local arqueiro = Perfil.novo()
	assert(Perfil.escolherArma(arqueiro, "Arco") and arqueiro.equipamentos.arma == "arco_madeira")
	assert(not arqueiro.inventario.escudo_velho and arqueiro.equipamentos.escudo == nil, "O arco não leva escudo")

	local mago = Perfil.novo()
	assert(Perfil.escolherArma(mago, "Cajado") and mago.equipamentos.arma == "cajado_aprendiz")
	assert(not mago.inventario.escudo_velho and mago.equipamentos.escudo == nil, "O cajado não leva escudo")
	return true
end
