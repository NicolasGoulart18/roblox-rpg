--!strict
-- Confirmação da troca de classe e da prova de grau no santuário. Mostra o que muda e o preço.
-- Só envia o pedido: o servidor confere lugar, luta, classe e moedas.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Pecas = require(script.Parent:WaitForChild("PecasDaVigilia"))
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local Janela = {}
local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local px = UDim2.fromOffset
local cores, escrever = Pecas.cores, Pecas.escrever
local OCUPADA = "ConversaAberta" -- esconde as outras telas e trava a luta

local tela = Instance.new("ScreenGui")
tela.Name = "TrocaDeClasse"
tela.ResetOnSpawn = false
tela.DisplayOrder = 12
tela.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Enabled = false
local caixa, folha = Pecas.painel(tela, "Janela")
caixa.AnchorPoint, caixa.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
local escala = Instance.new("UIScale")
escala.Parent = caixa
local titulo = escrever(folha, "Titulo", "", Enum.Font.GrenzeGotisch, cores.vinho)
local linhas: { TextLabel } = {}
for n = 1, 3 do linhas[n] = escrever(folha, "Linha" .. n, "", Enum.Font.Garamond, cores.tinta) end
for _, t in { titulo, linhas[1], linhas[2], linhas[3] } do
	t.TextXAlignment, t.TextWrapped, t.RichText = Enum.TextXAlignment.Center, true, true
end
local trocar = Pecas.botaoVinho(folha, "Trocar", "")
local voltar = Pecas.botaoMadeira(folha, "Voltar", "Agora não")

local escolha: string? = nil
local enviar: ((string) -> ())? = nil
local daProva = false -- os textos da prova são mais longos que os da troca
local ligacoes: { RBXScriptConnection } = {}

local function arrumar()
	local espaco = tela.AbsoluteSize
	local baixo = espaco.Y < 420
	local largura = math.min(470, math.max(300, espaco.X - 24))
	local estreito = largura < 420
	local letra = if baixo or estreito then 18 else 22
	local y = if baixo then 10 else 20
	titulo.TextSize, titulo.Position, titulo.Size = if baixo then 30 else 40, px(16, y), UDim2.new(1, -32, 0, if baixo then 34 else 46)
	y += if baixo then 38 else 56
	for n, altura in if daProva then { if estreito then 3 else 2, if estreito then 4 else 3, 2 } else { 1, if estreito then 3 else 2, 2 } do
		local linha = linhas[n]
		linha.TextSize, linha.Position, linha.Size = letra, px(18, y), UDim2.new(1, -36, 0, altura * (letra + 3))
		y += altura * (letra + 3) + (if baixo then 4 else 10)
	end
	local alto = if baixo then 44 else 50
	trocar.TextSize, voltar.TextSize = if estreito then 20 else 25, if estreito then 20 else 25
	trocar.Position, trocar.Size = UDim2.new(0, 18, 0, y), UDim2.new(0.6, -22, 0, alto)
	voltar.Position, voltar.Size = UDim2.new(0.6, 6, 0, y), UDim2.new(0.4, -24, 0, alto)
	caixa.Size = px(largura, y + alto + (if baixo then 26 else 36))
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrumar)

function Janela.fechar()
	if not escolha then return end
	escolha, enviar = nil, nil
	for _, c in ligacoes do c:Disconnect() end
	table.clear(ligacoes)
	tela.Enabled = false
	GuiService.SelectedObject = nil
	ProximityPromptService.Enabled = true
	playerGui:SetAttribute(OCUPADA, false)
end

