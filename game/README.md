# Vincular a ilha do Studio

1. Encerre o modo de teste e volte à edição. Verifique se o trabalho está no mapa correto.
2. Na primeira vez, use **Arquivo → Salvar como arquivo** e escolha o formato XML de lugar do Roblox. Grave na pasta deste documento com o nome exato **Ilhas.rbxlx**. Preserve o original. Se o arquivo de destino já existir, compare as versões antes de fazer qualquer troca.
3. Confirme que o arquivo existe no disco e que o Studio está editando a cópia local. Pelo MCP, use list_roblox_studios para selecionar a instância certa. Confira nome e conteúdo. Se houver ambiguidade, não grave.
4. Antes de mudar a ilha, registre a versão inicial com a autorização do proprietário. Confira a presença de dados privados, scripts desconhecidos e conteúdo que não possa ser distribuído publicamente. O repositório é público.
5. Para cada atualização, trabalhe no modo Edit. Teste no modo Play, confira a saída e pare o teste. Grave a cópia local pelo save_place do MCP. Confirme que o arquivo mudou no Git e use o fluxo do AGENTS.md. Uma mudança só no modo Play pode desaparecer ao parar o teste.

## Integração dos módulos

O mapa local guarda a cena. Os arquivos de src guardam a lógica. Não há sincronização automática com o Studio. Crie ModuleScripts em ServerScriptService/RPG a partir dos fontes de src e confira o conteúdo após a cópia. Mantenha o mesmo nome sem a extensão. Ao mudar um módulo integrado, confirme que a cópia no Studio e o arquivo fonte coincidem, salve o mapa e inclua os dois no mesmo commit.

O controlador do servidor deve confirmar a derrota e a participação antes de chamar Travessias.concluir. Se a vitória for nova, use Equipamentos.premio e persista vitória e item juntos no mesmo perfil, com repetição segura. Calcule a janela de aparo, a distância, o fôlego e o tempo no servidor. Tecnicas.usar devolve o dano e parâmetros de efeito. A aplicação de dano, o efeito de área e a lentidão ainda precisam de um controlador.

## Primeiro teste jogável

- Nascer em solo firme, ver o farol e chegar ao cais por duas rotas.
- Escolher espada, arco ou cajado e receber a arma correta. Verificar atalhos de teclado e toque.
- Defender e acertar uma riposta. Tentar repetir sem fôlego e fora do alcance.
- Derrotar o Vigia e receber o prêmio uma vez. Voltar ao cais, embarcar e chegar à segunda ilha.
- Conferir saída do cliente e do servidor. Não considerar a persistência pronta sem sair e voltar em um ambiente de teste.
