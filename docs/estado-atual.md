# Estado atual do RPG

## Checkpoint V0.3 · 30/12/2026

- Studio local em Edit, 17 fontes integrados em `game/Ilhas.rbxlx`. A geometria Quaternius aparece em Play por meio de Acervo, AcervoVila e Cenario.client. Oito malhas compartilhadas ou agrupadas resolveram o limite encontrado no Studio. O personagem entrou na estalagem, no armazém e no moinho. [Fontes e créditos](assets-v03.md).
- Cavaleiro, comerciante e habitante são NPCs de ambientação. Leonardo adaptou cinco categorias de equipamento e Rafael integrou movimentos, ataque pesado X, rolamento C e riposta com R após bloqueio. A distribuição inicial das armas e a raridade Comum são experimentais. Retire o escudo antes de equipar o arco.
- Em Play, disparo de 18, riposta de 29 e pesado de 36. Com machado e escudo, a ronda entregou 55 XP, 20 moedas e botas. A patrulha levou ao nível 2. Pela interface de Sofia, Vitalidade elevou a vida máxima a 108 e Fio afiado foi aprendido. Toque virtual no Galaxy A06 equipou a adaga e iniciou a ronda. Victor revisou os fontes. Evidências locais em `.evidencias-v03.tmp/`.
- Próximo teste em aparelho físico e multiplayer. Conferir orçamento de malhas em clientes de menor memória e permissões de malhas antes de uma publicação futura. Perfil ainda por sessão. Sem publicação no Roblox.

## Hotfix V0.2 · 29/12/2026

- Corrigida a transformação que deslocava as 423 peças da expansão. As fundações, degraus, troncos, rochas, ruínas, tendas e passarela foram ajustados ao terreno. A comparação do XML confirmou o mesmo conjunto de instâncias e o terreno preservado.
- Os pontos de combate da costa e do acampamento foram ajustados ao chão. O saqueador mantém distância do jogador e respeita a área segura ao redor da vigia e do nascimento. Evolução e Mochila ganharam uma faixa abaixo da interface nativa.
- Em Play, o personagem percorreu vila, píer, colinas, ruínas e acampamento. O teste de percurso usou vida ampliada temporariamente. A área da vigia manteve a vida em 100 no teste separado. A ronda concedeu 55 XP, 20 moedas e botas. Os dois botões abriram no PC e com toque virtual no Galaxy A06 horizontal.
- Mapa salvo em Edit. Quatorze fontes conferidos no XML. Capturas locais em `.evidencias-v02.tmp/`. Celular físico e multiplayer continuam pendentes.

## Checkpoint V0.2 · 28/12/2026

- **Integração** — Studio em Edit, mapa local salvo, 14 fontes conferidos no XML. Sem publicação. Victor revisou os lotes. Capturas e vídeos locais em `.evidencias-v02.tmp/`. Não reaplicar o gerador temporário de Arthur. A montagem final usou a altura medida depois da atualização dos voxels.
- **Ilha** — Arthur ampliou a terra seca de 6.464 para 15.968 studs² (grade de 4, primeiro impacto em Terrain sem água). Em Play, caminhada do centro pela vila até o píer e da praça pelas colinas, bosque e ruínas até o acampamento. Barco e moinho cenográficos. Gabriel separou os dois encontros. Vitória no acampamento durante a ronda manteve 0 XP. Costa e entrega renderam 55 XP e 20 moedas. Outra vitória no campo levou ao nível 2.
- **Personagens** — Leonardo e Rafael entregaram trajes, espada articulada e combo. Play gravado com guarda, golpe recebido, reação, queda e esquiva. Dano 18/19/25 → 22/23/29 com Força e Fio afiado. Renascimento preservou espada, botas, 145 XP, 108 de vida máxima e Defesa 5.
- **Evolução** — Perfil v2 em memória. Servidor testado com sete atributos e 12 habilidades, limites, crédito único, pré-requisitos e gasto inválido. T abre Stats e H abre a árvore de Sofia. Cliques em Vitalidade e Aprender confirmados no PC. Toque virtual no Galaxy A06 horizontal abriu Stats, trocou de aba, selecionou Couraça, ampliou e rolou. Sem teste físico.
- **Próximo passo** — Testar dois jogadores, aparelho físico, desempenho e balanceamento. A patrulha de 45 XP após a entrega e os valores de efeitos e limites em Catalogo são experimentais. Sem persistência entre sessões.

## Base anterior

Atualizado em 28/12/2026. As Ilhas do Sino Partido é um RPG medieval original de progressão contínua e mundo expansível para PC e celular. A Ponta da Vigília é a primeira ilha. A visão de referência e os pilares aprovados estão no [GDD](gdd.md).

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A Ponta da Vigília mantém a praia, o farol e os dois acessos ao cais. A vigia fica junto ao posto de ronda. As pedras levam à costa oeste, onde está o saqueador, fora da área de nascimento. A Ilha Tropical original está preservada no histórico Git.
- **Ciclo jogável** — A ronda do cais concede 55 XP, 20 moedas e botas de couro pela derrota e pela primeira entrega. A mochila mostra, equipa e retira as botas. A peça aparece no personagem e soma 4 de Defesa. Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. As regras estão em `src/` e as versões executadas no Studio estão no mapa.
- **Testes confirmados** — Ciclo completo em PC e Galaxy A06 emulado na horizontal. Repetir a entrega manteve 55 XP e 20 moedas. Testes confirmaram equipar e retirar, Defesa 0 → 4, dano de 18 → 14 e conservação do progresso e das botas no renascimento da mesma sessão. A guarda reduziu dano e a esquiva evitou um golpe. Os consoles do cliente e do servidor ficaram sem erros ou avisos nos percursos finais. As regras passaram nos testes de missão, travessias, equipamentos e técnicas.
- **Pendente** — Testar em celular físico e com vários jogadores simultâneos. O perfil existe em memória, por sessão. Gravação em DataStore, reconexão e concorrência entre servidores ainda não foram implementadas nem testadas.
- **Próxima etapa** — Validar toque em celular físico e participação com dois jogadores. O perfil em memória já tem estrutura versionada para fundamentar o trabalho futuro de persistência. O mapa segue sem publicação no Roblox.

