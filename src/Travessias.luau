-- Só o servidor conclui a missão, após confirmar a participação do jogador.
local T = {}
local XP_POR_NIVEL = 100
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
    p.nivel=1+math.floor(p.xp/XP_POR_NIVEL)
end
function T.limitesXP(nivel)
    return (nivel - 1) * XP_POR_NIVEL, nivel * XP_POR_NIVEL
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
