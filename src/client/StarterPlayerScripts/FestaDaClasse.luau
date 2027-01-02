--!strict
-- A hora em que o jogador ganha a classe: o vulto no salão, a luz que estoura e o nome batendo na tela.
-- Só apresentação. O servidor já entregou a classe e a arma quando esta tela abre.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo")) :: any
local Ajustes = require(script.Parent:WaitForChild("Ajustes"))
local Anuncio = require(script.Parent:WaitForChild("Anuncio"))
local Brilhos = require(script.Parent:WaitForChild("Brilhos"))
local Efeitos = require(script.Parent:WaitForChild("EfeitosCombate")) :: any
local Sala = require(script.Parent:WaitForChild("SalaDaVigilia")) :: any
local Salao = require(script.Parent:WaitForChild("Salao"))

local jogador = Players.LocalPlayer
local rgb = Color3.fromRGB
local TOM: { [string]: Brilhos.Tom } = {
	guerreiro = { claro = rgb(255, 232, 214), cor = rgb(255, 104, 66), fundo = rgb(190, 28, 24) },
	arqueiro = { claro = rgb(236, 255, 222), cor = rgb(122, 226, 104), fundo = rgb(26, 130, 62) },
	mago = { claro = rgb(228, 232, 255), cor = rgb(122, 140, 255), fundo = rgb(64, 44, 206) },
}
local ESPERA = 20 -- segundos até seguir sozinho

-- "pronto" roda quando o salão já cobre a tela. Só volta quando o jogador continua.
return function(id: string, pronto: () -> ())
	local classe, tom = Catalogo.classe(id), TOM[id]
	local corpo = jogador.Character
	if not classe or not tom or not corpo or not corpo:FindFirstChild("HumanoidRootPart") then
		pronto()
		return
	end
	local calmo = GuiService.ReducedMotionEnabled
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.ScreenInsets, gui.ResetOnSpawn = "FestaDaClasse", 52, Enum.ScreenInsets.CoreUISafeInsets, false
	-- As sombras e o clarão passam da área segura, até a borda do aparelho.
	gui.ClipToDeviceSafeArea = false
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, jogador:WaitForChild("PlayerGui")
	local tocar = Sala.sonoplastia(gui) :: (string) -> ()
	local function soar(nome: string, altura: number, forca: number)
		Efeitos.som(nome, workspace.CurrentCamera.CFrame * Vector3.new(0, 0, -4), altura, forca)
	end

	Anuncio.clarao(gui, tom.claro, 0.9, 0.7)
	local palco = Salao.abrir({ x = 0.5, y = 0.46, alto = 0.5 })
	pronto()
	palco.vestir(true)
	palco.balanca = false
	local longa = classe.arma ~= "Espada" -- arco e cajado erguidos pedem mais espaço no alto
	local function enquadrar(perto: boolean)
		local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		local emPe = w < h * 0.85
		palco.quadro = if perto then Anuncio.quadro(gui, w / 2, h * 0.46, h * (if emPe then 0.5 else 0.8))
			else Anuncio.quadro(gui, w / 2, h * (if emPe then 0.36 elseif longa then 0.43 else 0.4), h * (if emPe then 0.4 elseif longa then 0.54 else 0.62))
	end
	if not calmo then
		-- O vulto junta a luz da classe antes de aparecer.
		palco.sombra(tom.cor)
		palco.tom(tom.cor)
		enquadrar(true)
		Brilhos.carregar(Salao.PES + Vector3.new(0, 3, 0), tom, 7, 1.5)
		soar("Energia", 1, 2)
		local inicio = os.clock()
		while os.clock() - inicio < 1.5 do
			local u = (os.clock() - inicio) / 1.5
			palco.tremor = u * u * 0.4 * Ajustes.tremor()
			task.wait()
		end
	end
	palco.sombra(nil)
	palco.tom(tom.cor)
	palco.pose = Salao.poses.vitoria
	palco.virada = if id == "arqueiro" then 0.25 else -0.2
	if not calmo then
		palco.rodopio = 9
		palco.tremor = 1.1 * Ajustes.tremor()
	end
	enquadrar(false)
	Anuncio.clarao(gui, tom.claro, 0.95, 0.8)
	Anuncio.estourar(tom, 3)
	soar("Explosao", 1.1, 0.7)
	soar("Sininhos", 1.05, 2)

	local anuncio = Anuncio.novo(gui)
	local seguir = false
	anuncio.mostrar({
		sobre = "Você agora é", nome = classe.nome, tom = tom,
		frase = "<b>" .. classe.golpe.nome .. ":</b> " .. string.lower(string.sub(classe.golpe.texto, 1, 1)) .. string.sub(classe.golpe.texto, 2),
		linhas = { classe.vantagem, "Evolui no nível " .. tostring(Catalogo.graus[2].nivel) },
		botoes = { { texto = "Continuar", principal = true, aoUsar = function()
			tocar("Papel")
			seguir = true
		end } },
		aoBater = function()
			tocar("Aco")
			if not calmo then palco.tremor = 0.7 * Ajustes.tremor() end
		end,
		aoLinha = function(n) soar("Tchim", 1.05 + n * 0.16, 0.5) end,
	})
	local medida = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		enquadrar(false)
		anuncio.ajustar()
	end)
	local limite = os.clock() + ESPERA
	while not seguir and os.clock() < limite do task.wait() end
	medida:Disconnect()
	anuncio.esconder()
	GuiService.SelectedObject = nil
	palco.fechar()
	gui:Destroy()
end
