-- Recompensas garantidas. Resolver somente a primeira vitória de cada ilha.
local E={}
E.itens = {
    botas_couro = {nome="Botas de couro", slot="Botas", defesa=4},
}
E.armas={
    espada={"Espada de guarda","Espada de ferro","Lâmina de maré","Montante do sino"},
    arco={"Arco de caça","Arco de teixo","Arco do brejo","Arco de chifre"},
    cajado={"Vara de freixo","Báculo de sal","Cajado de âmbar","Cetro da geada"}
}
E.armaduras={
    {nome="Gibão de viagem",defesa=0,esquiva=16},
    {nome="Couro fervido",defesa=8,esquiva=17},
    {nome="Cota de malha",defesa=17,esquiva=21},
    {nome="Placas da Vigília",defesa=28,esquiva=28}
}
function E.premio(arma,ilha)
    local lista=E.armas[arma]
    if not lista or type(ilha)~="number" or ilha%1~=0 or ilha<1 or ilha>3 then return nil end
    return {arma=lista[ilha+1],poder=10+ilha*5,armadura=E.armaduras[ilha+1].nome}
end
return E
