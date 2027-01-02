--!strict
-- Guarda o progresso de cada jogador. Um servidor por vez é o dono do perfil: a trava fica junto dos dados
-- e vence sozinha se o servidor cair. Nunca grava por cima sem ser o dono, nem troca dados que não conseguiu ler.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Salvamento = {}
-- Subir quando um servidor antigo não puder regravar o perfil novo sem estragar: ele passa a recusar a leitura.
-- 2: curva de XP nova, prêmios de nível e pedidos.
Salvamento.VERSAO = 2
Salvamento.TRAVA = 300 -- segundos até outro servidor poder assumir um perfil abandonado
Salvamento.INTERVALO = 90 -- segundos entre gravações durante o jogo
local REPETIR = 15 -- depois de uma gravação que falhou
local DEMORA = 10 -- maior pausa entre tentativas na entrada e na saída

export type Loja = { UpdateAsync: (self: any, chave: string, mudar: (any, any) -> (any, any)) -> any }
-- Ocupado: outro servidor é o dono. Novo: gravado por uma versão mais nova do jogo. Estranho: dado irreconhecível.
export type Abertura = "Certo" | "Ocupado" | "Novo" | "Estranho" | "Falhou"
export type Gravacao = "Certo" | "Perdeu" | "Falhou"
type Trava = { sessao: string, ate: number }
type Envelope = { versao: number, perfil: any, trava: Trava?, ultima: string?, salvoEm: number? }
export type Sessao = { usuario: number, id: string, gravando: boolean, fechada: boolean }

-- Loja de mentira, para o Studio sem publicação e para os testes. Passa por JSON, como a de verdade.
-- "inicial" é o perfil, em JSON, de quem ainda não tem nada guardado.
function Salvamento.memoria(inicial: string?): Loja
	local dados: { [string]: string } = {}
	return {
		UpdateAsync = function(_, chave, mudar)
			local atual = dados[chave] or (inicial and string.format('{"versao":%d,"perfil":%s}', Salvamento.VERSAO, inicial))
			local novo = mudar(if atual then HttpService:JSONDecode(atual) else nil, nil)
			if novo ~= nil then dados[chave] = HttpService:JSONEncode(novo) end
			return novo
		end,
	}
end

-- Devolve a loja e se ela guarda de verdade. No Studio usa outro nome, longe dos dados dos jogadores.
function Salvamento.loja(): (Loja, boolean)
	local noStudio = RunService:IsStudio()
	if game.GameId == 0 then
		-- Para testar a volta de um jogador: um perfil em JSON neste atributo, só no Studio.
		local teste = noStudio and ServerStorage:GetAttribute("PerfilDeTeste")
		local loja = Salvamento.memoria(if typeof(teste) == "string" then teste else nil)
		return {
			UpdateAsync = function(_, chave, mudar)
				local novo = loja:UpdateAsync(chave, mudar)
				-- Deixa à vista o que seria gravado. Copiar para PerfilDeTeste simula sair e voltar.
				if novo and novo.perfil then ServerStorage:SetAttribute("PerfilGravado", HttpService:JSONEncode(novo.perfil)) end
				return novo
			end,
		}, false
	end
	local nome = if noStudio then "PerfisDeTeste" else "Perfis"
	if noStudio then
		local certo, erro = pcall(function() DataStoreService:GetDataStore(nome):GetAsync("Sonda") end)
		if not certo then
			warn("Studio sem acesso ao salvamento: " .. tostring(erro))
			return Salvamento.memoria(), false
		end
	end
	return {
		UpdateAsync = function(_, chave, mudar) return DataStoreService:GetDataStore(nome):UpdateAsync(chave, mudar) end,
	}, true
end

