--!strict
-- Baús escondidos pelo mapa: o servidor escolhe o lugar e o tipo, e o primeiro que abrir leva.
-- Cada esconderijo é uma peça invisível da pasta "Esconderijos", no chão e virada para quem chega.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Missao = require(script.Parent.MissaoVigilia)
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local Baus = {}
local REGRAS = Catalogo.baus.escondidos
local FOLGA = 3
local LONGE = 80 -- o baú não surge na frente de ninguém
local CENA = 9.5 -- segundos até o baú aberto sumir
-- Ferragens de cada tipo.
local METAIS = {
	Bronze = Color3.fromRGB(150, 92, 52), Prata = Color3.fromRGB(186, 194, 204), Ouro = Color3.fromRGB(240, 184, 62),
}
local FERRAGENS = { Cinta = true, Canto = true, Moldura = true, Espelho = true, Argola = true, ["Base da argola"] = true, Trinco = true }

function Baus.iniciar(rede: Instance, molde: Model, esconderijos: Instance, abrir: (Player, number) -> (Missao.Premio?, number?))
	local colisor = molde:FindFirstChild("Colisor", true)
	assert(colisor and colisor:IsA("BasePart"), "O molde do baú escondido precisa de uma peça Colisor")
	local achado = Instance.new("RemoteEvent")
	achado.Name = "BauEscondido"
	achado.Parent = rede
	local dados = Random.new()
	local ocupados: { [BasePart]: Model } = {}
	local ultimo: BasePart? = nil
	local fechados = 0

	local function visto(onde: Vector3): boolean
		for _, jogador in Players:GetPlayers() do
			local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
			if raiz and raiz:IsA("BasePart") and (raiz.Position - onde).Magnitude < LONGE then return true end
		end
		return false
	end

	local function esconder(): boolean
		local livres: { BasePart } = {}
		for _, lugar in esconderijos:GetChildren() do
			if lugar:IsA("BasePart") and not ocupados[lugar] and lugar ~= ultimo and not visto(lugar.Position) then
				table.insert(livres, lugar)
			end
		end
		if #livres == 0 then return false end
		local lugar = livres[dados:NextInteger(1, #livres)]
		local tipo = Missao.tipoDeEscondido(function() return dados:NextInteger(0, 999999) / 1000000 end)
		local nome = REGRAS.tipos[tipo].nome

		local bau = molde:Clone()
		bau.Name = "Baú escondido"
		for _, peca in bau:GetDescendants() do
			if peca:IsA("BasePart") and FERRAGENS[peca.Name] then peca.Color = METAIS[nome] end
		end
		bau:SetAttribute("Tipo", nome)
		bau:PivotTo(lugar.CFrame * CFrame.new(0, -0.08, 0))
		local corpo = bau:FindFirstChild("Colisor", true) :: BasePart
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.Style = "Abrir o baú escondido", "Abrir o baú", Enum.ProximityPromptStyle.Custom
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 8, false
		prompt.Parent = corpo

		local aberto = false
		prompt.Triggered:Connect(function(jogador)
			local personagem = jogador.Character
			local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if aberto or not humanoide or humanoide.Health <= 0 or not raiz or not raiz:IsA("BasePart")
				or (raiz.Position - corpo.Position).Magnitude > prompt.MaxActivationDistance + FOLGA then return end
			-- Fecha a vez antes de pagar: só o primeiro leva.
			aberto = true
			local certo, premio, falta = pcall(abrir, jogador, tipo)
			if certo and not premio then
				aberto = false
				local aviso = rede:FindFirstChild("Lugar")
				if falta and aviso and aviso:IsA("RemoteEvent") then
					aviso:FireClient(jogador, "Recusa", prompt, { motivo = "Escondido", segundos = falta })
				end
				return
			end
			-- Com erro, o baú some sem reabrir: as moedas podem já ter entrado.
			if not certo then warn("Baú escondido: " .. tostring(premio)) end
			prompt:Destroy()
			CollectionService:RemoveTag(bau, "BauEscondido")
			fechados -= 1
			-- Todos veem o baú abrir; só quem achou recebe o que veio dentro.
			for _, outro in Players:GetPlayers() do
				achado:FireClient(outro, bau, nome, if certo and outro == jogador then premio else nil)
			end
			task.delay(CENA, function()
				ocupados[lugar] = nil
				bau:Destroy()
			end)
		end)

		ocupados[lugar], ultimo = bau, lugar
		fechados += 1
		CollectionService:AddTag(bau, "BauEscondido")
		bau.Parent = workspace
		return true
	end

	task.spawn(function()
		task.wait(REGRAS.primeiro)
		while true do
			-- Com gente perto de todos os lugares livres, tenta de novo logo.
			local semLugar = fechados < REGRAS.maximo and not esconder()
			task.wait(if semLugar then 15 else REGRAS.espera)
		end
	end)
end

return Baus
