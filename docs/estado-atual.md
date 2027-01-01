# Estado atual do RPG

- Peças do mapa travadas (`Locked`) a pedido do proprietário, depois de um arrasto acidental da ilha inteira. Peças novas precisam ser travadas antes de salvar. Para editar à mão, usar a ferramenta de cadeado do Studio ou selecionar pelo Explorer.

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
- Próximo passo: o proprietário decidir a [proposta da etapa de conteúdo](proposta-conteudo.md). Nada dela pode começar antes do aval.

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

## Mago e animações de combate (31/12/2026, Sabrina)

- Autorizado e aprovado pelo proprietário em 31/12/2026.
- Terceira classe. Cajado, +2 de fôlego por segundo e Bola de fogo: 2,6 vezes o dano da arma a todos em 7,5 studs de onde cai, 20 de fôlego, espera de 12 s. De fora do território do inimigo vale a mesma regra da chuva de flechas: avisa, não fere e a espera cai para 3 s.
- Cajado: 7 de dano base, 0,95 golpe por segundo, 25 studs de alcance e 13 de fôlego. Ocupa as duas mãos, atira pela mira e não apara nem dá riposta, como o arco. Os bônus de arco da árvore e do elfo não valem para ele. `Catalogo.deLonge` junta os dois tipos.
- Cinco cajados: aprendiz (inicial), andarilho (bandidos e baús), do saque (baús), reforçado e do mestre (forja). Uma malha só, com cor de madeira e cristal própria. O cristal dá a cor ao feitiço.
- Saque: fora do tipo em uso, as outras duas armas saem por igual. As chances de cair arma não mudaram.
- Entrada com três cartas: lado a lado na tela deitada, duas em cima e uma embaixo no celular em pé. O terceiro pedestal do santuário tem o cajado e a troca por 200 moedas.
- Golpes de perto: o corpo recua na preparação, avança com um passo de verdade e sente o tranco do contato. O rastro virou um arco fino no fio da lâmina. Tempo, alcance e dano não mudaram. Vale para jogador e bandidos; o chefe tem animação própria.
- Arquivos: `Magia.luau` (novo), `PosturaCombate.luau`, `Combate.luau`, `Combate.local.luau` e `tools/cajado.py`.
- Conferido em Play no computador: três cartas, dano dos três golpes do mago (7, 10,5 e 18,2), guarda com as duas mãos, troca paga no santuário já com o melhor cajado, flecha e chuva do arqueiro com o dano de antes, golpes de espada quadro a quadro e console sem erros do jogo. No simulador, Android de 359 pixels: cartas em pé e deitado e botões deitado. Onze testes automáticos passaram, com casos novos de cajado.
- **Limite do mapa atual:** cada inimigo fica no próprio território, e nenhum território se cruza com outro. Por isso a bola de fogo e a chuva quase nunca pegam mais de um. Em teste, com três bandidos no mesmo lugar, a explosão feriu os três uma vez cada. Grupos de inimigos são proposta para a etapa de conteúdo.
- Revisor (subagente, só leitura): sem falha de segurança nem dano duplicado. Corrigidos: textos da árvore que não citavam o cajado, carta do arqueiro, aviso do santuário e mira que soltava antes do feitiço forte.
- Não testados: celular e controle de verdade, dois jogadores, internet lenta, mago contra o chefe, bola lançada de fora do território e sons ouvidos por uma pessoa. Sem salvamento, a classe se perde ao sair.
- Próximo passo: depois da aprovação, o salvamento.

## Interface no celular (31/12/2026, Sabrina)

- Autorizada e aprovada pelo proprietário em 31/12/2026.
- Botões de luta no toque: redondos, com ícone e nome, em volta do pulo. Atacar tem 76 pixels e os outros, de 58 a 62. Respondem ao encostar, sem esperar o dedo sair. Crescem no tablet. Teclado e controle continuam com a faixa de madeira. Fica em `BotoesDeToque.luau`; arco, chuva e volta são ícones próprios em `GlifosDaArvore.luau`.
- Celular deitado: a missão foi para o canto direito e deixou o direcional livre. Recados e arma achada usam esse mesmo canto por alguns segundos. O convite de conversa fica entre o direcional e os botões.
- Aba Atributos em pé: nome e número na mesma linha e efeito por extenso, sem cortes. Inventário deitado: o Crítico não some mais embaixo. Cartas de classe em pé: a escolhida mostra a descrição em letra grande.
- Corrigido: os recados usavam a medida antiga quando o aparelho girava com eles escondidos, e apareciam sobre os botões.
- Conferido no simulador: Android de 359 pixels em pé e deitado, iPhone 17 Pro deitado e iPad em pé e deitado. No Android, cada um dos seis botões mandou um pedido por toque. No computador, a faixa e o clique seguem iguais. Console sem erros do jogo. Só telas mudaram: nada no servidor nem no mapa.
- Revisor (subagente, só leitura): sem defeito grave. Corrigidos: ícone que voltava por cima da contagem ao trocar de classe, convite sobre Defender em celular deitado muito estreito e risco de botão encolhido quando uma tela abre com o dedo nele.
- Não testados: celular, tablet e controle de verdade, dois dedos ao mesmo tempo (andar e atacar) e conforto do polegar.

## Classes guerreiro e arqueiro (31/12/2026, Sabrina)

- Autorizadas e aprovadas pelo proprietário em 31/12/2026, com a troca por 200 moedas.
- As cartas de entrada agora são de classe. Guerreiro: espada e escudo, +10 de vida, Investida. Arqueiro: arco, +5% de dano com arco, Chuva de flechas. Números e textos em `Catalogo.classes`.
- Golpe especial: sexto botão, tecla V ou Y no controle, 20 de fôlego, com a contagem da espera no próprio botão. Morrer ou trocar de classe não zera a espera. Só sai com a arma da classe; o guerreiro pode usar qualquer arma de perto.
- Investida (12 s): avança até 11 studs, parando em parede, água ou degrau, causa 2,4 vezes o dano da arma a quem estiver na frente e derruba por 1,9 s. O chefe leva o dano, mas não cai. Ninguém é empurrado para fora do próprio território.
- Chuva de flechas (14 s): círculo de 8 studs no ponto mirado, cinco ondas de 0,6 vez o dano. De fora do território do inimigo, avisa, não fere e a espera cai para 3 s.
- Troca no santuário: espada e arco expostos em dois pedestais, 200 moedas, com janela de confirmação. Nível, pontos, árvore e itens ficam. Quem não tem a arma ou o escudo da classe recebe os iniciais. O terceiro pedestal recebeu o mago depois.
- `Combate.luau`: o acerto do golpe comum virou a função `ferir`, usada também pelos especiais. Novos módulos de tela: `ChuvaDeFlechas.luau` e `JanelaDeClasse.luau`. A tela Evoluir mostra a classe ao lado do nível quando há espaço.
- Conferido em Play no computador: cartas, as duas classes, vida 110 do guerreiro, dano dos dois golpes, queda e empurrão do bandido, investida em lobo, slime e chefe, XP de um slime vencido pela chuva, chuva lançada de fora, troca paga, falta de moedas, pedidos falsos e repetidos cobrando uma vez só, espera mantida ao morrer e console sem erros. No simulador, Android de 359 pixels: botões em pé e janela em pé e deitado.
- Revisor (subagente, só leitura): cinco achados corrigidos. Espera reduzida com ondas ainda ferindo, guerreiro sem escudo ao trocar já com arma de perto, aliado na frente desviando a chuva, empurrão para fora do território e troca contada como luta. Onze testes automáticos passaram, com o novo `tests/classes.luau`.
- Não testados: celular e controle de verdade, dois jogadores (inclusive aliado na linha da chuva), internet lenta, investida contra dono de casa e na borda do território, e sons ouvidos por uma pessoa. Sem salvamento, a classe se perde ao sair.

## Aparência livre (31/12/2026, Sabrina)

- Autorizada e aprovada pelo proprietário em 31/12/2026.
- Tela Aparência, aberta depois da escolha da arma e antes da raça. Oito cabelos (mais careca e o do próprio avatar), oito cores de cabelo, quatro rostos, quatro barbas, oito tons de pele e oito cores de roupa. Tem prévia em 3D, Sortear e Pronto. Fechar no × não muda nada.
- Um espelho de pé no salão da estalagem reabre a tela, de graça e quantas vezes quiser.
- Só visual, sem bônus. `Catalogo.aparencia` guarda as listas, o servidor confere os seis campos e aceita um pedido a cada 0,5 segundo. `Aparencia.luau` veste o personagem no jogo e nas prévias. Cor de pele da raça (orc) vence a escolhida.
- Malhas e rostos próprios, feitos em `tools/aparencia.py` e `tools/rostos.py`, guardados no modelo `ReplicatedStorage."Aparência da Vigília"`. IDs em [blender-studio](blender-studio.md).
- Conferido em Play no computador: botões, sorteio, aplicar, fechar sem aplicar, passagem para a raça, espelho, pedidos falsos ignorados, quatro pedidos juntos valendo um, dano, renascer, sete raças com cabelos, um elmo, primeira pessoa, 60 quadros por segundo e console sem erros. No simulador: Android de 359 pixels, em pé e deitado.
- Revisor (subagente, só leitura): sem falha de segurança. Corrigidos: cabeça que sumia se faltasse a peça nova, botões do mapa ativos com a tela aberta (também na Evoluir), aparência e raça que não abriam se a mochila estivesse aberta, avatar sem cores de corpo e tom da orelha do elfo na prévia. Nove testes automáticos passaram, com o novo `tests/aparencia.luau`.
- Não testados: celular e controle de verdade, dois jogadores, avatar R6, cada elmo com cada cabelo. Sem salvamento, a aparência se perde ao sair.

## Raças por giros e redefinição da árvore (31/12/2026, Sabrina)

- Aprovado pelo proprietário em 31/12/2026, junto com a leva do lobo, mira, corrida e clima. Pedido dele: 5 giros com raridades, cada resultado mudando o avatar, e uma redefinição grátis da árvore, com as próximas por Robux.
- Aba Raça na tela Evoluir, que abre sozinha depois da escolha da arma. Roleta de cartas, avatar em 3D, bônus e todas as chances em %. Trocar uma raça rara ou melhor pede um segundo toque. A raça nova substitui a antiga.
- Oito raças: humano, anão e coelho (comuns), elfo e orc (raros), lobo e raposa (épicos) e dragão (lendário). Chances, bônus e nomes em `Catalogo.racas` são proposta da Sabrina. Decisão dele: o sorteio fica só nas raças, e a classe de combate é escolhida pelo jogador.
- `Racas.luau` sorteia no servidor e monta orelhas, chifres, barba e caudas com formas próprias. `TelaDaRaca.luau` só anima o resultado recebido.
- Redefinir: botão na aba Habilidades, com confirmação. Devolve os pontos gastos na árvore, não os de atributo.
- Vida: ao mudar o teto, a vida agora mantém a proporção. Antes, subir o teto curava. Vale também para pontos de Vitalidade.
- Robux: nada à venda e nenhum produto criado. Exige jogo publicado, salvamento e, para giros, checagem de restrição por jogador. Sem salvamento, sair e voltar devolve os 5 giros e a redefinição.
- Conferido em Play no computador: giros pelos botões, confirmação, quatro pedidos juntos gastando um giro só, sexto giro recusado, argumentos falsos ignorados, raça mantida ao renascer, pele restaurada ao sair do orc, vida proporcional, tela que só fecha com dano, troca de aba no meio do giro, redefinição e recusa da segunda. Console sem mensagens do jogo e oito testes automáticos, com o novo `tests/racas.luau`. No simulador: iPhone deitado e em pé e, para as abas, um Android de 360 pixels.
- Revisor (subagente, só leitura): cinco achados, todos corrigidos. O maior fechava a tela no meio da roleta quando o teto de vida caía.
- Para medir depois: anão e dragão têm perto de 140 peças pequenas cada. Com servidor cheio, pode valer trocar por malhas únicas. Em 360 pixels, os textos da aba Atributos ficam espremidos; tratar na etapa da interface no celular.
- Não testados: celular e controle de verdade, dois jogadores, orelhas com cada elmo, avatar R6, movimento reduzido, cada bônus de raça medido em luta e sons ouvidos por uma pessoa.
- Próximo passo: aparência livre, depois as classes de combate.

