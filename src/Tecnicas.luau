-- Relógio, alcance, fôlego e dano calculados pelo servidor.
-- O controlador deve conferir personagem, alvo, equipe e linha de visão antes de chamar.
local T={}
T.escolas={
    bastiao={nome="Riposta da Guarda",arma="espada",custo=20,alcance=7,recarga=4,fator=2},
    batedor={nome="Tiro de tendão",arma="arco",custo=25,alcance=64,recarga=6,fator=1.3},
    guardiao={nome="Selo da geada",arma="cajado",custo=30,alcance=22,recarga=8,fator=1.5}
}
local function valido(n)
    return type(n)=="number" and n>=0 and n<math.huge
end
function T.usar(s,agora,distancia,poder)
    local t=T.escolas[s.escola]
    if not t or s.arma~=t.arma or not valido(agora) or not valido(distancia)
        or not valido(poder) or poder<=0 or not valido(s.folego) or not valido(s.prontoEm)
        or s.folego<t.custo or distancia>t.alcance or agora<s.prontoEm then return nil end
    if s.escola=="bastiao" then
        if not valido(s.aparo) or agora<s.aparo or agora-s.aparo>1 then return nil end
        s.aparo=nil
    end
    s.folego=s.folego-t.custo
    s.prontoEm=agora+t.recarga
    return {dano=math.floor(poder*t.fator),lentidao=s.escola=="batedor" and 2 or 0,
        raio=s.escola=="guardiao" and 5 or 0}
end
return T
