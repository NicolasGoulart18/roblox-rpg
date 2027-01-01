# Agentes da Alpha

Flávia (Codex) e Sabrina (Claude Code) são orquestradoras e se revezam, conforme o [AGENTS.md](../AGENTS.md). Os perfis abaixo pertencem ao Codex. Sabrina usa os mesmos papéis em subagentes próprios, quando necessário, sem chamar o Codex. Na vez dela, Flávia trabalha sozinha por padrão e integra as entregas. A configuração do repositório em `.codex/config.toml` permite um subagente simultâneo.

| Perfil | Responsabilidade |
| --- | --- |
| `Mundo_UI` | Terrain, modelos, iluminação e interface para teclado e toque |
| `Revisor` | Revisão somente leitura de remotes, dano, recompensas, inventário e persistência, com até cinco achados concretos |

A prioridade atual é a etapa 10, conteúdo, depois da aprovação do proprietário. Delegar só o que ele pedir ou o que o plano exigir, e preservar o trabalho local.

O [plano Alpha](PLANO-ALPHA-EXECUCAO.md) define quando delegar e quando a revisão é obrigatória. A instrução de leitura do Revisor orienta o trabalho. Para impor a restrição tecnicamente, use uma sessão com acesso somente leitura.

Os perfis anteriores podem ser recuperados em `.codex/agents/` a partir da tag `v0.3-antes-do-plano` ou do backup privado da etapa 00. Consulte o [checkpoint](estado-atual.md) para saber o que foi verificado nesta sessão.
