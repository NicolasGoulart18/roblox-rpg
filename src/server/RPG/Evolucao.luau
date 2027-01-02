--!strict
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Perfil = require(script.Parent.PerfilPersonagem)
type Dados = Perfil.Dados
local E = {}

function E.creditar(p: Dados)
	local saldo = p.pontos
	local nivel = p.progresso.nivel
	if nivel > saldo.nivelCreditado then
		local atributos, habilidades = C.pontosAte(nivel)
		local antes, antesDaArvore = C.pontosAte(saldo.nivelCreditado)
		saldo.atributos += atributos - antes
		saldo.habilidades += habilidades - antesDaArvore
		saldo.nivelCreditado = nivel
	end
	-- Prêmios dos níveis marcados. Sem classe ainda não dá para saber a arma.
	local classe = C.classe(p.classe)
	if not classe then return end
	while p.premiado < nivel do
		p.premiado += 1
		local premio = C.premioDoNivel(p.premiado)
		if not premio then continue end
		p.saldos.moedas += premio.moedas
		p.giros += premio.giros or 0
		p.redefinicoes += premio.redefinicoes or 0
		if premio.arma then
			local id = C.armasRaras[classe.arma]
			p.inventario[id] = (p.inventario[id] or 0) + 1
		end
	end
end

function E.gastar(p: Dados, tipo: unknown, id: unknown): boolean
	if typeof(id) ~= "string" or #id > 32 then return false end
	if tipo == "Atributo" and p.pontos.atributos > 0 then
		for _, a in C.atributos do
			if id == a[1] then
				local atual = p.atributos[id] or 0
				-- Reserva espaço para Marcha, Precisão, Couraça e botas, em qualquer ordem.
				if a[5] and atual >= a[5] then return false end
				p.atributos[id] = atual + 1
				p.pontos.atributos -= 1
				return true
			end
		end
	elseif tipo == "Habilidade" and not p.habilidades[id] then
		local h = C.habilidade(id)
		if h and p.pontos.habilidades >= h.custo and C.aberta(id, function(outro) return p.habilidades[outro] == true end) then
			p.habilidades[id] = true
			p.pontos.habilidades -= h.custo
			return true
		end
	end
	return false
end

-- Devolve todos os pontos da árvore. Os atributos ficam como estão.
function E.redefinir(p: Dados): boolean
	if p.redefinicoes < 1 or next(p.habilidades) == nil then return false end
	for _, h in C.habilidades do
		if p.habilidades[h.id] then p.pontos.habilidades += h.custo end
	end
	p.habilidades = {}
	p.redefinicoes -= 1
	return true
end

function E.bonus(p: Dados): { [string]: number }
	local b: { [string]: number } = {}
	for efeito in C.efeitos do b[efeito] = 0 end
	for _, a in C.atributos do b[a[3]] += (p.atributos[a[1]] or 0) * a[4] end
	for _, h in C.habilidades do
		if p.habilidades[h.id] then b[h.efeito] += h.valor end
	end
	local raca = C.raca(p.raca)
	if raca then
		for efeito, valor in raca.bonus do b[efeito] += valor end
	end
	local classe = C.classe(p.classe)
	if classe then
		local vezes = C.graus[Perfil.grau(p)].vantagem
		for efeito, valor in classe.bonus do b[efeito] += valor * vezes end
	end
	b.Passo = math.min(C.corrida.teto - C.corrida.base, b.Passo)
	b.CriticoExtra = math.min(C.efeitos.CriticoExtra.teto, b.CriticoExtra)
	return b
end

function E.publicar(j: Player, p: Dados)
	E.creditar(p)
	j:SetAttribute("PontosAtributo", p.pontos.atributos)
	j:SetAttribute("PontosHabilidade", p.pontos.habilidades)
	j:SetAttribute("Classe", p.classe)
	j:SetAttribute("Grau", Perfil.grau(p))
	for _, c in C.classes do j:SetAttribute("Grau_"..c.id, p.graus[c.id] or 1) end
	j:SetAttribute("Raca", p.raca)
	j:SetAttribute("Giros", p.giros)
	j:SetAttribute("Redefinicoes", p.redefinicoes)
	for i, a in C.atributos do j:SetAttribute("Stat"..i, p.atributos[a[1]] or 0) end
	for _, h in C.habilidades do j:SetAttribute("Hab_"..h.id, p.habilidades[h.id] == true) end
	local b = E.bonus(p)
	for k, v in b do j:SetAttribute(k, v) end
	local humanoide = j.Character and j.Character:FindFirstChildOfClass("Humanoid")
	if humanoide and humanoide.Health > 0 then
		-- A vida acompanha o teto na mesma proporção: trocar de raça ou redefinir não cura nem fere.
		local parte = humanoide.Health / humanoide.MaxHealth
		if humanoide.MaxHealth ~= 100 + b.Vida then
			humanoide.MaxHealth = 100 + b.Vida
			humanoide.Health = math.max(1, humanoide.MaxHealth * parte)
		end
		humanoide.WalkSpeed = C.corrida.base + b.Passo
	end
end

return E
