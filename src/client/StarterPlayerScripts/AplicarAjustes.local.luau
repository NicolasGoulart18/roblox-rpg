--!strict
-- Põe em prática as configurações que não são de nenhuma tela: gráficos, mouse e os sons do próprio Roblox.
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))

-- Passos, pulo e queda ainda usam Sound. Um grupo só dá o volume de todos.
local grupo = Instance.new("SoundGroup")
grupo.Name = "Sons do corpo"
grupo.Parent = SoundService
local function juntar(som: Instance)
	if som:IsA("Sound") and not som.SoundGroup then som.SoundGroup = grupo end
end
workspace.DescendantAdded:Connect(juntar)
for _, d in workspace:GetDescendants() do juntar(d) end

local sombras = Lighting.GlobalShadows
local enfeites: { PostEffect } = {}
for _, e in Lighting:GetChildren() do
	if e:IsA("PostEffect") and not e:IsA("ColorCorrectionEffect") and e.Enabled then table.insert(enfeites, e) end
end

local function aplicar(id: string?)
	if not id or id == "volume" or id == "efeitos" then grupo.Volume = Ajustes.som("efeitos") end
	if not id or id == "camera" then
		-- No meio da barra, a velocidade de sempre. Nas pontas, metade e o dobro.
		UserInputService.MouseDeltaSensitivity = 2 ^ (((Ajustes.ler("camera") :: number) - 50) / 50)
	end
	if not id or id == "graficos" then
		local completo = Ajustes.ler("graficos") == "completo"
		Lighting.GlobalShadows = completo and sombras
		for _, e in enfeites do e.Enabled = completo end
	end
end
Ajustes.aoMudar(aplicar)
aplicar(nil)
