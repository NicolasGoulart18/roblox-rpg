--!strict
-- Leva um personagem do servidor até um ponto, desviando de paredes e móveis.
local PathfindingService = game:GetService("PathfindingService")

local Caminho = {}
local CHEGOU = 1.6
export type Andar = (para: Vector3, agora: number, pressa: boolean?) -> boolean

local function plano(v: Vector3): number
	return (v * Vector3.new(1, 0, 1)).Magnitude
end

-- A função devolvida é chamada a cada passo do laço e responde se já chegou.
function Caminho.novo(humanoide: Humanoid, raiz: BasePart): Andar
	local rota = PathfindingService:CreatePath({ AgentRadius = 1.3, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 3 })
	local pontos: { PathWaypoint }? = nil
	local indice, calculadoEm, calculando = 2, -math.huge, false
	local destino: Vector3? = nil
	return function(para, agora, pressa)
		if plano(para - raiz.Position) < CHEGOU then
			humanoide:MoveTo(raiz.Position)
			pontos, destino = nil, nil
			return true
		end
		local mudou = not destino or (para - destino).Magnitude > 1.5
		if not calculando and (agora - calculadoEm > (if pressa then 1.2 else 3) or (mudou and agora - calculadoEm > 0.35)) then
			calculando, calculadoEm, destino = true, agora, para
			task.spawn(function()
				local certo = pcall(rota.ComputeAsync, rota, raiz.Position, para)
				if certo and rota.Status == Enum.PathStatus.Success then
					pontos, indice = rota:GetWaypoints(), 2
				else
					pontos = nil
				end
				calculando = false
			end)
		end
		local lista = pontos
		while lista and lista[indice] and plano(lista[indice].Position - raiz.Position) < CHEGOU do indice += 1 end
		local proximo = lista and lista[indice]
		humanoide:MoveTo(if proximo then proximo.Position else para)
		return false
	end
end

return Caminho