## Tela Evoluir e árvore de habilidades (31/12/2026, Sabrina)

- Aprovada pelo proprietário em 31/12/2026. Ele pediu a árvore horizontal, com muitos nós ligados entre si. Isso libera só a árvore; classes seguem sem autorização.
- Tela refeita em madeira e pergaminho, com as peças do inventário. Cada atributo e habilidade mostra antes e depois. Gastar ponto dá brilho, salto do número e som. Regras e valores dos sete atributos não mudaram.
- Árvore em `Catalogo.luau`: 39 nós, três ramos, três finais e pontes entre ramos. Custos de 1 a 3 pontos, 57 no total. `Catalogo.aberta` decide a vizinhança; `Evolucao.luau` confere e cobra no servidor.
- Efeitos novos em `Combate.luau`: golpe pesado e tiro forte, riposta, força do crítico, arco, vida no golpe final, fôlego poupado na esquiva e na guarda, fôlego do aparo. Marcha passou de 2 para 1 de velocidade, com outro nó dando o resto. O teto de 24 segue igual.
- Conferido em Play no computador: compra pelos botões, ponte entre ramos, recusa de pedidos inválidos, dano pesado, crítico, riposta e arco, custo da guarda, aparo, vida no golpe final com e sem missão, arrasto, zoom, 61 quadros por segundo, console sem mensagens do jogo e os sete testes automáticos. No simulador de iPhone: deitado e em pé.
- Revisor (subagente, só leitura): sem problema grave. Corrigidos: textos dos nós que não valem com arco, cura dada só no golpe final, zoom maior no toque, texto do crítico e repintura dos ícones.
- Para decidir no balanceamento: Força não tem teto e cada nível custa sempre 100 de XP. Muito acima do nível 20, um golpe pesado derruba o chefe. Já era assim antes da árvore.
- Não testados: celular e controle de verdade, compra pelo botão A, custo da esquiva em jogo, dois jogadores e sons ouvidos por uma pessoa.
- Próximo passo: o proprietário decidir a [proposta de classes, raças e personalização](proposta-classes.md). Nada dela pode começar antes do aval.

## Guias de animação, efeitos e recompensas (31/12/2026, Sabrina)

- Com o aval do proprietário, entraram em `.agents/skills/` três guias de RoDesignerAI/roblox-skills (MIT): `roblox-character-motion`, `roblox-feel-audio-vfx` e `roblox-fun-effects`. Só os textos, sem scripts nem imagens. Créditos em `licenses/README.md`.
- Uma nota no início de cada guia manda seguir as regras do projeto e ignorar as recomendações do serviço da RoDesigner. Vale o limite de duas skills por tarefa. Os guias são longos: abrir só a seção necessária.
- Avaliados e não instalados: os pacotes completos de gamedev-skills e de brockmartin (este sem licença declarada). Para testar na etapa de animações, só com aval: Keywright, em cópia do mapa.
- Nada mudou no jogo nem no mapa. Próximo passo: tela Evoluir, depois do aval do proprietário.

## Escolha de arma mais clara (31/12/2026, Sabrina)

- Pedido do proprietário: a tela ficava escura por muito tempo. As cartas já estavam lá, mas as luzes da sala levam segundos para acender enquanto o mapa carrega; aos 4 segundos de jogo ainda estava quase preta.
- `EscolhaDeArma.local.luau` agora abre com uma luz de fundo forte, que baixa entre 3 e 7 segundos para um tom médio, sem voltar ao escuro. A cortina abre em 0,35 segundo, antes 0,6.
- Conferido em Play no computador: cartas visíveis desde a primeira captura (2 segundos de jogo) e legíveis aos 3; escolha rápida do arco no meio da transição devolvendo a luz original do mapa; console sem mensagens. Não testado em celular.

## Quebra-mar e pesca (31/12/2026, Sabrina)

- Aprovado pelo proprietário em 31/12/2026, o que fecha o acabamento do mapa. Com ele, `Gate A` não tem mais nenhum bloco cinza visível: todas as partes do mapa têm acabamento.
- Mapa, em `Ponta da Vigília/Quebra-mar`: trilha da vila até a encosta, escada de pedra de 16 degraus, calçada com murada, rochas na linha d'água e ponta redonda com lampião e três varas. Ele sai um pouco mais a leste do que o bloco cinza, para não encostar na doca. Uma árvore e doze pedras ou plantas foram afastadas da trilha e da escada. Peças travadas.
- Mar: a grade quadriculada que aparecia na água era a textura do `Baseplate` padrão do Studio. Ficou invisível na ilha inteira.
- Uso: o mesmo botão lança e puxa. A boia afunda entre 3 e 7 segundos, e há 1,6 segundo para puxar. Sardinha (60%) paga 2 moedas, robalo (32%) 4 e peixe dourado (8%) 15. Depois de três peixes, a espera é de 5 minutos por jogador. Valores em `Catalogo.lugares.pesca`, proposta da Sabrina. `Pesca.luau` sorteia, confere o tempo e paga; `LinhaDePesca.luau` só desenha. O Pescador da vila conta onde fica.
- Conferido em Play no computador: caminhada da vila até a ponta, volta em torno do lampião, puxar cedo, deixar escapar, pegar os três tipos de peixe, 21 moedas creditadas, recusa com o cardume vazio, 61 quadros por segundo e console sem mensagens. Passaram os sete testes automáticos, com o novo `tests/pesca.luau`. Depois do último Play mudaram só a força do lampião e a textura do mar.
- Revisor (subagente, só leitura): sem problema grave. Corrigidos: quem leva dano com a linha na água agora pode puxar, e o recado mostra o valor pago. Fica para o salvamento: guardar a espera do cardume, para trocar de servidor não zerar.
- Não testados: fala nova do Pescador, dois jogadores, vara ocupada, morrer pescando, celular, controle e sons ouvidos por uma pessoa.
- Próximo passo: tela Evoluir em estilo medieval, depois do aval do proprietário.

## Acervo separado do mapa (31/12/2026, Sabrina)