function Salvamento.novo(loja: Loja, relogio: (() -> number)?, dormir: ((number) -> ())?)
	local agora: () -> number = relogio or os.time
	local esperar: (number) -> () = dormir or function(s) task.wait(s) end
	local cofre = {}
	local pendentes = 0 -- entradas e despedidas ainda em andamento
	local saindo: { [number]: number } = {} -- despedidas de cada jogador que ainda não entraram na loja

	-- O nome da chave segue o padrão que o Roblox usa para apagar dados a pedido do jogador.
	local function chave(usuario: number): string
		return "User_" .. usuario
	end

	-- Uma tentativa de ler o perfil e virar dono dele, no mesmo pedido.
	function cofre.abrir(usuario: number, id: string): (Abertura, any)
		local resposta: Abertura, perfil = "Falhou", nil
		local certo, erro = pcall(function()
			loja:UpdateAsync(chave(usuario), function(atual: any)
				-- O Roblox pode chamar esta função mais de uma vez. Cada volta começa do zero.
				resposta, perfil = "Falhou", nil
				if atual ~= nil and (typeof(atual) ~= "table" or typeof(atual.versao) ~= "number") then
					resposta = "Estranho"
					return nil
				end
				local envelope: Envelope = atual or { versao = Salvamento.VERSAO, perfil = nil }
				if envelope.versao > Salvamento.VERSAO then
					resposta = "Novo"
					return nil
				end
				local trava = envelope.trava
				if trava and trava.sessao ~= id and trava.ate > agora() then
					resposta = "Ocupado"
					return nil
				end
				resposta, perfil = "Certo", envelope.perfil
				envelope.trava = { sessao = id, ate = agora() + Salvamento.TRAVA }
				return envelope, { usuario }
			end)
		end)
		if not certo then
			warn("Perfil não carregou: " .. tostring(erro))
			return "Falhou", nil
		end
		return resposta, perfil
	end

	-- Uma tentativa de gravar. Sem perfil, mantém o que já estava guardado. "soltar" devolve a trava.
	function cofre.gravar(usuario: number, id: string, perfil: any, soltar: boolean): Gravacao
		local resposta: Gravacao = "Falhou"
		local certo, erro = pcall(function()
			loja:UpdateAsync(chave(usuario), function(atual: any)
				resposta = "Perdeu"
				if typeof(atual) ~= "table" then return nil end
				local trava = atual.trava
				if not trava or trava.sessao ~= id then
					-- A gravação anterior pode ter entrado sem a resposta chegar.
					if soltar and atual.ultima == id then resposta = "Certo" end
					return nil
				end
				resposta = "Certo"
				local envelope: Envelope = {
					versao = Salvamento.VERSAO, perfil = if perfil ~= nil then perfil else atual.perfil, salvoEm = agora(),
					trava = if soltar then nil else { sessao = id, ate = agora() + Salvamento.TRAVA },
					ultima = if soltar then id else nil,
				}
				return envelope, { usuario }
			end)
		end)
		if not certo then
			warn("Perfil não gravou: " .. tostring(erro))
			return "Falhou"
		end
		return resposta
	end

	-- Insiste enquanto o servidor viver: esta é a única cópia do que o jogador fez por último.
	local function despedir(usuario: number, id: string, perfil: any)
		pendentes += 1
		local pausa = 1
		while true do
			local resposta = cofre.gravar(usuario, id, perfil, true)
			if resposta == "Perdeu" and perfil ~= nil then warn("Última gravação recusada: outro servidor já assumiu o perfil.") end
			if resposta ~= "Falhou" then break end
			esperar(pausa)
			pausa = math.min(DEMORA, pausa * 2)
		end
		pendentes -= 1
	end

	-- Insiste até conseguir o perfil. Devolve nil só quando o jogador vai embora antes.
	function cofre.entrar(usuario: number, presente: () -> boolean, avisar: (Abertura) -> ()): (Sessao?, any)
		pendentes += 1
		local id = HttpService:GenerateGUID(false)
		local tentativa, duvida = 0, false
		local sessao: Sessao?, perfil = nil, nil
		-- Quem volta ao mesmo servidor espera a despedida anterior, que tem a cópia mais nova.
		while saindo[usuario] and presente() do
			avisar("Ocupado")
			esperar(0.5)
		end
		while presente() do
			tentativa += 1
			local resposta, lido = cofre.abrir(usuario, id)
			-- Uma falha pode ter deixado a trava gravada.
			duvida = duvida or resposta == "Falhou" or resposta == "Certo"
			if resposta == "Certo" then
				if presente() then
					sessao, perfil = { usuario = usuario, id = id, gravando = false, fechada = false }, lido
				end
				break
			end
			avisar(resposta)
			esperar(math.min(DEMORA, 3 * tentativa))
		end
		if not sessao and duvida then despedir(usuario, id, nil) end
		pendentes -= 1
		return sessao, perfil
	end

	-- Grava de tempos em tempos e renova a trava. "avisar" diz se a última deu certo; "perdeu" encerra a visita.
	function cofre.acompanhar(sessao: Sessao, capturar: () -> any, avisar: (boolean) -> (), perdeu: () -> ())
		-- O primeiro intervalo é sorteado, para os jogadores não gravarem todos juntos.
		local pausa = Salvamento.INTERVALO * (0.3 + 0.7 * math.random())
		while true do
			esperar(pausa)
			if sessao.fechada then return end
			local certo, perfil = pcall(capturar)
			if not certo then warn("Perfil não pôde ser copiado: " .. tostring(perfil)) end
			sessao.gravando = true
			local resposta = if certo then cofre.gravar(sessao.usuario, sessao.id, perfil, false) else "Falhou"
			sessao.gravando = false
			if sessao.fechada then return end
			if resposta == "Perdeu" then
				sessao.fechada = true
				perdeu()
				return
			end
			avisar(resposta == "Certo")
			pausa = if resposta == "Certo" then Salvamento.INTERVALO else REPETIR
		end
	end

	-- Última gravação. Só começa depois que a gravação em andamento termina, para não trocar a ordem.
	function cofre.sair(sessao: Sessao, perfil: any)
		if sessao.fechada then return end
		sessao.fechada = true
		local usuario = sessao.usuario
		pendentes += 1
		saindo[usuario] = (saindo[usuario] or 0) + 1
		while sessao.gravando do esperar(0.1) end
		despedir(usuario, sessao.id, perfil)
		saindo[usuario] = if saindo[usuario] > 1 then saindo[usuario] - 1 else nil
		pendentes -= 1
	end

	function cofre.terminar(limite: number)
		local inicio = os.clock()
		while pendentes > 0 and os.clock() - inicio < limite do task.wait(0.1) end
	end

	return cofre
end

return Salvamento
