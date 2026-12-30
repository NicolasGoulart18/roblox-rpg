# Estado atual do RPG

## Alpha · etapa 04 · Gate A em avaliação

- A etapa 03 recebeu aceite técnico como base intermediária em `70e0811`, integrada em master e confirmada no GitHub. A direção artística definitiva está na etapa 05 do [plano](PLANO-ALPHA-EXECUCAO.md).
- Branch `etapa/04-graybox`, arquivo `game/Ilhas-graybox.rbxlx`. Só a cópia usa início provisório e volumes cinza. O cenário anterior e os NPCs ficam em ServerStorage. Os 15 fontes conferem com a base e os scripts executáveis de gameplay ficam desativados no Gate A.
- Amostragem por raycast em malha de 4 studs no terreno principal, incluindo as duas margens e excluindo ilhotas distantes. Extensão aproximada de 612 × 612 studs e 288 mil studs² secos. Centros X/Z do porto (0, 227), vila (0, 93), bosque (−192, 40), ruínas (−173, −126), farol (208, 0) e acampamento (10, −204). As reservas seguem as dimensões do plano e estão nos atributos dos modelos em Workspace/Gate A.
- Play no Studio a 16 studs/s, via Humanoid:MoveTo. Início → vila 10,2 s, vila → bosque 13,0 s, bosque → ruínas 11,6 s, ruínas → acampamento 13,8 s, acampamento → farol 18,6 s, farol → vila 14,7 s, vila → bifurcação norte 16,8 s. As duas pontes foram percorridas. Capturas locais em `.evidencias-alpha04.tmp`.
- Aguarda percurso do proprietário e aprovação de forma, distâncias e relevo. Só então executar Gate B na cópia, reposicionar spawn, NPCs e zonas, reativar sistemas e validar a ronda. O aceite da promoção do mapa é separado. Candidatos de arte estão na [triagem](assets-v03.md), com testes de importação e desempenho pendentes.

## Alpha · etapa 03 · base intermediária aprovada

- O proprietário solicitou o refinamento do mapa oficial antes do graybox. Em `etapa/03-arte`, a base recuperável é `4d777b1`. O Studio confirmou `game/Ilhas.rbxlx` salvo e em Edit. A cópia experimental ficou fora do trabalho.
- Substituímos as copas esféricas por 29 árvores da mata, abrimos a clareira, ajustamos a vegetação ao solo e trabalhamos a orla, a luz, o farol, as fachadas, a doca e o acampamento. Conferimos os apoios das 29 árvores novas e dos 22 recipientes existentes. O histórico de integração abaixo registra as contagens anteriores à reformulação.
- Em Play, nove pontos de caminhada, três entradas e a ronda passaram. Foram observados 55 XP, 20 moedas, botas equipadas, patrulha até 100 XP, nível 2, 108 de vida e Fio afiado com +3 de dano. A luz da fogueira variou. Os 14 scripts anteriores conferem com a base. O único acréscimo foi LumeDaVigilia, com fonte conferido.
- Comparações locais em `.evidencias-alpha03.tmp/` com sufixos Antes e Final para Farol, Bosque, Doca, Rua e Costa, além de FogoPlay. Pendem avaliação visual do proprietário, desempenho em aparelho físico e verificação em outra conta. A etapa 04 depende do aceite.

### Integração inicial

- Branch local `etapa/03-arte`. A etapa 02 foi integrada a master e confirmada no GitHub em `9380a6f08ca3f78ab0343fd9112c15ff907be41b`. O Script Sync automático segue como pendência técnica. A integração de fontes continua pelo MCP.
- O 3D Importer integrou os 13 modelos identificados nos [créditos](assets-v03.md). São 113 instâncias no cenário, com 272 MeshParts e 29 IDs de malha reutilizados. Os protótipos ficam em `ServerStorage/Kit`. A geometria visual usa colisão desativada. Colisões, posições e rotações originais continuam nos marcadores.
- Na cópia de prova, as 29 malhas carregaram em Edit e Play após salvar e reabrir. Após retirar Cenario, Acervo e AcervoVila, a ronda voltou a conceder 55 XP e 20 moedas. A caminhada do porto até a vila passou pelos sete pontos de controle. As capturas de Edit e Play usam o mesmo ângulo.
- O XML confirmou somente a adição do kit e das instâncias, a retirada dos três scripts de cenário e a remoção de 113 tags de geração. Câmera, fontes restantes e propriedades físicas conferiram com a etapa 02. `game/Ilhas.rbxlx` foi reaberto no Studio, com as 29 malhas carregadas em Edit e Play. O Studio ficou em Edit. A cópia anterior fica no backup local ignorado `.alpha03-antes-promocao.rbxlx` e no histórico da etapa 02. As capturas locais estão em `.evidencias-alpha03.tmp/`.
- O teste de acesso às malhas cobriu o Studio local. A validação em outra conta, o desempenho em celular físico e a publicação ficam fora dos resultados desta etapa. Próximo passo após aceite do proprietário é a etapa 04, em cópia separada.

## Alpha · etapa 02 aprovada com pendência técnica

- A etapa 01 foi integrada a master em `48491635f1be8a7118c5c8d047da1c59ac944e64`, confirmado no GitHub. A etapa 02 usou o branch `etapa/02-sync`.
- A primeira prova em diretório iniciado por ponto exportou o módulo, mas a edição externa não chegou ao Studio. O vínculo ficou pausado depois de reabrir e a resolução de divergência foi cancelada.
- No reteste, a pasta limpa `sync-prova.tmp` aceitou o vínculo e criou `ProvaAlpha02/Marcador.luau`. Uma gravação em UTF-8 sem BOM mudou o retorno de 101 para 202 no disco e no Studio. Depois de salvar e reabrir a cópia, o valor continuou em 202. Uma segunda edição no disco restaurou 101 e o Studio recebeu a alteração sem reconfigurar o vínculo. A causa isolada da primeira falha não foi determinada.
- Os três grupos reais exportaram 17 fontes para `src/shared/ReplicatedStorage`, `src/server/RPG` e `src/client/StarterPlayerScripts`. Uma edição reversível no disco chegou ao Studio em cada grupo. Os fontes originais conferiram e foram arquivados localmente. Dois testes tiveram seus caminhos ajustados. O mapa salvo tem o mesmo hash da cópia anterior ao vínculo, incluindo a câmera do proprietário.
- A atualização automática dos vínculos após reabrir o mapa ficou como pendência técnica. O proprietário aprovou a reorganização e os testes e autorizou a integração temporária dos fontes pelo MCP. [Mapeamento e procedimento](../game/README.md#script-sync-na-alpha).
- Em Play, o combo registrou 18, 19 e 25 de dano. A ronda pagou 55 XP e 20 moedas uma vez. As botas equipadas deram 4 de Defesa. A patrulha levou a 100 XP e ao nível 2. Vitalidade elevou a vida máxima a 108 e a árvore desbloqueou Fio afiado.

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
- Na V0.3, os 13 modelos do Quaternius apareciam em Play via Acervo, AcervoVila e Cenario.client. Os interiores da vila foram percorridos em Play. Créditos em [assets da V0.3](assets-v03.md).
- O checkpoint da V0.3 registrou missão, equipamento, progressão e toque virtual no Galaxy A06. Aparelho físico e multiplayer permanecem pendentes. As evidências estão em `.evidencias-v03.tmp/`.
- Para consultar a memória anterior completa, abra `docs/estado-atual.md` na tag `v0.3-antes-do-plano`.
