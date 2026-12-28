# Análise Multidisciplinar V1

*How to Make A Roblox Game Using AI (Full Course)*, 35 min 50 s. Flávia coordenou a análise com o [GDD aprovado](gdd.md) como referência. A análise reutiliza a [amostragem da primeira rodada](analise-curso-roblox-ia.md) e acrescenta sete quadros perto de 32:29–32:32 a 2 fps pelo Video Understanding. As observações foram compartilhadas em texto para evitar extrações duplicadas. A faixa de áudio existe, mas o trecho de 05:00–05:25 retornado na primeira rodada não ficou perceptível. FFmpeg e Whisper seguem indisponíveis no ambiente local. A edição do curso e a amostragem limitam avaliações de tempo, desempenho e causalidade.

Os perfis personalizados testados nesta sessão foram recusados (Leonardo, Victor e o identificador legado de modelagem). O CLI local segue sem login. Os pareceres novos foram feitos por agentes genéricos em substituição, com até três ativos simultaneamente. Helena e Gabriel têm pareceres reaproveitados da rodada anterior, produzidos pelos respectivos perfis antes da renomeação. A identificação abaixo indica a disciplina de cada análise, com sua origem explícita.

## Pareceres individuais

### Leonardo · modelagem 3D e personagens

*Parecer substituto.* Em 08:00–11:20, o kit modular e a lista de 19 modelos mostram planejamento de escala e reuso. Em 08:50–13:00, Blender, Creator Store e Studio/Open Cloud aparecem no fluxo de integração com IDs, escala, ancoragem e ajuste em boneco R15. Em 14:30 aparecem folhas de conceito, em 17:10 rigs e peças em cena e em 26:13 uma peça vestida. A silhueta e as peças podem ser julgadas nesses enquadramentos. Topologia, pesos, autoria, interpenetração em movimento, desempenho e R6 seguem sem verificação. Para a Vigília, revisar o traje local original pela silhueta, usar as botas como controle e verificar pivô, colisão e encaixe em caminhada, esquiva, equipamento e renascimento nos rigs aplicáveis.

### Arthur · construção, terrenos e arquitetura

*Parecer substituto.* Em 05:30, o mapa rotulado organiza marcos. Em 06:20–07:10, o teste em blocos no modo Play do Roblox Studio mostra circulação e relata a correção de um vão de três studs. Em 08:00–09:40 aparecem kit modular, integração e verificações de escala e ancoragem. O método se repete no lobby em 10:30. A iteração de circulação é observável, com verificação independente da correção, Terrain, streaming e desempenho ainda em aberto. Na Vigília, usar farol e cais como marcos, percorrer praia e gramado nos dois sentidos e prototipar em blocos qualquer ligação nova antes de produzir um kit original de cantaria e madeira. Observar vãos, folga, obstrução de câmera e interferência com combate.

### Helena · mecânicas, progressão e gameplay

*Parecer da primeira rodada.* O briefing e o plano em 03:50–04:40 ajudam a definir a pergunta do teste. Em 24:50 o menu mostra requisitos e recompensas possíveis, em 26:13 a peça aparece no avatar, em 31:00 há inventário e em 31:45–32:31 aparece combate. O ciclo de entrada, enfrentamento e recompensa é visível. Balanceamento, regras de concessão e cooperação ficam em aberto. Medir tempo até aceitar, derrotar e equipar na ronda, registrar mortes e fôlego esgotado e verificar o valor percebido dos +4 de Defesa. Depois da persistência validada, testar a escolha de técnica e peso em encontro isolado. Fórmulas, escolas e preços dependem de aprovação.

### Rafael · animações e movimentação

*Parecer substituto.* Em 17:10 aparece um rig inimigo em Edit. Em 18:30, a tela apresenta um plano com Blender em modo headless, IK, clipe R15 e teste em boneco. Em 22:30–26:13 aparece equipamento em Play. Em 31:45 e 32:29–32:32, pose, espada e distância da câmera variam, com a silhueta parcialmente coberta por efeitos. Em 34:02 ocorre uma passagem entre salas. A amostragem deixa em aberto a fluidez, contato, deslizamento dos pés, importação e sincronismo com áudio. O rascunho da Vigília usa `TweenService` no `Motor6D` da empunhadura. O corte começa após 0,06 s de armação, enquanto o dano é aplicado na chamada do golpe. Em teste autorizado, medir essa diferença, validar guarda, esquiva e reaparecimento em R6/R15 e verificar legibilidade para dois jogadores.

### Luna · efeitos visuais, partículas e iluminação

*Parecer substituto.* Em 10:00, piso e lava luminosos dão unidade ao cenário e competem com os sinais de combate. Em 31:45, um arco claro indica a trajetória da arma. Em 32:29–32:32, clarão e fumaça cobrem parte da silhueta enquanto as barras permanecem legíveis. O Studio aparece no fluxo. Os quadros deixam em aberto os componentes usados, duração, cintilação e custo. Testar arco original discreto e impacto localizado acionado pelo resultado do servidor. No celular físico, distinguir golpe no vazio, acerto e aviso de perigo com dois jogadores e comparar a estabilidade de quadros com a linha de base.

