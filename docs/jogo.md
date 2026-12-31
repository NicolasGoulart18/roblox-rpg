# As Ilhas do Sino Partido

> **Descartado em 31/12/2026:** a história deste documento (sino, fragmentos, naufrágio, reis e desfecho). O jogo não tem enredo. Os baús passam a ser bronze, prata e ouro. Ver a direção atual no [GDD](gdd.md).

> Documento de propostas e histórico. O [GDD](gdd.md) é a referência oficial da visão aprovada e prevalece em divergências. Nomes, história, quantidades, fórmulas, valores e sistemas futuros abaixo aguardam aprovação específica.

A cada ano, a maré de inverno apaga a rota entre três ilhas. Na última travessia, o sino do farol rachou. Agora cada fortaleza usa um de seus fragmentos para atrair embarcações. O jogador é um sobrevivente de naufrágio que precisa reabrir as rotas.

## Escolha no cais

O jogador testa as técnicas em um boneco de treino antes de escolher. A proposta é poder mudar de escola no acampamento, preservando os itens. Cada escola tem uma arma e uma técnica principal.

| Escola | Técnica | Como funciona |
| --- | --- | --- |
| Bastião | Riposta da Guarda | A espada causa dano dobrado se o contra-ataque vier até um segundo após um aparo. |
| Batedor | Tiro de tendão | Uma flecha reduz a velocidade do alvo por dois segundos, abrindo espaço para reposicionamento. |
| Guardião | Selo da geada | O cajado marca uma área de cinco studs de raio para atingir um grupo próximo. |

## As travessias

| Ilha | Encontro proposto | Vitória inicial |
| --- | --- | --- |
| Ponta da Vigília | O Vigia de Bronze levanta a âncora antes de golpear. A corrente no chão indica o alcance. | 100 XP, couro fervido, primeira arma melhorada e passagem aos Charcos. |
| Charcos de Ferro | A Barqueira Cega ouve passos na água. Tábuas altas permitem uma aproximação silenciosa. | 150 XP, cota de malha, segunda melhoria e passagem à Fortaleza. |
| Fortaleza do Inverno | O Rei sem Porto quebra pilares que servem de abrigo. Um impacto deixa a lâmina presa por um instante. | 250 XP, placas da Vigília, última arma e o desfecho da rota. |

Cada 100 XP rende um nível. Na primeira versão, o prêmio da escola escolhida é garantido. Repetir o chefe não gera outra recompensa de progressão. A armadura pode ficar na mochila se o jogador preferir gastar menos fôlego ao esquivar.

## Direção visual

Torres de alvenaria, telhados inclinados, couro gasto, ferro escurecido e bandeiras rasgadas. Use o âmbar das lanternas para orientar o percurso. Reserve a luz fria para a geada e a névoa. As escolas devem ser reconhecíveis pela postura e pela silhueta da arma.

As cenas, os comportamentos dos chefes e os acampamentos são propostas. Os módulos atuais cobrem as regras numéricas e a progressão.

## Primeira versão jogável

**Mundo.** Ponta da Vigília é um porto de sobreviventes sob um farol de cantaria. O jogador pode chegar ao cais pelo gramado ou pela praia. A primeira missão leva às pedras da costa, fora da área de nascimento, onde um saqueador ameaça quem passa. Charcos de Ferro e Fortaleza do Inverno continuam como destinos planejados, com perigos e silhuetas próprios. Vilas, ruínas e novos portos entram conforme as travessias ganham sentido. O primeiro barco será uma chalupa com piloto e um lugar para passageiro, usando o cais atual como ponto de partida. Tempestades, navios inimigos e encontros como o Leviatã ficam para depois. O Leviatã pode ser anunciado por ondas, aves em fuga e um aviso da tripulação, com espaço para lutar ou fugir.

**Evolução.** Começar no nível 1 com uma espada simples, vida e fôlego. Testar o valor inicial de 100 XP por nível e conceder um ponto a cada nível ganho. O jogador escolhe quando investir em Força, que aumenta o dano físico e permite usar armas mais pesadas, ou Defesa, que reduz parte do dano recebido até um limite. O fôlego volta com o tempo e dá custo à defesa sustentada, à esquiva e às técnicas. Armaduras pesadas melhoram a proteção e aumentam o custo da esquiva. Os valores iniciais são hipóteses de teste.

