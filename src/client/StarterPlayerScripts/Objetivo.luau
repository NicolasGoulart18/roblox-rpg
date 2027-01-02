--!strict
-- O que fazer agora e o que isso traz. Lê só o que o servidor publica.
-- Usado pelo painel do jogador e pela festa de conquista.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))

local jogador = Players.LocalPlayer
local RONDA, CARGA, CHEFE = Catalogo.missoes.vigilia, Catalogo.missoes.carga, Catalogo.missoes.chefe

local Objetivo = {}
-- "depois" é o motivo: o prêmio da missão ou o que ela libera. "medida" vai de 0 a 1 enquanto falta nível.
export type Ficha = {
	titulo: string, texto: string, depois: string, medida: number?, emCurso: boolean, alvo: number, vencidos: number,
}

local TEXTOS: { [string]: { [string]: string } } = {
	ronda = {
		Disponivel = "Fale com o vigia junto ao cais.",
		EmCurso = "Siga as pedras a oeste e vença os bandidos.",
		ParaEntregar = "Volte ao vigia e receba sua recompensa.",
	},
	carga = {
		Disponivel = "O vigia tem um serviço novo para você.",
		EmCurso = "Vença os guardas do acampamento, além das ruínas.",
		ParaRecolher = "Pegue o caixote da vila, perto da carroça.",
		ParaEntregar = "Leve a carga de volta ao vigia.",
	},
	chefe = {
		Disponivel = "O vigia quer falar sobre o chefe dos bandidos.",
		EmCurso = "Vença o chefe na ruína de pedra, a oeste do acampamento.",
		ParaEntregar = "Conte ao vigia que o chefe caiu.",
		Concluida = string.format("O chefe volta em %d segundos. Cada vitória vale um baú.", Catalogo.inimigos.chefe.retorno),
	},
}

local function numero(nome: string, padrao: number): number
	local n = jogador:GetAttribute(nome)
	return if typeof(n) == "number" then n else padrao
end

-- Primeiro a peça, que é o que mais chama.
local function premio(entrega: { xp: number, moedas: number, item: string? }): string
	local partes = {}
	if entrega.item then table.insert(partes, Catalogo.itens[entrega.item].nome) end
	table.insert(partes, entrega.xp .. " XP")
	table.insert(partes, entrega.moedas .. " moedas")
	return "Prêmio: " .. table.concat(partes, ", ")
end

-- Grau que já pode ser disputado no santuário. A missão em andamento vem antes.
function Objetivo.prova(): number?
	local meta = numero("XPDaProva", 0)
	if meta <= 0 or numero("XP", 0) < meta or jogador:GetAttribute("MissaoVigilia") ~= "Concluida" then return nil end
	for _, nome in { "MissaoCarga", "MissaoChefe" } do
		local fase = jogador:GetAttribute(nome)
		if fase == "EmCurso" or fase == "ParaRecolher" or fase == "ParaEntregar" then return nil end
	end
	return numero("Grau", 1) + 1
end

