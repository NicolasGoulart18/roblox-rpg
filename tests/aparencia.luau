-- Listas, conferência do pedido e o que a aparência muda no corpo.
return function(rpg)
	local RS = game:GetService("ReplicatedStorage")
	local C, A = require(RS.Catalogo), require(RS.Aparencia)
	local P, R, T = require(rpg.PerfilPersonagem), require(rpg.Racas), require(rpg.Trajes)
	local moldes = RS["Aparência da Vigília"]
	-- Toda opção das listas tem malha, desenho ou cor de verdade.
	for _, o in C.aparencia.cabelo do assert(o.id == "avatar" or o.id == "careca" or moldes:FindFirstChild("Cabelo_" .. o.id), o.id) end
	for _, o in C.aparencia.barba do assert(o.id == "nenhuma" or moldes:FindFirstChild("Barba_" .. o.id), o.id) end
	for _, o in C.aparencia.rosto do assert(o.id == "avatar" or moldes:GetAttribute("Rosto_" .. o.id), o.id) end
	for _, campo in { "corCabelo", "pele", "roupa" } do
		for _, o in C.aparencia[campo] do assert(o.cor or o.id == "avatar", o.id) end
	end

	local p = P.novo()
	assert(p.aparencia ~= P.novo().aparencia and p.aparencia.cabelo == "avatar" and p.aparencia.roupa == "mar")
	local boa = { cabelo = "Curto", corCabelo = "ruivo", rosto = "Gentil", barba = "Cheia", pele = "ebano", roupa = "vinho", moedas = 999 }
	local limpa = C.conferirAparencia(boa)
	assert(limpa and limpa ~= boa and limpa.moedas == nil and limpa.pele == "ebano")
	for campo, ruim in { cabelo = "Cabeca", corCabelo = "avatar", rosto = 3, barba = {}, pele = "orc", roupa = "" } do
		local errada = table.clone(boa)
		errada[campo] = ruim
		assert(not C.conferirAparencia(errada), campo)
		errada[campo] = nil
		assert(not C.conferirAparencia(errada), campo)
	end
	assert(not C.conferirAparencia(nil) and not C.conferirAparencia("Curto") and not C.conferirAparencia({}))

	-- Num boneco parado: veste, troca de raça, põe o elmo e volta ao avatar.
	local b = game:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	b.Parent = workspace
	local corpo = b:FindFirstChildOfClass("BodyColors")
	local antes = Color3.fromRGB(200, 150, 120)
	corpo.HeadColor3, corpo.TorsoColor3 = antes, antes
	T.vestir(b, "Jogador")
	local ok, erro = pcall(function()
		local function grupo(nome) return b["Aparência da Vigília"]:FindFirstChild(nome) end
		local function cor(id) return C.opcaoAparencia("pele", id).cor:ToHex() end
		A.vestir(b, limpa, nil)
		R.vestir(b, "elfo")
		assert(grupo("Cabelo") and grupo("Barba") and grupo("Rosto"):FindFirstChildOfClass("Decal") and b.Head.Transparency == 1)
		assert(corpo.HeadColor3:ToHex() == cor("ebano"))
		-- Mudar o tom repinta as orelhas, por fora e por dentro.
		local orelha, dentro = b["Raça da Vigília"]["Orelha"], b["Raça da Vigília"]["Dentro da orelha"]
		local antesDentro = dentro.Color
		local clara = table.clone(limpa)
		clara.pele = "clara"
		A.vestir(b, clara, "elfo")
		assert(orelha.Color:ToHex() == cor("clara") and dentro.Color ~= antesDentro and dentro.Color ~= orelha.Color)
		A.vestir(b, limpa, "elfo")
		-- Sem a peça nova no lugar, a cabeça do avatar aparece.
		b["Aparência da Vigília"]:Destroy()
		A.esconder(b, limpa)
		assert(b.Head.Transparency == 0)
		A.vestir(b, limpa, "elfo")
		assert(b.Head.Transparency == 1)
		T.vestir(b, "Jogador") -- o traje refeito mantém a cor escolhida
		assert(b["Traje da costa"].Manto.Color:ToHex() == C.opcaoAparencia("roupa", "vinho").cor:ToHex())
		A.vestir(b, limpa, "orc")
		assert(corpo.HeadColor3:ToHex() == C.raca("orc").pele:ToHex())
		A.vestir(b, limpa, "anao")
		assert(not grupo("Barba") and corpo.HeadColor3:ToHex() == cor("ebano"))
		T.capacete(b, "elmo_remendado")
		A.esconder(b, limpa)
		assert(grupo("Cabelo").Transparency == 1)
		T.capacete(b, nil)
		A.esconder(b, limpa)
		assert(grupo("Cabelo").Transparency == 0)
		A.vestir(b, C.aparenciaInicial(), nil)
		assert(#b["Aparência da Vigília"]:GetChildren() == 0 and b.Head.Transparency == 0)
		assert(corpo.HeadColor3:ToHex() == antes:ToHex() and corpo.TorsoColor3:ToHex() == antes:ToHex())
	end)
	b:Destroy()
	assert(ok, erro)
	return "aparencia ok"
end
