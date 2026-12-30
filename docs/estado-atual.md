# Estado atual do RPG

## Alpha · etapa 02 aprovada com pendência técnica

- A etapa 01 está em master no commit `48491635f1be8a7118c5c8d047da1c59ac944e64`, confirmado no GitHub. O branch local atual é `etapa/02-sync`.
- A primeira prova em diretório iniciado por ponto exportou o módulo, mas a edição externa não chegou ao Studio. O vínculo ficou pausado depois de reabrir e a resolução de divergência foi cancelada.
- No reteste, a pasta limpa `sync-prova.tmp` aceitou o vínculo e criou `ProvaAlpha02/Marcador.luau`. Uma gravação em UTF-8 sem BOM mudou o retorno de 101 para 202 no disco e no Studio. Depois de salvar e reabrir a cópia, o valor continuou em 202. Uma segunda edição no disco restaurou 101 e o Studio recebeu a alteração sem reconfigurar o vínculo. A causa isolada da primeira falha não foi determinada.
- Os três grupos reais exportaram 17 fontes para `src/shared/ReplicatedStorage`, `src/server/RPG` e `src/client/StarterPlayerScripts`. Uma edição reversível no disco chegou ao Studio em cada grupo. Os fontes originais conferiram e foram arquivados localmente. Dois testes tiveram seus caminhos ajustados. O mapa salvo tem o mesmo hash da cópia anterior ao vínculo, incluindo a câmera do proprietário.
- A atualização automática dos vínculos após reabrir o mapa ficou como pendência técnica. O proprietário aprovou a reorganização e os testes e autorizou a integração temporária dos fontes pelo MCP. [Mapeamento e procedimento](../game/README.md#script-sync-na-alpha).
- Em Play, o combo registrou 18, 19 e 25 de dano. A ronda pagou 55 XP e 20 moedas uma vez. As botas equipadas deram 4 de Defesa. A patrulha levou a 100 XP e ao nível 2. Vitalidade elevou a vida máxima a 108 e a árvore desbloqueou Fio afiado. A etapa 03 continua em espera.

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
