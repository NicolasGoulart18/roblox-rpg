# Game Design Document — RPG medieval de ilhas (nome a definir)

## Autoridade e estado

O proprietário aprovou o GDD e o roadmap geral em 28/12/2026, com o ajuste de definir a estrutura extensível dos dados do personagem antes de implementar a persistência. Este GDD é a referência oficial para o trabalho do projeto e prevalece sobre documentos anteriores em caso de divergência. Propostas e detalhes pendentes abaixo não se tornam requisitos por constarem neste documento.

## Visão e requisitos aprovados

RPG de ação, exploração e progressão contínua em um mundo medieval original e expansível, para PC e celular. O foco é a evolução do personagem. O jogo não tem história nem roteiro a seguir. A Ponta da Vigília é a primeira ilha, com sua própria ambientação e missões.

- Evolução por XP, níveis, atributos e habilidades.
- Combate contra inimigos e chefes de dificuldade progressiva.
- Economia com moedas e diamantes.
- Inventário, armas, armaduras e equipamentos.
- Baús de diferentes raridades.
- Missões, recompensas e exploração de várias ilhas.
- Navegação e eventos marítimos, incluindo criaturas como o Leviatã.
- Persistência do progresso e suporte a PC e mobile.
- Interface principal com retrato do personagem, nível, barra de XP, vida, moedas, diamantes e acesso aos sistemas principais.

O jogador explora, enfrenta desafios, recebe recompensas, desenvolve seu personagem e escolhe equipamentos e habilidades para enfrentar novos desafios e alcançar outras regiões. O combate com fôlego e escolhas de equipamento com vantagens e custos integram a direção já registrada do projeto. Conteúdo e identidade são originais, sem estética de anime.

## Direção definida pelo proprietário em 31/12/2026

Prevalece sobre qualquer trecho anterior deste e de outros documentos.

