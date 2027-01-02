--!strict
-- Raças: o sorteio dos giros. O visual fica em CorpoDaRaca, que a prévia do cliente também usa.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Perfil = require(script.Parent.PerfilPersonagem)
local CorpoDaRaca = require(ReplicatedStorage:WaitForChild("CorpoDaRaca"))

local Racas = {}
Racas.vestir = CorpoDaRaca.vestir

-- "sorte" vai de 0 a menos de 1 e vem do servidor. Gasta um giro e troca a raça.
function Racas.girar(p: Perfil.Dados, sorte: number): string?
	if p.giros < 1 then return nil end
	local ponto, soma = sorte * 100, 0
	for _, r in C.racas do
		soma += r.chance
		if ponto < soma then
			p.giros -= 1
			p.raca = r.id
			return r.id
		end
	end
	return nil
end

return Racas
