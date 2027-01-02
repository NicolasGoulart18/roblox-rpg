-- Cópia parada do personagem do jogador, para as prévias das telas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boneco = {}
local FIO = CFrame.Angles(0, math.pi / 2, 0) -- vira o fio da lâmina para a frente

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

-- Antes de entrar no mapa as mãos estão vazias. Aqui a arma dele vem da vitrine, na mesma pega do servidor.
local function empunhar(copia, mao)
	local item = Players.LocalPlayer:GetAttribute("ArmaItem") or "espada_enferrujada"
	local rede = ReplicatedStorage:FindFirstChild("Vigilia")
	local molde = item and rede and rede:FindFirstChild("Vitrine") and rede.Vitrine:FindFirstChild(item)
	if not molde then return end
	local arco = Players.LocalPlayer:GetAttribute("Arma") == "Arco"
	if arco then mao = copia:FindFirstChild("LeftHand") or mao end
	local arma = molde:Clone()
	arma.Name = "Espada de guarda"
	arma:PivotTo(mao.CFrame * CFrame.new(0, -0.08 * mao.Size.X, 0) * CFrame.Angles(-math.pi / 2, 0, 0) * (if arco then CFrame.identity else FIO))
	for _, d in arma:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			local solda = Instance.new("WeldConstraint")
			solda.Part0, solda.Part1, solda.Parent = mao, d, d
		end
	end
	arma.Parent = copia
end

-- Cópia que obedece a poses, sem física: cada peça presa é levada pela junta que a segura.
-- "preparar" recebe a cópia antes, para vestir outra raça. "comArma" mantém o que está nas mãos.
function Boneco.articular(pai, comArma, preparar)
	local personagem = Players.LocalPlayer.Character
	if not personagem or not personagem:FindFirstChild("HumanoidRootPart") then return nil end
	local podia = personagem.Archivable
	personagem.Archivable = true
	local copia = personagem:Clone()
	personagem.Archivable = podia
	copia.Name = "Personagem no salão"
	if not comArma then
		for _, nome in { "Espada de guarda", "Escudo da costa" } do
			local peca = copia:FindFirstChild(nome)
			if peca then peca:Destroy() end
		end
	end
	for _, d in copia:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			d.LocalTransparencyModifier = 0
		end
	end
	local humanoide = copia:FindFirstChildOfClass("Humanoid")
	local altura = 3
	if humanoide then
		humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoide.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoide.EvaluateStateMachine = false
		local perna = if humanoide.RigType == Enum.HumanoidRigType.R6 then 2 else 0
		altura = humanoide.HipHeight + copia.HumanoidRootPart.Size.Y / 2 + perna
	end
	copia.Parent = pai
	if preparar then preparar(copia) end
	local mao = copia:FindFirstChild("RightHand")
	if comArma and mao and not copia:FindFirstChild("Espada de guarda") then empunhar(copia, mao) end

	-- Quem segura quem. As juntas com nome giram; as outras só acompanham.
	local vizinhos = {}
	local function unir(a, b, de, ate, nome)
		if not a or not b or not a:IsA("BasePart") or not b:IsA("BasePart") then return end
		vizinhos[a], vizinhos[b] = vizinhos[a] or {}, vizinhos[b] or {}
		table.insert(vizinhos[a], { peca = b, de = de, ate = ate:Inverse(), nome = nome })
		table.insert(vizinhos[b], { peca = a, de = ate, ate = de:Inverse(), nome = nome, volta = true })
	end
	local solda = {}
	for _, d in copia:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("RigidConstraint") then
			-- As juntas do corpo giram. O encaixe rígido prende cabelo, máscara e outros acessórios.
			if d.Attachment0 and d.Attachment1 then unir(d.Attachment0.Parent, d.Attachment1.Parent, d.Attachment0.CFrame, d.Attachment1.CFrame, if d:IsA("AnimationConstraint") then d.Name else nil) end
			table.insert(solda, d)
		elseif d:IsA("JointInstance") then
			if d.Part0 and d.Part1 then unir(d.Part0, d.Part1, d.C0, d.C1, if d:IsA("Motor6D") then d.Name else nil) end
			table.insert(solda, d)
		elseif d:IsA("WeldConstraint") then
			if d.Part0 and d.Part1 then unir(d.Part0, d.Part1, d.Part0.CFrame:ToObjectSpace(d.Part1.CFrame), CFrame.identity, nil) end
			table.insert(solda, d)
		elseif d:IsA("Constraint") then
			table.insert(solda, d)
		end
	end
	local raiz = copia.HumanoidRootPart
	local ordem, vistos = { { peca = raiz } }, { [raiz] = 1 }
	local n = 1
	while ordem[n] do
		for _, liga in vizinhos[ordem[n].peca] or {} do
			if not vistos[liga.peca] then
				table.insert(ordem, { peca = liga.peca, pai = n, de = liga.de, ate = liga.ate, nome = liga.nome, volta = liga.volta })
				vistos[liga.peca] = #ordem
			end
		end
		n += 1
	end
	for _, d in copia:GetDescendants() do
		if d:IsA("BasePart") and not vistos[d] then
			table.insert(ordem, { peca = d, pai = 1, de = raiz.CFrame:ToObjectSpace(d.CFrame), ate = CFrame.identity })
		end
	end
	for _, d in solda do d:Destroy() end
	local partes, poses = table.create(#ordem), table.create(#ordem)
	for i, o in ordem do partes[i] = o.peca end
	-- "chao" é o ponto sob os pés; "pose" traz o giro de cada junta, em graus.
	local function posar(chao, pose)
		poses[1] = chao * CFrame.new(0, altura, 0)
		for i = 2, #ordem do
			local o = ordem[i]
			local a = o.nome and pose[o.nome]
			if a then
				local g = CFrame.Angles(math.rad(a.X), math.rad(a.Y), math.rad(a.Z))
				poses[i] = poses[o.pai] * o.de * (if o.volta then g:Inverse() else g) * o.ate
			else
				poses[i] = poses[o.pai] * o.de * o.ate
			end
		end
		workspace:BulkMoveTo(partes, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
	return copia, posar
end

return Boneco
