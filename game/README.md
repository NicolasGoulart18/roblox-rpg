# Vincular a ilha do Studio

1. Encerre o modo de teste e volte à edição. Verifique se o trabalho está no mapa correto.
2. Na primeira vez, use **Arquivo → Salvar como arquivo** e escolha o formato XML de lugar do Roblox. Grave na pasta deste documento com o nome exato **Ilhas.rbxlx**. Preserve o original. Se o arquivo de destino já existir, compare as versões antes de fazer qualquer troca.
3. Confirme que o arquivo existe no disco e que o Studio está editando a cópia local. Pelo MCP, use list_roblox_studios para selecionar a instância certa. Confira nome e conteúdo. Se houver ambiguidade, não grave.
4. Antes de mudar a ilha, registre a versão inicial com a autorização do proprietário. Confira a presença de dados privados, scripts desconhecidos e conteúdo que não possa ser distribuído publicamente. O repositório é público.
5. Para cada atualização, trabalhe no modo Edit. Teste no modo Play, confira a saída e pare o teste. Grave a cópia local pelo save_place do MCP. Confirme que o arquivo mudou no Git e use o fluxo do AGENTS.md. Uma mudança só no modo Play pode desaparecer ao parar o teste.

## Lugar publicado para teste

Há uma experiência privada na conta do proprietário, só para testar o que depende do Roblox, como o salvamento. O arquivo `Ilhas.rbxlx` continua sendo a versão oficial do mapa.

- **Arquivo local aberto** (GameId 0): cada Play começa do zero, com a loja de memória. É o modo do trabalho diário.
- **Lugar publicado aberto:** o Play guarda o progresso em `PerfisDeTeste`. Fora do Studio, o jogo usa `Perfis`.
- Depois de publicar, o Studio deixa de mostrar o caminho do arquivo no título, e Ctrl+S ou o `save_place` do MCP podem gravar na nuvem. Para atualizar o mapa do projeto, use **Arquivo → Salvar em arquivo** e confira no Git se o arquivo mudou. Testado em 01/01/2027: grava direto em `game/Ilhas.rbxlx`, sem perguntar o caminho, e não atualiza a experiência publicada.
- Na experiência já publicada, **Arquivo → Publicar** atualiza o jogo na hora, sem pedir confirmação. Só use com autorização explícita do proprietário e confira depois se a experiência continua privada. Se abrir a tela de lançamento ao público, não avance.
- **Permitir acesso do Studio aos serviços API** está ligado em **Configurações de experiência → Segurança**. Desligue antes de abrir o jogo a outras pessoas.

## Integração dos módulos

