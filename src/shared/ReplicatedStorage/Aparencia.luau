--!strict
-- Veste a aparência escolhida: pele, rosto, cabelo, barba e cor da roupa.
-- O servidor usa no personagem. A tela de aparência usa na cópia da prévia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local Aparencia = {}
Aparencia.RUBOR = Color3.fromRGB(150, 70, 56) -- tom por dentro da orelha do elfo, misturado à pele
type Escolha = { [string]: string }
local GRUPO = "Aparência da Vigília" -- nome do grupo no personagem e do modelo com os moldes
local LADO = 1.2 -- cabeça para a qual os moldes foram feitos
local GUARDADA = "TransparenciaOriginal"

-- Cor do corpo e as partes que ela pinta.
local CORPO: { [string]: { string } } = {
	HeadColor3 = { "Head" },
	TorsoColor3 = { "UpperTorso", "LowerTorso", "Torso" },
	LeftArmColor3 = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" },
	RightArmColor3 = { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" },
	LeftLegColor3 = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" },
	RightLegColor3 = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" },
}
local ROUPA: { [string]: string } = {
	Manto = "cor", Gola = "cor", ["Gibão"] = "sombra", ["Pedra do broche"] = "sombra",
	Dobra = "sombra", Esmalte = "sombra", Saio = "sombra", Manga = "sombra",
}
local ROSTO = { Enum.AccessoryType.Face, Enum.AccessoryType.Eyebrow, Enum.AccessoryType.Eyelash }

-- O traje pode ser refeito depois. Por isso a cor fica guardada no personagem.
function Aparencia.pintarRoupa(personagem: Model)
	local cores = Catalogo.opcaoAparencia("roupa", personagem:GetAttribute("CorDaRoupa") or "")
	local traje = personagem:FindFirstChild("Traje da costa")
	if not cores or not traje then return end
	for _, p in traje:GetChildren() do
		local qual = ROUPA[p.Name]
		if qual and p:IsA("BasePart") then p.Color = cores[qual] end
	end
end

local function cobrir(alvo: BasePart | Decal, sim: boolean)
	local guardada = alvo:GetAttribute(GUARDADA)
	if sim and guardada == nil then
		alvo:SetAttribute(GUARDADA, alvo.Transparency)
		alvo.Transparency = 1
	elseif not sim and typeof(guardada) == "number" then
		alvo.Transparency = guardada
		alvo:SetAttribute(GUARDADA, nil)
	end
end

-- Esconde o que a escolha e o elmo substituem, e devolve o que voltou a aparecer.
function Aparencia.esconder(personagem: Model, escolha: Escolha)
	local elmo = personagem:FindFirstChild("Capacete da Vigília") ~= nil
	local grupo = personagem:FindFirstChild(GRUPO)
	local cabelo = grupo and grupo:FindFirstChild("Cabelo")
	-- O original só some quando a peça nova existe. Sem ela, ninguém fica sem cabeça.
	local outroRosto = escolha.rosto ~= "avatar" and grupo ~= nil and grupo:FindFirstChild("Rosto") ~= nil
	local outroCabelo = escolha.cabelo == "careca" or (escolha.cabelo ~= "avatar" and cabelo ~= nil)
	for _, acessorio in personagem:GetChildren() do
		if not acessorio:IsA("Accessory") then continue end
		local sim
		if acessorio.AccessoryType == Enum.AccessoryType.Hair then sim = elmo or outroCabelo
		elseif table.find(ROSTO, acessorio.AccessoryType) then sim = outroRosto
		else continue end
		for _, p in acessorio:GetDescendants() do
			if p:IsA("BasePart") then cobrir(p, sim) end
		end
	end
	local cabeca = personagem:FindFirstChild("Head")
	if cabeca and cabeca:IsA("BasePart") then
		cobrir(cabeca, outroRosto)
		for _, d in cabeca:GetChildren() do
			if d:IsA("Decal") then cobrir(d, outroRosto) end
		end
	end
	if cabelo and cabelo:IsA("BasePart") then cobrir(cabelo, elmo) end
end

-- Pinta o corpo e devolve o tom da cabeça. Sem tom, volta ao original do avatar.
local function pintarPele(personagem: Model, tom: Color3?): Color3?
	local corpo = personagem:FindFirstChildOfClass("BodyColors")
	if not corpo then return nil end -- sem como pintar o corpo, a cabeça segue a cor atual
	local cores = corpo :: any
	for campo, partes in CORPO do
		-- Se a cor atual não é a que pintamos, o avatar acabou de chegar e ela é a original.
		local pintada = corpo:GetAttribute("Pintada_" .. campo)
		if typeof(pintada) ~= "Color3" or pintada:ToHex() ~= cores[campo]:ToHex() then
			corpo:SetAttribute("Original_" .. campo, cores[campo])
		end
		local nova = tom or corpo:GetAttribute("Original_" .. campo)
		cores[campo] = nova
		corpo:SetAttribute("Pintada_" .. campo, nova)
		for _, nome in partes do
			local p = personagem:FindFirstChild(nome)
			if p and p:IsA("BasePart") then p.Color = nova end
		end
	end
	return cores.HeadColor3
end

-- Pode ser chamada de novo a qualquer momento. A pele da raça vence a escolhida.
function Aparencia.vestir(personagem: Model, escolha: Escolha, raca: string?)
	local r = Catalogo.raca(raca)
	local pele = pintarPele(personagem, (r and r.pele) or Catalogo.opcaoAparencia("pele", escolha.pele).cor)
	local daRaca = personagem:FindFirstChild("Raça da Vigília")
	if daRaca and pele then
		for _, p in daRaca:GetChildren() do
			local rubor = p:GetAttribute("TomDePele")
			if p:IsA("BasePart") and typeof(rubor) == "number" then p.Color = pele:Lerp(Aparencia.RUBOR, rubor) end
		end
	end
	personagem:SetAttribute("CorDaRoupa", escolha.roupa)
	Aparencia.pintarRoupa(personagem)

	local anterior = personagem:FindFirstChild(GRUPO)
	if anterior then anterior:Destroy() end
	local cabeca = personagem:FindFirstChild("Head")
	local moldes = ReplicatedStorage:FindFirstChild(GRUPO)
	if not cabeca or not cabeca:IsA("BasePart") or not moldes then return end
	local grupo = Instance.new("Model")
	grupo.Name = GRUPO
	-- Cabeças de malha variam de medida. A clássica é um bloco que só parece menor.
	local escala = if cabeca:IsA("MeshPart") then cabeca.Size / LADO else Vector3.one
	local function colocar(nome: string, molde: string, cor: Color3): BasePart?
		local original = moldes:FindFirstChild(molde)
		if not original or not original:IsA("BasePart") then return nil end
		local p = original:Clone()
		p.Name, p.Color, p.Size = nome, cor, original.Size * escala
		p.CFrame = cabeca.CFrame * CFrame.new(original.Position * escala) * original.CFrame.Rotation
		local junta = Instance.new("WeldConstraint")
		junta.Part0, junta.Part1, junta.Parent = cabeca, p, p
		p.Anchored = cabeca.Anchored and personagem:FindFirstAncestorOfClass("WorldModel") ~= nil
		p.Parent = grupo
		return p
	end
	local cor = Catalogo.opcaoAparencia("corCabelo", escolha.corCabelo).cor
	if escolha.rosto ~= "avatar" then
		local nova = colocar("Rosto", "Cabeca", pele or cabeca.Color)
		if nova then
			local desenho = Instance.new("Decal")
			desenho.Face = Enum.NormalId.Back -- o importador deixou a frente da malha em +Z
			desenho.Texture = tostring(moldes:GetAttribute("Rosto_" .. escolha.rosto))
			desenho.Parent = nova
		end
	end
	if escolha.cabelo ~= "avatar" and escolha.cabelo ~= "careca" then colocar("Cabelo", "Cabelo_" .. escolha.cabelo, cor) end
	-- A barba do anão faz parte da raça.
	if escolha.barba ~= "nenhuma" and raca ~= "anao" then colocar("Barba", "Barba_" .. escolha.barba, cor) end
	grupo.Parent = personagem
	Aparencia.esconder(personagem, escolha)
end

return Aparencia
