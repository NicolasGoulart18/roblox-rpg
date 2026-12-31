--!strict
local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))
local Perfil = require(script.Parent.PerfilPersonagem)
type Dados = Perfil.Dados
local E = {}

function E.creditar(p: Dados)
	local saldo = p.pontos
	local niveis = p.progresso.nivel - saldo.nivelCreditado
	if niveis <= 0 then return end
	saldo.atributos += niveis * C.porNivel.atributos
	saldo.habilidades += niveis * C.porNivel.habilidades
	saldo.nivelCreditado = p.progresso.nivel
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
		for _, h in C.habilidades do
			if id == h.id and p.pontos.habilidades >= h.custo and (not h.anterior or p.habilidades[h.anterior]) then
				p.habilidades[id] = true
				p.pontos.habilidades -= h.custo
				return true
			end
		end
	end
	return false
end

function E.bonus(p: Dados): { [string]: number }
	local b: { [string]: number } = { Vida = 0, Armadura = 0, Passo = 0, DanoExtra = 0, FolegoExtra = 0,
		CriticoExtra = 0, RegenExtra = 0, EsquivaExtra = 0, BloqueioExtra = 0 }
	for _, a in C.atributos do b[a[3]] += (p.atributos[a[1]] or 0) * a[4] end
	for _, h in C.habilidades do
		if p.habilidades[h.id] then b[h.efeito] += h.valor end
	end
	b.Passo = math.min(C.corrida.teto - C.corrida.base, b.Passo)
	b.CriticoExtra = math.min(80, b.CriticoExtra)
	return b
end

function E.publicar(j: Player, p: Dados)
	E.creditar(p)
	j:SetAttribute("PontosAtributo", p.pontos.atributos)
	j:SetAttribute("PontosHabilidade", p.pontos.habilidades)
	for i, a in C.atributos do j:SetAttribute("Stat"..i, p.atributos[a[1]] or 0) end
	for _, h in C.habilidades do j:SetAttribute("Hab_"..h.id, p.habilidades[h.id] == true) end
	local b = E.bonus(p)
	for k, v in b do j:SetAttribute(k, v) end
	local humanoide = j.Character and j.Character:FindFirstChildOfClass("Humanoid")
	if humanoide and humanoide.Health > 0 then
		local anterior = humanoide.MaxHealth
		humanoide.MaxHealth = 100 + b.Vida
		humanoide.Health += math.max(0, humanoide.MaxHealth - anterior)
		humanoide.WalkSpeed = C.corrida.base + b.Passo
	end
end

return E