O mapa guarda a cena e uma cópia executável dos scripts. Os arquivos de `src` guardam os fontes. Consulte o [mapeamento abaixo](#script-sync-na-alpha). Enquanto a retomada automática do Script Sync estiver pendente, edite os fontes no disco e integre pelo MCP no mapa local. Confirme a correspondência no Studio e salve o mapa antes de registrar mudanças.

## Primeiro teste jogável

1. Espere o carregamento. Na tela inicial, abra a Loja e toque em alguns itens, abra Configurações, mexa em uma barra e volte. Toque em Jogar. Escolha classe e aparência e gire a raça. Chegue ao posto de ronda e fale com o vigia usando **E** ou o botão de conversa. Leia as duas falas e aceite. Com "Agora não" (**Q**), a missão deve continuar disponível.
2. Siga as pedras a oeste. Clique na bússola ou aperte **G** para ver o caminho no chão. Ataque com **R**, defenda com **F** e esquive com **Q**, ou use os botões. Os bandidos avisam antes de golpear. Cada vitória pinta um losango e dá 20 XP e 5 moedas. Após a terceira, o objetivo deve pedir o retorno.
3. Volte ao vigia, receba a recompensa e converse de novo. O total deve permanecer em 200 XP e 30 moedas, no nível 3, com um único par de botas no inventário.
4. Abra o inventário com **B** ou pelo botão. Equipe e retire as botas. A Defesa deve passar de 0 a 4 e voltar a 0. A aparência acompanha a troca.
5. Equipe novamente e renasça na mesma sessão. Confira se o progresso e as botas voltam. Revise os consoles do cliente e do servidor. No mapa local o perfil fica só na memória do teste; o salvamento exige o [lugar publicado](#lugar-publicado-para-teste).
6. Após entregar a ronda, derrote outro bandido na costa ou no acampamento além das ruínas. Três ataques com cerca de 0,75 s de intervalo encadeiam Talho, Revés e Martelo. A patrulha concede 45 XP por bandido da costa e 70 XP pelo guarda do acampamento, que é nível 5.
7. No nível 5, fale com o vigia e aceite "A carga roubada". Vença dois guardas no acampamento, pegue o caixote destacado perto da carroça e volte. A entrega dá 160 XP, 40 moedas e o Colete de couro, que soma 5 de Defesa. Falar com o vigia de novo não deve repetir o prêmio.
8. No nível 2, abra Evoluir ou pressione **T** e invista em Vitalidade. Confira a vida máxima de 108. Abra Habilidades com **H** ou pela aba. Aprenda Fio afiado, verifique se Mão pesada e Ritmo se acendem e teste o aumento de dano. Use os botões de zoom e arraste a árvore com o mouse ou o dedo.

## Cenário estático

Os 13 modelos do Quaternius ficam em `ServerStorage/Kit` do [acervo](#acervo). As instâncias em `Workspace` aparecem em Edit e Play, usam a paleta da V0.3 e mantêm as colisões nos marcadores originais. Ao adicionar um objeto, ajuste a escala e o pivô no modo Edit e verifique o apoio no terreno em Play. A recuperação do cenário anterior está no histórico da etapa 02.

## Acervo

`Acervo.rbxlx` guarda as peças que saíram do mapa: volumes provisórios, forja e saqueador antigos, palmeiras, primeira versão da costa e o `Kit`. O jogo não depende dele. Abra como um lugar comum no Studio; tudo está em `ServerStorage`. Para reaproveitar algo, copie de lá e cole no mapa. Novas peças aposentadas vão para lá, não para o `ServerStorage` do mapa.

## Script Sync na Alpha

O [registro da etapa 02](../docs/historico.md) registra o teste dos três vínculos no mapa principal. A edição do disco funcionou com os vínculos abertos. Fechar e reabrir o mapa às vezes desfaz os vínculos: aconteceu em 31/12/2026 e de novo depois da pausa de 02/01/2027. Confira com uma edição pequena. Se precisar, refaça os três em **Sincronização de script → Sincronizar com…**, escolhendo `src/server` para `RPG`, `src/shared` para `ReplicatedStorage` e `src/client` para `StarterPlayerScripts`.

| Serviço ou pasta do Studio | Diretório criado pelo Studio | Instâncias em 02/01/2027 |
| --- | --- | --- |
| `ReplicatedStorage` | `src/shared/ReplicatedStorage` | 4 módulos |
| `ServerScriptService.RPG` | `src/server/RPG` | 20 fontes; a que inicia tudo é `Vigilia.legacy.luau` |
| `StarterPlayer.StarterPlayerScripts` | `src/client/StarterPlayerScripts` | 53 fontes |

`src/client/ReplicatedFirst/Carregamento.local.luau` é a fonte de `ReplicatedFirst.Carregamento` e **não é sincronizada**. Depois de editar o arquivo, copie o texto para o script pelo MCP e confira se ficou igual.

Apagar um arquivo de uma pasta vinculada pode pausar a sincronização dela, sem aviso. Se uma edição parar de chegar ao Studio, selecione a pasta no Explorer e use **Sincronização de script → Retomar sincronização**, mantendo a versão do disco.

Preservar os `require` e os remotes em seus caminhos atuais. Os LocalScripts requerem extensão `.local.luau` no Script Sync. Vigilia é um Script com RunContext Legacy e requer `Vigilia.legacy.luau`. Módulos usam `.luau`, como `Aparencia`, `Boneco`, `EfeitosCombate`, `PecasDaVigilia`, `PosturaCombate` e `SalaDaVigilia`. `Tecnicas.luau` não está no mapa e deve ficar fora dos diretórios sincronizados, junto da cobertura de testes existente.

Para configurar, usar **Sincronização de script → Sincronizar com…** no Explorer do Studio. O reteste usou diretório limpo sem ponto inicial, caminho com barras invertidas no seletor e fonte em UTF-8 sem BOM. O Studio criou uma subpasta com o nome da instância sob o diretório selecionado. Conferir o caminho criado antes de editar no disco, verificar a fonte pelo MCP, salvar e reabrir. Se houver conflito, revisar a lista de adições, alterações e remoções antes de confirmar qualquer lado. Na migração, exigir uma cópia recuperável e conferir todas as instâncias antes e depois de vincular as três áreas reais.

O [Creator Hub](https://create.roblox.com/docs/scripting/sync) documenta as extensões e a resolução de divergências. Se a atualização do disco continuar falhando no Studio local, a alternativa documentada é avaliar [Rojo](https://create.roblox.com/docs/projects/file-based-workflows) em tarefa separada, com instalação autorizada.