## Entregas da sprint aprovada

- **Mapa** — O cais ganhou abrigo e a costa ganhou um caminho em declive até um mirante. No Play, o personagem percorreu a trilha e o acesso ao abrigo nos dois sentidos. O grupo novo ficou separado da ilha existente no Explorer. Commit `072f219`.
- **Combate** — O trabalho local retomado foi integrado com preparação, corte e recuperação. O contato é agendado a partir do início do corte, e o servidor confirma acerto, bloqueio ou ferida antes do efeito. Em Play, três golpes concluíram o encontro. Outro teste registrou golpe recebido, bloqueado e esquivado. Commit `c2ace94`.
- **Personagem** — O perfil v1 em memória inclui progressão, atributos, moedas, diamantes, inventário, equipamentos e missões. O teste de missão passou no servidor do Studio. A ronda preservou 55 XP e 20 moedas após repetir a entrega. Equipar as botas levou Defesa de 0 a 4 e retirar voltou a 0. Commit `a6dbfbf`.
- **Interface** — HUD com retrato, vida, nível, barra de XP, moedas e diamantes. Mochila com conteúdo rolável e ações fixas. Abrir por B funcionou no PC. A HUD e a mochila foram capturadas também no Galaxy A06 emulado, com viewport de 705 × 338. O clique automatizado no emulador não acionou a abertura. Toque em aparelho físico e teste com vários jogadores seguem pendentes. Commit `f409f20`.
- **Integração** — Victor revisou os lotes em leitura. Dez arquivos de código integrados conferiram com o XML salvo. O rascunho local do traje foi preservado para a próxima rodada.

## Infraestrutura de agentes

- **Identidade** — Flávia é a principal no Habblaud. Os nove especialistas usam Leonardo, Arthur, Helena, Rafael, Luna, Gabriel, Sofia, Miguel e Victor, conforme [operação dos agentes](agentes-codex.md). Arquivos e identificadores foram renomeados. Confirmar a descoberta em nova sessão e a exibição dos nomes no Habblaud. O código local distingue papel e nome visual persistido por sessão.

- **28/12/2026** — Nove especialistas definidos para o Codex CLI 0.180.0. O orquestrador integra, pede auditoria independente e mantém até três subagentes simultâneos. Consulte [a operação dos agentes](agentes-codex.md) para responsabilidades e teste de retomada.
- **Verificado** — Nove perfis expostos na sessão do Codex. TOML e lista de exclusão do Git validados. O `Victor` concluiu uma revisão independente em leitura. Os perfis `Gabriel` e `Helena` foram usados na análise do curso.
- **Pendente** — Validar a descoberta e execução de um papel personalizado no CLI após login e confiança no checkout. A disponibilidade de modelos e MCPs no CLI deve ser conferida na sessão de uso.

## Referência de desenvolvimento com IA

- **28/12/2026** — Análise do curso concluída com quadros seletivos compartilhados entre os agentes e sem transcrição utilizável. O Studio listou o mapa em Edit e nove scripts integrados coincidiram com os arquivos em `src/`. A etapa foi documental, sem novos playtests.
- **Análise Multidisciplinar V1** — Nove pareceres por disciplina, com análises anteriores reaproveitadas para Helena e Gabriel e agentes substitutos nas demais disciplinas, incluindo a auditoria. Os quadros adicionais de combate sustentam observações de legibilidade. A escuta continua indisponível. O [plano priorizado](analise-multidisciplinar-v1.md) serviu de referência para a retomada autorizada.

## Checkpoint da Sprint Experimental V0.1

- **28/12/2026** — Sprint interrompida pelo limite de uso. A animação de ataque tem uma alteração local em `src/Combate.luau`, com antecipação, corte e recuperação. Ela passou em `git diff --check` e aguarda integração, teste visual e auditoria. O script de traje do bandido ficou no arquivo temporário local `.sprint-bandido.tmp`, ignorado pelo Git, sem aplicação ao modelo.
- **Studio** — `Ilhas.rbxlx` estava em Edit, em um lugar local. A hierarquia e as contagens inspecionadas da ilha, da costa e do saqueador coincidiram com o XML salvo. O módulo de combate aberto ainda tem a versão anterior da animação. O arquivo do mapa segue sem diff no Git. Ampliação da costa, traje, animação integrada e feedback de golpes seguem pendentes. Nenhum novo playtest foi executado.
- **Retomada** — A animação foi integrada na sprint aprovada. O rascunho do traje segue local.

## Visão de produto

- **28/12/2026** — O proprietário definiu progressão contínua como foco, com XP, níveis, atributos, habilidades, combate, moedas e diamantes, equipamentos, baús, missões, ilhas, navegação, eventos marítimos, persistência e interface completa em PC e mobile. A história complementa o RPG e não exige encerramento. Fórmulas, escolas, quantidade de ilhas, guardiões, regras da economia e desfecho aguardam decisão.
- **Aprovação** — O proprietário aprovou o [GDD](gdd.md) e o roadmap geral em 28/12/2026, condicionando a implementação da persistência à definição prévia de uma estrutura extensível com progressão, atributos, moedas, diamantes, inventário e equipamentos. Fórmulas e balanceamento seguem pendentes. As regras de orquestração e revisão de produto ficam em [AGENTS.md](../AGENTS.md).