**Missão e recompensa.** Falar com a vigia do cais, derrotar um saqueador e voltar para receber uma recompensa garantida. Proposta para o primeiro teste: 10 XP e 5 moedas pelo inimigo, mais 45 XP, 15 moedas e botas de couro pela primeira entrega. O ganho do inimigo depende de participação confirmada pelo servidor. O jogador compara as botas no inventário e equipa a peça, com efeito na Defesa e aparência visível. O catálogo cresce para arma, capacete, armadura de corpo e botas, com requisitos de nível ou atributo quando fizer sentido. As moedas poderão pagar melhorias na forja em etapas posteriores. Medir tempo até o primeiro item equipado, mortes, consumo de fôlego e moedas acumuladas antes de definir preços.

### Baús de gameplay

Proposta de uma peça por abertura. As porcentagens definem a raridade e, dentro dela, as peças do conjunto do baú têm a mesma chance. A tela de abertura mostra como obter o baú, a lista de peças disponíveis e as chances reais por raridade e por peça antes da confirmação. O primeiro equipamento da missão é garantido.

| Baú | Como obter | Comum | Incomum | Raro | Épico | Lendário |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Madeira | Descoberta ou tarefa opcional da costa | 75% | 22% | 3% | 0% | 0% |
| Prata | Missão secundária em ruínas | 48% | 37% | 13% | 2% | 0% |
| Ouro | Primeira vitória contra um chefe de ilha | 22% | 43% | 27% | 7% | 1% |
| Diamante | Conclusão de uma cadeia avançada de exploração ou evento marítimo | 8% | 27% | 42% | 19% | 4% |

Exemplos na mesma ordem: botas de couro, capacete de couro reforçado, espada de ferro temperado, couraça da Vigília e Lâmina do Sino Partido. O conjunto de cada baú segue a faixa da região e inclui somente peças elegíveis para aquela tabela. O cliente recebe do servidor as chances da tabela usada no sorteio. Após confirmação, o servidor valida a posse do baú, verifica espaço no inventário, decide a recompensa e persiste o consumo e a concessão no mesmo perfil. Um identificador por baú permite devolver o mesmo resultado em tentativas repetidas. A animação revela o resultado confirmado. Aquisição prevista por gameplay. Compras com Robux exigem uma discussão separada.

### Ordem de desenvolvimento

1. **Porto e combate básico.** Reaproveitar as duas rotas e integrar vigia, missão, saqueador e espada. Testar ataque, defesa e esquiva com teclado e toque, longe do ponto de nascimento.
2. **Fechar o ciclo.** Validar participação e entrega no servidor. Mostrar XP, moedas e inventário, permitir comparar e equipar as botas, refletir seus efeitos e testar entrega repetida com dois jogadores.
3. **Persistência e recompensas.** Salvar um perfil versionado com progresso, atributos, inventário, equipamentos e entregas. Testar reconexão, falha de gravação e concorrência em ambiente privado de teste. Implementar primeiro o baú de Madeira e conferir a tabela, a interface e a repetição de pedidos com simulação e playtest. Expandir com forja, técnicas e chefe depois desse ciclo validado.
4. **Navegação.** Atracar e conduzir uma chalupa com passageiro até um destino curto. Expandir o arquipélago depois de medir a travessia e a memória. Navios maiores, melhorias, tripulação e eventos marítimos vêm em etapas posteriores.

**Celular.** Manter o streaming já ativo, separar cenário estático de objetos físicos, reutilizar materiais e limitar efeitos, sombras e NPCs ativos por região. Manter botões de combate acessíveis ao polegar, com pistas visuais que funcionem sem som. Validar cedo em janela pequena e emulação e medir FPS, memória e tempo de entrada em aparelho Android real antes de aumentar a densidade do mapa. [Streaming no Roblox](https://create.roblox.com/docs/workspace/streaming) · [Armazenamento de dados](https://create.roblox.com/docs/cloud-services/data-stores)
