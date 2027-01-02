# Estado atual do RPG

- Peças do mapa travadas (`Locked`) a pedido do proprietário, depois de um arrasto acidental da ilha inteira. Peças novas precisam ser travadas antes de salvar. Para editar à mão, usar a ferramenta de cadeado do Studio ou selecionar pelo Explorer.

## Agora (02/01/2027)

- **Trabalho pausado** em 02/01/2027, a pedido do proprietário. Ler primeiro o [resumo da pausa](RESUMO-TEMPORARIO.md).
- **Pronto e aprovado:** mapa, três missões, chefe, baús, forja, árvore, raças, aparência, três classes, HUD, bússola e salvamento. Situação por etapa no [plano](PLANO-ALPHA-EXECUCAO.md).
- **Próximo passo:** o proprietário ver o [carregamento, o salão e a loja](#carregamento-salão-da-raça-e-da-classe-e-loja-02012027-sabrina), junto com o [menu e as configurações](#menu-inicial-e-configurações-02012027-sabrina), e jogar a [nova progressão](#nova-progressão-e-pedidos-do-vigia-01012027-sabrina). Depois do aceite, o que resta da Entrega C. Ordem completa na [proposta de conteúdo](proposta-conteudo.md).
- **Master:** recebeu todo o trabalho até `fad6364` em 01/01/2027, com autorização do proprietário. As Entregas A e B ainda não foram juntadas.
- **Decisões paradas do proprietário:** nome do jogo; itens e preços em Robux, já visíveis na loja como "Em breve"; venda de giros, hoje proibida a menores de 18 no Brasil; arqueiro que circula o chefe quase sem risco.
- **Nunca testado:** dois jogadores nas classes, chefe, baús, furto e salvamento; internet lenta; sessão inteira cronometrada.
- Entregas anteriores ao HUD e ao salvamento ficam no [histórico](historico.md).

## Carregamento, salão da raça e da classe, e loja (02/01/2027, Sabrina)

- Pedido do proprietário depois de ver o menu: título junto com a tela, raça mais bonita, animação ao ganhar a classe, loja e tela de carregamento. As capturas de outro jogo serviram só de referência.
- **Carregamento:** primeira coisa que aparece. Título, farol ao fundo e uma fileira de lampiões que acende conforme o jogo carrega, com dicas. Traz o mapa, o perfil e as imagens, e passa para o menu sem corte. De 2,7 a 4,5 s no Studio.
- **Salão:** cenário próprio, com vitral, velas e pedestal. Serve à raça, à festa da classe e à loja.
- **Raça:** oito cartas ilustradas com a chance de cada uma. Tocar mostra o personagem com aquela raça. O giro é uma roleta de cartas, com suspense maior nas raras, vulto no pedestal e revelação com a cor da raridade. Trocar uma raça rara pede um segundo toque. O sorteio, as chances e os giros continuam no servidor, sem mudança.
- **Classe:** ao escolher a carta, o vulto junta a luz da classe e aparece com a arma, o nome, o golpe e a vantagem.
- **Loja do Mercador:** no menu e no HUD. Armário com oito itens, prévia no pedestal e arraste para girar. **Só Robux, nunca moedas do jogo**, por decisão do proprietário: o preço traz "Robux" por extenso e há um aviso sob o título. **Não vende nada:** o botão fica em "Em breve", nenhum produto foi criado e o servidor não mudou.
- **Itens e preços propostos pela Sabrina, à espera de aprovação (Robux):** Refazer a árvore 39, Arma em brasa 59, Capa do Farol 79, Segunda raça 99, 5 giros de raça 99, Traje de Corsário 149, Apoiador 199, Cavalo 249.
- **Antes de vender:** checagem de restrição por jogador (`PolicyService`, `ArePaidRandomItemsRestricted`) para os giros, chances visíveis antes da compra, entrega validada no servidor e Revisor. Nada disso existe ainda. Cavalo, Segunda raça e os outros itens também não existem no jogo, só a prévia.
- **Consertos:** cabelo e acessórios seguem a cabeça no salão; as salas de cartas e da raça ficam logo acima do mapa e abrem acesas para quem está na vila. Aberta pelo menu, a loja ainda pode levar uns dois segundos para clarear; a bolsa não abre mais clara demais.
- **No mapa:** pasta `ReplicatedStorage["Loja do Mercador"]`, com capa, traje e cavalo, e o script `ReplicatedFirst.Carregamento`.
- Passou em Play: criação do arqueiro até entrar no mapa, festa do mago no celular simulado, giro comum e épico, troca de rara com confirmação, aba Raça pelo livro, loja pelo menu e pelo jogo, bolsa; iPhone simulado deitado e em pé; doze testes automáticos. Um aviso de textura da capa apareceu uma vez no console ao abrir o lugar; a imagem chegou em seguida.
- Revisor não foi chamado: nada mudou no servidor, em prêmios ou no salvamento.
- Não testados: sons; controle; movimento reduzido; celular de verdade; internet lenta; lugar publicado; dois jogadores.

## Menu inicial e configurações (02/01/2027, Sabrina)

- Visual aprovado pelo proprietário em esboço antes de montar. A loja do esboço ficou de fora.
- **Menu:** aparece antes do mapa, com o farol aceso, a lua, a fogueira e o próprio personagem com a arma dele. Jogar ou Continuar, Personagem (abre a aparência) e Configurações. O cartão mostra nível, grau, classe, raça e quanto falta para a próxima evolução. Quem ainda não criou o personagem vê só Jogar e Configurações.
- O servidor segura o corpo parado até o pedido de entrar. A luz da noite existe só no cliente e a do mapa volta ao sair.
- **Configurações:** um livro com três abas, aberto pelo menu ou pela engrenagem do HUD. Som: cinco volumes, com exemplo ao mexer. Combate: tremor, clarões, números de dano e câmera do mouse. Interface: tamanho e nomes dos botões, festa de conquista, gráficos e nome na cabeça. A página direita mostra o efeito na hora. Em tela pequena vira uma folha só. Levar dano fecha o livro.
- As escolhas ficam salvas no perfil, conferidas no servidor por `AjustesDoJogo.luau`. Só o que saiu do padrão é guardado. Perfil antigo começa no padrão.
- Diferenças do esboço: sem "correr", porque o jogo não tem corrida; gráficos são Completo ou Leve.
- **No mapa:** pasta `ReplicatedStorage["Cena do menu"]`, com a fogueira e o estandarte. Peça invisível `Mirante do menu`, criada pelo servidor, faz o morro do farol chegar a quem está no menu.
- Passou em Play: entrada de jogador novo e antigo; luz, câmera e controles de volta ao normal; mouse e toque simulados nas três abas; iPhone simulado deitado e em pé; doze testes automáticos e os de travessias; console sem erro do jogo.
- Revisor (subagente, só leitura): aprovado, sem brecha de ganho nem risco ao perfil. Corrigidos: quem parou na criação podia andar às cegas; uma mudança podia se perder com a rede ruim; convites do mapa voltavam com o menu aberto. Também foi posta uma proteção: se a cena falhar, o menu segue sem ela. Testado com a cena retirada de propósito.
- Conferido depois das correções: W na criação e com o livro aberto não move o personagem.
- Não testados: a velocidade da câmera com o mouse de verdade; a música e os sons de exemplo, que o agente não consegue ouvir; controle; celular de verdade; internet lenta; ajustes salvos no lugar publicado; dois jogadores.
- O Studio parou de desenhar o 3D uma vez durante os testes, até no modo Edit. Fechar e reabrir o lugar resolveu. Os vínculos do Script Sync continuaram funcionando.

## Nova progressão e pedidos do vigia (01/01/2027, Sabrina)

- Pedido do proprietário: evoluir de classe mais tarde, sem ficar repetitivo, com cada evolução melhorando o jogador. Substitui os níveis, prêmios e provas da seção seguinte. Os nomes continuam.

| Nível | Dano em tudo | Golpe especial | Vantagem da classe | Prova | Visual | Moedas |
|---|---|---|---|---|---|---|
| 1 | normal | 1 vez | 1 vez | nenhuma | traje comum | 0 |
| 30 | +10% | 1,15 vez | 2 vezes | uma por classe, e libera o segundo golpe | ombreiras de aço | 300 |
| 100 | +20% | 1,3 vez | 3 vezes | três ondas, 210 s | capa de batalha | 1000 |
| 200 | +35% | 1,5 vez | 4 vezes | três ondas, 240 s | gola de pele | 2500 |
| 350 | +50% | 1,7 vez | 5 vezes | três ondas, 300 s | armadura dourada | 6000 |

- **Segundo golpe** (tecla Z, seta esquerda no controle, botão próprio no celular): Quebra-Terra, Flecha Perfurante e Raios em Cadeia. Antes do nível 30 aparece apagado. O primeiro alvo precisa estar na luta; a flecha e o raio também ferem os vizinhos, menos o chefe.
- **XP:** cada nível custa um pouco mais (100 no primeiro, 12 a mais a cada um). O nível 30 pede 7.772 XP. Até ele, 3 pontos de atributo e 1 de habilidade por nível. Depois, um tipo de cada vez. Força tem limite de 40 pontos.
- **Prêmios no caminho:** níveis 5, 10, 15, 20 e 25, e depois a cada 10.
- **Pedidos do vigia:** nove tipos, depois da primeira missão. Trocam sozinhos, pagam na hora e a cada cinco vem uma arma rara. Dá para pedir outro na conversa.
- **Inimigo temido:** 8% de chance, dourado, mais forte e com prêmio maior.
- **Tela:** barra da próxima classe sempre visível, pedido no painel e na bússola, prêmio na festa de nível.
- **Perfil salvo:** a conversão mantém o nível e a fração, uma vez só. Evolução sem o nível exigido é disputada de novo. Ao publicar, encerrar os servidores antigos.
- Todos os números são proposta da Sabrina. Nesta ilha só a evolução do nível 30 é realista. As outras esperam novas ilhas.
- Passou em Play: doze testes automáticos; prova do guerreiro no nível 30 vencida em luta por um robô, em 67 s; segundo golpe das três classes, com três alvos de uma vez no raio e na flecha; pedido pago com arma rara; festa de nível e de evolução; troca de pedido; inimigo temido; iPhone simulado deitado e em pé; console limpo.
- Revisor (subagente, só leitura): sem prêmio indevido pelo cliente. Corrigidos: servidor antigo podia regravar o perfil novo (formato do salvamento subiu para 2, e o antigo passa a recusar); pontos gastos acima da regra nova agora voltam todos; vizinho ferido de longe se curava na hora; texto da última onda; dois testes.
- Não testados: o tempo real até o nível 30 com uma pessoa jogando; provas dos níveis 100, 200 e 350 com a força nova; provas do arqueiro e do mago com a janela nova; dois jogadores; controle e celular de verdade.

## Cinco graus de classe (01/01/2027, Sabrina)

- Pedido do proprietário: mais graus antes dos atuais, com nomes no estilo sombrio, escolhido por ele. Substitui os três graus descritos na Entrega B, abaixo.

| Nível | Guerreiro | Arqueiro | Mago | Prova | Visual |
|---|---|---|---|---|---|
| 1 | Lâmina Cega | Mão Trêmula | Faísca | nenhuma | traje comum |
| 5 | Lâmina de Ferro | Passo Leve | Brasa | dois guardiões rachados, um de cada vez, 90 s | ombreiras de couro |
| 10 | Quebra-Escudos | Flecha Negra | Chama Viva | três ondas, 150 s | ombreiras de aço |
| 15 | Punho de Aço | Sombra da Mata | Tempestade | uma por classe | capa nova com gola de pele |
| 20 | Lobo de Guerra | Morte Silenciosa | Senhor das Chamas | três ondas, 210 s | armadura dourada |

- **Provas do nível 15:** o guerreiro defende a fonte em três ondas, 180 s; o arqueiro acerta 15 alvos em 45 s; o mago mantém 6 tochas acesas ao mesmo tempo, em 45 s. Alvos e tochas ficam em `Marcos.luau` e usam como molde os do posto e da arena. Nenhum asset novo.
- Prêmios: 50, 100, 200 e 300 moedas, vantagem da classe 1,5 a 3 vezes, golpe especial 1,15 a 1,7 vez. Números são proposta da Sabrina.
- **Perfil salvo:** quem tinha três graus vai para o grau do mesmo nível, uma vez só. Ao publicar, encerrar os servidores antigos: um servidor antigo regrava sem a marca da escala, e o grau seria convertido de novo.
- Passou em Play: doze testes automáticos; prova do nível 5 vencida em luta por um robô; alvos e tochas vencidos com tiros de verdade; fonte quebrada; guardião ferido larga a fonte; ficar longe não pausa o cerco; conversão do perfil antigo; janela, placar e festa no iPhone simulado deitado; console limpo.
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: tocha em cima de pedestal, cerco que parava com o jogador longe, arma de outra classe valendo na prova e tempo ausente na janela.
- Não testados: a defesa da fonte vencida em luta (o teste derrubou os guardiões), a recusa da arma de outra classe no meio da prova, mira por toque nos alvos, dificuldade com uma pessoa jogando, dois jogadores e celular de verdade.

## Entrega B: graus de classe e entrada (01/01/2027, Sabrina)

- **Entrada, pedido do proprietário:** classe, aparência e raça aparecem antes do mapa. O corpo fica preso até o fim, mesmo se renascer.
- **Raça:** antes do primeiro giro, a tela mostra uma prévia de cada raça, que passa sozinha ou por toque. O visual das raças foi para `CorpoDaRaca.luau`.
- **Redefinir** não cobre mais os outros botões da árvore.
- **Graus por classe:** Aprendiz, Veterano (nível 10) e Mestre (nível 20). Prova em três ondas no pedestal da própria classe, uma pessoa por vez, com 150 e 210 s. Prêmio pago uma vez por classe: 100 e 300 moedas, vantagem da classe em dobro e em triplo, golpe especial 1,3 e 1,7 vez mais forte, área maior, ombreiras e brilho que os outros veem (`Insignias.luau`). Números são proposta da Sabrina.
- Os graus ficam salvos no perfil. Perfil antigo começa como Aprendiz.
- Passou em Play: entrada no computador e no iPhone simulado em pé; em deitado, até a tela da raça; provas de Veterano e Mestre vencidas; prova perdida por queda e por saída; golpe novo das três classes; troca de classe; doze testes automáticos. Na prova de Mestre, os guardiões foram derrubados pelo teste, não em luta.
- Revisor (subagente, só leitura): um defeito grave, corrigido. O soco do guardião feria quem só passava pelo santuário. Também corrigidos: guardião jogado para fora contava como vencido, cura da fonte durante a prova, placar preso, personagem solto ao renascer na entrada, e agora há 8 s de espera entre tentativas. Quem sobe alto demais não fere o guardião.
- Conferido depois das correções: guardião fora do pátio volta sem contar vitória, golpe de cima não fere, fonte recusada na prova, prova nova recusada logo após a derrota e prova perdida por tempo.
- Não testados: a correção do soco, que precisa de dois jogadores; a prova de Mestre em luta de verdade, com a força do guardião reduzida de 2 para 1,7 no fim; dificuldade com uma pessoa jogando; celular de verdade e internet lenta.

## Entrega A: objetivo, moedas e festas (01/01/2027, Sabrina)

- Pedido do proprietário: ligar missão, nível, pontos e classe, para a pessoa querer continuar. Ele aprovou a proposta em três entregas (A, B e C).
- **Objetivo sempre na tela** (`Objetivo.luau`): o que fazer, o motivo (prêmio ou missão que libera) e, quando falta nível, o XP que falta com uma barra. Depois do chefe, mostra em quantos baús o épico é certo. O jogador novo já entra com o caminho até o vigia no chão.
- **Moeda em toda vitória**, com ou sem missão: slime 1, lobo 1 a 2, bandido 1 a 3, guarda e arqueiro 3 a 5, chefe 10 a 15. Antes de entregar a ronda, gente armada paga 20 de XP e não conta missão nem baú. Guardas e arqueiro também podem largar arma nessa fase. Valores são proposta da Sabrina. Na ronda, o bandido segue pagando 5.
- **Festas** (`Conquistas.local.luau`): missão cumprida, com moedas e XP voando até o painel e botão Equipar (tecla Y); chefe vencido, com raios e aviso do baú. A festa de nível espera a vez.
- **Painel:** XP em número, moedas contando e diamantes escondidos enquanto forem zero. Os nomes dos botões de luta só começam a contar o tempo depois das telas de entrada.
- Passou em Play: doze testes automáticos; entrega da ronda e da carga; colete vestido pela tecla; chefe, baú e nível em ordem; bandidos antes da missão; computador e iPhone simulado em pé e deitado; console limpo.
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: saldo salvo contado como ganho na entrada e medalhão adiantado em relação à conta. Também corrigido: a festa de nível saía grande demais no celular.
- Não testados: dois jogadores, celular e controle de verdade, internet lenta e abrir outra tela no meio da festa.

## Posto do leste (01/01/2027, Sabrina)

- Pedido do proprietário em 01/01/2027: voltar a mexer no mapa. **Cenário aprovado por ele no mesmo dia**, com pedido de pôr a luta.
- Só cenário, em `Ponta da Vigília/Posto do leste`, na bifurcação da trilha do farol: torre com escada, paliçada com um trecho torto e outro derrubado, duas tendas, fogueira, estandartes, dois alvos de arco com flechas e carroça saqueada na beira da trilha. A clareira foi aplainada sem mudar a trilha.
- Reaproveita as malhas do acampamento. Os alvos são peças próprias, montadas no Studio. Nenhum asset novo.
- Adianta o lugar previsto na Leva 3 da [proposta](proposta-conteudo.md). A quarta missão e o baú de prata não foram feitos e seguem à espera do aval. O baú do posto é enfeite.
- Conferido em Play: caminhada da trilha até a entrada, tendas e baú, saída e volta pela brecha, subida à torre, cerca bloqueando, 60 quadros por segundo no computador e console sem erros. Peças ancoradas e travadas.
- Depois do Play: 24 das 280 faias da ilha, em encostas, desceram de 0,8 a 4,5 studs, porque as raízes de um lado ficavam no ar.
- Não testados: celular e dois jogadores. A experiência privada publicada não recebeu esta versão.

### Luta do posto

- Dois guardas iguais aos do acampamento e um **arqueiro bandido** (nível 6, 48 de vida, 18 por flecha, 75 XP, 40% de chance de arma). Os números são proposta da Sabrina. Todos dividem um território de 24 studs, no máximo dois atacam juntos e cada um volta 50 s depois de cair.
- O arqueiro acompanha o jogador por 0,6 s e trava a mira. Uma faixa no chão mostra a linha por 0,55 s antes do tiro. Cenário barra a flecha. Entre os tiros, ele recua de quem chega a menos de 9 studs. Defesa e esquiva valem; aparo rebate, mas não deixa tonto.
- Como nos outros guardas, só dão XP depois da primeira missão. Os guardas daqui também contam para "A carga roubada". O arqueiro não conta.
- Código em `Combate.luau` (servidor), `Catalogo.luau` e `EfeitosCombate.luau` (faixa). Pontos no mapa: `Centro do posto`, `Ponto do guarda` e `Ponto do arqueiro`.
- Passou em Play: jogador parado é acertado; andando de lado, 1 de 6 flechas acertou; nunca mais de dois ataques juntos; sem dano pela cerca; volta e cura quando o jogador sai; XP certo do guarda e do arqueiro; console sem erros do jogo. Doze testes automáticos passaram antes dos últimos ajustes de combate, que eles não cobrem.
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: guarda na frente cegava o arqueiro, que se curava; ele andava no meio do tiro; faixa mais estreita que o acerto; jogador um pouco acima não era atingido.
- Não testados: dificuldade com uma pessoa jogando, dois jogadores, celular e as classes de longe contra o arqueiro.

### Teste geral (01/01/2027)

- Pedido do proprietário: testar vários lugares. Play no computador, com um robô que ataca e esquiva 0,25 s depois do aviso.
- **Passou:** classe, aparência, giro de raça, as três missões, morte e volta, saque, chefe e baú, posto com os três vencidos, ensopado, cama, assento, baú esquecido, bigorna, gavetas, fonte, farol, início da pesca e conversa com os sete moradores. 60 quadros por segundo, console limpo e doze testes automáticos.
- **Corrigidos:**
  - Dois inimigos encostados se escalavam e subiam sem parar (guarda e arqueiro a 800 studs). `Climbing` desligado nos inimigos e nos donos das casas.
  - O jogador podia ficar de pé na cabeça do chefe, onde nenhum alcança o outro. Agora escorrega para o lado.
  - Nas casas de moradores e na do faroleiro, a câmera saía pela parede. As chapas opacas estavam sem colisão. Olhando rente a uma janela, a moldura ainda tapa parte da vista.
- **Dificuldade, a decidir pelo proprietário:** no nível 8, com a espada inicial, o robô caiu em 17 s no posto e em 51 s no acampamento. Os três só foram vencidos com cura de teste ligada.
- **Não testados:** arqueiro e mago, forja de três armas, fisgada até o fim, troca de classe, dois jogadores e celular.

## Lobo com ossos no lugar publicado (01/01/2027, Sabrina)

- Pedido do proprietário: corrigir o lobo, que ficava sem esqueleto na experiência publicada.
- A malha com 21 ossos foi guardada na conta dele (77978784067278) e já vem no molde `Bicho lobo`. O cliente só anima, sem EditableMesh. Aparência, vida, dano e XP não mudaram.
- `LoboMalha.luau` saiu do jogo e virou `tools/lobo.luau`. Como usar: [Lobo com ossos](blender-studio.md#lobo-com-ossos).
- **Passou, em Play no lugar publicado:** seis lobos com ossos, corrida, mordida, bote, queda, sumiço, 12 de XP e volta após 60 s com o jogador longe. Corpo retirado e devolvido no cliente, também no meio do surgimento. Slime luta e cai como antes. 60 quadros por segundo no computador do proprietário e console limpo.
- Revisão somente leitura: sem erro grave. Corrigidos a espera pela junta `Raiz`, a conferência dos ossos pelo nome, um aviso no console se faltar algo por 10 s e a opacidade do lobo que volta à memória no meio do surgimento.
- O servidor não mudou, então os testes de `tests/` não foram repetidos. Não há teste automático para `Bichos.luau`.
- Mapa salvo em `game/Ilhas.rbxlx` e comparado com o anterior: entraram os 21 ossos, saiu o módulo `LoboMalha` e o terreno é idêntico. O Studio também regravou dados auxiliares das roupas em camadas dos moradores.
- Não testados: tontura do lobo depois da troca, Play com o arquivo local aberto, rede lenta e dois jogadores.
- Experiência privada atualizada com essa versão em 01/01/2027, 1h25, com autorização do proprietário. Conferido depois: continua privada e nada à venda.
- **Salvamento e lobo aprovados pelo proprietário em 01/01/2027**, depois do convite para testar no celular: "tudo certo, aprovo". Ele não detalhou aparelho nem passos, e a Sabrina não acompanhou o teste.

## Teste real do salvamento (01/01/2027, Sabrina)

- Autorizado pelo proprietário em 01/01/2027: mapa publicado como experiência **privada** na conta dele e acesso do Studio às APIs ligado. Nada à venda, ninguém convidado. Criação em equipe e compartilhamento de dados para IA ficaram desligados.
- **Passou, com o DataStore de verdade, no Studio:**
  - Jogador novo cria o registro em `PerfisDeTeste`, com a trava. `Perfis` nem foi criada.
  - Classe, raça, XP, moedas, missão, atributos, árvore, arma, botas e cabelo ganhos pelos pedidos normais do cliente voltaram iguais na entrada seguinte, direto no mapa e sem cartas.
  - Gravação automática aos 83 s e aos 172 s de jogo, renovando a trava.
  - Saída com o servidor aberto: gravou e soltou a trava em cerca de 2 s.
  - Fechamento do servidor: três fechamentos conferidos, um deles logo depois de um golpe especial. A última mudança entrou, e a espera do especial continuou de onde estava.
  - Console sem erro de salvamento. Nenhum código mudou, então não houve revisão nem repetição dos testes automáticos.
- Um dos testes parou sozinho 12 s depois de começar, sem comando da Sabrina e sem travar o Studio. Causa não confirmada. O progresso foi gravado.
- **Achado, lobo sem ossos:** experiência publicada bloqueia o EditableMesh, e os seis lobos ficaram com a peça inteira, sem esqueleto. Corrigido na entrega acima.
- **Achado, chão que some:** apareceu logo depois de entrar, com a câmera levada de repente a cerca de 440 studs do personagem. Em menos de 10 s o chão estava desenhado, e a colisão do terreno estava lá. Indica demora do Roblox para desenhar o terreno, não falha do mapa. A cortina de 1,2 s cobre a entrada normal.
- Não testados: entrada pelo aplicativo do Roblox (loja `Perfis`), celular de verdade, dois jogadores, trava disputada por dois servidores reais, queda do DataStore e furto com saída no meio.
- O perfil de teste do proprietário ficou guardado em `PerfisDeTeste`: o Play no lugar publicado entra como mago anão de nível 3. Com o arquivo local aberto, cada Play continua começando do zero.
- O mapa não mudou nesta entrega. Cuidados com o lugar publicado no [guia do mapa](../game/README.md#lugar-publicado-para-teste).

## Salvamento do progresso (31/12/2026, Sabrina)

- Autorizado pelo proprietário em 31/12/2026, junto da aprovação do mago, do HUD e da bússola.
- O DataStore só existe em experiência publicada. Com o mapa local, o jogo usa uma loja de memória, avisa no console e não guarda nada entre um teste e outro. O teste com o DataStore de verdade está na seção acima.
- `Salvamento.luau`: um perfil por jogador na chave `User_<id>`, com trava de sessão no mesmo registro. Só o servidor dono grava. A trava vence em 300 s se ele cair. Grava a cada 90 s (15 s depois de uma falha), ao sair e ao fechar o servidor. No Studio publicado usa a loja `PerfisDeTeste`, separada de `Perfis`.
- Sem conseguir ler, o jogador espera na cortina com um aviso e o servidor insiste. Nunca começa do zero por falha. Perfil gravado por versão mais nova ou irreconhecível fica intacto.
- `PerfilPersonagem.guardar` e `restaurar`: XP, atributos, árvore, moedas, diamantes, bolsa com quantidades, equipamento, classe, raça, giros, redefinição, aparência, missões, baús do chefe, `semSaque`, cardume e esperas. Nível e pontos livres são recalculados: tirar um nó ou mudar o custo devolve os pontos. Item fora do catálogo fica guardado e volta quando existir.
- Contra abuso por troca de servidor: esperas de comida, bigorna, baús, gavetas, pesca, farol, fonte, sono e golpe especial vão com o perfil; no máximo três baús escondidos por jogador a cada 15 minutos; moedas de um furto flagrado não são salvas enquanto a briga não acaba.
- Quem volta entra direto no mapa, sem cartas, com a cortina de 1,2 s, e sem festa de nível.
- Para simular a volta no Studio: o que seria gravado aparece no atributo `PerfilGravado` do `ServerStorage` durante o Play. Copiado para `PerfilDeTeste` em Edit, vira o perfil de entrada. Apagar `PerfilDeTeste` antes de salvar o mapa.
- Conferido em Play: jogador novo; jogador de nível 12 voltando com tudo; compra, venda, giro e aparência gravados na saída e lidos na entrada seguinte; espera da bigorna e do especial mantidas; loja fora do ar na entrada; renascimento. Doze testes automáticos passaram, com o novo `tests/salvamento.luau` (dois servidores, trava vencida, falha antes e depois de gravar, dados estragados, saída no meio de uma gravação).
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: farol que pagaria de novo em cada servidor, despedida que desistia em queda longa e erro ao refazer o perfil que prenderia o jogador.
- Risco que resta: numa queda do DataStore de mais de 5 minutos, quem trocar de servidor pode voltar à última gravação que deu certo.
- Não testados nesta entrega: dois jogadores ou dois servidores reais e briga por furto com saída no meio.

## HUD novo, bússola e chão da ilha (31/12/2026, Sabrina)

- Pedido do proprietário em 31/12/2026, com capturas. Aprovado por ele na mesma data.
- HUD: saíram as caixas de madeira. Medalhão do nível com anel de experiência, barras finas de vida e fôlego, bolsa, botões redondos com ícones de traço próprios (`Path2D`) e missão só em texto, à direita. Os botões de luta viraram uma fileira no centro de baixo no computador e seguem em volta do pulo no celular. Os nomes aparecem nos primeiros 25 segundos e, depois, só com o mouse em cima. Os botões das outras telas ficaram com uma borda só. Fica em `PecasDoHud.luau`, `ProgressoVigilia.local.luau` e `BotoesDeToque.luau`.
- Bússola (`Bussola.local.luau`): no canto direito, gira com a câmera, aponta para a missão, mostra a distância e pinta de vermelho os inimigos dela a até 90 studs. Ao clicar, tocar ou apertar **G** (direcional para cima no controle), liga setas no chão pelo caminho e uma marca com nome e distância sobre o destino. Só lê atributos: nada mudou no servidor.
- Chão: o proprietário viu a ilha sem o terreno, com cara de água. O terreno salvo está inteiro: 32.064 pontos medidos, nenhum sem chão. **O defeito não se repetiu** em três qualidades gráficas e com trocas bruscas de câmera, então a causa não está provada. Duas proteções: a água que existia escondida embaixo da ilha virou rocha (196.543 células), e a cortina da entrada espera 1,2 s com a câmera já no mapa. Se voltar, anotar o que foi feito antes e a qualidade gráfica.
- Conferido em Play no computador e no simulador (Android de 359 pixels em pé e deitado, iPhone 17 Pro deitado): destino certo nas 14 fases de missão, 12 rotas do cais e da vila até os seis destinos, clique na bússola sem atacar, personagem levado só pelas setas da vila aos bandidos (295 studs, sem travar), espera do especial, inventário e Evolução, 60 quadros por segundo e console sem erros do jogo.
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: a linha reta de reserva que não voltava a procurar rota, resposta atrasada de rota antiga, texto longo sobre os losangos, dica sobre a missão no celular deitado e listas refeitas a cada quadro.
- Não testados: celular e controle de verdade, percurso a pé até o acampamento e o chefe, e internet lenta. Os testes automáticos não foram repetidos, porque só telas e terreno mudaram.