- A pedido do proprietário, as peças antigas saíram do mapa para [`game/Acervo.rbxlx`](../game/README.md#acervo): 16 pastas e peças de `ServerStorage`, com 3.183 instâncias. O mapa caiu de 62,7 para 51 MB e o acervo tem 12 MB. Onde este documento cita `ServerStorage/Volumes antigos ...`, `Kit`, `Forja anterior ao Blender` e parecidos, o conteúdo está no acervo. No mapa ficou só `Modelos da Vigília`, que o jogo usa.
- Conferido: nenhum script nem ligação do mapa apontava para as peças; contagem e soma de posições, tamanhos, cores e malhas iguais antes e depois; mapa com as mesmas 14.427 instâncias; Play sem mensagens no console e os seis testes automáticos passando.
- Reabrir o mapa desfez os três vínculos do Script Sync. Foram refeitos em `src/server`, `src/shared` e `src/client`, sem conflito.
- Se o mapa voltar a passar de 85 MB: avaliar o formato `.rbxl`, bem menor, sabendo que o Git guarda pior as versões dele.

## Santuário e mata oeste (31/12/2026, Sabrina)

- Aprovado pelo proprietário em 31/12/2026.
- Mapa, em `Ponta da Vigília/Santuário da Vigília`: terraço redondo de três degraus, doze colunas com seis arcos de pé, fonte com a pedra da Vigília, três pedestais vazios, quatro bancos, duas piras e um pórtico no caminho. O morro foi aplainado embaixo. `Mata do oeste` pôs 86 árvores e 161 plantas no lugar de 11 volumes cinza. Volumes antigos em `ServerStorage/Volumes antigos do oeste`.
- Uso: beber da fonte enche a vida e dá 10% de dano por 5 minutos (`Catalogo.lugares.fonte`, proposta da Sabrina). Só volta a servir quando a bênção acaba. Os 10 pontos somam com Força e habilidades. `Lugares.luau` confere, `Combate.luau` aplica e a ficha do inventário mostra. Dá para sentar nos bancos, com oito lugares.
- Os pedestais são só cenário, reservados para a escolha de classe. Nenhuma lógica de classe foi feita.
- Conferido em Play no computador: chegada a pé pelo pórtico até a fonte, beber, recusa com a bênção ativa, sentar, dano na slime de 5,0 para 5,5, ficha indo a 5,5 e voltando a 5 no fim da bênção, 60 quadros por segundo e console sem mensagens. Passaram os seis testes automáticos, antes do ajuste da ficha.
- Revisor (subagente, só leitura): ficha sem a bênção, corrigida. Fica como está: "em luta" conta só dano recebido nos últimos 6 segundos, regra que já valia para comer, dormir e farol.
- Não testados: beber ferido, recusa em luta, arco com a bênção, dois jogadores, celular, controle e sons ouvidos por uma pessoa.

## Lado leste e farol (31/12/2026, Sabrina)

- Aprovado pelo proprietário em 31/12/2026.
- Mapa, em `Ponta da Vigília/Ponta do farol`: farol de pedra com porta, escada em caracol de 52 degraus, varanda e braseiro; casa do faroleiro ao lado, no alto, e não mais na água; ponte de pedra igual à do oeste; mata no lugar de 25 volumes cinza, um deles no morro ao norte; cinco lampiões na trilha. O farol é `Persistent`, para aparecer de longe. Volumes antigos em `ServerStorage/Volumes antigos do leste`.
- Uso: acender a chama no alto. Dois fachos varrem a ilha por 5 minutos, para todos, e quem acendeu ganha 6 moedas. Enquanto brilha, ninguém acende nem recebe. Valores em `Catalogo.lugares.farol`, proposta da Sabrina. `Lugares.luau` confere e paga; `Farol.local.luau` só mostra.
- Faroleiro com falas próprias, capa e lanterna (`Trajes.faroleiro`). A casa dele tem interior, sem gaveta: a regra combinada é de duas ou três casas.
- Conferido em Play no computador: subida a pé até a varanda, ponte e casa a pé, conversa, chama acesa, recusada, apagada pelo prazo e reacesa, 60 quadros por segundo e console sem mensagens. Passaram os seis testes automáticos. Depois do último Play mudaram só a largura inicial do facho e a cor do cabelo.
- Revisor (subagente, só leitura): sem problemas. Não testados: dois jogadores acendendo juntos, entrar com o farol aceso, celular, controle e sons ouvidos por uma pessoa.

## Casas com dono e gavetas (31/12/2026, Sabrina)

- Aprovadas pelo proprietário em 31/12/2026. Última parte do mapa interativo combinado.
- Mapa: as casas do Tecelão, do Pescador e da Ponte (Lenhador) agora têm porta aberta e cômodo de verdade, com lareira acesa, mesa, cama e cômoda. Casca, interior, móveis e gaveta vêm de `tools/casa_aberta.py`; o telhado é o antigo. Colisores finos no lugar do bloco maciço. Terreno sob o piso virou terra, para o capim não atravessar.
- Rotina: cada dono (boneco R15 comum) alterna lareira, quarto e frente da casa, e conversa.
- Regra em `Catalogo.lugares.gaveta`: 30% vazia, senão 1 a 5 moedas, uma vez a cada 10 min por jogador e por casa. Revirar leva 0,9 s e o dono ainda flagra por 3 s, com visão de frente e sem parede no meio. A chance de vazia, os tempos e a vida do dono (40) são proposta da Sabrina.
- Flagrante: o dono puxa a espada só contra quem mexeu. Ele se rende sem morrer; vencer dá só o que havia na gaveta, sem XP. Perder, fugir a mais de 26 studs ou morrer devolve as moedas e ele fica 5 min sem conversar.
- Código: `Casas.luau` (rotina, visão, furto), `Caminho.luau` (rota entre móveis), `Combate.enfrentar` (briga só com o ladrão), `Missao.cobrar` (bolsa nunca negativa).
- Conferido em Play no computador, com posição e sorteio ajustados por script: furto escondido com 5 moedas, segunda tentativa recusada, flagrante antes e depois de a gaveta abrir, vitória com rendição (sem XP, com as moedas da gaveta), morte, fuga com a moeda devolvida, recusa de conversa e rotina dos três donos. Passaram `gavetas`, `missao-vigilia`, `forja`, `status-armas`, `baus-escondidos` e `evolucao`. Console sem erros do jogo.
- Revisor (subagente, só leitura): sem duplicação de moedas nem dano em terceiros. Corrigidos: briga sem prazo (agora 75 s), dois ladrões na mesma cômoda (um por vez), dono virando alvo na tela de quem não roubou, conexões que sobravam a cada briga e dono salvo fora da casa.
- Não testados: prazo de 75 s, arco contra o dono, sair do jogo no meio da briga, dois jogadores, celular, controle e sons ouvidos por uma pessoa.
- Quando houver salvamento, a espera das gavetas precisa ser salva.

## Ambientação sombria, bichos da mata e clima (31/12/2026, Sabrina)

- Pedido do proprietário: mais vegetação e clima medieval levemente sombrio, árvores sem flutuar, bichos no caminho com pouco XP, vento e chuva de vez em quando.
- Feito no mapa: pasta `Ambientação` (mata, lampiões, cercas, cemitério antigo, névoa baixa), luz mais baixa (ClockTime 16,85) e árvores, moitas e pedras assentadas no terreno. Nove volumes cinza guardados em `ServerStorage/Volumes antigos da ambientação`.
- Feito no código: `lobo` e `slime` em `Catalogo.inimigos` (12 e 6 de XP, proposta da Sabrina), 5 slimes e 6 lobos em `Bichos da mata`, moldes `Bicho lobo` e `Bicho slime`, animação em `Bichos.luau`, XP sem contar para a missão. `Ambiente.local.luau` toca os sons do lugar.
- O proprietário jogou: combate e slime aprovados na conversa; lobo reprovado (quadrado, sem animação de ataque, som ruim). Pediu também mira no arco e corrida mais rápida com trava.
- Lobo refeito: malha nova numa peça só, com 21 ossos. Os ossos vêm prontos no molde desde 01/01/2027, e `Bichos.luau` anima: patas que procuram o chão, galope com a coluna, mordida com recuo, avanço e sacudida, bote com salto, tonto e queda.
- Mira do arco (`MiraDoArco.luau`): segue o mouse; no toque e no controle fica perto do meio da tela. Creme sem alvo, âmbar fora de alcance ou do território, vermelha quando a flecha vale. O cliente só manda o ponto; `Combate.luau` escolhe o alvo na linha, confere alcance, território, visão e frente.
- Corrida: base 20 e teto 24 em `Catalogo.corrida`, para a soma de tudo. Agilidade dá 0,25 por ponto, até 8 pontos; a habilidade Marcha dá 2. Lobo corre a 18 e slime a 10. Números propostos pela Sabrina.
- Clima na tela (`Clima.local.luau`): ventania com folhas e rajadas; chuva com respingos, névoa e clarão distante. Para sob teto e na cena do inventário. Muda aos poucos, em 7 segundos. Não mexe em Ambient, Exposure nem ClockTime.
- Conferido em Play no computador: XP de 6 e 12 pagos, arco e espada contra bichos e bandido, tiro ao lado, para trás, longe e com valor inválido sem acerto, chefe, morte e retorno, ventania, chuva, 60 quadros por segundo e console sem mensagens. Passaram `missao-vigilia`, `forja`, `status-armas`, `baus-escondidos` e `evolucao`.
- Revisor (subagente, só leitura): sem falha na validação da mira nem XP em dobro. Corrigidos o movimento de reserva do lobo sem ossos, a troca de malha que o deixava invisível de longe e o registro em aparelho lento. Em aberto para o proprietário: com a base 20, o arqueiro circula o chefe (13) quase sem risco. Falta teste automático para mira e XP dos bichos, e medir o arco com atraso de rede.
- Não testados: celular, dois jogadores, controle e sons ouvidos por uma pessoa.
- Próximo passo: aprovação do proprietário; depois, gavetas com dono em duas ou três casas.

## Caminho da primeira missão e baús escondidos (31/12/2026, Sabrina)

- À espera da aprovação visual do proprietário. Segunda parte do mapa interativo.
- Mapa, em `Ponta da Vigília/Caminho da costa`: ponte oeste de pedra com lampiões, casa de guarda em ruína no lugar dos dois vestígios, placa na bifurcação, posto dos bandidos e mata no lugar de 15 volumes cinza do lado oeste. A ruína reaproveita muros da arena. Os volumes antigos estão em `ServerStorage/Volumes antigos do caminho` e os moldes novos em `ServerStorage/Peças do caminho`.
- Ainda cinza: ponte e mata do leste, farol, molhe, pórticos do santuário e a mata mais a oeste, das partes seguintes.
- Baús escondidos: 26 esconderijos na pasta `Esconderijos`, todos com rota a pé calculada desde o cais. O primeiro baú surge 20 s depois de o servidor abrir e depois um a cada 5 min, até 3 fechados, nunca a menos de 80 studs de alguém. O primeiro que abrir leva. Brilho e tilintar só de perto.
- Valores em `Catalogo.baus.escondidos`. Bronze 80%: 10 a 25 moedas e 6% de arma comum. Prata 17%: 25 a 45 moedas e 25% de arma comum. Ouro 3%: 60 a 100 moedas e sempre uma arma rara. Os números de prata, de ouro e das chances de arma são proposta da Sabrina.
- `BausEscondidos.luau` (servidor) esconde, confere e paga; `Missao.abrirEscondido` sorteia. A cena de abertura saiu de `BauDoChefe.local.luau` para `AberturaDeBau.luau`, usada pelos dois baús.
- Conferido em Play no computador: baús de ouro e de prata abertos, limite de três, troca de lugar, cena do baú do chefe, travessia da ponte até a ruína a pé e 60 quadros por segundo. Passaram os testes `baus-escondidos`, `forja`, `missao-vigilia` e `status-armas`. Console sem mensagens.
- Revisão em leitura feita por subagente, sem falha grave; os quatro ajustes sugeridos no código entraram. Oito esconderijos foram afastados das copas depois do último Play. Quando houver salvamento, trocar de servidor não pode virar fonte de baús.
- Não testado: dois jogadores no mesmo baú, celular e controle.
- Próximo passo: aprovação; depois, gavetas com dono em duas ou três casas.

## Forja que junta três armas (31/12/2026, Sabrina)

- Aprovada pelo proprietário em 31/12/2026. Três armas do mesmo tipo e raridade viram uma da raridade seguinte: Comum para Raro por 30 moedas, Raro para Épico por 120. Sempre dá certo. A arma inicial e a que está na mão não entram.
- Valem espadas e arcos. Machado e martelo entram quando tiverem versões comuns e raras. Épicas de chefe não saem da forja.
- Seis armas novas, só com cores novas sobre malhas que já existiam: Sabre de bandido e Arco de caça (Comum, caem na luta), Espada de aço dobrado e Arco reforçado (Raro), Lâmina do mestre e Arco do mestre (Épico, só da forja). Nomes escolhidos pela Sabrina, podem mudar.
- Bandidos soltam arma em 20% das vitórias que contam para a missão ou a ronda, e guardas em 40%. Depois de sete seguidas sem nada, a oitava vem certa. Em geral vem do tipo que o jogador usa.
- Arma repetida agora fica na bolsa, com a quantidade na célula, e a cópia extra pode ser vendida (20, 60 ou 200 moedas). Armadura repetida do baú continua virando moedas.
- `Forja.luau` confere vida, distância e vez; `Missao.juntar` confere, cobra e troca tudo de uma vez, antes da cena. `Forja.local.luau` tem a bancada, a cena do ferreiro e a arma girando na tela; `Saques.local.luau` mostra a arma que caiu; `Retratos.luau` guarda a célula e o retrato 3D, antes dentro do inventário. Valores em `Catalogo.forja`, `saques` e `venda`.
- Testado em Play local, com armas, moedas e vida ajustadas por script: conversa, escolha das três, espada rara, espada épica, arco raro, equipar, guardar, vender, arma caindo de bandido e morte no meio da cena. `tests/forja.luau`, `missao-vigilia.luau` e `status-armas.luau` passaram. Sem erros no console.
- Revisor (subagente, só leitura): aprovou com ressalvas, sem falha grave, duplicação ou lucro na revenda. Corrigidos a contagem do aviso, o tempo de espera do ferreiro, tipos e a limpeza da cena em caso de erro.
- Não testados: celular, dois jogadores, controle, guardas soltando arma em luta real e sons ouvidos por uma pessoa. A venda sai com um toque, sem confirmação.
- Quando houver salvamento, `semSaque` e as quantidades da bolsa precisam ser salvas.

## Estalagem e forja interativas (31/12/2026, Sabrina)

- Primeira leva do mapa interativo. O proprietário seguiu para a forja que junta armas sem aprovar formalmente esta leva. Ordem combinada depois dela: baús escondidos com o caminho da primeira missão; gavetas com dono em duas ou três casas; o restante do mapa.
- Estalagem: estalajadeiro com falas, 17 assentos, ensopado que enche a vida (a cada 45 s), três camas que enchem a vida e dão fôlego extra por 5 minutos, e um baú escondido no quarto (5 a 15 moedas, a cada 10 minutos por jogador).
- Forja: ferreiro com falas e bigorna. Três marteladas pagam 4 moedas, a cada 5 minutos. Ele ainda não vende.
- Pontos de uso: `ProximityPrompt` com a etiqueta `UsoVigilia` e o atributo `Uso`. `Lugares.luau` confere vida, distância, espera e luta recente, e paga; `Lugares.local.luau` só mostra. Valores em `Catalogo.lugares`. Serve para o resto do mapa.
- A pedido do proprietário, a arma e o escudo vão para as costas dentro da estalagem e ao sentar, com gesto, e voltam à mão na saída. Atacar ou defender lá dentro puxa a arma. A área é uma caixa invisível com a etiqueta `LugarCalmo`. Com a carga da missão nas costas, a arma vai para a cintura.
- Testado em Play local, com posição e vida ajustadas por script: comer, recusa logo após dano, dormir, sentar, levantar, conversa com o estalajadeiro e com o ferreiro, bigorna, baú, guardar, puxar e golpear um bandido. `tests/missao-vigilia.luau` passou. Sem erros no console.
- Revisor (subagente, só leitura), duas rodadas: sem falha grave. Corrigidos sono com morte, cama ocupada, cura no meio da luta, guarda valendo com a arma nas costas e troca repetida na porta. Aceito por ora: o servidor confere distância, não parede.
- Não testados: celular, dois jogadores, sons ouvidos por uma pessoa e arma na cintura com a carga.
- Quando houver salvamento, as esperas do baú e da bigorna precisam ser salvas junto, senão reconectar vira fonte de moedas.

## Sino partido fora do jogo (31/12/2026, Sabrina)

- O proprietário descartou o sino partido: era só um nome antigo e não entra em itens, lugares, chefes ou textos.
- Trocados: a arma épica virou Martelo de bronze (`martelo_bronze`), a estalagem virou Estalagem da Enseada no mapa e no letreiro, e o nome saiu dos documentos. Nomes escolhidos pela Sabrina, podem mudar.
- O proprietário decidiu manter o sino pequeno da fachada da estalagem, como enfeite e ponto turístico. As malhas do martelo seguem com o nome interno `Sino`.

## Direção do mapa: lugares interativos (31/12/2026, Sabrina)

- Pedido do proprietário: todo lugar visitado precisa ter algo para usar, inclusive a forja, as casas e a estalagem de dois andares. Vale para o acabamento do mapa.
- Ideia dele para depois, sem autorização de início: montarias desbloqueáveis, como cavalos, com raças mais raras.
- Levantamento, sem alterar o jogo: há só três interações (vigia, carga e baú do chefe) e nenhum assento. A pé, saindo do cais a 16 studs/s: costa 28 s, farol 35 s, arena 47 s, acampamento 51 s (rota calculada no Studio).
- Restam 73 blocos cinza visíveis em `Gate A`: 60 gabaritos de mata, duas pontes com bordas (6), ruínas (2), farol e casa do guarda (2), santuário (2) e molhe (1).
- Proposta, a aprovar: começar por estalagem e forja interativas; depois, por partes, caminho da primeira missão, lado leste com farol, santuário com a mata oeste, e quebra-mar com o restante. Cada parte sai com cenário e interações juntos. Moedas, itens e bônus validados no servidor.

## Efeitos do baú e do nível refeitos (31/12/2026, Sabrina)

- A pedido do proprietário, o facho liso do baú virou um conjunto de luzes em `Brilhos.luau`: carga antes de abrir, coluna de bordas macias, círculo mágico no chão, raios, espirais, relâmpagos e clarão. A força segue a raridade. A peça surge como luz, gira e voa para o jogador.
- Subir de nível ficou maior e mais brilhante, com relâmpago, coluna, anéis e som próprio. Quem ativa a redução de movimento no Roblox não vê o clarão.
- Só apresentação no cliente; nada mudou no servidor. Usa texturas nativas do Roblox e três sons novos, creditados em [assets](assets-v03.md).
- Visto em Play com valores forçados: épico, raro, comum, só moedas e nível. 60 quadros por segundo no épico, sem erros e sem restos de efeito no mapa.
- Não testados: celular e o som ouvido por uma pessoa. O som antigo de recompensa, `electronicpingshort.wav`, não está na pasta do aplicativo dos jogadores e pode sair mudo fora do Studio; conferir e trocar.

## Armas novas no jogo, ainda sem origem (31/12/2026, Sabrina)

- Visual aprovado pelo proprietário. Seis armas com malhas próprias (`tools/armas_futuras.py`), importadas em `ServerStorage/Modelos da Vigília/Armas` e com ficha em `Catalogo.itens`. `Trajes` liga cada peça à sua malha pela tabela `malhas`.
- Nenhum jogador consegue obtê-las ainda: não há loja, sorteio nem missão que as entregue.
- Preços, níveis e origens aprovados pelo proprietário em 31/12/2026 (dano da fórmula do catálogo, não foi mudada):

| Arma | Nível e raridade | Dano · golpes/s | Origem aprovada |
|---|---|---|---|
| Espada do ferreiro | 3, Comum | 7,2 · 1,7 | Loja, 60 moedas |
| Alfanje do porto | 8, Comum | 10,2 · 1,7 | Loja, 200 moedas |
| Espada do cavaleiro | 12, Raro | 15,8 · 1,79 | Loja, 900 moedas |
| Lâmina da maré | 15, Épico | 24 · 1,87 | Chefe do mar |
| Martelo de bronze | 20, Épico | 46,4 · 1,21 | Chefe de nível 20, a definir |
| Montante das brasas | 25, Épico | 54,4 · 1,21 | Ferreiro das brasas |

- O martelo e o montante usam o tipo Machado (golpe pesado). O nível da ficha só define o dano: ainda não impede equipar.
- Aprovado junto: vender a Espada do cavaleiro só em uma loja mais adiante, porque por segundo ela (28,3) passa o Machado do chefe (27,1); e exigir o nível da peça para equipar quando as lojas existirem.
- Testado em Play local, com arma e vida ajustadas por script: as seis golpearam um bandido pelo pedido do cliente e tiraram o dano da ficha; ícones no inventário; três épicas vistas na mão. `tests/missao-vigilia.luau` e `tests/status-armas.luau` passaram. Sem erros no console.
- Não testados: celular, dois jogadores, equipar pelo botão do inventário (ninguém possui as peças) e a aparência do rastro em luta.
- Revisor (subagente, só leitura): sem falhas. Aviso: o mapa precisa ter as seis pastas de malha, senão a Vitrine falha ao iniciar. Conferidas antes de salvar.
- Lojas e chefes novos seguem sem autorização de início. Preços só no documento, fora do código.

## Baú do chefe ligado e efeito de subir de nível (31/12/2026, Sabrina)

- Terceira missão no vigia, "o chefe": exige a carga entregue e o nível 10. Paga 300 XP e 100 moedas. O baú vale mesmo sem a missão.
- Cada vitória dá um baú ao lado do trono, visível só para quem ganhou. O sorteio acontece no servidor (`Missao.abrirBau`), com chances, moedas e garantias em `Catalogo.baus.chefe`. O cliente só mostra a abertura.
- Repetido vira 20 moedas (comum), 60 (raro) ou 200 (épico). Todo baú traz ainda de 15 a 30 moedas.
- XP e baú exigem 10% da vida do chefe em dano. Quem fez a sua parte recebe mesmo se cair antes do fim.
- Inventário com espaços de Capacete e Calças ligados. O elmo esconde o cabelo, que volta ao tirar.
- A pedido do proprietário, subir de nível mostra o nível novo, os pontos ganhos e o botão "Usar pontos" (`NivelNovo.local.luau`), com luz, centelhas e som. Só apresentação.
- Testado em Play local, com vida e deslocamento ajustados por script: três missões até a entrega, missão do chefe recusada no nível 8 e aceita no 10, quatro vitórias, ajuda pequena sem prêmio, prêmio de quem caiu, toques repetidos pagando uma vez, elmo com defesa 3 e espada do saque em luta. 100 mil sorteios: 50,05% comum, 9,92% raro e 1,98% épico. `tests/missao-vigilia.luau` passou. Sem erros no console no fim.
- Abertura épica e subida de nível foram vistas com valores forçados. Não testados: celular, dois jogadores, arco do saque e machado do chefe em luta, dificuldade com vida normal, peça repetida em Play (coberta pelo teste de regras).
- Revisor (subagente, só leitura): sem falha grave. Corrigidos: quem caía antes do fim perdia o prêmio; cabelo com transparência própria não voltava; arredondamento no limite de 10%. O baú já usa streaming Atomic.
- O perfil ainda não é salvo entre sessões: itens, baús e a contagem do épico se perdem ao sair.

## Visual do baú e dos itens do chefe (31/12/2026, Sabrina)

- `Baú do chefe` em `ServerStorage/Modelos da Vigília`: feito com partes do Studio, sem asset externo. `Tampa` é um grupo próprio, com o pivô na dobradiça, para abrir girando no eixo X.
- Itens propostos: Elmo remendado e Calças de couro (Comum), Espada do saque e Arco do saque (Raro), Machado do chefe (Épico). As armas usam as malhas do projeto com acabamento próprio em `Trajes`. Elmo e calças têm `Trajes.capacete` e `Trajes.calcas`.
- Conferido em Play: elmo e calças vestem o personagem, sem erros no console. O visual foi visto no Studio parado.
- Visual aprovado pelo proprietário em 31/12/2026 e ligado ao jogo na seção acima.

## Luta do chefe dos bandidos (31/12/2026, Sabrina)

- Chefe de nível 10, vida 260 e 200 XP, valores em `Catalogo.inimigos.chefe`. Persegue o jogador pela arena inteira e volta 60 s depois de vencido. Se a arena esvaziar, volta ao trono e recupera a vida.
- Ordem dos golpes: dois talhos seguidos, machado cravado no chão, dois talhos, soco. O soco avisa por 1,7 s, atinge todos em um raio de 15 studs, inclusive atrás dele, e deixa o chefe preso por 1,9 s.
- A pedido do proprietário, animações só do chefe em `PosturaChefe.luau`: repouso, passos pesados, rugido de entrada e golpes com salto. No soco, o chão racha e levanta lajes; tudo é apresentação do cliente, sem colisão, e some depois. Dano e XP continuam no servidor.
- O XP do chefe exige a primeira missão concluída, igual ao guarda. Lutar antes do nível 10 é permitido.
- Mapa: `Centro da arena` e `Ponto do chefe`, invisíveis, dentro de `Arena do chefe`.
- Play local no computador, com vida e deslocamento ajustados por script: soco dá 0 fora do círculo e 72 atrás dele; bloqueio, guarda quebrada, aparo e rolamento respondem; vitória no nível 3 em 88 s com 200 XP uma vez; retorno em cerca de 60 s; fuga cura o chefe. Primeira missão e bandidos sem regressão. 60 quadros por segundo no soco, sem erros no console.
- Não testados: celular, dois jogadores, dificuldade com vida normal no nível 10, outras armas contra o chefe.
- Revisor (subagente, só leitura): sem falha grave; dano, XP e crédito só no servidor. Corrigidos: jogador na frente protegia quem estava atrás do soco; chefe andava no meio do golpe sem alvo; golpe pesado empurrava o chefe preso; falta do modelo travava o servidor.
- Luta aprovada pelo proprietário em 31/12/2026. Próximo passo: missão do chefe, baú e raridades.

## Visual do chefe dos bandidos (31/12/2026, Sabrina)

- `Chefe dos bandidos` em `ServerStorage/Modelos da Vigília`: boneco R15 comum com roupas da conta Roblox, listadas em [assets](assets-v03.md). Usa o Machado do projeto. O atributo `Escala` (1,35) deve ser aplicado depois de `Trajes.equipar`, para a arma crescer junto.
- Conferido em Play na arena, parado ao lado do jogador. Console sem mensagens.
- Visual aprovado pelo proprietário em 31/12/2026.

## Visual da arena do chefe (31/12/2026, Sabrina)

- `Arena do chefe`, na ilha, a oeste do acampamento: ruína circular de pedra tomada pelos bandidos, com portal, trono, quatro braseiros, estandartes, piso de lajes e mata em volta. Malhas próprias do Blender (`tools/arena.py`).
- Entrada pelo acampamento: um trecho da paliçada virou portão, com uma rampa curta até o portal. A outra passagem do acampamento não mudou.
- Espaço livre de cerca de 68 studs de diâmetro, plano, na altura 62. Centro em (-92, 62, -327). O trono fica fora do círculo de luta.
- Terreno nivelado só na arena e na rampa. Quatro volumes cinza e o trecho da paliçada estão em `ServerStorage/Volumes antigos da arena`.
- Play local no computador, com deslocamento e vida ajustados por script: ida do acampamento ao trono, volta interna completa e saída, sem travar. Seis tentativas de pular os muros, todas barradas. 60 quadros por segundo no meio da arena, medida curta. Console sem mensagens.
- Não testados: celular, dois jogadores e o caminho a pé desde a vila. Alguns blocos cinza do bosque ainda aparecem ao fundo.
- Visual aprovado pelo proprietário em 31/12/2026. Próximo passo: chefe de nível 10 e a luta; depois baú e raridades. Nada disso foi iniciado.

## Segunda missão, a carga roubada (31/12/2026, Sabrina)

- O proprietário aprovou o visual do acampamento e pediu para continuar.
- Fluxo: o vigia libera no nível 5, depois da primeira missão. O jogador vence dois guardas, pega o caixote com o pano da vila, perto da carroça, e volta. A carga aparece nas costas e continua com o jogador se ele cair.
- Prêmio único: 160 XP, 40 moedas e o Colete de couro (Comum, defesa 5), primeira peça do espaço Peitoral. Cada guarda segue pagando 70 XP. Quantidades propostas pela Sabrina, em `Catalogo.missoes.carga`.
- Mapa: `Ponto do guarda` junto da carroça, com o segundo guarda, e `Carga da vila` em `Acampamento dos bandidos`. Um guarda vencido volta em 25 s; um bandido, em 9 s.
- Servidor: aceitar e entregar valem só ao lado do vigia; recolher, só ao lado do caixote e com os dois guardas vencidos. A defesa de cada peça agora vem de `Catalogo.itens`.
- Entre as missões, o painel mostra o nível pedido e quanto XP vale cada inimigo.
- Play local no computador: as duas missões seguidas, com golpes reais, e deslocamento e vida ajustados por script. Recusas conferidas: aceitar antes da primeira missão, aceitar no nível 3 e entregar sem a carga. Morte com a carga nas costas, entrega, colete equipado e Defesa em 5. Final: 725 XP, nível 8, 70 moedas. Console sem mensagens.
- Revisor em subagente: sem falha grave. Conferidos depois, pelas regras: recusa no nível 4 e Defesa 9 com botas e colete.
- Limite conhecido: o caixote levado some só para quem o levou; no servidor ele continua sólido.
- Não testados: afastar-se e voltar com o mapa recarregando, celular, controle, dois jogadores, o caminho a pé da vila ao acampamento e a dificuldade dos guardas sem ajuda. O desenho final do colete foi conferido no corpo e no inventário, sem repetir a missão.
- Pendente: aceite do proprietário. Próximo passo: arena com o chefe de nível 10, baú e raridades.

## Visual do acampamento (31/12/2026, Sabrina)

- `Acampamento dos bandidos`, na ilha: paliçada, duas torres com escada, cinco tendas, fogueira, carroça com a carga, estandartes, chão batido e mata em volta. Malhas próprias feitas no Blender (`tools/acampamento.py`), com caixotes, barris, baú e plantas já usados no projeto.
- As duas trilhas continuam abertas, uma de cada lado das torres. O ponto do guarda não mudou.
- As sete caixas cinza do território estão em `ServerStorage/Volumes antigos do acampamento`.
- Play local no computador: trilhas, portão, tenda, muro e subida na torre percorridos sem travar. O guarda persegue e golpeia. 61 quadros por segundo no meio do acampamento, medida curta. Console sem erros.
- Não testados: celular, dois jogadores e o trajeto completo da vila até lá. Os blocos cinza do bosque ainda aparecem ao fundo e ficam para a etapa do restante do mapa.
- Visual aprovado pelo proprietário em 31/12/2026.

## Níveis dos inimigos (31/12/2026, Sabrina)

- O proprietário aprovou a ordem: níveis, acampamento com a segunda missão, arena com o chefe, restante do mapa e tela Evoluir. Está anotada no plano.
- `Catalogo.inimigos` reúne nome, nível, vida, força e XP. Bandido: nível 1, 30 de vida, 45 XP de patrulha. Guarda do acampamento: nível 5, 70 de vida, golpes 60% mais fortes e 70 XP. Os valores de vida, força e XP são proposta da Sabrina.
- O nome sobre o inimigo mostra o nível: claro, âmbar quando ele é mais forte e vermelho a partir de três níveis de diferença.
- A primeira missão passou de 75 para 200 XP e termina no nível 3.
- Play local no computador: missão completa com golpes reais e deslocamento e vida ajustados por script. 20, 40, 60 e 200 XP, nível 3, 30 moedas. Guarda: golpe rápido de 22, vitória com 70 XP, cor do nome mudando com o nível. Console sem erros.
- Revisor em subagente: sem falha grave ou média. O painel passou a citar também o XP do guarda.
- Não testados: celular, dois jogadores e a dificuldade do guarda jogando sem ajuda.
- A trava de nível nas missões entra junto com a segunda missão. Próximo passo: visual do acampamento, com imagem para o proprietário antes de montar a missão.

## Correções do servidor após a revisão (31/12/2026, Sabrina)

- Um piloto de delegação ao Codex revisou o servidor em leitura. O proprietário decidiu não chamar mais o Codex pela Sabrina e autorizou subagentes próprios. A regra do Revisor no AGENTS.md mudou por isso.
- Vitória: a recompensa sai no golpe fatal. Morrer logo depois não a cancela.
- Aparo: só o primeiro golpe de cada guarda devolve fôlego. Os seguintes são bloqueio comum.
- Patrulha: um golpe dado durante a primeira missão não rende o XP de patrulha depois da entrega.
- Equipamento: toda tentativa conta no intervalo de 0,25 s, e identificadores longos são recusados.
- Play local: as quatro correções conferidas com um jogador, com posições, vida do bandido e estado da missão ajustados por script. O aparo usou um ponto de luta temporário, já removido. Console sem erros.
- Revisor em subagente: sem falha grave ou média, e o servidor da conversa e da missão sem problemas. Um ponto leve foi corrigido (o bloqueio depois do aparo encurtava a riposta), conferido só pela leitura.
- Em aberto: o arqueiro que recua durante o voo da flecha pode sair da área e perder a recompensa (leve, já existia). Um cliente modificado pode ter a proteção da esquiva sem sair do lugar. O perfil precisa ser validado ao carregar quando houver salvamento.
- Não testado: dois jogadores reais. Pendente: aceite do proprietário. Próximo passo: segunda missão, recuperar a carga.

## Conversa, missão dos bandidos e painel do jogador (31/12/2026, Sabrina)

- O proprietário aprovou o vigia idoso e pediu para continuar.
- `Conversa` no cliente: janela de pergaminho com o retrato do vigia, falas curtas, recompensa à vista e respostas. Abre com **E** ou pelo botão. **E** adianta a fala e responde; **Q** recusa. Fecha ao andar para longe, apanhar, morrer ou renascer.
- Missão "Bandidos da costa": três bandidos, em três pontos da costa. Cada vitória dá 10 XP e 5 moedas; a entrega dá 45 XP, 15 moedas e as botas. Total de 75 XP e 30 moedas. As quantidades ficam em `Catalogo.missoes` e são proposta da Sabrina. A contagem continua depois da morte.
- Servidor: falar com o vigia não muda mais a missão sozinho. Aceitar e entregar chegam pelo RemoteEvent `Conversa` e só valem ao lado dele, com vida e linha de visão.
- Os bandidos usam o boneco R15 comum com roupas do catálogo da Roblox, três aparências (`Bandido 1` a `3` em `ServerStorage/Modelos da Vigília`). O saqueador antigo saiu do mapa e de `Trajes.vestir`. Os locais do mapa mantêm "saqueador" no nome interno.
- Painel do jogador refeito em madeira e pergaminho: nível, vida, fôlego, experiência, bolsa, missão com um losango por bandido e botões Inventário e Evoluir. Os botões de luta seguem o mesmo estilo. `PecasDaVigilia` reúne as peças visuais, antes dentro do inventário.
- Play local no computador: missão completa, com aceite, três lutas, morte no meio, entrega e botas no inventário. Entrega de longe, repetida e aceite repetido recusados. Fechar com Q e por distância. Inventário e Evoluir abrem pelo painel. iPhone 17 Pro simulado: painel e conversa em pé e deitado, aceite por toque em pé. Verificações de `tests/missao-vigilia.luau` repetidas no servidor. Console sem erros.
- Não testados: celular físico, controle, dois jogadores, sons por escuta e o caminho a pé do cais até a costa (o teste usou teletransporte).
- A tela Evoluir segue no estilo antigo. A costa ainda tem pedras provisórias, em blocos.
- Pendente: aceite do proprietário. Próximo passo: segunda missão, recuperar a carga.

## Vigia idoso no cais (31/12/2026, Sabrina)

- O inventário foi aprovado e o proprietário pediu para começar o vigia. Bonecos modelados no Blender foram recusados: ele quer o personagem comum do Roblox, com roupas melhores. Escolheu um só, idoso e barbudo.
- **Regra para os próximos personagens:** boneco R15 comum, vestido com peças feitas pela própria Roblox no catálogo. Não modelar corpos novos.
- `Vigia do cais` no mapa agora é R15, com capuz de couro, barba branca, casaco com ombreiras, suéter, calça e botas. As peças e os números estão em [assets](assets-v03.md). `Trajes.sentinela` põe a postura, o cajado, a lanterna acesa e a respiração. O papel "Vigia" saiu de `Trajes.vestir`.
- Textos visíveis passaram de "a vigia" para "o vigia". O nome interno do ProximityPrompt continua "Falar com a vigia".
- Play local no computador: aparência, pés no chão, conversa com E e missão de Disponivel para EmCurso. Console sem mensagens. Não testados: celular, dois jogadores e a missão até o fim com o vigia novo.
- Pendente: aceite do proprietário. Próximo passo: janela de conversa medieval, missão dos bandidos da costa (trocar "saqueador" nos textos) e painel de objetivo no mesmo estilo.

## Status das armas e inventário novo (31/12/2026, Sabrina)

- Status: espada inicial com 5 de dano e 1,7 golpe por segundo; arco inicial com 6 e 1,1. `Catalogo.calcular` define as próximas armas por tipo, raridade e nível: Comum ×1,2, Raro ×1,5, Épico ×2 e mais 10% do dano de partida por nível. O bônus de Força virou porcentagem. A vida do saqueador baixou de 110 para 30, para a nova escala.
- As cartas da escolha seguem com os losangos, sem números. Os números aparecem só no inventário.
- `Inventario` substitui a mochila antiga: personagem no centro, equipamento e atributos à esquerda, itens e ficha da peça à direita. Abre com **B** ou pelo botão. O personagem repete a pose real, gira ao arrastar e muda na hora da troca. A ficha compara com a peça em uso.
- O proprietário gostou das cores, do estilo, do fundo e das posições, e pediu mais personalidade. Entraram ferragens, fitas, pergaminho gasto, medalhão de nível, barra de XP, ícones de atributos, botas em 3D, placa com o nome e uma sala com armas na parede, livros, arca e velas que tremulam. Os ícones do inventário são desenhos próprios.
- `SalaDaVigilia` guarda a sala, os sons e a luz comuns às cartas e ao inventário. A sala do inventário fica 110 studs acima do jogador e só existe no cliente dele.
- Servidor: equipar o arco guarda o escudo; o bloqueio do escudo vem do Catálogo. O inventário fecha ao apanhar, morrer ou renascer.
- Play local no computador: as duas cartas, troca de espada por arco e de volta, botas, giro, fechar por B, X, dano e morte, luz e câmera restauradas. Mediana de 16,6 ms por quadro com a tela aberta. iPhone 17 Pro simulado: visual em pé e deitado, seleção e fechamento por toque em pé. Console sem erros do jogo. Em uma das sessões, as capturas do Studio vieram sem o cenário 3D; ao reabrir voltou e a mesma sequência não repetiu o problema. Causa não identificada.
- Não testados: celular físico, controle, dois jogadores, sons por escuta e bloqueio com escudo depois da mudança para o Catálogo.
- Capacete, peitoral e calças ainda não existem como peças. O jogo segue sem salvamento.
- Pendente: aceite do proprietário e revisão do Revisor pela Flávia (dano, equipar e bloqueio no servidor). Próximo passo: vigia novo com conversa, primeira missão com bandidos e interface no mesmo estilo.

## Peças iniciais e mochila (31/12/2026, Sabrina)

- Pedido do proprietário antes do vigia: as armas das cartas pareciam as melhores do jogo. Agora são espada enferrujada, escudo velho e arco de madeira, sobre as mesmas malhas, com cor e material gastos.
- `Catalogo.itens` traz a ficha de cada peça (nome, espaço, tipo, raridade). `Catalogo.iniciais` diz o que cada carta entrega. O inventário guarda a peça, e o atributo `Arma` segue com o tipo usado na luta. A aparência fica em `acabamentos`, no `Trajes`. Cavaleiro e saqueadores mantêm o acabamento original.
- A mochila lista só o que o jogador possui. O layout novo fica para a etapa do inventário.
- O dano não mudou: os medidores das cartas ficaram mais baixos para dar espaço às peças melhores, cujos valores ainda serão definidos.
- Play local no computador: escolha das duas cartas, mochila, golpe de espada, retirar e pôr o escudo, itens não possuídos recusados, renascimento com a mesma peça. Verificações de `tests/escolha-arma.luau` repetidas no servidor. Console sem mensagens. Não testados nesta mudança: celular e dois jogadores.
- Pendente: aceite do proprietário e revisão do Revisor pela Flávia. Próximo passo: vigia novo com conversa, primeira missão e interface.

## Cartas de escolha da arma (31/12/2026, Sabrina)

- O proprietário aprovou começar pelas cartas, depois vigia e inventário. É uma exceção à ordem do plano. As decisões da conversa estão no [GDD](gdd.md).
- Novo `EscolhaDeArma` no cliente: sala com velas e duas cartas em 3D, montadas com peças nativas e as armas do jogo (`Trajes.vitrine`, copiadas para `ReplicatedStorage/Vigilia/Vitrine`). As cartas se viram, sobem no destaque e a recusada queima. Mouse, toque e controle. A luz do lugar muda só no cliente e volta ao fim.
- Servidor: o perfil começa sem armas. `PerfilPersonagem.escolherArma` aceita uma única escolha, espada com escudo ou arco. O personagem fica parado e sem lutar até escolher. Só equipa o que está no inventário. A mochila mostra o restante como bloqueado.
- Play local: escolha de espada e de arco, queima, volta ao jogo, tiro, renascimento com a mesma arma, segunda escolha e itens não liberados recusados. iPhone 17 Pro simulado: cartas vistas em pé e deitado, escolha completa por toque em pé. 60 FPS na tela das cartas. Console sem mensagens do jogo. Verificações de `tests/escolha-arma.luau` repetidas no servidor. 18 scripts no Studio, os 17 de `src/server` e `src/client` com o mesmo tamanho dos fontes.
- **Sem salvamento:** o jogo ainda não grava progresso. Ao sair e voltar, a escolha aparece de novo.
- Ainda não há como liberar o arco para quem escolheu espada, a espada para quem escolheu arco, nem o machado.
- Não testados: celular físico, controle, dois jogadores, sons por escuta e `tests/missao-vigilia.luau`.
- Pendente: aceite do proprietário e revisão do Revisor pela Flávia (inventário e escolha no servidor). Próximo passo: vigia novo com conversa, primeira missão e interface.

## Armas, arco, esquiva e rolagem (31/12/2026, Sabrina)

- Pedido do proprietário depois de jogar: pega melhor, armas menos quadradas, arco que lança flecha, esquiva e rolagem com animação própria e para qualquer lado.
- Armas novas modeladas no Blender: espada, adaga, machado, arco, flecha, escudo e sabre do saqueador. IDs em [fluxo Blender](blender-studio.md). O cavaleiro da vila também usa. As mãos com luva foram recusadas e removidas; vale a mão normal do avatar.
- Pega: novo módulo `PosturaCombate`. O cabo passa por dentro da mão, o pulso acompanha a lâmina e cada arma tem repouso próprio. O fio vai na frente do golpe. Na guarda, o escudo cobre o peito.
- Arco na mão esquerda, com corda que estica, braços que flexionam e flecha encaixada. A flecha sempre sai, com ou sem alvo, crava no terreno ou no inimigo e o dano ocorre na chegada. O servidor valida alvo, alcance, ângulo e visão no disparo e confere na chegada se o inimigo segue vivo e na zona. Alcance de 16 para 28 studs, só com o jogador dentro da zona de luta de 14 studs. De fora, aparece "Longe demais • aproxime-se para acertar".
- Esquiva e rolagem seguem o movimento. Parado, a esquiva recua e a rolagem avança. O servidor valida a direção, mede o trecho livre e decide fôlego e proteção; o cliente percorre o trecho. Distâncias: esquiva de 4,6 para 5,4 studs e rolagem de 6,5 para 8,2.
- Play local: quatro direções de esquiva e quatro de rolagem pelo teclado, com distância percorrida igual à autorizada (diferença de até 0,7 stud); flecha sem alvo; flecha comum (18) e forte (30) no saqueador; aviso de longe; golpes, guarda com escudo e corrida vistos quadro a quadro. Mediana de 16,5 ms por quadro na costa. Console sem mensagens. 17 scripts no Studio, os 16 de `src/server` e `src/client` com o mesmo tamanho dos fontes.
- Não testados: celular, controle, dois jogadores (o cliente move o próprio personagem na esquiva), som por escuta, missão completa e `tests/`.
- Pendente: aceite do proprietário e revisão do Revisor pela Flávia, com atenção à direção enviada pelo cliente e ao dano da flecha na chegada.

## Luta contra o saqueador (31/12/2026, Sabrina)

- O proprietário escolheu "começar pela luta" antes do bosque. É uma exceção à ordem do plano, limitada ao saqueador da costa e ao do acampamento, que usam o mesmo código.
- Servidor (`Combate`): golpe rápido e, a cada três, golpe forte com aviso maior; aparo perfeito (guarda erguida até 0,28 s antes do contato) que atordoa e abre a riposta; guarda quebrada pelo golpe forte; pesado e riposta interrompem o golpe rápido. Vida do saqueador de 60 para 110. Zona de luta de 11 para 14 studs. Esquiva aceita desnível de até 2,4 studs, antes 1,45. Dano, fôlego, XP e moedas seguem no servidor.
- Cliente (`Combate` e o novo módulo `EfeitosCombate`): cotovelos, joelhos, tornozelos e cintura articulados, aceleração do golpe, pausa curta no contato, rastro, marca no chão com o setor real do golpe, números de dano, barra de vida do inimigo, sons e bolinhas de recompensa. O clique do mouse também ataca, e o ataque vira o personagem para o inimigo próximo.
- `ServerStorage/Modelos da Vigília/Saqueador` agora é R15. O anterior está em `ServerStorage/Saqueador anterior (R6)`.
- Corrigido durante o teste: inimigo parado entre 4,4 e 5,1 studs do jogador e corpo R15 caindo pelo chão na morte.
- Play local: combo, pesado, clique, golpe correndo, rolamento, esquiva, aparo, guarda quebrada, arco, morte do inimigo, missão com 10 XP e 5 moedas, renascimento do jogador e inimigo do acampamento. Mediana de 16,7 ms por quadro na costa (400.794 triângulos, 490 chamadas). Console sem erros do jogo. 16 scripts do Studio com o mesmo tamanho dos fontes, com Script Sync ativo.
- Não testados: celular, dois jogadores, bloqueio comum e riposta no código novo, volume dos sons por escuta e `tests/`.
- Pendente: revisão do perfil Revisor pela Flávia (dano, fôlego e recompensa) e aceite do proprietário. O saqueador só dá XP depois da conversa com a vigia; dar XP sempre é proposta. Próximo passo proposto: ajustar a luta com o retorno do proprietário e seguir para o bosque.

## Direção do proprietário · jogo sem história (31/12/2026, Sabrina)

- Decidido: sem história, liberdade de rumo no espírito de Skyrim, classe e raça escolhidas pelo jogador, raça com bônus de atributos, equipamentos com raridade em baús de bronze, prata e ouro. Registrado no [GDD](gdd.md), que prevalece. Nada foi implementado e o mapa não mudou.
- A definir: giros para algo raro, novo nome do jogo e lista de raças.
- A luta contra o saqueador da costa antes do bosque foi aceita e está registrada acima.

## Etapa 05 · Estalagem da Enseada (31/12/2026, Sabrina)

- O proprietário pediu a estalagem depois de ouvir a proposta de nome, salão, quartos e varanda. Construção em `Ponta da Vigília/Vila da Enseada/Estalagem da Enseada`, com a frente para a trilha. O volume cinza está em `ServerStorage/Volumes antigos da vila`.
- Térreo com lareira, três mesas, balcão, prateleiras e barris. Escada para dois quartos, canto de leitura e varanda. Letreiro na fachada. Sem função de jogo: descanso, missões e comércio seguem fora do escopo do mapa.
- Paredes, pisos e telhado têm um núcleo opaco escondido nas malhas (`Núcleo das paredes`), que serve de colisão e impede a câmera de atravessar.
- Play local: 20 pontos percorridos entre entrada, salão, balcão, escada, quartos e varanda com 100 de vida; parede do fundo e grade da varanda bloqueiam; câmera sempre dentro; 60 FPS no andar superior (506.785 triângulos, 509 chamadas); console sem mensagens; 15 scripts com o mesmo conteúdo do commit anterior. Não testados: celular, combate e missão.
- Pendente: aceite visual da vila e da estalagem. As vigas do telhado podem aparecer perto da câmera no andar de cima. Próximo passo proposto: testar em celular e, com o aceite, iniciar o bosque costeiro.

## Etapa 05 · casas da vila, encosta e trilha (31/12/2026, Sabrina)

- O proprietário aprovou a Forja da Enseada "por enquanto" e pediu continuidade.
- `Ponta da Vigília/Vila da Enseada`: sete casas (dois modelos do Blender com telhados em tons variados) e o poço substituem os volumes Oficina, Casas 1, 2, 4, 5, 6, 8 e Poço. As casas são fechadas, sem interior. Casa 6 avançou para fora do morro e Casa 8 para longe do barranco. Reserva em `ServerStorage/Volumes antigos da vila`.
- Encosta: grama nas partes suaves, rocha nas íngremes, árvores, arbustos e pedras do acervo já creditado, em `Ponta da Vigília/Entorno da vila`. Só o material do terreno mudou, sem alterar o relevo. Praça de pedra no poço e caminhos de terra até as portas.
- As 64 placas `Pedra de passagem` saíram, com 31 pedras naturais na margem. Reserva em `ServerStorage/Pedras de passagem antigas`.
- Play local: caminhada da vigia até as sete portas e o poço com 100 de vida, parede bloqueando, nenhuma peça atravessando os colisores, console sem mensagens, 15 scripts com o mesmo conteúdo do commit anterior. 60 FPS nas vistas forja (484.733 triângulos, 451 chamadas), praça (637.296, 608), encosta (805.510, 601) e aérea (1.317.707, 848). Sem medição anterior equivalente. Não testados: celular, combate e missão.
- Pendente: aceite visual. No porto e vila restam em volume cinza a estalagem e, como colisores do cais, o píer e a doca; o molhe também segue provisório. Próximo passo proposto: estalagem no Blender.

## Etapa 05 · Forja da Enseada em Blender integrada ao mapa (31/12/2026, Sabrina)

- A forja aprovada na prova entrou de forma definitiva em `Workspace/Ponta da Vigília/Forja da Enseada`: três malhas em `Arquitetura`, 14 colisores simples em `Colisores`, plantas, rochas, fogo, luzes e fumaça mantidos. De 355 para 84 descendentes. A versão anterior completa está em `ServerStorage/Forja anterior ao Blender`.
- Ajustes sobre a prova: piso em lajes, paredes sem frestas, textura de pedra sem esticar, telhado e oitão traseiro da ala de têmpera fechados. Detalhes em [fluxo Blender](blender-studio.md).
- Envio pelo importador 3D do Studio para a conta do proprietário, com autorização dele. O jogo não foi publicado.
- Play local: subida dos degraus, forno, bancada e saída percorridos; parede direita e do fundo bloqueiam; 60 FPS na saída da forja; console sem mensagens. Os 15 scripts têm o mesmo conteúdo do commit anterior. Não testados: celular, combate, missão e medição de triângulos e chamadas de desenho.
- Aprovada pelo proprietário, por enquanto.

## Sessão de 31/12/2026 · análise do projeto no Claude Code

- O proprietário passou a usar o Claude Code e pediu commit e push de todas as alterações do projeto ao fim de cada tarefa, como já define o AGENTS.md.
- Análise em leitura do repositório e do Studio em Edit: só o porto tem acabamento e o restante segue em volumes cinza. Os 15 scripts do Studio têm o mesmo tamanho dos fontes (conteúdo não comparado). O mapa oficial mantém a forja feita no Studio; a prova Blender ainda não foi integrada. Play e testes de `tests/` não foram executados.
- Sem agente próprio para o Claude Code nesta fase. O AGENTS.md é carregado; os perfis em `.codex/agents` não valem nele.
- Habblaud local reiniciado, com o mod de uso no Claude Code, sem os plugins de permissões e mensagens. A porcentagem de uso do Claude ainda não foi conferida no painel.
- Capturas e vídeos do Ascendia Online analisados em [referência própria](referencia-ascendia.md). Classes, tela inicial, interface e efeitos seguem como propostas para depois do mapa.
- Próximo passo proposto: integração permanente da forja aprovada, preservando a atual e confirmando permissões antes do upload. Os arquivos da prova seguem apenas no PC, fora do Git.

## Etapa 05 · prova artística e técnica do Blender aprovada pelo proprietário

- O proprietário aprovou a prova da Forja da Enseada em `baa65d8`. Blender é a ferramenta preferencial de modelagem externa para construções, equipamentos e demais assets.
- Após a renovação da cota, retomar pela integração permanente da forja aprovada. Preservar a versão oficial anterior e confirmar permissões antes de qualquer upload.
- Preservar os arquivos locais ignorados pelo Git em `.evidencias-alpha05.tmp/Blender/` (Enseada.blend, Enseada.fbx, quatro texturas PNG e vista.png) e as seis capturas `.evidencias-alpha05.tmp/*Bpy.jpg`. Não sobrescrever a prova ao gerar variantes. Scripts versionados em `tools/`.

- Blender 5.3.1 confirmado. Gerador em `7bc13c5`, prévia local em `5d3e08f`. [Fluxo, comandos, orçamento e limites](blender-studio.md). Modelo original da prova criado em paralelo à forja oficial. Capturas e arquivos regeneráveis em `.evidencias-alpha05.tmp`.
- Play local com três malhas do FBX releito, quatro mapas e 14 colisores. Fachada e interior a 60 FPS, aumento de triângulos de cena e queda de chamadas de desenho. Percurso aprovado no cliente. Edit restaurado com 355 descendentes e mapa idêntico a `9c8a72a`. Sem upload ou integração permanente.

## Etapa 05 · prova da Forja da Enseada aguardando aceite visual

- Base recuperável `6d2702f`, mapa salvo em Edit em `2512948`. Nas vistas do porto, preservar a relação entre mata, ronda, armazém e cais. Encosta nua, marcadores e volumes cinza continuam fora da prova. A forja tinha pouca profundidade na fachada, exposição excessiva da bancada e iluminação uniforme.
- Modelagem própria no Studio com recortes CSG, cobertura de duas inclinações por água, emblema, caixilhos, forno, bigorna e tanque. Reuso local do Kit e do Forest Pack já creditados em [assets-v03](assets-v03.md). Nenhum novo asset externo. Blender não localizado no PATH ou nas pastas padrão verificadas. Importação e UVs não testados.
- Validação local em Play. Percurso de dez pontos entre entrada, forno e bancada com retorno e 100 de vida, câmera Custom, centro livre e colisão no cepo e na base da janela. Vigia acessível a 5,32 studs com prompt habilitado. Piso acima do terreno em 567 amostras em Edit. 15 scripts idênticos por classe, nome e fonte. Sem teste integral de combate ou missão neste lote.
- Forja com entorno de 171 para 355 descendentes, de 6 para 23 MeshParts e 10 operações CSG finais. Studio 1736 × 764, amostras de 2 s após 1,3 s por câmera fixa, fachada 60 → 60 FPS e interior 58 → 60. Sem contagem disponível de triângulos ou chamadas de desenho. Falta validar celular antes de replicar. Capturas locais em Edit e Play fora do Git.
- Aguardar aprovação do proprietário. Proposta de kit após aceite: variar perfis de cobertura, vãos e apoios, mantendo insígnias e ferramentas específicas por ofício. Medir custo em celular antes de expandir. Sem integração em master.

## Histórico · direção revisada da etapa 05

- Base remota revisada: `7c93c11` no branch `etapa/05-porto-vila`; master em `c6664a8`. O proprietário solicitou arquitetura mais personalizada e realista, sem aparência de brinquedo, e adotou Ascendia Online como referência de qualidade complementar (onboarding, prévia de personagem, interface, combate, animações e efeitos). Blox Fruits segue referência de escala e navegação; Skyrim de atmosfera e naturalidade. Ver [GDD](gdd.md) e [plano Alpha, etapa 05](PLANO-ALPHA-EXECUCAO.md).
- Próximo lote: revisar **uma estrutura existente** como prova arquitetônica original, com entorno integrado. Avaliar Blender e malhas originais/licenciadas; não construir novas casas nem espalhar decoração até aceite visual da prova. Preservar 15 scripts, layout, três regiões, rotas e gameplay. Depois do aceite, retomar encosta, trilhas, estalagem e demais regiões por lote.
- Esta revisão alterou apenas documentação remota. Nenhuma inspeção nova do Studio, alteração de mapa ou teste em Play/celular foi executado aqui. Flávia deve conferir estado local, sincronizar apenas com segurança, preservar alterações locais e seguir o gate. Classes, menu, UI e combate ficam para depois do mapa. Não publicar, integrar master ou chamar subagentes neste lote.

## Etapa 05 · porto e vila em execução

- Refinamento da trilha e do acesso à ronda. Redução dos arbustos, revisão dos apoios no declive e retirada de 76 detalhes baixos sobrepostos. A mata passou de 420 para 344 modelos. Play confirmou interação com a vigia, entrada e saída da casa e passagem até a curva norte com 100 de vida.
- O enquadramento local anterior está em `237c651`. Armazém da Maré (`e937c1e`) e Forja da Enseada (`aa7bf51`) substituem os volumes guardados em ServerStorage. No Cais das Lanternas (`1d8a95b`), o píer e a doca originais continuam como colisores invisíveis. Cabos decorativos não bloqueiam quedas.
- Em Play, entrada e saída das duas construções e travessia do cais até a doca lateral e a ponta com 100 de vida. Os 15 scripts salvos conferem com `8de3efa` por classe, nome e fonte. Mata, armazém e forja a 60 FPS antes e depois no Studio (1736 × 764, 3 s por vista fixa após 1,2 s de espera). Teste em celular físico pendente.
- Pendência anterior: integrar a encosta nua ao lado do armazém e substituir os marcadores claros da trilha junto à forja; retomar após a prova arquitetônica indicada acima.

## Etapa 05 · Casa da Ronda aprovada (porto junto à vigia)

- `Workspace/Ponta da Vigília/Casa da Ronda` substituiu o volume cinza `Gate A / Porto e vila / Ronda segura` em `(-36.8, 7.0, 360.4)` (`rotY = -12°`, ~132 studs² internos, 253 instâncias, 237 peças ancoradas, 28 MeshParts verificados do `ServerStorage/Kit`, 0 scripts novos — mantidos os 15 oficiais). Materiais nativos do Roblox: reboco bege acinzentado, vigas e porta escuras mais grossas, base/chaminé em pedra irregular acinzentada, telhado de telhas de madeira sobrepostas com beiral maior, venezianas, lenha, barris, cordas e lanterna de ferro.
- Entorno imediato ajustado: vista da fachada e entrada liberada a partir da trilha, `BroadLeafTree_Var01` afastada da Vigia (`(23,0, 370,0)`), `Vigia do cais` conferida apoiada no solo (`+0,03` studs), 3 `MaterialVariant` vazios removidos (`0` em `MaterialService`) e terreno sob a fundação convertido de `Grass`/`LeafyGrass` para `Ground`. Play confirmou entrada/saída livre sem travar, piso interno sem capim e console limpo.
- Pendências à época da aprovação da casa incluíam capim e arbusto, tratados no refinamento acima. Restam volumes cinza no porto e na vila.

## Etapa 05 · Prova artística florestal (checkpoint aprovado)

- Branch `etapa/05-porto-vila`, mapa oficial `game/Ilhas.rbxlx` salvo em Edit e aprovado pelo proprietário como checkpoint. Trecho experimental em `Workspace/Mata da Vigília`: 420 modelos, 476 MeshParts (28 `MeshId` únicos) e 476 `SurfaceAppearance` PBR do Forest Pack, cobrindo `X [-56.5, 26.4]`, `Z [271.0, 375.6]`. Zero peças sem âncora, 43 colisores `Apoio` e exatamente os 15 scripts oficiais (nenhum dos 13 scripts do Forest Pack).
- **Caminhada, colisões, apoio, interação e console (Play no PC):** percurso completo Spawn `(0.0, 7.2, 382.0)` → Vigia `(-14.0, 10.0, 357.0)` → saída norte da mata `(-0.9, 16.3, 260.2)` → retorno à Vigia passou em 12/12 trechos sem travamentos (`stalls = 0`), sem toques indesejados na faixa da trilha (`MataTouches = 0`) e sem oclusão de câmera (`0/91` amostras). Teste deliberado contra `BeechwoodTree_Var01.Apoio` confirmou bloqueio sólido a 1,43 studs do centro. Interação `Falar com a vigia` a 4,34 studs atualizou o objetivo da ronda sem erros no console (Output limpo). Apoio central no terreno nos 420 modelos ficou entre `-6,19` e `+0,07` studs; na checagem de bordas em declive, 2 modelos amplos tiveram folga na projeção externa do bounding box (`Fern_Var01` em `(-39.7, 11.3, 320.8)` e `BroadLeafTree_Var01` em `(-42.0, 15.5, 298.0)`).
- **Medição comparativa de FPS e triângulos (Play no PC, mesma resolução `1736×764`, qualidade `Automatic`, FOV `70`, 1,5 s aquecimento + 5,0 s amostragem em `RenderStepped`):** cópia temporária `.evidencias-alpha05.tmp/Ilhas-antes.rbxlx` (SHA-256 `413d690d2bc09e03c68671645d6df3251dd69940f781909b65fa81d9a09e5cbd`) vs `game/Ilhas.rbxlx` atual:
  - **Câmera 1 (Porto → Vigia e Mata):** `Pos = (2.0, 13.5, 378.0)`, `LookAt = (-14.0, 14.0, 325.0)`, `FOV = 70` — Antes: **60,00 FPS** médio (P99 low 55,21, mín 53,66, 512 draw calls, **604.395 triângulos**) | Depois: **60,00 FPS** médio (P99 low 55,53, mín 46,20, 549 draw calls, **962.365 triângulos**, +59,2%).
  - **Câmera 2 (Trilha na Mata):** `Pos = (-11.0, 13.5, 344.0)`, `LookAt = (-11.0, 15.0, 290.0)`, `FOV = 70` — Antes: **60,00 FPS** médio (P99 low 56,19, mín 53,24, 479 draw calls, **569.502 triângulos**) | Depois: **60,02 FPS** médio (P99 low 54,95, mín 47,22, 520 draw calls, **817.764 triângulos**, +43,6%).
- **Pendências registradas para o próximo passo:** (1) bloco provisório junto à vigia (`Gate A / Ronda segura`); (2) capim pontudo e repetido; (3) arbusto grande à direita do caminho; (4) teste em celular físico (com atenção ao orçamento de triângulos antes de expandir a floresta pela ilha). Novas capturas íntegras preservadas localmente em `.evidencias-alpha05.tmp/` (`PlayAntes_Cam1_PortoMata.jpg`, `PlayDepois_Cam1_PortoMata.jpg`, `PlayAntes_Cam2_TrilhaMata.jpg`, `PlayDepois_Cam2_TrilhaMata.jpg`, `PlayDepois_Vigia.jpg`, `PlayDepois_VistaMata.jpg`, `PlayDepois_RaizesPedras.jpg`) sem apagar as antigas.

## Etapa 04 · Gate B aprovado e promovido

- O proprietário aprovou o Gate B em `26b9a8d`. O arquivo oficial `game/Ilhas.rbxlx` recebeu a cópia integral de `game/Ilhas-graybox.rbxlx`. SHA-256 de ambos `413d690d2bc09e03c68671645d6df3251dd69940f781909b65fa81d9a09e5cbd`. Versão anterior em `70e0811` e no backup local verificado `.alpha04-anterior.rbxlx`.
- Checkpoint de cota após a promoção. Aguardar confirmação para abrir o branch da etapa 05 e trabalhar apenas no trecho experimental de floresta junto ao porto. Registrar as vistas iniciais e o desempenho antes da montagem.

- O proprietário aprovou o Gate A revisado em `aa62857`. O Gate B está salvo em `game/Ilhas-graybox.rbxlx`, no branch `etapa/04-graybox`. O terreno e os 15 fontes são idênticos aos do Gate A. O mapa anterior segue recuperável em `70e0811` e no acervo em ServerStorage da cópia.
- Nascimento e vigia no porto, três moradores na vila, primeiro saqueador no bosque e patrulha no acampamento. A vigia está a 409 studs do encontro mais próximo. As pedras de passagem reaproveitadas sinalizam o trajeto da ronda pelas trilhas existentes.
- Play confirmou 10 XP e 5 moedas no primeiro encontro e um total de 55 XP e 20 moedas após a entrega, sem duplicar na segunda conversa. Botas equipadas, retiradas e reequipadas mudaram a Defesa 0 → 4 → 0 → 4. A patrulha levou a 100 XP e nível 2. Vitalidade elevou a vida máxima a 108 e Fio afiado concedeu +3 de dano. Após renascer no porto, o perfil da sessão manteve missão, XP, moedas, habilidade, espada e botas.
- No reteste salvo, a ida e a volta cruzaram a ponte oeste. O combo causou 18, 19 e 23 de dano efetivo. A aproximação automática em linha reta esbarrou na vigia no retorno. Contornei a NPC pelo oeste e entreguei a ronda a 4,1 studs com 100 de vida. A segunda conversa manteve a recompensa. Capturas em `.evidencias-alpha04.tmp/`.

## Histórico · Gate A revisado

- Em `etapa/04-graybox`, o commit `9c83351` incorporou os cinco documentos de `origin/docs/direcao-alpha-20261230`. A versão de seis regiões é recuperável em `2784a01`. O Studio salvou a revisão em `game/Ilhas-graybox.rbxlx`. Os 15 fontes conferem com o mapa oficial e a cópia anterior. Gameplay suspenso apenas na cópia.
- No terreno principal, a grade de raycasts a cada 4 studs estimou 956 × 920 studs e 635.888 studs² secos, excluindo ilhotas. Porto e vila ao sul, bosque costeiro com duas pontes, farol a leste e reserva do Santuário a noroeste, território dos saqueadores ao norte. O bosque usa 64 volumes provisórios para testar espaço e visibilidade. A reserva mede 113 × 104 studs em X/Z −273/−155.
- Play a 16 studs/s, por trechos em duas sessões. Início → vila 8,5 s, vila → bosque 22,6 s, bosque → reserva 12,7 s, reserva → acampamento 23,2 s, acampamento → clareira 19,2 s, clareira → farol 14,7 s e farol → vila 30,8 s. Soma de 131,7 s. Atalho transversal 20,5 s e ligação leste 6 s.
- O primeiro retorno do farol travou. Corrigido o meandro e repetida a caminhada nos dois sentidos. Pico amostrado da rota caiu de 68,9° para 14,4°. Máximo nas nove rotas de 16,9°. Em 2.772 sondagens no eixo e a ±5 studs, nenhum volume bloqueou a faixa. Retirado um gabarito sem apoio na margem. Nova checagem dos apoios terrestres em nove pontos por volume passou.
- O proprietário aprovou forma, distâncias, relevo e distribuição. Evidências em `.evidencias-alpha04.tmp/`, vistas Aerea9Final e Costa9Final.

## Histórico · primeira proposta do Gate A

- A etapa 03 recebeu aceite técnico como base intermediária em `70e0811`, integrada em master e confirmada no GitHub. A direção artística definitiva está na etapa 05 do [plano](PLANO-ALPHA-EXECUCAO.md).
- Branch `etapa/04-graybox`, arquivo `game/Ilhas-graybox.rbxlx`. Só a cópia usa início provisório e volumes cinza. O cenário anterior e os NPCs ficam em ServerStorage. Os 15 fontes conferem com a base e os scripts executáveis de gameplay ficam desativados no Gate A.
- Amostragem por raycast em malha de 4 studs no terreno principal, incluindo as duas margens e excluindo ilhotas distantes. Extensão aproximada de 612 × 612 studs e 288 mil studs² secos. Centros X/Z do porto (0, 227), vila (0, 93), bosque (−192, 40), ruínas (−173, −126), farol (208, 0) e acampamento (10, −204). As reservas seguem as dimensões do plano e estão nos atributos dos modelos em Workspace/Gate A.
- Play no Studio a 16 studs/s, via Humanoid:MoveTo. Início → vila 10,2 s, vila → bosque 13,0 s, bosque → ruínas 11,6 s, ruínas → acampamento 13,8 s, acampamento → farol 18,6 s, farol → vila 14,7 s, vila → bifurcação norte 16,8 s. As duas pontes foram percorridas. Capturas locais em `.evidencias-alpha04.tmp`.
## Alpha · etapa 03 · base intermediária aprovada

- O proprietário solicitou o refinamento do mapa oficial antes do graybox. Em `etapa/03-arte`, a base recuperável é `4d777b1`. O Studio confirmou `game/Ilhas.rbxlx` salvo e em Edit. A cópia experimental ficou fora do trabalho.
- Substituímos as copas esféricas por 29 árvores da mata, abrimos a clareira, ajustamos a vegetação ao solo e trabalhamos a orla, a luz, o farol, as fachadas, a doca e o acampamento. Conferimos os apoios das 29 árvores novas e dos 22 recipientes existentes. O histórico de integração abaixo registra as contagens anteriores à reformulação.
- Em Play, nove pontos de caminhada, três entradas e a ronda passaram. Foram observados 55 XP, 20 moedas, botas equipadas, patrulha até 100 XP, nível 2, 108 de vida e Fio afiado com +3 de dano. A luz da fogueira variou. Os 14 scripts anteriores conferem com a base. O único acréscimo foi LumeDaVigilia, com fonte conferido.
- Comparações locais em `.evidencias-alpha03.tmp/` com sufixos Antes e Final para Farol, Bosque, Doca, Rua e Costa, além de FogoPlay. Pendem avaliação visual do proprietário, desempenho em aparelho físico e verificação em outra conta. A etapa 04 depende do aceite.

### Integração inicial

- Branch local `etapa/03-arte`. A etapa 02 foi integrada a master e confirmada no GitHub em `9380a6f08ca3f78ab0343fd9112c15ff907be41b`. O Script Sync automático segue como pendência técnica. A integração de fontes continua pelo MCP.
- O 3D Importer integrou os 13 modelos identificados nos [créditos](assets-v03.md). São 113 instâncias no cenário, com 272 MeshParts e 29 IDs de malha reutilizados. Os protótipos ficam em `ServerStorage/Kit`. A geometria visual usa colisão desativada. Colisões, posições e rotações originais continuam nos marcadores.
- Na cópia de prova, as 29 malhas carregaram em Edit e Play após salvar e reabrir. Após retirar Cenario, Acervo e AcervoVila, a ronda voltou a conceder 55 XP e 20 moedas. A caminhada do porto até a vila passou pelos sete pontos de controle. As capturas de Edit e Play usam o mesmo ângulo.
- O XML confirmou somente a adição do kit e das instâncias, a retirada dos três scripts de cenário e a remoção de 113 tags de geração. Câmera, fontes restantes e propriedades físicas conferiram com a etapa 02. `game/Ilhas.rbxlx` foi reaberto no Studio, com as 29 malhas carregadas em Edit e Play. O Studio ficou em Edit. A cópia anterior fica no backup local ignorado `.alpha03-antes-promocao.rbxlx` e no histórico da etapa 02. As capturas locais estão em `.evidencias-alpha03.tmp/`.
- O teste de acesso às malhas cobriu o Studio local. A validação em outra conta, o desempenho em celular físico e a publicação ficam fora dos resultados desta etapa. Próximo passo após aceite do proprietário é a etapa 04, em cópia separada.

## Alpha · etapa 02 aprovada com pendência técnica

- A etapa 01 foi integrada a master em `48491635f1be8a7118c5c8d047da1c59ac944e64`, confirmado no GitHub. A etapa 02 usou o branch `etapa/02-sync`.
- A primeira prova em diretório iniciado por ponto exportou o módulo, mas a edição externa não chegou ao Studio. O vínculo ficou pausado depois de reabrir e a resolução de divergência foi cancelada.
- No reteste, a pasta limpa `sync-prova.tmp` aceitou o vínculo e criou `ProvaAlpha02/Marcador.luau`. Uma gravação em UTF-8 sem BOM mudou o retorno de 101 para 202 no disco e no Studio. Depois de salvar e reabrir a cópia, o valor continuou em 202. Uma segunda edição no disco restaurou 101 e o Studio recebeu a alteração sem reconfigurar o vínculo. A causa isolada da primeira falha não foi determinada.
- Os três grupos reais exportaram 17 fontes para `src/shared/ReplicatedStorage`, `src/server/RPG` e `src/client/StarterPlayerScripts`. Uma edição reversível no disco chegou ao Studio em cada grupo. Os fontes originais conferiram e foram arquivados localmente. Dois testes tiveram seus caminhos ajustados. O mapa salvo tem o mesmo hash da cópia anterior ao vínculo, incluindo a câmera do proprietário.
- A atualização automática dos vínculos após reabrir o mapa ficou como pendência técnica. O proprietário aprovou a reorganização e os testes e autorizou a integração temporária dos fontes pelo MCP. [Mapeamento e procedimento](../game/README.md#script-sync-na-alpha).
- Em Play, o combo registrou 18, 19 e 25 de dano. A ronda pagou 55 XP e 20 moedas uma vez. As botas equipadas deram 4 de Defesa. A patrulha levou a 100 XP e ao nível 2. Vitalidade elevou a vida máxima a 108 e a árvore desbloqueou Fio afiado.

## Alpha · etapa 01 aprovada

- Branch local `etapa/01-bugs`. O HUD próprio mantém a barra de vida. O cliente desativa somente o módulo Health do Roblox. Cavaleiro, Comerciante e Habitante agora têm nomes de exibição próprios. A Vigia do cais manteve o nome e a missão.
- Em Play no PC, o jogador permaneceu com a mesma vida perto da vigia. A ronda e a conversa repetida deixaram o saldo em 55 XP e 20 moedas. As botas deram 4 de Defesa e voltaram no renascimento junto da espada. A patrulha levou ao nível 2. Stats concedeu 108 de vida máxima com Vitalidade e a árvore desbloqueou Fio afiado. A Guarda respondeu à tecla F.
- No servidor de teste do Studio, dois clientes foram observados. O primeiro concluiu a ronda e recebeu 55 XP e 20 moedas. O segundo, sem participação, permaneceu sem recompensa, com missão disponível e vida 100.
- Com toque virtual no Galaxy A06 emulado, Evolução e Mochila abriram. O teste em celular físico está pendente. O arquivo local foi salvo em Edit e o fonte do HUD conferiu com o XML.
- O proprietário aprovou a etapa 01, autorizou a integração em master e pediu a execução da etapa 02 com aceite separado.

## Alpha · etapa 00

- O [plano Alpha](PLANO-ALPHA-EXECUCAO.md) rege a execução. O [GDD](gdd.md) continua como referência de produto.
- A tag local `v0.3-antes-do-plano` aponta para `ca3c8ece028fd96c90b9915b6900007d6c733ae0`. A cópia privada da etapa 00 inclui o histórico, o mapa, os nove perfis anteriores, as evidências e os arquivos de trabalho ignorados. O backup foi verificado por hashes de arquivos selecionados e `git fsck`.
- Flávia continua como principal. O projeto limita a execução a um subagente simultâneo. Uma nova sessão efêmera do Codex CLI detectou Mundo_UI e Revisor sem abrir subagentes.
- O MCP confirmou `game/Ilhas.rbxlx` local em Edit e informou que o mapa já estava salvo. O hash do arquivo conferiu com o backup. Nenhum arquivo de gameplay mudou na etapa 00.
- A integração da etapa 00 em master e a tag da V0.3 foram confirmadas no GitHub. Commit `f6ee5a3`.

## Base jogável preservada

- A V0.3 tem missão e patrulha, sete atributos, doze habilidades, cinco categorias de equipamento, combo, riposta e rolamento. O perfil ainda é por sessão.
- Na V0.3, os 13 modelos do Quaternius apareciam em Play via Acervo, AcervoVila e Cenario.client. Os interiores da vila foram percorridos em Play. Créditos em [assets da V0.3](assets-v03.md).
- O checkpoint da V0.3 registrou missão, equipamento, progressão e toque virtual no Galaxy A06. Aparelho físico e multiplayer permanecem pendentes. As evidências estão em `.evidencias-v03.tmp/`.
- Para consultar a memória anterior completa, abra `docs/estado-atual.md` na tag `v0.3-antes-do-plano`.
