--!strict
-- Ferramenta do Studio, fora do jogo. Dá esqueleto à malha do lobo, guarda na conta e troca o corpo do molde.
-- Cada uso cria uma malha nova na conta. Como rodar: docs/blender-studio.md, seção "Lobo com ossos".
local AssetService = game:GetService("AssetService")

local LoboMalha = {}
local V = Vector3.new
local MEIO = -0.155 -- eixo do corpo na malha original
-- Alonga o corpo e as pernas da malha original.
LoboMalha.escala = V(1.12, 1.38, 1.62)

-- Nome, pai, começo e fim do osso em coordenadas da malha original, raio de influência e lado.
-- Lado: 0 no centro, 1 e -1 nas pernas, 2 no rabo.
local OSSOS: { { any } } = {
	{ "Quadril", nil, V(0, 0.42, 0.85), V(0, 0.42, 0.42), 0.42, 0 },
	{ "Peito", "Quadril", V(0, 0.42, 0.3), V(0, 0.36, -0.55), 0.42, 0 },
	{ "Pescoco", "Peito", V(0, 0.5, -0.6), V(0, 0.82, -0.88), 0.34, 0 },
	{ "Cabeca", "Pescoco", V(0, 0.82, -0.95), V(0, 0.72, -1.45), 0.3, 0 },
	{ "Mandibula", "Cabeca", V(0, 0.53, -1.04), V(0, 0.4, -1.4), 0.1, 0 },
	{ "Rabo1", "Quadril", V(0, 0.45, 1.38), V(0, -0.02, 1.46), 0.13, 2 },
	{ "Rabo2", "Rabo1", V(0, -0.02, 1.46), V(0, -0.5, 1.5), 0.14, 2 },
}
for letra, lado in { E = -1, D = 1 } do
	for _, osso in {
		{ "Ombro", "Peito", V(0.35, 0.22, -0.5), V(0.35, -0.38, -0.38), 0.2 },
		{ "Cotovelo", "Ombro", V(0.35, -0.38, -0.38), V(0.35, -1.05, -0.47), 0.13 },
		{ "Pulso", "Cotovelo", V(0.36, -1.08, -0.49), V(0.42, -1.35, -0.75), 0.17 },
		{ "Coxa", "Quadril", V(0.38, 0.32, 0.9), V(0.4, -0.2, 0.8), 0.24 },
		{ "Joelho", "Coxa", V(0.4, -0.2, 0.8), V(0.44, -0.65, 1.2), 0.14 },
		{ "Jarrete", "Joelho", V(0.45, -0.65, 1.2), V(0.55, -1.1, 1.15), 0.12 },
		{ "Pe", "Jarrete", V(0.56, -1.13, 1.13), V(0.6, -1.38, 1), 0.15 },
	} :: { { any } } do
		local pai = osso[2]
		if pai ~= "Peito" and pai ~= "Quadril" then pai ..= letra end
		local virar = V(lado, 1, 1)
		table.insert(OSSOS, { osso[1] .. letra, pai, osso[3] * virar, osso[4] * virar, osso[5], lado })
	end
end

