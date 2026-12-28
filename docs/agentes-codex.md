# Operação dos agentes no Codex

Os perfis em `.codex/agents/` são descobertos pelo Codex em um projeto confiável. O `AGENTS.md` concentra as regras da equipe e `.codex/config.toml` limita a três os subagentes simultâneos. O orquestrador integra as entregas. Os papéis herdam as permissões da sessão. A instrução de leitura do auditor orienta seu trabalho. Para impor leitura em um teste dedicado, selecione o sandbox `read-only` na sessão principal.

As regras comuns de consulta e alinhamento ao [GDD](gdd.md) estão em [AGENTS.md](../AGENTS.md). Cada perfil segue essas regras além das responsabilidades abaixo.

Flávia continua como agente principal no Habblaud. Os nove perfis foram renomeados em seus arquivos e no campo `name`, preservando responsabilidades, herança de modelo, permissões e limite de concorrência. Use o nome próprio exato ao selecionar o perfil.

| Perfil | Especialidade | Recursos a conferir na sessão |
| --- | --- | --- |
| `Leonardo` | Personagens, criaturas, armas e objetos 3D | Studio para integração e rig, skill de animação e leitura visual, ferramenta 3D autorizada |
| `Arthur` | Arquitetura, terrenos, ilhas e ambientação | Skills de construção de mundo, rotas e leitura visual, Studio para edição e percurso |
| `Helena` | Mecânicas, progressão, economia e balanceamento | GDD, propostas em `docs/jogo.md`, skills de sistemas, progressão e economia |
| `Rafael` | Movimentação, combate, rigs e animações | Skills de animação e combate, Studio para reprodução |
| `Luna` | Efeitos, partículas e iluminação | Skills de leitura visual e desempenho, Studio para inspeção |
| `Gabriel` | Luau, sistemas, integração e desempenho | Skills de Luau e arquitetura, terminal para testes, Studio para integração |
| `Sofia` | Interfaces, acessibilidade, PC e celular | Skills de UI e playtest, Studio para teste de controles e telas |
| `Miguel` | Efeitos sonoros, ambientação e áudio original | Skill do Sound e ferramenta de áudio, Studio para teste de mixagem |
| `Victor` | Segurança, qualidade, testes e regressões | Skills de auditoria, testes e segurança, Git para revisar o diff |

As skills do RPG foram conferidas em `.agents/skills/`. O terminal do projeto oferece Git e Python. Nesta sessão foram identificadas ferramentas para Roblox Studio, Sound e geração 3D do Runway. Não houve validação de acesso a uma instância do Studio, geração de assets ou uso de contas de terceiros. No CLI local, `codex mcp list` não encontrou servidores configurados. Confira a disponibilidade na sessão que executará a tarefa. Nenhuma dependência foi instalada.

Os perfis herdam o modelo da sessão por padrão. A política de seleção entre Sol e Astra está no `AGENTS.md`. A disponibilidade de ambos no CLI depende da conta e do provedor e ainda precisa ser conferida após o login.

## Validação e retomada

- A migração de identidade corresponde a modeling → Leonardo, world_builder → Arthur, game_designer → Helena, animator → Rafael, vfx → Luna, developer → Gabriel, ui_ux → Sofia, audio → Miguel e auditor → Victor. Cada nome substitui o perfil anterior.
- A inspeção do código local do Habblaud confirmou que o papel recebido do Codex e o nome visual são campos separados, e que nomes visuais persistem por sessão/subagente. A exibição do nome próprio no personagem precisa de confirmação em uma nova execução. Nesta sessão, a tentativa de delegar a Victor falhou tanto pelo identificador anterior quanto pelo novo. O carregamento dos perfis renomeados exige nova validação de sessão. A identidade visual de Flávia permanece a referência solicitada pelo proprietário.

- A referência oficial e o esquema da versão instalada, 0.180.0, confirmam o formato e o limite. O parser TOML aceitou os nove perfis e a configuração. O Git confirmou a lista seletiva de arquivos compartilhados em `.codex/`. A delegação independente de revisão funcionou na sessão que implementou a infraestrutura.
- O teste pelo CLI local terminou com o checkout sem confiança e sem login. A descoberta e a execução dos papéis personalizados no CLI ainda precisam ser verificadas. Após autenticar com `codex login` e marcar o checkout como confiável, abra uma sessão nova na raiz. Rode o teste abaixo. Confirme nos eventos que `Victor` foi iniciado, concluiu e devolveu o resultado ao principal. Em uma sessão interativa, use `/subagents` para inspecionar a execução. Registre o resultado em `docs/estado-atual.md`.

```powershell
codex -a never exec --strict-config --ephemeral --subagents --sandbox read-only --json "Delegue ao perfil personalizado Victor uma revisão apenas da finalidade de docs/estado-atual.md. Aguarde a resposta e informe qual perfil executou a revisão."
```

A cada marco, atualize [o estado do RPG](estado-atual.md) com decisões, testes observados, bloqueios, pendências e próximo passo. Use [o registro de aplicações](aplicacoes.md) e o histórico Git para recuperar os commits. Vincule o hash de uma alteração em registros posteriores, quando for necessário.

- [Agentes personalizados e controles de execução](https://learn.chatgpt.com/docs/agent-configuration/subagents#custom-agents)
- [Esquema oficial do Codex CLI 0.180.0](https://github.com/openai/codex/blob/rust-v0.180.0/codex-rs/core/config.schema.json)