function Objetivo.ler(): Ficha
	local etapa, ficha, vencidos = "ronda", RONDA :: any, numero("BandidosVencidos", 0)
	local fase = jogador:GetAttribute("MissaoVigilia")
	if fase == "Concluida" then
		etapa, ficha, vencidos = "carga", CARGA, numero("GuardasVencidos", 0)
		fase = jogador:GetAttribute("MissaoCarga")
		if fase == "Concluida" then
			fase = jogador:GetAttribute("MissaoChefe")
			etapa, ficha, vencidos = "chefe", CHEFE, if fase == "ParaEntregar" then 1 else 0
		end
	end
	if typeof(fase) ~= "string" then fase = "Disponivel" end
	local emCurso = fase ~= "Disponivel" and fase ~= "Concluida"
	local f: Ficha = {
		titulo = if emCurso then ficha.titulo else "Uma conversa no cais",
		texto = TEXTOS[etapa][fase :: string] or "", depois = premio(ficha.entrega),
		emCurso = emCurso, alvo = ficha.alvo, vencidos = vencidos,
	}
	if fase == "Concluida" then
		f.titulo = "Patrulha da costa"
		local falta = numero("FaltaEpico", 0)
		f.depois = if falta > 1 then string.format("Peça épica certa em até %d baús", falta) else "O próximo baú traz uma peça épica"
	elseif etapa ~= "ronda" and fase == "Disponivel" and numero("Nivel", 1) < ficha.nivel then
		local meta, xp = numero("XPDoServico", 0), numero("XP", 0)
		f.titulo = "Patrulha da costa"
		f.texto = string.format("Faltam %d XP para o nível %d. Vença %s.", math.max(0, meta - xp), ficha.nivel,
			if etapa == "carga" then "bandidos na costa" else "guardas no acampamento ou no posto")
		f.depois = "Libera a missão: " .. ficha.titulo
		f.medida = if meta > 0 then math.clamp(xp / meta, 0, 1) else nil
	end
	local pedido = Objetivo.pedido()
	if pedido then
		local resta = Catalogo.regraDosPedidos.bonus - numero("PedidosCumpridos", 0) % Catalogo.regraDosPedidos.bonus
		f.titulo, f.texto, f.medida = pedido.titulo, pedido.texto, nil
		f.emCurso, f.alvo, f.vencidos = true, pedido.alvo, numero("PedidoFeitos", 0)
		f.depois = string.format("Prêmio: %d XP e %d moedas\n%s", numero("PedidoXP", 0), numero("PedidoMoedas", 0),
			if resta == 1 then "Este vale também uma arma rara!" else string.format("Arma rara em %d pedidos", resta))
	end
	local grau = Objetivo.prova()
	if grau then
		f.titulo = "Prova: " .. Catalogo.nomeDoGrau(jogador:GetAttribute("Classe"), grau)
		f.texto = "Vá ao santuário e use o pedestal da sua classe."
		f.depois, f.medida = "Prêmio: " .. Catalogo.premioDoGrau(Catalogo.classe(jogador:GetAttribute("Classe")), grau)[1], nil
		f.emCurso = false
	end
	-- Um baú esperando vem antes de tudo, mas as marcas da missão continuam.
	if numero("BausDoChefe", 0) > 0 then
		f.texto, f.depois, f.medida = "Abra o baú do chefe, ao lado do trono.", "Pode sair uma arma rara ou épica", nil
	end
	return f
end

-- O caminho até a próxima evolução da classe, para a barra que fica sempre no painel.
export type Caminho = { nome: string, nivel: number, alvo: number, medida: number, pronta: boolean }
function Objetivo.evolucao(): Caminho?
	local meta, grau = numero("XPDaProva", 0), numero("Grau", 1) + 1
	if meta <= 0 or not jogador:GetAttribute("Classe") then return nil end
	local antes = numero("XPDoGrauAtual", 0)
	return {
		nome = Catalogo.nomeDoGrau(jogador:GetAttribute("Classe"), grau), nivel = numero("Nivel", 1), alvo = Catalogo.graus[grau].nivel,
		medida = math.clamp((numero("XP", 0) - antes) / math.max(1, meta - antes), 0, 1), pronta = numero("XP", 0) >= meta,
	}
end

-- O pedido do vigia vale quando não há missão em curso nem prova aberta.
function Objetivo.pedido(): any
	if Objetivo.prova() or jogador:GetAttribute("MissaoVigilia") ~= "Concluida" then return nil end
	for nome, regra in { MissaoCarga = CARGA, MissaoChefe = CHEFE } :: { [string]: any } do
		local fase = jogador:GetAttribute(nome)
		if fase == "EmCurso" or fase == "ParaRecolher" or fase == "ParaEntregar" then return nil end
		-- Serviço novo esperando: o vigia vem antes.
		if fase == "Disponivel" and numero("Nivel", 1) >= regra.nivel and (nome == "MissaoCarga" or jogador:GetAttribute("MissaoCarga") == "Concluida") then return nil end
	end
	return Catalogo.pedido(jogador:GetAttribute("Pedido"))
end

-- Tudo o que pode mudar a resposta.
Objetivo.atributos = {
	"XP", "Nivel", "XPDoServico", "FaltaEpico", "MissaoVigilia", "BandidosVencidos", "MissaoCarga", "GuardasVencidos",
	"MissaoChefe", "BausDoChefe", "XPDaProva", "Grau", "XPDoGrauAtual", "Classe",
	"Pedido", "PedidoFeitos", "PedidosCumpridos", "PedidoXP",
}

return Objetivo
