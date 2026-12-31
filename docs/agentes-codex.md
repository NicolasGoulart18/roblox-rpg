# Agentes da Alpha

Flávia (Codex) e Sabrina (Claude Code) são orquestradoras e se revezam, conforme o [AGENTS.md](../AGENTS.md). Os perfis abaixo pertencem ao Codex. Sabrina usa os mesmos papéis em subagentes próprios, quando necessário, sem chamar o Codex. Na vez dela, Flávia trabalha sozinha por padrão e integra as entregas. A configuração do repositório em `.codex/config.toml` permite um subagente simultâneo.

| Perfil | Responsabilidade |
| --- | --- |
| `Mundo_UI` | Terrain, modelos, iluminação e interface para teclado e toque |
| `Revisor` | Revisão somente leitura de remotes, dano, recompensas, inventário e persistência, com até cinco achados concretos |

Na prioridade atual (etapas 04 e 05), Flávia coordena apenas estrutura, ambientação e qualidade artística. Mundo_UI pode ajudar por lote de região quando necessário; não criar ou chamar agentes de classes, combate ou UI para ampliar o escopo. Classes e personalização são decisões posteriores ao aceite do mapa. Preservar trabalho local e consultar apenas o contexto relevante para reduzir cota. Na revisão artística atual, consultar as três referências do GDD e o gate da prova arquitetônica em 05-porto-vila; avaliar Blender/malhas quando necessário, sem replicar assets ou telas do Ascendia. Não abrir subagentes neste lote salvo nova autorização; não manter dois agentes principais editando o mesmo mapa. Após aceite do mapa, consultar 05-C para planejar classes, onboarding, UI e animações antes de qualquer implementação.

O [plano Alpha](PLANO-ALPHA-EXECUCAO.md) define quando delegar e quando a revisão é obrigatória. A instrução de leitura do Revisor orienta o trabalho. Para impor a restrição tecnicamente, use uma sessão com acesso somente leitura.

Os perfis anteriores podem ser recuperados em `.codex/agents/` a partir da tag `v0.3-antes-do-plano` ou do backup privado da etapa 00. Consulte o [checkpoint](estado-atual.md) para saber o que foi verificado nesta sessão.
