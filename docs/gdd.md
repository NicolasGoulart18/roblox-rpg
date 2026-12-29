# Game Design Document — As Ilhas do Sino Partido

## Autoridade e estado

O proprietário aprovou o GDD e o roadmap geral em 28/12/2026, com o ajuste de definir a estrutura extensível dos dados do personagem antes de implementar a persistência. Este GDD é a referência oficial para o trabalho do projeto e prevalece sobre documentos anteriores em caso de divergência. Propostas e detalhes pendentes abaixo não se tornam requisitos por constarem neste documento.

## Visão e requisitos aprovados

RPG de ação, exploração e progressão contínua em um mundo medieval original e expansível, para PC e celular. O foco é a evolução do personagem. A narrativa complementa a experiência e permite expansão, sem impor um encerramento obrigatório. A Ponta da Vigília é a primeira ilha, com sua própria ambientação e missões.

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

## Implementação atual

Atualização V0.2 autorizada pelo proprietário. Os sete atributos são Vitalidade, Força, Defesa, Destreza, Resistência, Inteligência e Agilidade. Cada nível ganho concede inicialmente 3 pontos de atributo e 1 de habilidade, configuráveis. A árvore começa com Guerreiro, Guardião e Explorador. A versão jogável inclui 12 habilidades, dois encontros, combo de três golpes, trajes, espada e a ilha ampliada. Valores de efeitos, tetos, XP de patrulha e custos são experimentais. Consulte o [checkpoint](estado-atual.md) para testes e limites.

### Base da V0.1

- A Ponta da Vigília contém porto, farol, praia, duas rotas para o cais e uma missão da vigia. A ronda inclui um saqueador, concede 55 XP, 20 moedas e um par de botas na primeira conclusão. A mochila permite equipar e retirar as botas, que acrescentam 4 de Defesa.
- Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. A interface atual mostra objetivo, nível, XP e moedas e oferece mochila e controles de combate. Ainda falta a interface principal completa requerida.
- O perfil dura apenas a sessão. As regras de técnicas e travessias existem em módulos e testes, mas as escolas e as travessias entre ilhas não estão integradas ao ciclo jogável. A memória registra testes em PC e Galaxy A06 emulado. Multiplayer, celular físico e persistência seguem pendentes. Consulte [estado atual](estado-atual.md) para evidências e limitações.

## Propostas, sujeitas a aprovação

O material anterior propõe escolas de combate, atributos específicos, fórmulas e valores de XP, forja, tabelas de baús, ilhas e chefes nomeados, uma chalupa e histórias locais. São opções para análise e testes, sem definição final. O sino e seus fragmentos podem compor uma história regional. O proprietário decide sua forma e alcance. Detalhes anteriores estão em [jogo.md](jogo.md).

## Decisões pendentes

- Curva de XP, limite de níveis, atributos, habilidades, custos e balanceamento.
- Quantidade de ilhas, ordem, acesso, conteúdo, chefes e progressão de dificuldade.
- Fontes, usos e aquisição de moedas e diamantes, preços, trocas e eventual monetização.
- Regras de inventário, equipamentos, baús, raridades, chances e recompensas.
- Forma da navegação, multiplayer, eventos marítimos e comportamento das criaturas.
- Layout e fluxos completos da interface, acessibilidade e controles para cada plataforma.
- Alcance das histórias locais e quaisquer conclusões narrativas opcionais.

## Roadmap geral aprovado

1. **Fundação e experiência atual.** Verificar a missão existente com dois jogadores e em celular físico, identificar dificuldades no combate e na leitura da interface e definir o escopo inicial da persistência e os critérios de recuperação.
2. **Estrutura de dados do personagem.** Antes de implementar a persistência, definir uma estrutura extensível que contemple progressão, atributos, moedas, diamantes, inventário e equipamentos. Preservar os dados existentes e permitir a evolução futura do perfil. Fórmulas e balanceamento permanecem pendentes.
3. **Progresso seguro.** Depois de definida a estrutura, projetar, implementar e validar em ambiente privado o salvamento e carregamento do perfil, inclusive falhas, reconexão e concorrência. Preservar missão, XP, moedas e equipamento existentes.
4. **Evolução e interface principal.** Definir com o proprietário as regras iniciais de níveis, atributos e habilidades. Projetar a interface obrigatória para PC e toque e validar compreensão e acessibilidade com jogadores.
5. **Economia e equipamento.** Definir fontes e usos de moedas e diamantes, ampliar inventário e equipamentos e testar recompensas e baús após aprovação de suas regras.
6. **Mundo expansível.** Definir dificuldade de inimigos e chefes, ampliar missões e ilhas e prototipar navegação e eventos marítimos. Testar desempenho e experiência em PC e celular a cada expansão.

O roadmap geral está aprovado. Cada etapa deve ter critérios de aceite e testes de experiência antes de sua implementação. As decisões pendentes continuam sujeitas à aprovação do proprietário.
