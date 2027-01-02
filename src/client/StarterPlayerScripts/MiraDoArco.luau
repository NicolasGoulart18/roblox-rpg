--!strict
-- Mira do arco e do cajado. Segue o mouse; no toque e no controle fica no meio da tela.
-- Só aponta: o servidor recebe o ponto como direção e decide alcance e acerto.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogo"))

local Mira = {}
local jogador = Players.LocalPlayer
local playerGui = jogador:WaitForChild("PlayerGui")
local CREME, VERMELHO, AMBAR = Color3.fromRGB(253, 238, 210), Color3.fromRGB(255, 84, 60), Color3.fromRGB(255, 196, 92)
local CENTRO = Vector2.new(0.5, 0.42) -- um pouco acima do personagem
local LONGE = 220

local permitida = false
local alvoAtual: BasePart? = nil
local pontoAtual = Vector3.zero
local puxando, puxouEm, puxarPor = false, 0, 0.5
local peca: Frame
local tracos: { Frame } = {}
local centro: Frame
local ponta: UIStroke

local function comMouse(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end

local function lugarNaTela(camera: Camera): Vector2
	if comMouse() then return UserInputService:GetMouseLocation() end
	return camera.ViewportSize * CENTRO
end

local function comArco(): (Model?, BasePart?)
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not permitida or not Catalogo.deLonge(jogador:GetAttribute("Arma")) or not personagem or personagem:GetAttribute("ModoArma")
		or not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0 then return nil, nil end
	return personagem, raiz
end

-- Ponto do mundo sob a mira. Perto de um inimigo ela gruda no corpo dele, com mais folga no toque.
local function calcular(personagem: Model, raiz: BasePart)
	local camera = workspace.CurrentCamera
	if not camera then return end
	local tela = lugarNaTela(camera)
	local raio = camera:ViewportPointToRay(tela.X, tela.Y)
	local filtro = RaycastParams.new()
	filtro.FilterDescendantsInstances = { personagem, camera }
	filtro.RespectCanCollide = true
	local batida = workspace:Raycast(raio.Origin, raio.Direction * LONGE, filtro)
	local limite = if batida then (batida.Position - raio.Origin).Magnitude + 2.5 else LONGE
	local melhor: BasePart?, menor = nil, math.huge
	for _, inimigo in CollectionService:GetTagged("InimigoVigilia") do
		local corpo = inimigo:FindFirstChild("HumanoidRootPart")
		local vida = inimigo:FindFirstChildOfClass("Humanoid")
		-- O dono de casa só é alvo de quem ele flagrou.
		local ladrao = inimigo:GetAttribute("Ladrao")
		if corpo and corpo:IsA("BasePart") and vida and vida.Health > 0 and (not ladrao or ladrao == jogador.UserId) then
			local ate = corpo.Position - raio.Origin
			local avanco = ate:Dot(raio.Direction)
			if avanco > 0 and avanco < limite then
				local fora = (ate - raio.Direction * avanco).Magnitude
				local folga = (if comMouse() then 1.9 else 3.4) + (if inimigo.Name == "Chefe" then 1.2 else 0)
				if fora < folga and fora < menor then melhor, menor = corpo, fora end
			end
		end
	end
	-- Alvos e tochas das provas, só os deste jogador.
	local marcado: Vector3? = nil
	for _, marco in CollectionService:GetTagged("MarcoDaProva") do
		local meio = marco:GetAttribute("Meio")
		if typeof(meio) ~= "Vector3" or not marco:IsA("Model") or not marco.PrimaryPart or marco:GetAttribute("Dono") ~= jogador.UserId then continue end
		local ate = meio - raio.Origin
		local avanco = ate:Dot(raio.Direction)
		local fora = (ate - raio.Direction * avanco).Magnitude
		if avanco > 0 and avanco < limite + 1 and fora < (if comMouse() then 1.9 else 3.4) and fora < menor then
			melhor, menor, marcado = marco.PrimaryPart, fora, meio
		end
	end
	alvoAtual = melhor
	pontoAtual = if marcado then marcado elseif melhor then melhor.Position + Vector3.new(0, 0.3, 0)
		elseif batida then batida.Position
		else raio.Origin + raio.Direction * LONGE
	-- Entre a câmera e o arqueiro não há o que mirar.
	if not melhor and (pontoAtual - raiz.Position).Magnitude < 4 then pontoAtual = raiz.Position + raio.Direction * 60 end
end

function Mira.ponto(): Vector3
	local personagem, raiz = comArco()
	if personagem and raiz then
		calcular(personagem, raiz)
		return pontoAtual
	end
	local corpo = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	return if corpo and corpo:IsA("BasePart") then corpo.Position + corpo.CFrame.LookVector * 40 else pontoAtual
end

-- Vermelha só quando a flecha conta: no alcance e com o arqueiro dentro do território do inimigo.
local function vale(alvo: BasePart, de: Vector3, alcance: number): boolean
	if (alvo.Position - de).Magnitude > alcance then return false end
	local modelo = alvo.Parent
	local centro, raio = modelo and modelo:GetAttribute("Territorio"), modelo and modelo:GetAttribute("RaioDoTerritorio")
	if typeof(centro) ~= "Vector3" or typeof(raio) ~= "number" then return true end
	return ((de - centro) * Vector3.new(1, 0, 1)).Magnitude <= raio
end

function Mira.permitir(valor: boolean)
	permitida = valor
end

-- A mira fecha enquanto a corda é puxada e abre de volta depois do tiro.
function Mira.puxar(tempo: number)
	puxando, puxouEm, puxarPor = true, os.clock(), tempo
end

function Mira.iniciar(gui: ScreenGui)
	peca = Instance.new("Frame")
	peca.Name = "Mira do arco"
	peca.AnchorPoint = Vector2.new(0.5, 0.5)
	peca.Size = UDim2.fromOffset(60, 60)
	peca.BackgroundTransparency = 1
	peca.Visible = false
	peca.ZIndex = 5
	centro = Instance.new("Frame")
	centro.AnchorPoint, centro.Position, centro.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(5, 5)
	centro.BorderSizePixel, centro.Rotation = 0, 45
	ponta = Instance.new("UIStroke")
	ponta.Color, ponta.Thickness, ponta.Transparency = Color3.fromRGB(24, 16, 12), 1.4, 0.15
	ponta.Parent = centro
	centro.Parent = peca
	for i = 1, 4 do
		local t = Instance.new("Frame")
		t.AnchorPoint, t.BorderSizePixel = Vector2.new(0.5, 0.5), 0
		t.Size = if i % 2 == 1 then UDim2.fromOffset(2, 10) else UDim2.fromOffset(10, 2)
		local borda = Instance.new("UIStroke")
		borda.Color, borda.Thickness, borda.Transparency = Color3.fromRGB(24, 16, 12), 1, 0.35
		borda.Parent = t
		t.Parent = peca
		tracos[i] = t
	end
	peca.Parent = gui
	local escondeu = false
	RunService:BindToRenderStep("MiraDoArco", Enum.RenderPriority.Camera.Value + 3, function()
		local personagem, raiz = comArco()
		local camera = workspace.CurrentCamera
		local mostrar = personagem ~= nil and raiz ~= nil and camera ~= nil and not GuiService.MenuIsOpen
		if mostrar and comMouse() then
			-- Sobre um botão volta o cursor comum.
			local folga = GuiService:GetGuiInset()
			local onde = UserInputService:GetMouseLocation() - folga
			for _, objeto in playerGui:GetGuiObjectsAtPosition(onde.X, onde.Y) do
				if objeto:IsA("GuiButton") and objeto.Visible then
					mostrar = false
					break
				end
			end
		end
		peca.Visible = mostrar
		local esconder = mostrar and comMouse()
		if esconder ~= escondeu then
			escondeu = esconder
			UserInputService.MouseIconEnabled = not esconder
		end
		if not mostrar or not personagem or not raiz or not camera then return end
		calcular(personagem, raiz)
		local tela = lugarNaTela(camera)
		local canto = gui.AbsolutePosition + GuiService:GetGuiInset()
		peca.Position = UDim2.fromOffset(tela.X - canto.X, tela.Y - canto.Y)
		local status = Catalogo.status(jogador:GetAttribute("ArmaItem"))
		local alcance = if status then status.alcance else 28
		local noAlvo = alvoAtual ~= nil
		local perto = alvoAtual ~= nil and vale(alvoAtual, raiz.Position, alcance)
		local cor = if perto then VERMELHO elseif noAlvo then AMBAR else CREME
		local u = (os.clock() - puxouEm) / puxarPor
		if puxando and u > 1.35 then puxando = false end
		local abre = if not puxando then 15 elseif u <= 1 then 15 - 8 * (1 - (1 - u) ^ 2) else 7 + 14 * (u - 1) / 0.35
		if perto then abre -= 2 end
		centro.BackgroundColor3 = cor
		for i, t in tracos do
			local volta = (i - 1) * math.pi / 2
			t.BackgroundColor3 = cor
			t.Position = UDim2.new(0.5, math.round(math.sin(volta) * abre), 0.5, math.round(-math.cos(volta) * abre))
		end
	end)
end

return Mira
