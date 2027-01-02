--!strict
-- O que toda tela cheia precisa enquanto está aberta: esconder os controles, parar o jogador e fechar se ele apanhar.
-- Serve às configurações e à loja, no menu e no jogo.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local Pausa = {}

local function humanoide(): Humanoid?
	return if jogador.Character then jogador.Character:FindFirstChildOfClass("Humanoid") else nil
end

-- Na tela inicial sempre pode. No jogo, só vivo e sem outra janela na frente.
function Pausa.livre(): boolean
	if playerGui:GetAttribute("AparenciaAberta") then return false end
	if playerGui:GetAttribute("MenuAberto") then return true end
	local corpo = humanoide()
	if not playerGui:GetAttribute("EscolhaConcluida") or not corpo or corpo.Health <= 0 then return false end
	return not playerGui:GetAttribute("EvolucaoAberta") and not playerGui:GetAttribute("MochilaVigiliaAberta") and not playerGui:GetAttribute("ConversaAberta")
end

-- Devolve a função que põe tudo de volta.
function Pausa.abrir(fechar: () -> ()): () -> ()
	local ligacoes: { RBXScriptConnection } = {}
	local toque, convites = GuiService.TouchControlsEnabled, ProximityPromptService.Enabled
	local escondidos: { Enum.CoreGuiType } = {}
	for _, tipo in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat } do
		if StarterGui:GetCoreGuiEnabled(tipo) then
			table.insert(escondidos, tipo)
			StarterGui:SetCoreGuiEnabled(tipo, false)
		end
	end
	GuiService.TouchControlsEnabled, ProximityPromptService.Enabled = false, false
	local corpo = humanoide()
	if corpo and not playerGui:GetAttribute("MenuAberto") then
		-- Apanhar ou morrer devolve o jogador à luta.
		local vida = corpo.Health
		table.insert(ligacoes, corpo.HealthChanged:Connect(function(agora)
			if agora < vida - 0.1 then fechar() end
			vida = agora
		end))
		table.insert(ligacoes, jogador.CharacterRemoving:Connect(fechar))
		-- Ele não anda às cegas enquanto lê.
		table.insert(ligacoes, RunService.PreRender:Connect(function() jogador:Move(Vector3.zero) end))
	end
	return function()
		for _, l in ligacoes do l:Disconnect() end
		GuiService.TouchControlsEnabled, ProximityPromptService.Enabled = toque, convites
		for _, tipo in escondidos do StarterGui:SetCoreGuiEnabled(tipo, true) end
	end
end

return Pausa
