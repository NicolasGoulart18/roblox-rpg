# Estado atual do RPG

Atualizado em 28/12/2026. As Ilhas do Sino Partido é um RPG medieval original de progressão contínua e mundo expansível para PC e celular. A Ponta da Vigília é a primeira ilha. A visão de referência e os pilares aprovados estão no [GDD](gdd.md).

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A Ponta da Vigília mantém a praia, o farol e os dois acessos ao cais. A vigia fica junto ao posto de ronda. As pedras levam à costa oeste, onde está o saqueador, fora da área de nascimento. A Ilha Tropical original está preservada no histórico Git.
- **Ciclo jogável** — A ronda do cais concede 55 XP, 20 moedas e botas de couro pela derrota e pela primeira entrega. A mochila mostra, equipa e retira as botas. A peça aparece no personagem e soma 4 de Defesa. Ataque, guarda, esquiva, fôlego, participação, recompensa e equipamento são validados no servidor. As regras estão em `src/` e as versões executadas no Studio estão no mapa.
- **Testes confirmados** — Ciclo completo em PC e Galaxy A06 emulado na horizontal. Repetir a entrega manteve 55 XP e 20 moedas. Testes confirmaram equipar e retirar, Defesa 0 → 4, dano de 18 → 14 e conservação do progresso e das botas no renascimento da mesma sessão. A guarda reduziu dano e a esquiva evitou um golpe. Os consoles do cliente e do servidor ficaram sem erros ou avisos nos percursos finais. As regras passaram nos testes de missão, travessias, equipamentos e técnicas.
- **Pendente** — Testar em celular físico e com vários jogadores simultâneos. O perfil existe em memória, por sessão. Gravação em DataStore, reconexão e concorrência entre servidores ainda não foram implementadas nem testadas.
- **Próxima etapa** — Aguardar a aprovação do plano da Análise Multidisciplinar V1. A implementação permanece suspensa. O mapa segue sem publicação no Roblox.

## Infraestrutura de agentes

- **Identidade** — Flávia é a principal no Habblaud. Os nove especialistas usam Leonardo, Arthur, Helena, Rafael, Luna, Gabriel, Sofia, Miguel e Victor, conforme [operação dos agentes](agentes-codex.md). Arquivos e identificadores foram renomeados. Confirmar a descoberta em nova sessão e a exibição dos nomes no Habblaud. O código local distingue papel e nome visual persistido por sessão.

- **28/12/2026** — Nove especialistas definidos para o Codex CLI 0.180.0. O orquestrador integra, pede auditoria independente e mantém até três subagentes simultâneos. Consulte [a operação dos agentes](agentes-codex.md) para responsabilidades e teste de retomada.
- **Verificado** — Nove perfis expostos na sessão do Codex. TOML e lista de exclusão do Git validados. O `Victor` concluiu uma revisão independente em leitura. Os perfis `Gabriel` e `Helena` foram usados na análise do curso.
- **Pendente** — Validar a descoberta e execução de um papel personalizado no CLI após login e confiança no checkout. A disponibilidade de modelos e MCPs no CLI deve ser conferida na sessão de uso.

## Referência de desenvolvimento com IA

- **28/12/2026** — Análise do curso concluída com quadros seletivos compartilhados entre os agentes e sem transcrição utilizável. O Studio listou o mapa em Edit e nove scripts integrados coincidiram com os arquivos em `src/`. A etapa foi documental, sem novos playtests.
- **Análise Multidisciplinar V1** — Nove pareceres por disciplina, com análises anteriores reaproveitadas para Helena e Gabriel e agentes substitutos nas demais disciplinas, incluindo a auditoria. Os quadros adicionais de combate sustentam observações de legibilidade. A escuta continua indisponível. Aguardamos aprovação do [plano priorizado](analise-multidisciplinar-v1.md).

## Checkpoint da Sprint Experimental V0.1

- **28/12/2026** — Sprint interrompida pelo limite de uso. A animação de ataque tem uma alteração local em `src/Combate.luau`, com antecipação, corte e recuperação. Ela passou em `git diff --check` e aguarda integração, teste visual e auditoria. O script de traje do bandido ficou no arquivo temporário local `.sprint-bandido.tmp`, ignorado pelo Git, sem aplicação ao modelo.
- **Studio** — `Ilhas.rbxlx` estava em Edit, em um lugar local. A hierarquia e as contagens inspecionadas da ilha, da costa e do saqueador coincidiram com o XML salvo. O módulo de combate aberto ainda tem a versão anterior da animação. O arquivo do mapa segue sem diff no Git. Ampliação da costa, traje, animação integrada e feedback de golpes seguem pendentes. Nenhum novo playtest foi executado.
- **Retomada** — O diff da animação e o rascunho do traje foram preservados durante a análise multidisciplinar. A sprint permanece suspensa até aprovação de escopo.

## Visão de produto

- **28/12/2026** — O proprietário definiu progressão contínua como foco, com XP, níveis, atributos, habilidades, combate, moedas e diamantes, equipamentos, baús, missões, ilhas, navegação, eventos marítimos, persistência e interface completa em PC e mobile. A história complementa o RPG e não exige encerramento. Fórmulas, escolas, quantidade de ilhas, guardiões, regras da economia e desfecho aguardam decisão.
- **Aprovação** — O proprietário aprovou o [GDD](gdd.md) e o roadmap geral em 28/12/2026, condicionando a implementação da persistência à definição prévia de uma estrutura extensível com progressão, atributos, moedas, diamantes, inventário e equipamentos. Fórmulas e balanceamento seguem pendentes. As regras de orquestração e revisão de produto ficam em [AGENTS.md](../AGENTS.md).
