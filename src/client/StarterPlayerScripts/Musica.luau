--!strict
-- Música do jogo. Por enquanto só a tela inicial tem uma: harpa, "Tiny Ripples in the River", da APM Music.
-- Crédito em docs/assets-v03.md.
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

local Musica = {}
local FORCA = 0.55

local saida = Instance.new("AudioDeviceOutput")
saida.Name = "Saida da musica"
local tema = Instance.new("AudioPlayer")
tema.Name, tema.Asset, tema.Looping, tema.Volume = "Tema do menu", "rbxassetid://9039607235", true, 0
local fio = Instance.new("Wire")
fio.SourceInstance, fio.TargetInstance, fio.Parent = tema, saida, saida
tema.Parent, saida.Parent = saida, SoundService

local noMenu, vez = false, 0
local function volume(tempo: number)
	TweenService:Create(tema, TweenInfo.new(tempo), { Volume = FORCA * Ajustes.som("musica") }):Play()
end
local function calar(tempo: number)
	vez += 1
	local minha = vez
	TweenService:Create(tema, TweenInfo.new(tempo), { Volume = 0 }):Play()
	task.delay(tempo, function()
		if vez == minha then tema:Stop() end
	end)
end

function Musica.tocar()
	vez += 1
	noMenu = true
	tema.TimePosition = 0
	tema:Play()
	volume(2.5)
end
function Musica.parar()
	noMenu = false
	calar(0.8)
end
-- Um trecho curto, para quem mexe no volume no meio do jogo.
function Musica.amostra()
	if noMenu then return end
	vez += 1
	local minha = vez
	if not tema.IsPlaying then tema:Play() end
	volume(0.2)
	task.delay(3, function()
		if vez == minha then calar(0.6) end
	end)
end
Ajustes.aoMudar(function(id)
	if noMenu and (id == "volume" or id == "musica") then volume(0.15) end
end)

return Musica
