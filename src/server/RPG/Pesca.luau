--!strict
-- Pesca nas varas do quebra-mar. O servidor sorteia a hora da fisgada e o peixe, e confere quando o jogador puxou.
local RunService = game:GetService("RunService")
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Pesca = {}
local REGRAS = Catalogo.lugares.pesca
local LONGE = 12 -- quem se afasta da vara larga a linha

export type Puxada = "Cedo" | "Pegou" | "Tarde"
type Linha = { jogador: Player, prompt: ProximityPrompt, ponto: BasePart, humanoide: Humanoid, raiz: BasePart, morde: number, avisou: boolean }

-- Peixe fisgado. O sorteio vai de 0 até menos de 1.
function Pesca.sortear(sorteio: number): number
	local soma = 0
	for i, peixe in REGRAS.peixes do
		soma += peixe.chance
		if sorteio < soma then return i end
	end
	return 1
end

function Pesca.julgar(agora: number, morde: number): Puxada
	if agora < morde then return "Cedo" end
	return if agora <= morde + REGRAS.janela then "Pegou" else "Tarde"
end

function Pesca.iniciar(aviso: RemoteEvent, premiar: (Player, number) -> boolean, sorte: Random)
	local linhas: { [ProximityPrompt]: Linha } = {}
	local peixes: { [Player]: { quantos: number, livreEm: number } } = {}

	local function soltar(linha: Linha, motivo: string, dados: { [string]: any }?)
		linhas[linha.prompt] = nil
		local pacote = dados or {}
		pacote.motivo, pacote.jogador = motivo, linha.jogador
		aviso:FireAllClients("LinhaSolta", linha.prompt, pacote)
	end

	RunService.Heartbeat:Connect(function()
		local agora = os.clock()
		for _, linha in linhas do
			if linha.humanoide.Health <= 0 or not linha.raiz.Parent or not linha.jogador.Parent
				or (linha.raiz.Position - linha.ponto.Position).Magnitude > LONGE then
				soltar(linha, "Largou")
			elseif Pesca.julgar(agora, linha.morde) == "Tarde" then
				soltar(linha, "Tarde")
			elseif agora >= linha.morde and not linha.avisou then
				linha.avisou = true
				aviso:FireAllClients("Fisgada", linha.prompt, { jogador = linha.jogador })
			end
		end
	end)

	-- Devolve o motivo e a espera quando não dá para pescar.
	local function usar(jogador: Player, prompt: ProximityPrompt, humanoide: Humanoid, raiz: BasePart, emLuta: boolean): (string?, number?)
		local linha = linhas[prompt]
		if linha then
			if linha.jogador ~= jogador then return "VaraOcupada", nil end
			local puxada = Pesca.julgar(os.clock(), linha.morde)
			if puxada ~= "Pegou" then soltar(linha, puxada) return nil, nil end
			local n = Pesca.sortear(sorte:NextNumber())
			local conta = peixes[jogador]
			conta.quantos += 1
			local acabou = conta.quantos >= REGRAS.cardume
			if acabou then conta.quantos, conta.livreEm = 0, os.clock() + REGRAS.espera end
			local pagou = premiar(jogador, REGRAS.peixes[n].moedas)
			soltar(linha, "Pegou", { peixe = n, moedas = if pagou then REGRAS.peixes[n].moedas else 0, acabou = acabou })
			return nil, nil
		end
		-- Em briga não se lança, mas quem já tem a linha na água pode puxar.
		if emLuta then return "Luta", nil end
		local conta = peixes[jogador]
		if not conta then
			conta = { quantos = 0, livreEm = 0 }
			peixes[jogador] = conta
		end
		local resta = conta.livreEm - os.clock()
		if resta > 0 then return "Pescar", resta end
		-- Uma linha por jogador.
		for _, outra in linhas do
			if outra.jogador == jogador then return nil, nil end
		end
		linhas[prompt] = {
			jogador = jogador, prompt = prompt, ponto = prompt.Parent :: BasePart, humanoide = humanoide, raiz = raiz,
			morde = os.clock() + sorte:NextNumber(REGRAS.demora[1], REGRAS.demora[2]), avisou = false,
		}
		aviso:FireAllClients("LinhaNaAgua", prompt, { jogador = jogador })
		return nil, nil
	end
	local function sair(jogador: Player)
		peixes[jogador] = nil
		for _, linha in linhas do
			if linha.jogador == jogador then soltar(linha, "Largou") end
		end
	end
	return { usar = usar, sair = sair }
end

return Pesca
