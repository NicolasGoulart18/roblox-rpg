local T=dofile("src/Tecnicas.luau")
for id,t in pairs(T.escolas) do
    local s={escola=id,arma=t.arma,folego=100,prontoEm=0}
    if id=="bastiao" then
        assert(not T.usar(s,2,1,10))
        s.aparo=1
    end
    assert(not T.usar(s,2,0/0,10) and not T.usar(s,2,t.alcance+.01,10))
    assert(s.folego==100)
    local golpe=T.usar(s,2,t.alcance,10)
    assert(golpe.dano==math.floor(10*t.fator))
    assert(not T.usar(s,2,1,10) and s.folego==100-t.custo and s.aparo==nil)
    s.folego=0
    assert(not T.usar(s,99,1,10))
end
print("Técnicas OK")
