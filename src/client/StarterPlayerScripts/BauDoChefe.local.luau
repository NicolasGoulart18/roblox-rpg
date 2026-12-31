--!strict
-- Baú do chefe na tela de cada jogador: aparece quando há baú ganho, e abre com a cena de AberturaDeBau.
-- O sorteio e o crédito já foram feitos no servidor. Aqui é só apresentação.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Abertura = require(script.Parent:WaitForChild("AberturaDeBau"))

local jogador = Players.LocalPlayer
local premioDoBau = ReplicatedStorage:WaitForChild("Vigilia"):WaitForChild("Bau") :: RemoteEvent
local rgb = Color3.fromRGB
local MODO: Abertura.Modo = { titulo = "Baú do chefe", consolo = "Vença o chefe de novo e tente a sorte." }

local ocupado = false
local function mostrarBau(bau: Instance)
	local visivel = ocupado or (tonumber(jogador:GetAttribute("BausDoChefe")) or 0) > 0
	for _, d in bau:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = if visivel then 0 else 1
			if d.Name == "Colisor" then d.CanCollide = visivel end
		elseif d:IsA("ProximityPrompt") then
			d.Enabled = visivel and not ocupado
		end
	end
	local brilho = bau:FindFirstChild("Brilho") :: Highlight?
	if not brilho then
		local novo = Instance.new("Highlight")
		novo.Name, novo.FillColor, novo.FillTransparency, novo.OutlineColor = "Brilho", rgb(255, 196, 96), 0.86, rgb(255, 222, 150)
		novo.Parent = bau
		brilho = novo
	end
	(brilho :: Highlight).Enabled = visivel and not ocupado
end
local function sincronizar()
	for _, bau in CollectionService:GetTagged("BauDoChefe") do mostrarBau(bau) end
end
jogador:GetAttributeChangedSignal("BausDoChefe"):Connect(sincronizar)
CollectionService:GetInstanceAddedSignal("BauDoChefe"):Connect(function(bau) task.defer(mostrarBau, bau) end)

premioDoBau.OnClientEvent:Connect(function(premio: Abertura.Premio)
	local bau = CollectionService:GetTagged("BauDoChefe")[1]
	local tampa = bau and bau:FindFirstChild("Tampa")
	-- Sem o baú por perto, o cartão ainda conta o que veio.
	if ocupado or not bau or not bau:IsA("Model") or not tampa or not tampa:IsA("Model") then
		Abertura.cartao(premio, MODO)
		return
	end
	ocupado = true
	sincronizar()
	local certo, erro = pcall(Abertura.abrir, bau, tampa, premio, MODO)
	ocupado = false
	sincronizar()
	if not certo then warn("Abertura do baú: " .. tostring(erro)) end
end)

sincronizar()