### Gabriel · programação, MCPs e automações

*Parecer da primeira rodada, aplicado à ordem aprovada do GDD.* Em 01:20–04:40 aparecem Studio Assistant, Claude em projeto local, conexão via MCP e salvamento em arquivo. Em 08:50–13:00, pasta de upload, IDs, Open Cloud e verificação no Studio. Em 20:30–21:10, plano, memória, configuração, servidor, cliente e playtest aparecem no checklist. Erros de asset aparecem no console e a vida de 10.000 em 34:02 tem causa indeterminada. A demonstração deixa em aberto autoridade, idempotência, isolamento, persistência e desempenho móvel. Usar tarefas curtas com aceites, checar paridade entre fonte e XML e registrar procedência e tipo de ativos próprios. Antes de implementar a persistência, definir estrutura extensível com progressão, atributos, moedas, diamantes, inventário e equipamentos.

### Sofia · HUD, menus e experiência do jogador

*Parecer substituto.* Em 15:50–16:40, uma variante de HUD é aprovada antes das demais, com arte separada de texto, barras e cooldown. Em 24:50, 26:13 e 31:00, requisitos, possíveis prêmios, peça visível e inventário comunicam progresso. Em 32:29–32:32, retrato, nível, vida, XP, moedas, barra do chefe e atalhos continuam distinguíveis sob clarão. A decisão por PC em 21:10 e os recortes deixam sem validação toque, estados vazios e acessibilidade. Prototipar interface original com elementos do GDD, fôlego, moedas e diamantes distintos, usando dados de demonstração antes de definir economia. Testar combate e mochila com teclado e toque, leitura de Defesa, alvos de toque, área segura e contraste sob efeitos.

### Miguel · música e efeitos sonoros

*Parecer substituto.* O retorno de 05:00–05:25 ficou inacessível à escuta. Em 21:10, a tela mostra campos reservados para sons, evidência de planejamento por evento. Em 31:45–32:32, o combate é visível, com trilha, efeitos, mixagem, ferramentas de áudio e sincronismo indeterminados. Após aprovação, testar dois efeitos originais curtos para acerto confirmado e bloqueio, com Sound e Roblox Studio. Em PC e celular físico, verificar distinção em volume baixo, empilhamento de sons com dois jogadores e leitura dos mesmos eventos com o áudio mudo. Trilha e ambiência ficam para outra rodada.

### Victor · auditoria técnica e alinhamento ao GDD

*Parecer substituto.* Em 32:29–32:32 os quadros sustentam observações sobre oclusão, mudanças de pose e leitura da interface. Cadência, contato, áudio e desempenho continuam sem validação. O checklist de 21:10 comprova planejamento de áudio. Os ensaios de HUD, animação e VFX cabem em cópia de teste com dados de demonstração. A integração segue o roadmap. A estrutura extensível deve ser definida e validada antes da persistência. O teste de linha de base deve distinguir contribuintes de observadores, conferir entrega única e equipamento por jogador. `git diff --check` passou e os hashes dos dois artefatos locais da sprint coincidiram com os do início. A auditoria foi somente leitura.

## Plano de implementação para aprovação

| Prioridade | Entrega proposta | Critério de aceite |
| --- | --- | --- |
| P0 | Reproduzir a linha de base da Vigília em PC, celular físico e com dois jogadores. Conferir fonte e mapa antes da integração. | Verificar crédito dos contribuintes, exclusão do observador, entrega repetida, equipamento restrito ao dono e leitura de HUD e rotas. O ciclo mantém 55 XP, 20 moedas e um par de botas por jogador elegível. |
| Fundação do roadmap | Definir e validar a estrutura extensível dos dados do personagem antes de implementar a persistência. Validar depois a persistência em ambiente privado. | Abranger progressão, atributos, moedas, diamantes, inventário e equipamentos. Testar reconexão, gravação e concorrência. Fórmulas e regras de economia aguardam aprovação. |
| P1 | Avaliar o rascunho de animação em cópia privada e prototipar um impacto visual localizado. Fazer um protótipo de HUD com dados de demonstração. | Medir contato visual versus confirmação do servidor, distinguir vazio, acerto e perigo com VFX, conferir guardas e esquivas. Avaliar toque, contraste e leitura sob combate em PC e celular físico. |
| P2 | Validar o rascunho do traje e prototipar em blocos somente conexões de costa justificadas pela linha de base. | Verificar silhueta, encaixe e colisão do traje, folga nas rotas e visibilidade dos marcos. Produzir ativos próprios em lote pequeno após aprovação. |
| Posterior | Testar efeitos sonoros originais de combate. | Distinguir acerto e bloqueio com áudio baixo e preservar toda a leitura com áudio mudo. |

O roadmap do GDD orienta a ordem de implementação. Os ensaios visuais e de interface acima são propostas isoladas, sujeitas à aprovação de escopo pelo proprietário.
