--!strict
-- Sons do lugar: vento sempre baixo, água perto das pontes e, de vez em quando, um bicho ou um galho ao longe.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local jogador = Players.LocalPlayer

local pasta = Instance.new("Folder")
pasta.Name = "Sons do ambiente"
pasta.Parent = workspace

-- Pro Sound Effects, pela Creator Store. Créditos em docs/assets-v03.md.
local VENTO, AGUA = "rbxassetid://9112781689", "rbxassetid://9120549639"
local PONTES = { Vector3.new(-112, 12, 86), Vector3.new(184, 13, 112) }
-- Ao sul do rio fica a vila; ao norte, a mata, onde também se ouvem lobos.
local RIO_Z = 86
-- Campos: arquivo, volume e se toca só na mata.
local AO_LONGE: { { any } } = {
	{ "rbxassetid://9117181540", 0.5, false },
	{ "rbxassetid://9117181886", 0.5, false },
	{ "rbxassetid://9120830213", 0.35, false },
	{ "rbxassetid://9120052385", 0.4, true },
}

local function ligar(de: Instance, para: Instance)
	local fio = Instance.new("Wire")
	fio.SourceInstance, fio.TargetInstance = de, para
	fio.Parent = de
end

local function tocador(arquivo: string, volume: number, repete: boolean, pai: Instance): AudioPlayer
	local t = Instance.new("AudioPlayer")
	t.Asset, t.Volume, t.Looping = arquivo, volume, repete
	t.Parent = pai
	return t
end

local function ponto(posicao: Vector3, curva: { [number]: number }): (Part, AudioEmitter)
	local p = Instance.new("Part")
	p.Name = "Som"
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.Position = 1, Vector3.one * 0.1, posicao
	local emissor = Instance.new("AudioEmitter")
	emissor:SetDistanceAttenuation(curva)
	emissor.Parent = p
	p.Parent = pasta
	return p, emissor
end

local saida = Instance.new("AudioDeviceOutput")
saida.Player = jogador
saida.Parent = pasta
local vento = tocador(VENTO, 0, true, pasta)
ligar(vento, saida)
vento:Play()
TweenService:Create(vento, TweenInfo.new(4), { Volume = 0.22 * Ajustes.som("ambiente") }):Play()

local aguas: { AudioPlayer } = {}
for _, onde in PONTES do
	local margem, emissorDaAgua = ponto(onde, { [15] = 1, [60] = 0.3, [120] = 0 })
	local agua = tocador(AGUA, 0.22 * Ajustes.som("ambiente"), true, margem)
	ligar(agua, emissorDaAgua)
	agua:Play()
	table.insert(aguas, agua)
end
Ajustes.aoMudar(function(id)
	if id ~= "volume" and id ~= "ambiente" then return end
	local volume = 0.22 * Ajustes.som("ambiente")
	TweenService:Create(vento, TweenInfo.new(0.2), { Volume = volume }):Play()
	for _, agua in aguas do agua.Volume = volume end
end)

local dados = Random.new()
local ultimo = 0
while true do
	task.wait(dados:NextNumber(22, 48))
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then continue end
	local naMata = raiz.Position.Z < RIO_Z
	local n = dados:NextInteger(1, #AO_LONGE)
	if n == ultimo or (AO_LONGE[n][3] and not naMata) then n = n % 2 + 1 end
	ultimo = n
	local volta = dados:NextNumber(0, math.pi * 2)
	local onde = raiz.Position + Vector3.new(math.cos(volta) * 60, 14, math.sin(volta) * 60)
	local origem, emissor = ponto(onde, { [30] = 1, [90] = 0.4, [180] = 0 })
	local som = tocador(AO_LONGE[n][1], AO_LONGE[n][2] * Ajustes.som("ambiente"), false, origem)
	som.PlaybackSpeed = dados:NextNumber(0.92, 1.04)
	ligar(som, emissor)
	som:Play()
	task.delay(14, origem.Destroy, origem)
end
