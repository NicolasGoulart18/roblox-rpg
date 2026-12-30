local E=dofile("src/server/RPG/Equipamentos.luau")
local n=0
for arma,lista in pairs(E.armas) do
    local poder=10
    for i=1,3 do
        local r=E.premio(arma,i)
        assert(r.arma==lista[i+1] and r.poder>poder and r.armadura==E.armaduras[i+1].nome)
        assert(E.armaduras[i+1].esquiva>E.armaduras[i].esquiva)
        poder=r.poder
        n=n+1
    end
end
assert(n==9 and not E.premio("arco",0) and not E.premio("outro",1))
print("Equipamentos OK")
