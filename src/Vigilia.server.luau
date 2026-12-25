--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Combate = require(script.Parent.Combate)
local Progresso = require(script.Parent.ProgressoVigilia)
local ilha = workspace:WaitForChild("Ponta da Vigília")
local encontro = ilha:WaitForChild("Costa do Saqueador") :: Model
local modelos = ServerStorage:WaitForChild("Modelos da Vigília")
local saqueador = modelos:WaitForChild("Saqueador") :: Model
local vigia = ilha:WaitForChild("Vigia do cais")
local prompt = vigia:WaitForChild("HumanoidRootPart"):WaitForChild("Falar com a vigia") :: ProximityPrompt

local rede = Instance.new("Folder")
rede.Name = "Vigilia"
local controle = Instance.new("RemoteEvent")
controle.Name = "Combate"
controle.Parent = rede
local equipamento = Instance.new("RemoteEvent")
equipamento.Name = "Equipamento"
equipamento.Parent = rede

local progresso = Progresso.iniciar(prompt, equipamento)
Combate.iniciar(controle, encontro, saqueador, progresso.derrotar, progresso.defesa, progresso.emMissao)
rede.Parent = ReplicatedStorage
