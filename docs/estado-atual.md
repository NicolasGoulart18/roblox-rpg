# Estado atual do RPG

Atualizado em 28/12/2026. A Ponta da Vigília é a primeira ilha de As Ilhas do Sino Partido, um RPG medieval original para PC e celular.

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A Ponta da Vigília mantém a praia, o farol e os dois acessos ao cais. A vigia fica junto ao posto de ronda. As pedras levam à costa oeste, onde está o saqueador, fora da área de nascimento. A Ilha Tropical original está preservada no histórico Git.
- **Ciclo jogável** — A ronda do cais concede 55 XP, 20 moedas e botas de couro pela derrota e pela primeira entrega. A mochila mostra, equipa e retira as botas. A peça aparece no personagem e soma 4 de Defesa. Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. As regras estão em `src/` e as versões executadas no Studio estão no mapa.
- **Testes confirmados** — Ciclo completo em PC e Galaxy A06 emulado na horizontal. Repetir a entrega manteve 55 XP e 20 moedas. Testes confirmaram equipar e retirar, Defesa 0 → 4, dano de 18 → 14 e conservação do progresso e das botas no renascimento da mesma sessão. A guarda reduziu dano e a esquiva evitou um golpe. Os consoles do cliente e do servidor ficaram sem erros ou avisos nos percursos finais. As regras passaram nos testes de missão, travessias, equipamentos e técnicas.
- **Pendente** — Testar em celular físico e com vários jogadores simultâneos. O perfil existe em memória, por sessão. Gravação em DataStore, reconexão e concorrência entre servidores ainda não foram implementadas nem testadas.
- **Próxima etapa proposta** — Após aprovação, testar a ronda com dois jogadores e implementar a persistência em ambiente privado de teste. O mapa segue sem publicação no Roblox.

## Infraestrutura de agentes

- **28/12/2026** — Nove especialistas definidos para o Codex CLI 0.180.0. O orquestrador integra, pede auditoria independente e mantém até três subagentes simultâneos. Consulte [a operação dos agentes](agentes-codex.md) para responsabilidades e teste de retomada.
- **Verificado** — Nove perfis expostos na sessão do Codex. TOML e lista de exclusão do Git validados. O `auditor` concluiu uma revisão independente em leitura. Os perfis `developer` e `game_designer` foram usados na análise do curso.
- **Pendente** — Validar a descoberta e execução de um papel personalizado no CLI após login e confiança no checkout. A disponibilidade de modelos e MCPs no CLI deve ser conferida na sessão de uso.

## Referência de desenvolvimento com IA

- **28/12/2026** — Análise do curso concluída com quadros seletivos compartilhados entre os agentes e sem transcrição utilizável. O Studio listou o mapa em Edit e nove scripts integrados coincidiram com os arquivos em `src/`. A etapa foi documental, sem novos playtests.
- **Decisão pendente** — Aprovar a linha de base multiplayer e a persistência. Depois, conferir sincronização com o mapa, testar percurso e controles em aparelho real e validar protótipos isolados. O [plano priorizado](analise-curso-roblox-ia.md) registra evidência do vídeo, critérios e dependências.
