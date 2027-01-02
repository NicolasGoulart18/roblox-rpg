--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Combate = require(script.Parent.Combate)
local Progresso = require(script.Parent.ProgressoVigilia)
local Trajes = require(script.Parent.Trajes)
local Lugares = require(script.Parent.Lugares)
local Forja = require(script.Parent.Forja)
local BausEscondidos = require(script.Parent.BausEscondidos)
local Clima = require(script.Parent.Clima)
local Players = game:GetService("Players")
local ilha = workspace:WaitForChild("Ponta da Vigília")
local encontro = ilha:WaitForChild("Costa do Saqueador") :: Model
local modelos = ServerStorage:WaitForChild("Modelos da Vigília")
-- Bonecos R15 comuns, vestidos no mapa com peças do catálogo da Roblox.
local bandidos = {}
for n = 1, 3 do bandidos[n] = modelos:WaitForChild("Bandido " .. n) :: Model end
-- Sem o chefe, o resto do jogo continua.
local chefe = modelos:WaitForChild("Chefe dos bandidos", 10) :: Model?
if not chefe then warn("Modelo do chefe não encontrado. A arena ficará vazia.") end
local bichos: { [string]: Model } = {}
for _, tipo in { "slime", "lobo" } do
	local molde = modelos:FindFirstChild("Bicho " .. tipo)
	if molde and molde:IsA("Model") then bichos[tipo] = molde else warn("Molde do bicho não encontrado: " .. tipo) end
end
local vigia = ilha:WaitForChild("Vigia do cais")
local prompt = vigia:WaitForChild("HumanoidRootPart"):WaitForChild("Falar com a vigia") :: ProximityPrompt

local carga = ilha:WaitForChild("Acampamento dos bandidos"):WaitForChild("Carga da vila") :: Model
local arena = ilha:FindFirstChild("Arena do chefe")
local bau = arena and arena:FindFirstChild("Baú do chefe") :: Model?
if not bau then warn("Baú do chefe não encontrado. Os baús ganhos não poderão ser abertos.") end

local rede = Instance.new("Folder")
rede.Name = "Vigilia"
local controle = Instance.new("RemoteEvent")
controle.Name = "Combate"
controle.Parent = rede
local equipamento = Instance.new("RemoteEvent")
equipamento.Name = "Equipamento"
equipamento.Parent = rede
local vitrine = Instance.new("Folder")
vitrine.Name = "Vitrine"
for id, item in Catalogo.itens do
	if item.tipo == "Botas" then continue end
	local modelo = Trajes.vitrine(item.tipo, id)
	modelo.Name = id
	modelo.Parent = vitrine
end
vitrine.Parent = rede

Trajes.sentinela(vigia :: Model)
for _, papel in { "Estalajadeiro", "Ferreiro" } do
	local pessoa = ilha:FindFirstChild(papel, true)
	if pessoa and pessoa:IsA("Model") then Trajes.oficio(pessoa, papel :: any) else warn(papel .. " não encontrado no mapa.") end
end
local faroleiro = ilha:FindFirstChild("Faroleiro", true)
if faroleiro and faroleiro:IsA("Model") then Trajes.faroleiro(faroleiro) else warn("Faroleiro não encontrado no mapa.") end
for _, morador in ilha:WaitForChild("Moradores"):GetChildren() do
	if not morador:IsA("Model") then continue end
	if morador.Name == "Cavaleiro" then
		Trajes.vestir(morador, "Cavaleiro")
		Trajes.equipar(morador, "Espada", true)
	elseif morador.Name == "Comerciante" then
		Trajes.vestir(morador, "Comerciante")
	else
		Trajes.vestir(morador, "Habitante")
	end
end
local function vestirJogador(jogador: Player)
	local function vestir(personagem: Model)
		local h = personagem:WaitForChild("Humanoid", 5)
		if not h or not h:IsA("Humanoid") then return end
		personagem:WaitForChild(if h.RigType == Enum.HumanoidRigType.R15 then "UpperTorso" else "Torso", 5)
		if jogador.Character == personagem then Trajes.vestir(personagem, "Jogador") end
	end
	jogador.CharacterAdded:Connect(vestir)
	jogador.CharacterAppearanceLoaded:Connect(vestir)
	if jogador.Character then task.spawn(vestir, jogador.Character) end
end
Players.PlayerAdded:Connect(vestirJogador)
for _, jogador in Players:GetPlayers() do vestirJogador(jogador) end

local progresso = Progresso.iniciar(prompt, equipamento, carga, bau)
local combate = Combate.iniciar(controle, encontro, bandidos, progresso.derrotar, progresso.defesa, progresso.podeContribuir, chefe, bichos)
Lugares.iniciar(rede, progresso.premiar, function(personagem, pose, contato, duracao)
	controle:FireAllClients("Pose", personagem, pose, workspace:GetServerTimeNow(), contato, duracao)
end, progresso.cobrar, combate.enfrentar, progresso.trocarClasse, progresso.perfil, progresso.reter, combate.provar, progresso.graduar, progresso.contar)
local ferreiro = ilha:FindFirstChild("Ferreiro", true)
if ferreiro and ferreiro:IsA("Model") then Forja.iniciar(rede, ferreiro, progresso.juntar) end
local moldeDoBau, esconderijos = modelos:FindFirstChild("Baú perdido"), ilha:FindFirstChild("Esconderijos")
if moldeDoBau and moldeDoBau:IsA("Model") and esconderijos then
	BausEscondidos.iniciar(rede, moldeDoBau, esconderijos, progresso.abrirEscondido)
else
	warn("Baús escondidos sem molde ou sem esconderijos no mapa.")
end
rede.Parent = ReplicatedStorage
Clima.iniciar()
