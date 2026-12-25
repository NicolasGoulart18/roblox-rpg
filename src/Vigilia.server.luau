--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Combate = require(script.Parent.Combate)
local ilha = workspace:WaitForChild("Ponta da Vigília")
local encontro = ilha:WaitForChild("Costa do Saqueador") :: Model
local modelos = ServerStorage:WaitForChild("Modelos da Vigília")
local saqueador = modelos:WaitForChild("Saqueador") :: Model

local rede = Instance.new("Folder")
rede.Name = "Vigilia"
local controle = Instance.new("RemoteEvent")
controle.Name = "Combate"
controle.Parent = rede

Combate.iniciar(controle, encontro, saqueador, nil, nil)
rede.Parent = ReplicatedStorage