local function suave(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local function distancia(p: Vector3, de: Vector3, ate: Vector3): number
	local d = ate - de
	return (p - (de + d * math.clamp((p - de):Dot(d) / d:Dot(d), 0, 1))).Magnitude
end

-- Quanto cada osso puxa um ponto da pele. Pontos iguais recebem o mesmo peso, então nada se abre.
local function pesos(p: Vector3, ids: { [string]: number }): ({ number }, { number })
	local lista: { { any } } = {}
	for _, osso in OSSOS do
		local nome, lado = osso[1], osso[6]
		if nome == "Mandibula" then continue end
		if lado == 2 and (math.abs(p.X) >= 0.26 or p.Z <= 1.12) then continue end
		if math.abs(lado) == 1 and p.X * lado <= 0.02 then continue end
		local forca = (distancia(p, osso[3], osso[4]) / osso[5] + 0.02) ^ -5
		if math.abs(lado) == 1 then forca *= suave((p.X * lado - 0.02) / 0.12) end
		if nome == "Cabeca" and p.Z > -0.72 then forca *= 0.02 end
		table.insert(lista, { ids[nome], forca })
	end
	table.sort(lista, function(a, b) return a[2] > b[2] end)
	-- A mandíbula é o que fica abaixo da linha dos dentes, à frente do canto da boca.
	local boca = suave((-0.98 - p.Z) / 0.12) * suave((0.55 - p.Y) / 0.05)
	local ossos: { number }, forcas: { number } = {}, {}
	local soma = 0
	for i = 1, math.min(3, #lista) do soma += lista[i][2] end
	for i = 1, math.min(3, #lista) do
		local f = lista[i][2] / soma * (1 - boca)
		if f > 0.01 then
			table.insert(ossos, lista[i][1])
			table.insert(forcas, f)
		end
	end
	if boca > 0.01 then
		table.insert(ossos, ids.Mandibula)
		table.insert(forcas, boca)
	end
	local total = 0
	for _, f in forcas do total += f end
	for i, f in forcas do forcas[i] = f / total end
	return ossos, forcas
end

-- A malha original traz uma argola solta perto da pata. Fica só o maior pedaço ligado.
local function limpar(malha: EditableMesh)
	local pai: { [number]: number }, iguais: { [string]: number } = {}, {}
	local function raiz(v: number): number
		while pai[v] ~= v do
			pai[v] = pai[pai[v]]
			v = pai[v]
		end
		return v
	end
	for _, v in malha:GetVertices() do
		pai[v] = v
		local p = malha:GetPosition(v)
		local chave = string.format("%.4f,%.4f,%.4f", p.X, p.Y, p.Z)
		if iguais[chave] then pai[v] = raiz(iguais[chave]) else iguais[chave] = v end
	end
	local faces = malha:GetFaces()
	local quinas = {}
	for _, f in faces do
		local t = malha:GetFaceVertices(f)
		quinas[f] = t[1]
		pai[raiz(t[1])] = raiz(t[2])
		pai[raiz(t[2])] = raiz(t[3])
	end
	local quantos: { [number]: number }, maior = {}, nil :: number?
	for _, f in faces do
		local r = raiz(quinas[f])
		quantos[r] = (quantos[r] or 0) + 1
		if not maior or quantos[r] > quantos[maior] then maior = r end
	end
	for _, f in faces do
		if raiz(quinas[f]) ~= maior then malha:RemoveFace(f) end
	end
	malha:RemoveUnused()
end

-- Devolve o corpo pronto: malha guardada na conta, com um Bone para cada osso.
function LoboMalha.publicar(original: MeshPart, nome: string): MeshPart
	local malha = AssetService:CreateEditableMeshAsync(original.MeshContent, { FixedSize = false })
	assert(#malha:GetBones() == 0, "Use a malha original, sem ossos.")
	limpar(malha)
	local vertices = malha:GetVertices()
	local menor, maior = Vector3.one * 1e9, Vector3.one * -1e9
	for _, v in vertices do
		local p = malha:GetPosition(v)
		menor, maior = menor:Min(p), maior:Max(p)
	end
	local centro = (menor + maior) / 2
	local function mudar(p: Vector3): Vector3 return (p - centro) * LoboMalha.escala end
	local ids: { [string]: number }, repouso: { [string]: Vector3 } = {}, {}
	for _, osso in OSSOS do
		local onde = mudar(osso[3] + V(MEIO, 0, 0))
		local dados: { [string]: any } = { Name = osso[1], CFrame = CFrame.new(onde), Virtual = false }
		if osso[2] then dados.ParentId = ids[osso[2]] end
		ids[osso[1]] = (malha :: any):AddBone(dados)
		repouso[osso[1]] = onde
	end
	for i, v in vertices do
		local p = malha:GetPosition(v)
		local ossos, forcas = pesos(p - V(MEIO, 0, 0), ids);
		(malha :: any):SetVertexBones(v, ossos);
		(malha :: any):SetVertexBoneWeights(v, forcas)
		malha:SetPosition(v, mudar(p))
		if i % 700 == 0 then task.wait() end
	end
	local guardada = (AssetService :: any):CreatePlatformContentAsync(malha, Enum.AssetType.Mesh, {
		Name = nome, Description = "Lobo do RPG, com ossos",
	})
	malha:Destroy()
	local parte = AssetService:CreateMeshPartAsync(guardada, {
		CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise,
	})
	for _, osso in OSSOS do
		local b = Instance.new("Bone")
		b.Name = osso[1]
		b.CFrame = CFrame.new(repouso[osso[1]] - (if osso[2] then repouso[osso[2]] else Vector3.zero))
		b.Parent = if osso[2] then parte:FindFirstChild(osso[2], true) else parte
	end
	return parte
end

-- Troca o corpo rígido do molde pelo corpo com ossos, no mesmo lugar e com as mesmas propriedades.
function LoboMalha.trocar(molde: Model, parte: MeshPart, altura: number)
	local antigo = molde:FindFirstChild("Corpo") :: MeshPart
	local motor = molde:FindFirstChild("Raiz", true) :: Motor6D
	assert(antigo and motor and motor.Part1 == antigo, "Molde diferente do esperado.")
	parte.TextureContent = antigo.TextureContent
	for _, nome in { "Name", "Color", "Material", "Reflectance", "DoubleSided", "CastShadow", "Massless", "Locked",
		"CanCollide", "CanTouch", "CanQuery", "Anchored", "CollisionGroup" } do
		(parte :: any)[nome] = (antigo :: any)[nome]
	end
	local raiz = motor.Part0 :: BasePart
	motor.C0, motor.C1 = CFrame.new(0, altura, 0), CFrame.identity
	parte.CFrame = raiz.CFrame * motor.C0
	parte.Parent = molde
	motor.Part1 = parte
	if motor.Parent == antigo then motor.Parent = parte end
	antigo:Destroy()
end

return LoboMalha
