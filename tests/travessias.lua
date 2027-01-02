local T=dofile("src/server/RPG/Travessias.luau")
local p=T.novo()
assert(not T.concluir(p,2,T.ilhas[2].chefe))
assert(not T.concluir(p,1,"Outro"))
for i,z in ipairs(T.ilhas) do
    assert(T.concluir(p,i,z.chefe))
    assert(not T.concluir(p,i,z.chefe))
    assert(p.liberadas==math.min(i+1,3))
end
assert(p.xp==500 and p.nivel==5 and not T.novo().vitorias[1])
print("Travessias OK")
