# Curso de Roblox com IA e aplicações ao RPG

Análise de *How to Make A Roblox Game Using AI (Full Course)*, vídeo local de 35 min 50 s. Os perfis `developer` e `game_designer` da Multi-Agent Architecture V1 receberam as mesmas observações com horários. A comparação técnica e a de design usaram o estado do repositório e uma única amostragem visual compartilhada.

O Video Understanding extraiu quadros seletivos ao longo do curso, com janelas adicionais nas etapas de maior interesse. O MP4 contém vídeo e áudio. FFmpeg/FFprobe e Whisper estavam indisponíveis localmente, a tentativa de obter pacotes para uso temporário falhou e a sessão não recebeu o conteúdo de áudio do conector. A análise se apoia no que aparece na tela. Menções a planos, mensagens do assistente e resultados visíveis têm os limites indicados abaixo.

## O que o curso mostra e como aplicar

| Tempo aproximado | Evidência na tela | Aplicação em As Ilhas do Sino Partido |
| --- | --- | --- |
| 01:20–04:40 | Roblox Studio Assistant, Claude com Opus em projeto local, conexão Studio via MCP, salvamento em arquivo, briefing, `gameplan.md` e conceitos com Higgsfield. | O Codex já tem papéis personalizados, acesso ao Studio e documentos de projeto. Cada tarefa pode partir de um objetivo observável em `docs/jogo.md`, com decisões registradas na memória compartilhada. |
| 05:30–11:20 | Mapa conceitual rotulado, percurso em blocos simples no Play, relato de correção de um vão de três studs, lista de peças para aprovar, kit modular e repetição do método no lobby. | Provar navegação, escala e colisão nas duas rotas da Vigília. Usar o mesmo método na próxima área, com kit original de cantaria, madeira do cais e lanternas âmbar depois que o percurso funcionar. |
| 08:50–13:00 | Bloqueio por pasta de upload, registro `asset_ids.md`, escala e ancoragem na integração. Studio Open Cloud, Creator Store, Blender e ajuste a um boneco R15 aparecem no fluxo. | Quando houver demanda aprovada, catalogar cada asset próprio com origem, tipo, ID e destino. Validar escala, ancoragem e encaixe numa cópia de teste. Conferir R6 e R15 nas peças aplicáveis. |
| 15:50–18:30 | Aprovação de uma variante de HUD antes das demais peças. Arte estática separada de texto, preenchimento e cooldown em código. Lista de animações e plano de testar um golpe em boneco com Blender em modo headless e IK. | Avaliar primeiro um estado da HUD e da mochila atual com teclado e toque. Isolar futuras animações de aviso, golpe e recuperação num boneco para conferir tempo e legibilidade. |
| 20:30–26:13 | Plano e memória alimentam uma lista de integração de configuração, sistemas de servidor, scripts de cliente e playtest. O curso escolhe PC. A demonstração mostra requisitos, possíveis recompensas e equipamento no avatar. | Dividir a integração em mudanças pequenas e testar cada uma. Incluir teclado e toque. Mostrar o objetivo, os +4 de Defesa e a peça equipada com dados do servidor. |
| 30:00–34:02 | Página da experiência, inventário, combate e log de publicação. O console do Studio também mostra erro de tipo de asset em trechos anteriores. Um trecho exibe 10.000 de vida com causa indeterminada. | Revisar console e ativos antes de dar uma etapa por concluída. A demonstração deixa em aberto persistência, concorrência, repetição de recompensas e desempenho móvel. A validação proposta é privada. |

## Estado verificado

- O Studio listou `Ilhas.rbxlx` aberto em Edit, com `persistedToCloud` falso. A comparação estática confirmou que nove scripts integrados coincidem com seus arquivos em `src/` após normalizar as quebras de linha. `Tecnicas.luau` fica em `src/` e está fora da integração jogável. A sincronização com o Studio é manual.
- Na ronda, a derrota elegível e a primeira entrega totalizam 55 XP, 20 moedas e um par de botas. Equipar soma 4 de Defesa. O perfil é criado em memória ao entrar e descartado ao sair. O registro histórico cobre PC, Galaxy A06 emulado na horizontal e renascimento na mesma sessão. O projeto tem quatro testes de regras versionados. Esta etapa fez inspeção estática. Playtest com dois jogadores, celular físico e reconexão persistente seguem pendentes.
- O RPG mantém farol e porto medievais, exploração das ilhas, combate com fôlego e escolhas de técnica e equipamento. As referências do curso servem ao processo de produção. Conceitos, personagens, mapas, interface e recursos visuais do RPG serão próprios.

## Plano para aprovação

| Ordem | Entrega proposta | Impacto · complexidade · viabilidade | Aceite |
| --- | --- | --- | --- |
| P0 | Fixar a linha de base com dois jogadores, antes da persistência | Alto · baixa a média · alta no Studio | Com perfis limpos, testar uma rodada com ambos elegíveis e outra com um contribuinte e um observador. Registrar o crédito por jogador, repetir a entrega e conferir que equipar afeta só o dono. |
| P0 | Persistir o perfil da Vigília no servidor | Muito alto · média a alta · depende de ambiente privado de teste e acesso ao DataStore | Usar um perfil versionado por jogador. Após reconectar antes da entrega, conferir missão pronta para entrega, 10 XP, 5 moedas e nenhuma bota. Após concluir, equipar e reconectar, conferir missão concluída, 55 XP, 20 moedas e um único par equipado mesmo ao repetir a entrega. Verificar gravação, encerramento e concorrência entre servidores. Impedir que uma falha de leitura gere um perfil vazio gravável. |
| P1 | Automatizar a conferência entre `src/` e mapa salvo | Alto · baixa · alta com o XML atual | Detectar divergências nas nove cópias integradas e identificar módulos intencionalmente fora do mapa. Avaliar sincronização completa se a cópia manual continuar causando retrabalho. |
| P1 | Playtest de percurso e controles | Alto · baixa a média · alta no Studio, com celular físico para a medição final | Testar praia e gramado sem dicas externas. Registrar tempo até falar, derrotar e equipar, pedidos de ajuda, mortes e fôlego esgotado. Conferir aviso do golpe, guarda, esquiva, leitura dos +4 de Defesa e toque. Em aparelho real, registrar FPS, memória e tempo de entrada. |
| P2 | Prototipar baú de Madeira e, em uma rodada separada, técnica e peso | Médio a alto · média · depende da persistência validada | No baú, consumo e prêmio no mesmo perfil, repetição com o mesmo resultado e chances exibidas iguais à tabela usada. No combate, medir se a proteção extra compensa o custo de esquivar e se cada técnica abre uma decisão perceptível. |
| P3 | Provar uma travessia curta em blocos simples | Médio · média · viável após fechar o ciclo da Vigília | Validar embarque, piloto e passageiro, recuperação após queda e desembarque. Medir a travessia antes de ampliar o mapa ou produzir um kit maior. |

Proposta de aprovação inicial: os dois itens P0, em mudanças separadas, com resultados registrados antes de expandir o conteúdo. Os itens P1 a P3 poderão ser reordenados com a evidência dessa rodada.

[Estado atual](estado-atual.md) · [Direção do RPG](jogo.md) · [Integração com o Studio](../game/README.md) · [Operação dos agentes](agentes-codex.md)