- **Sem história:** não há enredo geral, reis, ordens nem nada semelhante. O sino partido era só um nome antigo e não faz parte do jogo: não usar em itens, lugares, chefes ou textos. A pessoa entra, joga, luta, evolui e se equipa, com liberdade para seguir o próprio rumo, no espírito de Skyrim. Missões são tarefas curtas com recompensa, sem enredo.
- **Classe:** escolha livre do jogador, sem sorteio. Quem quer ser arqueiro começa como arqueiro.
- **Raça:** sorteada, com raridades, por pedido do proprietário em 31/12/2026. Cada jogador começa com 5 giros grátis. A raça muda o avatar (elfo com orelhas pontudas, coelho com orelhas em pé) e dá bônus. Um giro novo substitui a raça. Raças, chances e valores em `Catalogo.luau` são proposta da Sabrina.
- **Equipamentos:** armas e armaduras com raridades, obtidas em baús de bronze, prata e ouro. Quanto melhor o baú, melhores as peças possíveis.
- **Árvore de habilidades:** pedido do proprietário em 31/12/2026, antes das classes: horizontal, com vários nós e ligações entre todos os caminhos. São 39 nós em três ramos (Guerreiro, Guardião e Explorador). Um nó abre quando qualquer vizinho já foi aprendido, e há pontes entre os ramos. Nomes, efeitos, valores e custos em `Catalogo.luau` são proposta da Sabrina.
- **Redefinir a árvore:** cada jogador tem uma redefinição grátis. As próximas serão vendidas por Robux.
- **Giros:** só para raças. A classe de combate é escolhida pelo jogador, confirmado pelo proprietário em 31/12/2026. Vender giros exige jogo publicado, salvamento, chances visíveis e checagem de restrição por jogador ([regras](https://create.roblox.com/docs/production/monetization/paid-random-items)). **Atenção, 01/01/2027:** no Brasil, item sorteado pago é proibido a menores de 18 anos. A venda fica em aberto até o proprietário decidir; ver [análise](analise-projeto.md).
- **Missões com personagem:** o proprietário pediu depois um pequeno enredo por missão, com alguém que a entrega. O vigia do cais é um idoso de barba branca, com cajado e lanterna. Os personagens usam o boneco comum do Roblox com roupas melhores, sem corpos modelados. O jogador segue livre, sem história geral.
- **Bandidos** é o nome dos inimigos da ilha, no lugar de saqueadores. Os textos já mudaram. Os nomes internos dos locais do mapa continuam.
- **Níveis dos inimigos:** bandidos 1, guardas do acampamento 5 e chefe 10. O vigia só libera a segunda missão no nível 5 e o chefe no nível 10. Lutar antes disso é permitido, contra um inimigo mais forte. O nível 20 fica para um chefe futuro.
- **Primeira missão:** o vigia pede para vencer três bandidos na costa. A quantidade e a recompensa são proposta da Sabrina.
- **Armas:** quatro tipos: espada, arco, cajado e machado. No começo o jogador escolhe a classe em cartas medievais: guerreiro (espada), arqueiro (arco) ou mago (cajado). As outras são liberadas jogando. A adaga sai das opções.
- **Peças iniciais:** o jogador começa com peças gastas: espada enferrujada com escudo velho, arco de madeira ou cajado de aprendiz. As melhores vêm depois, com as raridades.
- **Lojas:** no futuro, o jogador verá e comprará peças em lojas dentro do jogo, com as moedas das missões. O inventário mostra só o que ele possui, sem itens bloqueados.
- **Inventário:** personagem no centro, equipamento à esquerda e itens à direita, no estilo medieval das cartas, com sala em 3D. Os números das armas aparecem só nele; as cartas da escolha usam losangos.
- **Status das armas:** espada inicial com 5 de dano e arco inicial com 6. As próximas evoluem por raridade e nível. Os multiplicadores no Catálogo são proposta da Sabrina.
- **Chefe dos bandidos:** ataque especial de soco no chão em área maior e com mais dano. Sorteio de item por vitória: 50% comum, 10% raro e 2% épico. Regras aprovadas pelo proprietário em 31/12/2026: item garantido na primeira vitória, épico garantido na 60ª vitória sem épico, repetido vira moedas, e XP e baú só para quem tirar pelo menos 10% da vida do chefe.
- **Sacar e guardar armas** na cintura e nas costas: ideia do proprietário, pausada por ele.
- **Ordem combinada:** cartas, vigia com missão e interface, inventário, bosque e chefe. Cumprida em 31/12/2026.
- **Graus de classe (aprovado em 01/01/2027):** cinco por classe, nos níveis 1, 30, 100, 200 e 350, com prova no santuário. Cada um aumenta um pouco o dano, e o do nível 30 traz um golpe novo. Nomes no estilo sombrio, escolhido pelo proprietário. Feito, à espera do aceite. Ideias para depois, sem autorização: dois caminhos por classe, grau Lendário com as outras ilhas, ladino e curandeiro.
- **Outras ilhas (ideia do proprietário, 01/01/2027, sem autorização para construir):** ilhas ligadas entre si, cada uma com tema próprio, como uma ilha dos demônios, novos chefes e novos personagens, para o jogo não acabar perto do nível 10.
- **Menu e configurações (visual aprovado em 02/01/2027):** tela inicial com o farol à noite e o personagem do jogador, e livro de configurações com som, combate e interface. Antes dele há uma tela de carregamento com o título. Feito, à espera do aceite.
- **Itens em Robux:** o proprietário quer vender alguns, mais baratos que os do jogo que ele usou como comparação. A loja existe no jogo só como vitrine, a pedido dele: mostra oito itens propostos, com "Em breve", e não vende. Itens, preços e a criação dos produtos dependem da aprovação dele. Lista no [estado atual](estado-atual.md).
- **Nome do jogo:** a definir pelo proprietário. A tela inicial mostra "Ponta da Vigília", o nome da ilha, até lá. O nome antigo foi descartado por ele em 31/12/2026.

## Direção aprovada em 30/12/2026

- **Mundo:** arquipélago original, cada ilha com identidade predominante, desafios e motivo para ser visitada. Blox Fruits é referência para sensação de escala, descoberta e navegação, não para copiar o mapa, personagens ou conteúdo. Evitar concentrar muitos biomas e regiões importantes numa ilha. Grandes ruínas, castelos e ecossistemas distintos podem motivar viagens futuras.
- **Ponta da Vigília:** identidade florestal medieval costeira semirrealista e estilizada, densa, misteriosa e levemente sombria. Skyrim e referências de fantasia servem para atmosfera, vegetação natural, relevo, iluminação e composição, não para reproduzir designs ou assets. Combinar árvores altas, raízes, copas volumosas, musgo, riachos, luz filtrada, névoa suave e arquitetura integrada à mata; evitar acabamento excessivamente blocado e preservar legibilidade e desempenho mobile.
- **Layout:** três regiões principais — porto e vila (núcleo seguro), bosque costeiro (exploração) e território dos bandidos (combate). Farol como marco integrado e pequenas ruínas como pontos de interesse. Graybox revisado aprovado: aproximadamente 956 × 920 studs e 635.888 studs² de terra seca estimada, com circuito principal de 131,7 s no teste registrado. O tamanho das demais ilhas, distância marítima e velocidade de navios ainda não estão definidos.
- **Santuário da Vigília:** reservar espaço agora para um futuro local de escolha de classe. Não implementar seu sistema no lote de mapa. Aparência e funcionamento final sujeitos a aprovação.
- **Personagem:** após a conclusão e aprovação do mapa, planejar personalização de personagem (cabelo e cor das roupas como requisitos; outras opções a definir) e escolha de classe. Guerreiro, arqueiro, mago, bruxa, assassino e ninja são candidatos citados pelo proprietário, não seis classes já autorizadas para a Alpha. Cada classe pode ter estilo, equipamento e habilidades distintos, sujeitos ao design e balanceamento. Preservar atributos, habilidades e inventário existentes e projetar dados extensíveis antes da persistência.
- **Prioridade (cumprida em 31/12/2026):** primeiro concluir estrutura e arte da ilha; depois aprovar escopo de classes/personalização e a ordem de animações, combate e interface medieval responsiva. Não implementar simultaneamente novos sistemas durante o mapa. Navegação funcional, outras ilhas acessíveis e grandes eventos marítimos permanecem objetivos posteriores à Alpha, salvo autorização explícita.

## Referências complementares e direção de qualidade — 30/12/2026

As três referências têm funções diferentes; nenhuma é especificação de cópia. A análise detalhada das capturas e dos vídeos está em [referência Ascendia](referencia-ascendia.md), com propostas ainda sujeitas a aprovação.

| Referência | O que estudar | Limite |
| --- | --- | --- |
| [Blox Fruits](https://www.roblox.com/games/2753915549/Blox-Fruits) | Escala percebida, navegação, distância entre ilhas, progressão territorial e identidade por ilha | Arquipélago, rotas e conteúdo próprios; não reproduzir mapa ou personagens |
| Skyrim (imagens fornecidas pelo proprietário) | Floresta medieval semirrealista, materiais, arquitetura envelhecida, relevo e luz atmosférica | Não copiar edifícios, mapas ou assets |
| [Ascendia Online — Joycade Studios](https://www.roblox.com/pt/games/99739404483021/Ascendia-Online) | Acabamento realizável no Roblox: entrada cinematográfica, seleção de personagem, prévia 3D, equipamento, HUD, tutorial contextual, animações de luta e feedback visual | Interface, símbolos, efeitos, animações, modelos, regras e conteúdo próprios; não reproduzir telas nem extrair assets |

A análise das capturas e dos dois vídeos enviados pelo proprietário identificou prévia de personagem, escolhas iniciais de arma e apresentação da armadura, HUD compacto, bússola, orientação de missões, barra de recarga de habilidades, defesa com efeito luminoso, partículas de impacto e números de dano. As referências mostram raças/linhagens/bênçãos e maestria de armas no Ascendia; isso não define nossas classes. Não adotar giros aleatórios, raridade de raça ou monetização desse jogo automaticamente.

**Mapa e arquitetura:** elevar o acabamento da etapa 05 antes de replicar o padrão. A floresta atual é uma base útil; as casas e objetos precisam de silhuetas e funções distintas, telhados com espessura e acabamento, fundações de pedra, madeira envelhecida, vãos, ferragens, interiores e integração com o terreno. Evitar aparência de brinquedo, blocos empilhados, superfícies uniformes, kit repetitivo e excesso de decoração sem propósito. Buscar realismo estilizado viável no Roblox, não fotorrealismo. Avaliar Blender para modelar peças originais ou adaptar assets licenciados, com UVs, materiais, escala, pivôs, colisão simples e orçamento de malhas; usar o Studio para montagem e validação. Não presumir que Blender, importação ou ferramentas estejam configurados. Não ampliar a ilha sem necessidade demonstrada e autorização; manter três regiões e a floresta como identidade predominante.

**Experiência futura:** após o mapa, definir o fluxo original de entrada (menu cinematográfico em cenário próprio, carregamento, seleção/slots se aprovados, personalização com prévia 3D e iniciação no Santuário), HUD responsivo, inventário e apresentação das habilidades. Cabelo e cor das roupas permanecem requisitos; outras opções e número de slots são propostas. Guerreiro, arqueiro, mago, bruxa, assassino e ninja são candidatos, não compromisso de seis classes na Alpha. Armaduras 3D e opção leve de apresentação são propostas. Desenvolver animações próprias ou licenciadas por arma/classe, com antecipação, impacto, recuperação, transições, guarda, esquiva e reação dos inimigos; sincronizar VFX, som original/autorizado e recargas com a ação, sem poluição visual. Projetar identidade visual marítima medieval própria (bronze, ferro, madeira escura, verde profundo como sugestões), com acessibilidade e desempenho em PC e mobile.

**Ordem operacional (histórico; a situação atual está no [plano](PLANO-ALPHA-EXECUCAO.md)):** terminar o mapa 05 por regiões e gates; depois 05-C (design e dados extensíveis de personagem/classes, inclusive fluxo de entrada e dependências); então revisar a sequência existente 06–10 de interface, animações, inimigos/feedback, persistência e conteúdo com o proprietário. Não implementar menu, classes, combate novo ou persistência durante o mapa. A quantidade de classes, regras, escopo da Alpha e reordenação final ainda exigem aprovação. A direção de qualidade não é aceite das construções atuais nem autorização de publicação.

## Implementação atual

Atualização V0.2 autorizada pelo proprietário. Os sete atributos são Vitalidade, Força, Defesa, Destreza, Resistência, Inteligência e Agilidade. Cada nível ganho concede inicialmente 3 pontos de atributo e 1 de habilidade, configuráveis. A árvore começa com Guerreiro, Guardião e Explorador. A versão jogável incluía 12 habilidades (39 desde 31/12/2026), dois encontros, combo de três golpes, trajes, espada e a ilha ampliada. Valores de efeitos, tetos, XP de patrulha e custos são experimentais. Consulte o [checkpoint](estado-atual.md) para testes e limites.

### Base da V0.1

- A Ponta da Vigília contém porto, farol, praia, duas rotas para o cais e uma missão do vigia. A missão pede três bandidos e concede 200 XP, 30 moedas e um par de botas na primeira conclusão. A mochila permite equipar e retirar as botas, que acrescentam 4 de Defesa.
- Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. O HUD de 31/12/2026 mostra nível com anel de XP, vida, fôlego, moedas, diamantes, missão, bússola e botões de luta. Ainda falta o retrato do personagem.
- O salvamento do perfil existe desde 31/12/2026 e foi testado em experiência privada e aprovado em 01/01/2027. As regras de técnicas e travessias existem em módulos e testes, mas as escolas e as travessias entre ilhas não estão integradas ao ciclo jogável. A memória registra testes em PC e Galaxy A06 emulado. O multiplayer segue pendente, e o celular físico só teve o teste do próprio proprietário. Consulte [estado atual](estado-atual.md) para evidências e limitações.

## Propostas, sujeitas a aprovação

Forja, baús, atributos e fórmulas da proposta inicial já existem no jogo. Continuam como opções, sem definição: novas ilhas, chefes nomeados e a chalupa. Detalhes anteriores, com a história já descartada, estão em [jogo.md](jogo.md).

## Decisões pendentes

- Curva de XP, limite de níveis, atributos, habilidades, custos e balanceamento.
- Quantidade de ilhas, ordem, acesso, conteúdo, chefes e progressão de dificuldade.
- Fontes, usos e aquisição de moedas e diamantes, preços, trocas e eventual monetização.
- Regras de inventário, equipamentos, baús, raridades, chances e recompensas.
- Forma da navegação, multiplayer, eventos marítimos e comportamento das criaturas.
- Layout e fluxos completos da interface, acessibilidade e controles para cada plataforma.

## Roadmap geral aprovado

1. **Fundação e experiência atual.** Verificar a missão existente com dois jogadores e em celular físico, identificar dificuldades no combate e na leitura da interface e definir o escopo inicial da persistência e os critérios de recuperação.
2. **Estrutura de dados do personagem.** Antes de implementar a persistência, definir uma estrutura extensível que contemple progressão, atributos, moedas, diamantes, inventário e equipamentos. Preservar os dados existentes e permitir a evolução futura do perfil. Fórmulas e balanceamento permanecem pendentes.
3. **Progresso seguro.** Depois de definida a estrutura, projetar, implementar e validar em ambiente privado o salvamento e carregamento do perfil, inclusive falhas, reconexão e concorrência. Preservar missão, XP, moedas e equipamento existentes.
4. **Evolução e interface principal.** Definir com o proprietário as regras iniciais de níveis, atributos e habilidades. Projetar a interface obrigatória para PC e toque e validar compreensão e acessibilidade com jogadores.
5. **Economia e equipamento.** Definir fontes e usos de moedas e diamantes, ampliar inventário e equipamentos e testar recompensas e baús após aprovação de suas regras.
6. **Mundo expansível.** Definir dificuldade de inimigos e chefes, ampliar missões e ilhas e prototipar navegação e eventos marítimos. Testar desempenho e experiência em PC e celular a cada expansão.

O roadmap geral acima registra a visão aprovada originalmente. Para a sequência operacional atual, prevalece o [plano Alpha](PLANO-ALPHA-EXECUCAO.md). Mapa, classes, interface e salvamento estão prontos; a próxima etapa é a 10, conteúdo. Cada etapa deve ter critérios de aceite e testes de experiência.
