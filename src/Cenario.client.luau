-- Geometria CC0 local. Cada tipo usa uma malha compartilhada por todas as cópias.
local Assets = game:GetService("AssetService")
local Storage = game:GetService("ReplicatedStorage")
local Encoding = game:GetService("EncodingService")
local Tags = game:GetService("CollectionService")
local natureza = require(Storage:WaitForChild("Acervo"))
local vila = require(Storage:WaitForChild("AcervoVila"))
local modelos = {}

local function adicionar(mesh, dados, pose, escala)
	local b = Encoding:Base64Decode(buffer.fromstring(dados.dados))
	local vertices, cores = {}, {}
	for _, cor in dados.cores do
		table.insert(cores, mesh:AddColor(Color3.fromHex(cor), 1))
	end
	local cursor = 2
	for _ = 1, buffer.readu16(b, 0) do
		local v = Vector3.new(buffer.readi16(b, cursor), buffer.readi16(b, cursor+2), buffer.readi16(b, cursor+4))
		table.insert(vertices, mesh:AddVertex(pose * (v * (escala / 12000))))
		cursor += 6
	end
	while cursor < buffer.len(b) do
		local a = vertices[1 + buffer.readu16(b, cursor)]
		local d = vertices[1 + buffer.readu16(b, cursor+2)]
		local c = vertices[1 + buffer.readu16(b, cursor+4)]
		local cor = cores[1 + buffer.readu8(b, cursor+6)]
		cursor += 7
		if a == d or a == c or d == c then continue end
		local face = mesh:AddTriangle(a, d, c)
		mesh:SetFaceColors(face, {cor, cor, cor})
	end
end

local function finalizar(mesh)
	local parte = Assets:CreateMeshPartAsync(Content.fromObject(mesh), {CollisionFidelity = Enum.CollisionFidelity.Box})
	parte.Anchored = true
	parte.CanCollide, parte.CanTouch, parte.CanQuery = false, false, false
	parte.Color = Color3.new(1,1,1)
	return parte
end

local function exibir(marca)
	local tipo = marca:GetAttribute("Modelo")
	local base = modelos[tipo]
	if not base or marca:FindFirstChild("Visual") then return end
	local p = base:Clone()
	p.Name = "Visual"
	p.Size = base.Size * (marca.Size.Y / base.Size.Y)
	p.CFrame = marca.CFrame
	p.Parent = marca
	marca.LocalTransparencyModifier = 1
end

-- Cinco espécies reutilizáveis e até três lotes estáticos, abaixo de 20 mil faces cada.
local function montar()
	local marcas = Tags:GetTagged("ArteVigilia")
	local lote, total = nil, 0
	local function fechar()
		local centro = lote:GetCenter()
		for _, id in lote:GetVertices() do
			lote:SetPosition(id, lote:GetPosition(id) - centro)
		end
		local parte = finalizar(lote)
		parte.Name = "Arquitetura do estuário"
		parte.Position = centro
		parte.Parent = workspace
	end
	for _, marca in marcas do
		local dados = vila[marca:GetAttribute("Modelo")]
		if not dados then continue end
		local b = Encoding:Base64Decode(buffer.fromstring(dados.dados))
		local faces = (buffer.len(b) - 2 - 6*buffer.readu16(b,0))/7
		if not lote or total + faces > 19000 then
			if lote then fechar() end
			lote = assert(Assets:CreateEditableMesh())
			total = 0
		end
		adicionar(lote, dados, marca.CFrame, marca.Size.Y)
		total += faces
		task.wait()
	end
	if lote then fechar() end
end

workspace:WaitForChild("Ponta da Vigília"):WaitForChild("Ofícios da Vigília")
Tags:GetInstanceAddedSignal("ArteVigilia"):Connect(exibir)
for tipo, dados in natureza do
	local mesh = assert(Assets:CreateEditableMesh())
	adicionar(mesh, dados, CFrame.identity, 1)
	modelos[tipo] = finalizar(mesh)
	for _, marca in Tags:GetTagged("ArteVigilia") do
		if marca:GetAttribute("Modelo") == tipo then exibir(marca) end
	end
	task.wait()
end
montar()
