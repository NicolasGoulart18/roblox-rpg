# Vincular a ilha do Studio

1. Encerre o modo de teste e volte à edição. Verifique se o trabalho está no mapa correto.
2. Na primeira vez, use **Arquivo → Salvar como arquivo** e escolha o formato XML de lugar do Roblox. Grave na pasta deste documento com o nome exato **Ilhas.rbxlx**. Preserve o original. Se o arquivo de destino já existir, compare as versões antes de fazer qualquer troca.
3. Confirme que o arquivo existe no disco e que o Studio está editando a cópia local. Pelo MCP, use list_roblox_studios para selecionar a instância certa. Confira nome e conteúdo. Se houver ambiguidade, não grave.
4. Antes de mudar a ilha, registre a versão inicial com a autorização do proprietário. Confira a presença de dados privados, scripts desconhecidos e conteúdo que não possa ser distribuído publicamente. O repositório é público.
5. Para cada atualização, trabalhe no modo Edit. Teste no modo Play, confira a saída e pare o teste. Grave a cópia local pelo save_place do MCP. Confirme que o arquivo mudou no Git e use o fluxo do AGENTS.md. Uma mudança só no modo Play pode desaparecer ao parar o teste.

## Integração dos módulos

O mapa local guarda a cena. Os arquivos de src guardam a lógica. Não há sincronização automática com o Studio. Crie ModuleScripts em ServerScriptService/RPG a partir dos fontes de src e confira o conteúdo após a cópia. Mantenha o mesmo nome sem a extensão. Ao mudar um módulo integrado, confirme que a cópia no Studio e o arquivo fonte coincidem, salve o mapa e inclua os dois no mesmo commit.

`src/Vigilia.server.luau` fica como Script em ServerScriptService/RPG. Os arquivos `*.client.luau` ficam como LocalScripts em StarterPlayer/StarterPlayerScripts. A ronda usa o perfil de XP de Travessias e o catálogo de Equipamentos. O saqueador comum da missão tem sua própria recompensa de participação, e a vitória do chefe continua planejada.

## Primeiro teste jogável

1. Nasça, chegue ao posto de ronda e fale com a vigia usando **E** ou o botão de conversa.
2. Siga as pedras a oeste. Ataque com **R**, defenda com **F** e esquive com **Q**, ou use os botões. O saqueador avisa antes de golpear. Após a derrota, o objetivo deve pedir o retorno com 10 XP e 5 moedas.
3. Volte à vigia e converse duas vezes. O total deve permanecer em 55 XP e 20 moedas, com uma única peça na mochila.
4. Abra a mochila com **B** ou pelo botão. Equipe e retire as botas. A Defesa deve passar de 0 a 4 e voltar a 0. A aparência acompanha a troca.
5. Equipe novamente e renasça na mesma sessão. Confira se o progresso e as botas voltam. Revise os consoles do cliente e do servidor. A sessão de teste ainda usa perfil em memória.
6. Após entregar a ronda, derrote outro saqueador na costa ou no acampamento além das ruínas. Três ataques com cerca de 0,75 s de intervalo encadeiam Talho, Revés e Martelo. A patrulha experimental concede 45 XP.
7. No nível 2, abra Evoluir ou pressione **T** e invista em Vitalidade. Confira a vida máxima de 108. Abra Habilidades com **H** ou pela aba. Aprenda Fio afiado, verifique a liberação de Precisão e teste o aumento de dano. Use os botões de zoom e arraste a árvore no celular.

`src/Catalogo.luau` fica em ReplicatedStorage. Os módulos Evolucao e Trajes ficam no RPG do servidor. Evolucao.client fica em StarterPlayerScripts.
