-- Só o servidor conclui a missão, após confirmar a participação do jogador.
local T = {}
-- Do nível n para o seguinte custa 100 + 12 por nível já ganho: começa rápido e pesa aos poucos.
local BASE, AUMENTO = 100, 12
local function xpAte(nivel)
    local n = nivel - 1
    return n * BASE + AUMENTO * n * (n - 1) / 2
end
local function nivelDe(xp)
    local a, b = AUMENTO / 2, BASE - AUMENTO / 2
    local nivel = 1 + math.floor((math.sqrt(b * b + 4 * a * xp) - b) / (2 * a))
    -- A raiz pode errar por um fio na virada do nível.
    while xpAte(nivel + 1) <= xp do nivel = nivel + 1 end
    while nivel > 1 and xpAte(nivel) > xp do nivel = nivel - 1 end
    return nivel
end
T.ilhas = {
    {nome="Ponta da Vigília", chefe="O Vigia de Bronze", xp=100},
    {nome="Charcos de Ferro", chefe="A Barqueira Cega", xp=150},
    {nome="Fortaleza do Inverno", chefe="O Rei sem Porto", xp=250}
}
function T.novo()
    return {xp=0, nivel=1, liberadas=1, vitorias={}}
end
function T.adicionarXP(p, ganho)
    p.xp=p.xp+ganho
    p.nivel=nivelDe(p.xp)
end
function T.limitesXP(nivel)
    return xpAte(nivel), xpAte(nivel + 1)
end
-- Perfil do tempo em que todo nível custava 100: mantém o nível e a parte já andada do seguinte.
function T.converterXP(antigo)
    local nivel = 1 + math.floor(antigo / 100)
    return xpAte(nivel) + math.floor((antigo % 100) / 100 * (xpAte(nivel + 1) - xpAte(nivel)))
end
function T.concluir(p, ilha, chefe)
    if type(ilha)~="number" or ilha~=ilha then return false end
    local z=T.ilhas[ilha]
    if not z or ilha>p.liberadas or z.chefe~=chefe or p.vitorias[ilha] then return false end
    p.vitorias[ilha]=true
    T.adicionarXP(p,z.xp)
    p.liberadas=math.min(#T.ilhas,ilha+1)
    return true
end
return T
