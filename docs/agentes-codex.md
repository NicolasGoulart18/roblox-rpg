# Agentes da Alpha

Flávia é a construtora e agente principal. Ela trabalha sozinha por padrão e integra as entregas. A configuração do repositório em `.codex/config.toml` permite um subagente simultâneo.

| Perfil | Responsabilidade |
| --- | --- |
| `Mundo_UI` | Terrain, modelos, iluminação e interface para teclado e toque |
| `Revisor` | Revisão somente leitura de remotes, dano, recompensas, inventário e persistência, com até cinco achados concretos |

Na prioridade atual (etapas 04 e 05), Flávia coordena apenas estrutura, ambientação e qualidade artística. Mundo_UI pode ajudar por lote de região quando necessário; não criar ou chamar agentes de classes, combate ou UI para ampliar o escopo. Classes e personalização são decisões posteriores ao aceite do mapa. Preservar trabalho local e consultar apenas o contexto relevante para reduzir cota.

O [plano Alpha](PLANO-ALPHA-EXECUCAO.md) define quando delegar e quando a revisão é obrigatória. A instrução de leitura do Revisor orienta o trabalho. Para impor a restrição tecnicamente, use uma sessão com acesso somente leitura.

Os perfis anteriores podem ser recuperados em `.codex/agents/` a partir da tag `v0.3-antes-do-plano` ou do backup privado da etapa 00. Consulte o [checkpoint](estado-atual.md) para saber o que foi verificado nesta sessão.
