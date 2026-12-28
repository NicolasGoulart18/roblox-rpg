# Estado atual do RPG

Atualizado em 28/12/2026. As Ilhas do Sino Partido é um RPG medieval original de progressão contínua e mundo expansível para PC e celular. A Ponta da Vigília é a primeira ilha. A visão de referência e os pilares aprovados estão no [GDD](gdd.md).

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A Ponta da Vigília mantém a praia, o farol e os dois acessos ao cais. A vigia fica junto ao posto de ronda. As pedras levam à costa oeste, onde está o saqueador, fora da área de nascimento. A Ilha Tropical original está preservada no histórico Git.
- **Ciclo jogável** — A ronda do cais concede 55 XP, 20 moedas e botas de couro pela derrota e pela primeira entrega. A mochila mostra, equipa e retira as botas. A peça aparece no personagem e soma 4 de Defesa. Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. As regras estão em `src/` e as versões executadas no Studio estão no mapa.
- **Testes confirmados** — Ciclo completo em PC e Galaxy A06 emulado na horizontal. Repetir a entrega manteve 55 XP e 20 moedas. Testes confirmaram equipar e retirar, Defesa 0 → 4, dano de 18 → 14 e conservação do progresso e das botas no renascimento da mesma sessão. A guarda reduziu dano e a esquiva evitou um golpe. Os consoles do cliente e do servidor ficaram sem erros ou avisos nos percursos finais. As regras passaram nos testes de missão, travessias, equipamentos e técnicas.
- **Pendente** — Testar em celular físico e com vários jogadores simultâneos. O perfil existe em memória, por sessão. Gravação em DataStore, reconexão e concorrência entre servidores ainda não foram implementadas nem testadas.
- **Próxima etapa proposta** — Aguardar a validação do GDD consolidado e do roadmap. A implementação permanece suspensa. O mapa segue sem publicação no Roblox.

## Infraestrutura de agentes

- **28/12/2026** — Nove especialistas definidos para o Codex CLI 0.180.0. O orquestrador integra, pede auditoria independente e mantém até três subagentes simultâneos. Consulte [a operação dos agentes](agentes-codex.md) para responsabilidades e teste de retomada.
- **Verificado** — Nove perfis expostos na sessão do Codex. TOML e lista de exclusão do Git validados. O `auditor` concluiu uma revisão independente em leitura. Os perfis `developer` e `game_designer` foram usados na análise do curso.
- **Pendente** — Validar a descoberta e execução de um papel personalizado no CLI após login e confiança no checkout. A disponibilidade de modelos e MCPs no CLI deve ser conferida na sessão de uso.

## Referência de desenvolvimento com IA

- **28/12/2026** — Análise do curso concluída com quadros seletivos compartilhados entre os agentes e sem transcrição utilizável. O Studio listou o mapa em Edit e nove scripts integrados coincidiram com os arquivos em `src/`. A etapa foi documental, sem novos playtests.
- **Decisão pendente** — Validar o GDD consolidado e seu novo roadmap. As prioridades antigas da [análise do curso](analise-curso-roblox-ia.md) são histórico e propostas, sujeitas ao GDD e à aprovação do proprietário.

## Visão de produto

- **28/12/2026** — O proprietário definiu progressão contínua como foco, com XP, níveis, atributos, habilidades, combate, moedas e diamantes, equipamentos, baús, missões, ilhas, navegação, eventos marítimos, persistência e interface completa em PC e mobile. A história complementa o RPG e não exige encerramento. Fórmulas, escolas, quantidade de ilhas, guardiões, regras da economia e desfecho aguardam decisão.
- **Documentação** — [GDD](gdd.md) centraliza requisitos, estado atual, propostas e decisões pendentes. As regras de orquestração e revisão de produto ficam em [AGENTS.md](../AGENTS.md). O roadmap depende de aprovação antes da execução.
