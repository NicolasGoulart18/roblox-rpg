-- Cópia parada do personagem do jogador, para as prévias das telas.
local Players = game:GetService("Players")

local Boneco = {}

-- Sem arma nem escudo, que tapariam o rosto. Fica na origem, olhando para -Z.
function Boneco.copiar(mundo)
	local personagem = Players.LocalPlayer.Character
	if not personagem then return nil end
	local antes = personagem.Archivable
	personagem.Archivable = true
	local copia = personagem:Clone()
	personagem.Archivable = antes
	for _, d in copia:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Highlight") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true end
	end
	for _, nome in { "Espada de guarda", "Escudo da costa" } do
		local peca = copia:FindFirstChild(nome)
		if peca then peca:Destroy() end
	end
	local humanoide = copia:FindFirstChildOfClass("Humanoid")
	if humanoide then humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	copia:PivotTo(CFrame.identity)
	copia.Parent = mundo
	return copia
end

return Boneco
