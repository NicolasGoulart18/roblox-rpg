--!strict
-- As configurações que o jogador pode mudar: valor de quem começa e o que cada uma aceita.
-- O servidor confere por aqui antes de guardar. O cliente monta a tela pela mesma lista.
export type Valor = number | string
export type Regra = { id: string, padrao: Valor, min: number?, max: number?, passo: number?, opcoes: { string }? }

local Ajustes = {}
Ajustes.lista = {
	-- Som, em porcentagem
	{ id = "volume", padrao = 100, min = 0, max = 100, passo = 5 },
	{ id = "musica", padrao = 100, min = 0, max = 100, passo = 5 },
	{ id = "efeitos", padrao = 100, min = 0, max = 100, passo = 5 },
	{ id = "ambiente", padrao = 100, min = 0, max = 100, passo = 5 },
	{ id = "avisos", padrao = 100, min = 0, max = 100, passo = 5 },
	-- Combate
	{ id = "tremor", padrao = "cheio", opcoes = { "cheio", "leve", "sem" } },
	{ id = "claroes", padrao = "cheios", opcoes = { "cheios", "leves" } },
	{ id = "numeros", padrao = "sim", opcoes = { "sim", "nao" } },
	{ id = "camera", padrao = 50, min = 0, max = 100, passo = 5 },
	-- Interface
	{ id = "botoes", padrao = 100, min = 80, max = 120, passo = 5 },
	{ id = "nomes", padrao = "comeco", opcoes = { "comeco", "sempre" } },
	{ id = "festa", padrao = "grande", opcoes = { "grande", "pequena" } },
	{ id = "graficos", padrao = "completo", opcoes = { "completo", "leve" } },
	{ id = "nome", padrao = "sim", opcoes = { "sim", "nao" } },
} :: { Regra }

local porId: { [string]: Regra } = {}
for _, regra in Ajustes.lista do porId[regra.id] = regra end

function Ajustes.regra(id: string): Regra?
	return porId[id]
end

-- Devolve o valor aceito, ou nada quando ele não serve.
function Ajustes.validar(id: string, valor: unknown): Valor?
	local regra = porId[id]
	if not regra then return nil end
	if regra.opcoes then
		return if typeof(valor) == "string" and table.find(regra.opcoes, valor) then valor else nil
	end
	if typeof(valor) ~= "number" or valor ~= valor then return nil end
	local passo = regra.passo :: number
	return math.clamp(math.round(valor / passo) * passo, regra.min :: number, regra.max :: number)
end

-- Só guarda o que o jogador mudou. Assim um padrão novo vale para quem nunca mexeu.
function Ajustes.ler(bruto: unknown): { [string]: Valor }
	local aceitos: { [string]: Valor } = {}
	if typeof(bruto) ~= "table" then return aceitos end
	for _, regra in Ajustes.lista do
		local valor = Ajustes.validar(regra.id, (bruto :: any)[regra.id])
		if valor ~= nil and valor ~= regra.padrao then aceitos[regra.id] = valor end
	end
	return aceitos
end

return Ajustes