function Janela.abrir(id: string, ponto: BasePart, confirmar: (string) -> (), grau: number?)
	local classe = Catalogo.classe(id)
	local corpo = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
	local raiz = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if escolha or not classe or not corpo or corpo.Health <= 0 or not raiz or not raiz:IsA("BasePart") or playerGui:GetAttribute(OCUPADA)
		or playerGui:GetAttribute("MochilaVigiliaAberta") or playerGui:GetAttribute("EvolucaoAberta") or playerGui:GetAttribute("AparenciaAberta") or playerGui:GetAttribute("AjustesAbertos") or playerGui:GetAttribute("LojaAberta") then return end
	escolha, enviar, daProva = id, confirmar, grau ~= nil
	titulo.Text = "Virar " .. string.lower(classe.nome) .. "?"
	linhas[1].Text = classe.vantagem
	linhas[2].Text = string.format("<b>%s:</b> %s", classe.golpe.nome, classe.golpe.texto)
	linhas[3].Text = "Nível, pontos, habilidades e itens continuam seus."
	if grau then
		local regra = Catalogo.graus[grau]
		local prova = Catalogo.provaDoGrau(id, grau)
		titulo.Text = "Prova: " .. Catalogo.nomeDoGrau(id, grau)
		linhas[1].Text = if prova.tipo == "Fonte" then string.format("Defenda a fonte e vença %d ondas em %d segundos. Ferido, o guardião larga a fonte e vem atrás de você.", #prova.ondas, prova.tempo)
			elseif prova.tipo == "Alvos" then string.format("Acerte %d alvos em %d segundos. Cada um some depois de %d segundos.", prova.total, prova.tempo, prova.dura)
			elseif prova.tipo == "Tochas" then string.format("Acenda %d tochas com magia e mantenha todas acesas ao mesmo tempo. Você tem %d segundos.", prova.total, prova.tempo)
			else string.format("Vença %d ondas de guardiões em %d segundos.", #prova.ondas, prova.tempo)
		linhas[2].Text = string.format("<b>Prêmio:</b> %s, %s e %d moedas.",
			table.concat(Catalogo.premioDoGrau(classe, grau), ", "), regra.visual, regra.moedas)
		linhas[3].Text = "Cair ou sair do santuário encerra a prova. Tentar de novo é de graça."
	end
	local function contar()
		if grau then
			trocar.Text, trocar.Interactable, trocar.BackgroundTransparency = "Começar a prova", true, 0
			return
		end
		local falta = Catalogo.trocaDeClasse - (tonumber(jogador:GetAttribute("Moedas")) or 0)
		trocar.Text = if falta > 0 then "Faltam " .. falta .. " moedas" else "Trocar por " .. Catalogo.trocaDeClasse .. " moedas"
		trocar.Interactable, trocar.BackgroundTransparency = falta <= 0, if falta > 0 then 0.45 else 0
	end
	contar()
	arrumar()
	playerGui:SetAttribute(OCUPADA, true)
	ProximityPromptService.Enabled = false
	escala.Scale = 0.7
	tela.Enabled = true
	TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = if trocar.Interactable then trocar else voltar
	end
	-- Apanhar, morrer ou sair de perto fecha a janela sem trocar nada.
	local vida = corpo.Health
	table.insert(ligacoes, jogador:GetAttributeChangedSignal("Moedas"):Connect(contar))
	table.insert(ligacoes, corpo.HealthChanged:Connect(function(agora)
		if agora < vida - 0.1 then Janela.fechar() end
		vida = agora
	end))
	table.insert(ligacoes, jogador.CharacterRemoving:Connect(Janela.fechar))
	table.insert(ligacoes, RunService.Heartbeat:Connect(function()
		if not raiz.Parent or not ponto.Parent or (raiz.Position - ponto.Position).Magnitude > 9.5 then Janela.fechar() end
	end))
end

trocar.Activated:Connect(function()
	local id, pedir = escolha, enviar
	if not id or not pedir then return end
	Janela.fechar()
	pedir(id)
end)
voltar.Activated:Connect(Janela.fechar)
local contexto = Instance.new("InputContext")
contexto.Name = "TrocaDeClasse"
local sair = Instance.new("InputAction")
sair.Name = "Voltar"
for _, tecla in { Enum.KeyCode.Q, Enum.KeyCode.ButtonB } do
	local ligacao = Instance.new("InputBinding")
	ligacao.KeyCode, ligacao.Parent = tecla, sair
end
sair.Pressed:Connect(Janela.fechar)
sair.Parent, contexto.Parent = contexto, script
tela.Parent = playerGui

return Janela
