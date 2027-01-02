--!strict
-- As configurações deste jogador, para qualquer tela ou efeito consultar.
-- A mudança vale na hora aqui e segue para o servidor, que confere e guarda com o progresso.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Regras = require(ReplicatedStorage:WaitForChild("AjustesDoJogo"))

local jogador = Players.LocalPlayer
local Ajustes = {}
local valores: { [string]: Regras.Valor } = {}
local ouvintes: { [(string) -> ()]: boolean } = {}
for _, regra in Regras.lista do valores[regra.id] = regra.padrao end

local function avisar(id: string)
	for ouvinte in ouvintes do task.spawn(ouvinte, id) end
end
local function carregar()
	for _, regra in Regras.lista do
		local valor = Regras.validar(regra.id, jogador:GetAttribute("Aj_" .. regra.id))
		if valor ~= nil and valor ~= valores[regra.id] then
			valores[regra.id] = valor
			avisar(regra.id)
		end
	end
end
if jogador:GetAttribute("PerfilPronto") then carregar() else jogador:GetAttributeChangedSignal("PerfilPronto"):Once(carregar) end

function Ajustes.ler(id: string): Regras.Valor
	return valores[id]
end
local function numero(id: string): number
	return valores[id] :: number
end

-- Junta os toques seguidos numa barra e manda um pedido só.
local pendentes: { [string]: Regras.Valor } = {}
local enviando = false
function Ajustes.mudar(id: string, pedido: Regras.Valor)
	local valor = Regras.validar(id, pedido)
	if valor == nil or valor == valores[id] then return end
	valores[id] = valor
	pendentes[id] = valor
	avisar(id)
	if enviando then return end
	enviando = true
	task.delay(0.6, function()
		enviando = false
		local envio = pendentes
		pendentes = {}
		local rede = ReplicatedStorage:FindFirstChild("Vigilia")
		local menu = rede and rede:FindFirstChild("Menu")
		if menu and menu:IsA("RemoteEvent") then menu:FireServer(envio) end
	end)
end

-- Chama a função a cada mudança, com o nome da configuração. Devolve como parar.
function Ajustes.aoMudar(ouvinte: (string) -> ()): () -> ()
	ouvintes[ouvinte] = true
	return function() ouvintes[ouvinte] = nil end
end

-- De 0 a 1, já com o volume geral. Grupos: musica, efeitos, ambiente e avisos.
function Ajustes.som(grupo: string): number
	return numero("volume") * numero(grupo) / 10000
end
function Ajustes.tremor(): number
	return if valores.tremor == "cheio" then 1 elseif valores.tremor == "leve" then 0.4 else 0
end
function Ajustes.clarao(): number
	return if valores.claroes == "cheios" then 1 else 0.3
end
function Ajustes.botoes(): number
	return numero("botoes") / 100
end

return Ajustes
