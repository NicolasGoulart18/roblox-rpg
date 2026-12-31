--!strict
-- A forja: o jogador escolhe três armas iguais em tipo e raridade e o ferreiro devolve uma melhor.
-- A troca acontece inteira aqui, na hora do pedido. A cena no cliente é só apresentação.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local Forja = {}
local FOLGA = 4 -- o jogador pode se mexer enquanto escolhe

function Forja.iniciar(rede: Instance, ferreiro: Model, juntar: (Player, { string }) -> (string?, string?))
	local pedido = Instance.new("RemoteEvent")
	pedido.Name = "Forja"
	pedido.Parent = rede
	local raizFerreiro = ferreiro:FindFirstChild("HumanoidRootPart") :: BasePart?
	local conversar = raizFerreiro and raizFerreiro:FindFirstChild("Conversar") :: ProximityPrompt?
	if not raizFerreiro or not conversar then
		warn("O ferreiro está sem o prompt Conversar. A forja não vai atender.")
		return
	end
	local ultimo: { [Player]: number } = {}
	local ocupadoAte = 0

	pedido.OnServerEvent:Connect(function(jogador: Player, escolha: unknown)
		local agora = os.clock()
		if agora - (ultimo[jogador] or -1) < 0.4 then return end
		ultimo[jogador] = agora
		if typeof(escolha) ~= "table" then return end
		local ids: { string } = {}
		for n = 1, Catalogo.forja.quantas do
			local id = (escolha :: any)[n]
			if typeof(id) ~= "string" or #id > 32 then return end
			ids[n] = id
		end
		local personagem = jogador.Character
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if not humanoide or humanoide.Health <= 0 or not raiz or not raiz:IsA("BasePart") then return end
		if (raiz.Position - raizFerreiro.Position).Magnitude > conversar.MaxActivationDistance + FOLGA then
			pedido:FireClient(jogador, "Recusa", "Longe")
			return
		end
		if agora < ocupadoAte then
			pedido:FireClient(jogador, "Recusa", "Ocupado")
			return
		end
		local nova, motivo = juntar(jogador, ids)
		if not nova then
			pedido:FireClient(jogador, "Recusa", motivo)
			return
		end
		ocupadoAte = agora + Catalogo.forja.duracao
		pedido:FireAllClients("Cena", jogador, ids, nova)
	end)
	Players.PlayerRemoving:Connect(function(jogador) ultimo[jogador] = nil end)
end

return Forja
