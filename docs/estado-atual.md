# Estado atual do RPG

## Alpha · etapa 01 aprovada

- Branch local `etapa/01-bugs`. O HUD próprio mantém a barra de vida. O cliente desativa somente o módulo Health do Roblox. Cavaleiro, Comerciante e Habitante agora têm nomes de exibição próprios. A Vigia do cais manteve o nome e a missão.
- Em Play no PC, o jogador permaneceu com a mesma vida perto da vigia. A ronda e a conversa repetida deixaram o saldo em 55 XP e 20 moedas. As botas deram 4 de Defesa e voltaram no renascimento junto da espada. A patrulha levou ao nível 2. Stats concedeu 108 de vida máxima com Vitalidade e a árvore desbloqueou Fio afiado. A Guarda respondeu à tecla F.
- No servidor de teste do Studio, dois clientes foram observados. O primeiro concluiu a ronda e recebeu 55 XP e 20 moedas. O segundo, sem participação, permaneceu sem recompensa, com missão disponível e vida 100.
- Com toque virtual no Galaxy A06 emulado, Evolução e Mochila abriram. O teste em celular físico está pendente. O arquivo local foi salvo em Edit e o fonte do HUD conferiu com o XML.
- O proprietário aprovou a etapa 01, autorizou a integração em master e pediu a execução da etapa 02 com aceite separado.

## Alpha · etapa 00

- O [plano Alpha](PLANO-ALPHA-EXECUCAO.md) rege a execução. O [GDD](gdd.md) continua como referência de produto.
- A tag local `v0.3-antes-do-plano` aponta para `ca3c8ece028fd96c90b9915b6900007d6c733ae0`. A cópia privada da etapa 00 inclui o histórico, o mapa, os nove perfis anteriores, as evidências e os arquivos de trabalho ignorados. O backup foi verificado por hashes de arquivos selecionados e `git fsck`.
- Flávia continua como principal. O projeto limita a execução a um subagente simultâneo. Uma nova sessão efêmera do Codex CLI detectou Mundo_UI e Revisor sem abrir subagentes.
- O MCP confirmou `game/Ilhas.rbxlx` local em Edit e informou que o mapa já estava salvo. O hash do arquivo conferiu com o backup. Nenhum arquivo de gameplay mudou na etapa 00.
- A integração da etapa 00 em master e a tag da V0.3 foram confirmadas no GitHub. Commit `f6ee5a3`.

## Base jogável preservada

- A V0.3 tem missão e patrulha, sete atributos, doze habilidades, cinco categorias de equipamento, combo, riposta e rolamento. O perfil ainda é por sessão.
- Os 13 modelos do Quaternius aparecem em Play via Acervo, AcervoVila e Cenario.client. Os interiores da vila foram percorridos em Play. Créditos em [assets da V0.3](assets-v03.md).
- O checkpoint da V0.3 registrou missão, equipamento, progressão e toque virtual no Galaxy A06. Aparelho físico e multiplayer permanecem pendentes. As evidências estão em `.evidencias-v03.tmp/`.
- Para consultar a memória anterior completa, abra `docs/estado-atual.md` na tag `v0.3-antes-do-plano`.
