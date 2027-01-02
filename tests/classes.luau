-- Execute no DataModel de servidor, em RPG, com a pasta dos módulos.
return function(RPG)
	local Catalogo = require(game:GetService("ReplicatedStorage").Catalogo)
	local Perfil, Evolucao = require(RPG.PerfilPersonagem), require(RPG.Evolucao)
	local PRECO = Catalogo.trocaDeClasse

	assert(#Catalogo.classes == 3 and Catalogo.classe("bruxa") == nil and Catalogo.classe(1) == nil and Catalogo.classe(nil) == nil)
	assert(Catalogo.serveNaClasse("guerreiro", "Espada") and Catalogo.serveNaClasse("guerreiro", "Machado") and not Catalogo.serveNaClasse("guerreiro", "Arco"))
	assert(Catalogo.serveNaClasse("arqueiro", "Arco") and not Catalogo.serveNaClasse("arqueiro", "Espada"))
	assert(Catalogo.serveNaClasse("mago", "Cajado") and not Catalogo.serveNaClasse("mago", "Espada") and not Catalogo.serveNaClasse("guerreiro", "Cajado") and not Catalogo.serveNaClasse("arqueiro", "Cajado"))
	assert(Catalogo.deLonge("Arco") and Catalogo.deLonge("Cajado") and not Catalogo.deLonge("Espada") and not Catalogo.deLonge(nil) and not Catalogo.deLonge("nada"))
	assert(not Catalogo.serveNaClasse("guerreiro", nil) and not Catalogo.serveNaClasse(nil, "Espada"))

	-- Primeira escolha: uma só, com a arma da classe.
	local p = Perfil.novo()
	for _, invalida in { "Espada", "Cajado", "bruxa", "", 1, false, {} } do assert(not Perfil.escolherClasse(p, invalida)) end
	assert(not Perfil.trocarClasse(p, "guerreiro"), "Sem classe não há troca")
	assert(Perfil.escolherClasse(p, "guerreiro") and p.classe == "guerreiro" and p.equipamentos.arma == "espada_enferrujada")
	assert(not Perfil.escolherClasse(p, "arqueiro") and p.classe == "guerreiro")

	-- Bônus só da classe atual.
	local limpo = Perfil.novo()
	local base, com = Evolucao.bonus(limpo), Evolucao.bonus(p)
	assert(com.Vida - base.Vida == 10 and com.ArcoExtra == base.ArcoExtra)

	-- Troca: recusa sem moedas ou para a mesma classe, sem cobrar.
	p.saldos.moedas = PRECO - 1
	local ok, motivo = Perfil.trocarClasse(p, "arqueiro")
	assert(not ok and motivo == "SemMoedas" and p.saldos.moedas == PRECO - 1 and p.classe == "guerreiro")
	p.saldos.moedas = PRECO * 3
	ok, motivo = Perfil.trocarClasse(p, "guerreiro")
	assert(not ok and motivo == "MesmaClasse" and p.saldos.moedas == PRECO * 3)
	assert(not Perfil.trocarClasse(p, "bruxa") and p.saldos.moedas == PRECO * 3)

	-- Sem arco: recebe o inicial. O escudo sai das costas e fica na bolsa.
	assert(Perfil.trocarClasse(p, "arqueiro") and p.saldos.moedas == PRECO * 2 and p.classe == "arqueiro")
	assert(p.equipamentos.arma == "arco_madeira" and p.equipamentos.escudo == nil and p.inventario.escudo_velho == 1 and p.inventario.espada_enferrujada == 1)
	assert(Evolucao.bonus(p).ArcoExtra - base.ArcoExtra == 5 and Evolucao.bonus(p).Vida == base.Vida)

	-- De volta: não duplica peças e escolhe a melhor arma de perto.
	local melhor, forca = nil, 0
	for id, item in Catalogo.itens do
		local s = Catalogo.status(id)
		if s and item.tipo == "Espada" and s.dano * s.velocidade > forca then melhor, forca = id, s.dano * s.velocidade end
	end
	p.inventario[melhor] = 1
	assert(Perfil.trocarClasse(p, "guerreiro") and p.equipamentos.arma == melhor and p.equipamentos.escudo == "escudo_velho")
	assert(p.inventario.espada_enferrujada == 1 and p.inventario.escudo_velho == 1 and p.saldos.moedas == PRECO)

	-- Quem já usa uma arma da nova classe continua com ela.
	p.equipamentos.arma, p.equipamentos.escudo = "arco_madeira", nil
	assert(Perfil.trocarClasse(p, "arqueiro") and p.equipamentos.arma == "arco_madeira" and p.saldos.moedas == 0)

	-- Arqueiro que já lutava de perto: guarda a arma em uso e ganha o escudo.
	local a = Perfil.novo()
	assert(Perfil.escolherClasse(a, "arqueiro"))
	a.saldos.moedas, a.inventario.sabre_bandido, a.equipamentos.arma = PRECO, 1, "sabre_bandido"
	assert(Perfil.trocarClasse(a, "guerreiro") and a.equipamentos.arma == "sabre_bandido")
	assert(a.equipamentos.escudo == "escudo_velho" and a.inventario.escudo_velho == 1)

	-- Mago: cajado inicial sem escudo e fôlego a mais. Na troca, recebe o cajado e guarda o resto.
	local m = Perfil.novo()
	assert(Perfil.escolherClasse(m, "mago") and m.equipamentos.arma == "cajado_aprendiz" and m.equipamentos.escudo == nil)
	assert(Evolucao.bonus(m).RegenExtra - base.RegenExtra == 2 and Evolucao.bonus(m).ArcoExtra == base.ArcoExtra)
	m.saldos.moedas = PRECO * 2
	assert(Perfil.trocarClasse(m, "guerreiro") and m.equipamentos.arma == "espada_enferrujada" and m.equipamentos.escudo == "escudo_velho")
	m.inventario.cajado_mestre = 1
	assert(Perfil.trocarClasse(m, "mago") and m.equipamentos.arma == "cajado_mestre" and m.equipamentos.escudo == nil and m.inventario.escudo_velho == 1)

	-- Graus: por classe, só com nível, um de cada vez, e a vantagem cresce junto.
	local g = Perfil.novo()
	assert(Perfil.grau(g) == 1 and Perfil.proximoGrau(g) == nil, "Sem classe não há prova")
	assert(Perfil.escolherClasse(g, "guerreiro"))
	local nada, falta = Perfil.proximoGrau(g)
	assert(nada == nil and falta == "FaltaNivel" and not Perfil.graduar(g, "guerreiro", 2) and g.saldos.moedas == 0)
	g.progresso.nivel = Catalogo.graus[2].nivel
	assert(Perfil.proximoGrau(g) == 2 and not Perfil.graduar(g, "mago", 2) and not Perfil.graduar(g, "guerreiro", 3))
	assert(Perfil.graduar(g, "guerreiro", 2) and Perfil.grau(g) == 2 and g.saldos.moedas == Catalogo.graus[2].moedas)
	assert(not Perfil.graduar(g, "guerreiro", 2) and g.saldos.moedas == Catalogo.graus[2].moedas, "A prova paga uma vez")
	assert(Evolucao.bonus(g).Vida - base.Vida == 20 and Catalogo.vantagem(Catalogo.classe("guerreiro"), 2):find("20"))
	g.progresso.nivel = Catalogo.graus[#Catalogo.graus].nivel
	g.saldos.moedas = PRECO
	assert(Perfil.trocarClasse(g, "mago") and Perfil.grau(g) == 1 and g.graus.guerreiro == 2, "Cada classe tem o próprio grau")
	for n = 2, #Catalogo.graus do assert(Perfil.graduar(g, "mago", n)) end
	-- Cada evolução é mais rara e mais forte que a anterior.
	for n = 2, #Catalogo.graus do
		local antes, agora = Catalogo.graus[n - 1], Catalogo.graus[n]
		assert(agora.nivel > antes.nivel and agora.dano > antes.dano and agora.golpe > antes.golpe and agora.moedas > (antes.moedas or 0))
	end
	assert(Catalogo.graus[2].nivel == 30)
	for _, c in Catalogo.classes do assert(c.segundo.espera > 0 and c.segundo.forca > 0 and Catalogo.premioDoGrau(c, 2)[1]:find(c.segundo.nome, 1, true)) end
	-- Todo grau tem nome nas três classes, e todo grau depois do primeiro tem prova e visual.
	for _, c in Catalogo.classes do
		assert(#Catalogo.nomesDosGraus[c.id] == #Catalogo.graus)
		for n = 2, #Catalogo.graus do
			local prova = Catalogo.provaDoGrau(c.id, n)
			assert(prova and prova.tempo > 0 and Catalogo.graus[n].visual and Catalogo.graus[n].moedas > 0 and (prova.total or #prova.ondas > 0))
			for _, onda in prova.ondas or {} do for _, tipo in onda do assert(Catalogo.inimigos[tipo]) end end
		end
	end
	assert(Catalogo.vantagem(Catalogo.classe("arqueiro"), 2):find("10"))
	local fim, maximo = Perfil.proximoGrau(g)
	assert(fim == nil and maximo == "GrauMaximo" and Evolucao.bonus(g).RegenExtra - base.RegenExtra == 10)
	return true
end
