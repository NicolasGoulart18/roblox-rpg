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

-- Cópia sem juntas de um personagem e a ligação de cada peça com a original.
function Boneco.espelhar(personagem)
	local originais = {}
	for _, d in personagem:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(originais, d)
			d:SetAttribute("Par", #originais)
		end
	end
	local podia = personagem.Archivable
	personagem.Archivable = true
	local novo = personagem:Clone()
	personagem.Archivable = podia
	for _, d in originais do d:SetAttribute("Par", nil) end
	local pares = {}
	for _, d in novo:GetDescendants() do
		if d:IsA("BasePart") then
			local original = originais[d:GetAttribute("Par") or 0]
			d:SetAttribute("Par", nil)
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			d.LocalTransparencyModifier = 0
			if original then table.insert(pares, { de = original, para = d }) end
		elseif d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint")
			or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then
			d:Destroy()
		end
	end
	local humanoide = novo:FindFirstChildOfClass("Humanoid")
	if humanoide then
		humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoide.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoide.EvaluateStateMachine = false
	end
	return novo, pares
end

-- Põe a cópia na pose de agora do original. "base" leva do lugar dele ao lugar dela.
function Boneco.repetir(pares, base)
	local partes, poses = table.create(#pares), table.create(#pares)
	for _, par in pares do
		table.insert(partes, par.para)
		table.insert(poses, base * par.de.CFrame)
	end
	workspace:BulkMoveTo(partes, poses, Enum.BulkMoveMode.FireCFrameChanged)
end

return Boneco
