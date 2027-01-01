# Forja da Enseada · prova Blender → Studio

## Gerar na raiz do projeto

PowerShell, Blender 5.3.1 com bpy e NumPy incluídos, Python externo 3.14 para Zstandard. Trabalhar em uma pasta ignorada nova por variante. O gerador sobrescreve as saídas de mesmo nome. Geometria, UV e padrões PBR autorais, sem download. O entorno, a chama e as luzes pertencem ao mapa existente.

```powershell
$blender = Join-Path $env:ProgramFiles 'Blender Foundation\Blender 5.3\blender.exe'
$out = '.evidencias-alpha05.tmp/Blender'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$env:BLENDER_USER_RESOURCES = (Resolve-Path .evidencias-alpha05.tmp).Path
& $blender --background --factory-startup --python-expr "import bpy,numpy;print(bpy.app.version_string,numpy.__version__)"
& $blender --background --factory-startup --python-exit-code 1 --python tools/enseada.py -- $out --render
if ($LASTEXITCODE) { throw 'Falha na geração' }
python.exe tools/pacote_local.py $out
if ($LASTEXITCODE) { throw 'Falha ao empacotar' }
```

Saídas locais regeneráveis fora do Git, inclusive para evitar caminhos pessoais em binários. Conferir Enseada.blend, Enseada.fbx, vista.png e quatro PNG. A cena reaberta contém as três malhas e quatro imagens empacotadas de 1024 × 512. O FBX usa metros, frente -Z e cima Y. A releitura no Blender verifica triângulos e extrai vértices e UVs de cada face em roundtrip.json. Os mapas da prévia vêm dos mesmos arrays originais, em RGBA 512 × 256. Não se presume que o importador nativo recupere PBR do FBX.

## Integração permanente (31/12/2026)

Variante gerada em `.evidencias-alpha05.tmp/BlenderV2`, sem sobrescrever a prova. O gerador também exporta `Enseada.glb`, com os quatro mapas embutidos em 2048 × 1024. Triângulos: Ardosia 8.764, Oficina 9.916, Fornalha 2.336.

1. Studio, Início, Importar, escolher o GLB. Criador "Eu", somente como modelo, ancorado. O importador recuperou a SurfaceAppearance completa.
2. Escalar com `ScaleTo(1/.28)` e posicionar pelo pivô na origem `CFrame.new(-58,18.45,190)*CFrame.Angles(0,math.rad(12),0)`.
3. O importador vira o modelo 180° no eixo Y. Girar em torno da mesma origem antes de conferir com os colisores.
4. Malhas sem colisão, consulta ou toque. Os 14 colisores são os da prova, com o topo do piso em 0,05.

| Malha | ID |
|---|---|
| Ardosia | 101174860420735 |
| Oficina | 73510140540896 |
| Fornalha | 131508720060596 |

Texturas: cor 130488423915554, normal 81430137926457, rugosidade 110304485944328, metal 138996068550846. Modelagem e texturas autorais, sem material de terceiros. A prévia descartável abaixo vale para o mapa anterior a esta integração, pois exige 355 descendentes.

## Casas e poço da vila (31/12/2026)

`tools/kit_vila.py` reúne materiais e peças comuns. `tools/enseada.py` e `tools/vila.py` usam esse kit. Gerar com o mesmo comando da forja, trocando o script por `tools/vila.py` e a saída por `.evidencias-alpha05.tmp/Vila`. O `Vila.glb` sai sem texturas, pois as malhas usam cópias da SurfaceAppearance da forja. O telhado é malha separada para receber cor própria em `SurfaceAppearance.Color`. No arquivo, CasaA fica em 0, CasaB em 40 e o poço em 80 studs no eixo X. Vale o mesmo giro de 180° da importação.

| Malha | Triângulos | ID |
|---|---|---|
| CasaA_Corpo | 4.548 | 81947597366425 |
| CasaA_Telhado | 4.228 | 128350181772210 |
| CasaB_Corpo | 9.868 | 93368381566954 |
| CasaB_Telhado | 5.432 | 76663948518564 |
| Poco_Corpo | 784 | 130306114446027 |
| Poco_Telhado | 980 | 132226068705877 |

## Estalagem da Enseada (31/12/2026)

Gerar com `tools/estalagem.py` e saída em `.evidencias-alpha05.tmp/Estalagem`. Frente em -Y, sem texturas no GLB, mesma SurfaceAppearance da forja e mesmo giro de 180° na importação. Térreo no nível 0, andar em 10,6 studs, paredes até 18,9 e cumeeira em 29.

| Malha | Triângulos | ID |
|---|---|---|
| Casca | 19.080 | 110359041113690 |
| Telhado | 8.660 | 86956638891935 |
| Interior | 5.132 | 111754700776515 |
| Moveis | 4.424 | 113650240560677 |

A câmera padrão ignora peças transparentes. Em construções com interior, usar peças opacas finas dentro das paredes no lugar de colisores invisíveis. Luzes internas fracas (0,28 de brilho), pois várias somadas estouram as cores.

## Acampamento dos bandidos (31/12/2026)

Gerar com `tools/acampamento.py` e saída em `.evidencias-alpha05.tmp/Acampamento` (`--render` cria a prévia). Madeira e pedra usam a SurfaceAppearance da forja. As lonas usam tecido e cor no Studio. O arquivo `acampamento.json` traz o centro de cada malha, para montar com `base * CFrame.new(cx, cz, -cy) * CFrame.Angles(0, math.pi, 0)`. A lona da torre importada está 0,9 abaixo do gerador atual e foi erguida no mapa.

| Malha | Triângulos | ID |
|---|---|---|
| Palicada_A | 1.060 | 134743471170627 |
| Palicada_B | 1.060 | 136237404854685 |
| Tenda_Lona | 2.312 | 130437078354695 |
| Tenda_Madeira | 996 | 114920199640583 |
| Torre_Madeira | 3.868 | 108836869707523 |
| Torre_Lona | 776 | 133752803796872 |
| Fogueira | 1.572 | 111820867287861 |
| Carroca | 1.288 | 101134816224612 |
| Estandarte_Madeira | 110 | 74566500363826 |
| Estandarte_Lona | 392 | 135994208276693 |

## Arena do chefe (31/12/2026)

Gerar com `tools/arena.py` e saída em `.evidencias-alpha05.tmp/Arena` (`--render` cria três prévias já com a disposição do mapa). A montagem segue a do acampamento, com os centros em `arena.json`. Pedra, madeira e ferro usam a SurfaceAppearance da forja; `Trono_Pele` usa tecido e cor no Studio. São 18 trechos de 20° em um raio de 40 studs, com o portal voltado para o acampamento. As funções `log`, `sheet` e `rope` passaram para `tools/kit_vila.py`.

| Malha | Triângulos | ID |
|---|---|---|
| Portal | 2.032 | 95822840693113 |
| Muro_Alto | 2.864 | 87443014020257 |
| Muro_Caido | 1.764 | 74187482022273 |
| Muro_Janela | 2.984 | 123187784723055 |
| Contraforte | 376 | 94092053755079 |
| Trono_Base | 2.094 | 72446184926843 |
| Trono_Pele | 1.296 | 71951548193338 |
| Braseiro | 820 | 108613505189494 |
| Piso_Centro | 5.244 | 88198889144114 |
| Portao | 1.110 | 138736770379597 |
| Estacas | 448 | 127628461764428 |

## Armas, flecha e escudo (31/12/2026)

Gerar com `tools/armas.py` e saída em `.evidencias-alpha05.tmp/Armas`, que também recebe `armas.json` (medidas) e duas pranchas de conferência. Medidas em studs nos eixos da arma: Y segue a lâmina, X aponta para o fio e o arco dispara para -Z. A origem é o centro da pega. Uma malha por material, sem texturas no GLB: cor e material nativo são aplicados no Studio. Na importação, escala de 1/0,28 e giro de 180° em Y.

Os moldes prontos ficam em `ServerStorage/Modelos da Vigília/Armas` e a flecha em `ReplicatedStorage/Flecha da Vigília`, para o cliente desenhar o voo. `Trajes.equipar` clona os moldes. O braço do arco é uma malha só, usada em cima e, girada, embaixo; a corda são dois `Beam`.

| Malha | Triângulos | ID |
|---|---|---|
| Espada_Lamina | 856 | 98785752603971 |
| Espada_Ferragem | 2.958 | 109252345556293 |
| Espada_Cabo | 1.616 | 116726073903519 |
| Espada_Joia | 656 | 74215356680542 |
| Sabre_Lamina | 486 | 128257066060533 |
| Sabre_Ferragem | 2.232 | 110509726352062 |
| Adaga_Lamina | 688 | 94982532621843 |
| Adaga_Ferragem | 1.458 | 124430573452618 |
| Adaga_Cabo | 1.472 | 98819357610319 |
| Machado_Haste | 1.368 | 105541287789370 |
| Machado_Cabeca | 1.336 | 108375644632176 |
| Machado_Fio | 300 | 122860944111745 |
| Machado_Ferragem | 548 | 99575990475136 |
| Machado_Cabo | 1.616 | 82424144427598 |
| Arco_Punho | 248 | 106812060072802 |
| Arco_Couro | 896 | 70992736242188 |
| Arco_Braco | 1.368 | 113850055075094 |
| Arco_Ferragem | 844 | 71001538180559 |
| Flecha_Haste | 96 | 82282369312877 |
| Flecha_Ponta | 132 | 94543239274812 |
| Flecha_Penas | 48 | 139272000479566 |
| Escudo_Face | 524 | 138550368307989 |
| Escudo_Costas | 1.836 | 84838119811702 |
| Escudo_Aro | 1.540 | 100184402732395 |
| Escudo_Emblema | 1.244 | 88264332109301 |

As mãos com luva testadas neste lote foram recusadas pelo proprietário e saíram do jogo e do gerador. A mão do avatar fica visível e o cabo passa por dentro dela.

## Armas de lojas e chefes futuros (31/12/2026)

Geradas por `tools/armas_futuras.py`, que também cria as pranchas e o JSON com centro e tamanho de cada malha. Importadas pelo importador do Studio, com escala 1/0,28 e giro de 180° em Y. Origem no centro da pega; o martelo fica 0,5 stud acima para a mão cair no cabo. Cor, material e brilhos ficam no molde.

| Malha | Triângulos | ID |
|---|---|---|
| Ferreiro_Lamina | 856 | 98699177137030 |
| Ferreiro_Ferragem | 1.032 | 81229672425841 |
| Ferreiro_Cabo | 1.472 | 110728143655306 |
| Alfanje_Lamina | 570 | 111279600652206 |
| Alfanje_Ferragem | 1.904 | 136841726865015 |
| Alfanje_Cabo | 1.328 | 125972022729681 |
| Cavaleiro_Lamina | 1.024 | 99147525292102 |
| Cavaleiro_Ferragem | 2.504 | 109165027173532 |
| Cavaleiro_Cabo | 2.048 | 80704963956572 |
| Cavaleiro_Joia | 896 | 120211897034678 |
| Brasas_Lamina | 816 | 90730620258896 |
| Brasas_Fogo | 1.234 | 139345421098315 |
| Brasas_Ferragem | 4.548 | 100682490130874 |
| Brasas_Cabo | 2.192 | 124250369116781 |
| Mare_Lamina | 1.018 | 72806145039955 |
| Mare_Fio | 296 | 129667049565942 |
| Mare_Runa | 836 | 126513943637327 |
| Mare_Ferragem | 3.936 | 114563542848198 |
| Mare_Perola | 422 | 138227340534370 |
| Mare_Cabo | 1.616 | 87251895731955 |
| Sino_Haste | 1.144 | 117120116440521 |
| Sino_Corpo | 956 | 85918272142615 |
| Sino_Eco | 520 | 93965046736460 |
| Sino_Ferragem | 2.176 | 85981916270685 |
| Sino_Cabo | 1.616 | 138847539249236 |

## Caminho da costa (31/12/2026)

Gerar com `tools/caminho.py` e saída em `.evidencias-alpha05.tmp/Caminho` (`--render` cria três prévias). A ponte corre no eixo X, com o piso em z = 0 e arco de raio 15. Montagem igual à do acampamento, com os centros em `caminho.json`, e SurfaceAppearance da forja. A frente da placa fica em +Z depois da montagem. `ruina`, `pedra` e `linha` passaram de `arena.py` para `tools/kit_vila.py`; a arena gerada depois disso saiu com as mesmas medidas.

| Malha | Triângulos | ID |
|---|---|---|
| Ponte_Arco | 18.264 | 111813029684054 |
| Ponte_Piso | 15.900 | 81423945668014 |
| Ruina_Arco | 1.164 | 75185529919984 |
| Ruina_Coluna | 600 | 135849930819315 |
| Placa | 400 | 139096609861206 |

## Casa aberta (31/12/2026)

Gerar com `tools/casa_aberta.py` e saída em `.evidencias-alpha05.tmp/CasaAberta` (`--render` cria três prévias). Substitui o `Corpo` de CasaA e mantém o telhado de `tools/vila.py`. Ponto (x, y, z) do Blender fica em (1,1375 − x, z − 9,85, y + 1,725) no espaço da casa. A gaveta é uma malha só, repetida em z 0,96, 2,13 e 3,3. `plaster`, `framed` e `planks` passaram de `estalagem.py` para `tools/kit_vila.py`. Dentro das paredes há chapas opacas finas, porque a câmera ignora peças transparentes.

| Malha | Triângulos | ID |
|---|---|---|
| CasaAberta_Casca | 5.500 | 122925343480820 |
| CasaAberta_Interior | 1.648 | 81279119006544 |
| CasaAberta_Moveis | 1.152 | 113430034711088 |
| CasaAberta_Gaveta | 116 | 81870436771506 |

Ao copiar acessórios de um boneco para outro, apagar o `AccessoryRigidConstraint` antigo: ele continua preso à pessoa de origem e arrasta a cópia.

## Santuário (31/12/2026)

Gerar com `tools/santuario.py` e saída em `.evidencias-alpha05.tmp/Santuario` (`--render` cria três prévias; `santuario.json` traz centro e medida). Chão em z = 0 e entrada para −Y. Já chega girado do importador: o ponto (x, y, z) do Blender vira (−x, z, y) no Studio, sem outro giro. O pórtico tem origem própria e fica 35 studs à frente do centro. Escala 1/0,28 e a mesma SurfaceAppearance da ponte. `setor` e `fiada` passaram do gerador do farol para `kit_vila.py`; o farol gerado de novo manteve triângulos e medidas.

| Malha | Triângulos | ID |
|---|---|---|
| Santuario_Terraco | 8.136 | 94286143677263 |
| Santuario_Arcada | 8.992 | 110443626351487 |
| Santuario_Fonte | 3.196 | 73272511617179 |
| Santuario_Portico | 1.540 | 136574408252148 |

## Farol (31/12/2026)

Gerar com `tools/farol.py` e saída em `.evidencias-alpha05.tmp/Farol` (`--render` cria cinco prévias). Chão em z = 0 e porta para −Y, que vira a frente (−Z) no Studio. Escala 1/0,28 e a mesma SurfaceAppearance da ponte. Cada degrau sobe 1 stud e gira 20°, a partir de −65°. A colisão é de caixas: parede com chapas opacas finas dentro da pedra, por causa da câmera, e dois blocos por degrau, um interno e outro externo.

| Malha | Triângulos | ID |
|---|---|---|
| Farol_Fuste | 15.568 | 123929506276629 |
| Farol_Dentro | 10.760 | 89343042529995 |
| Farol_Galeria | 7.822 | 101513604894302 |
| Farol_Telhado | 4.272 | 137489829843328 |

## Prévia descartável

1. Confirmar Ilhas.rbxlx local no MCP e 355 descendentes na forja original. Iniciar Play local. Registrar a base antes da transferência. Nunca executar a prévia em Edit ou servidor.
2. No cliente, executar via execute_luau o conteúdo de cada arquivo gerado *.client.txt da variante nova. Cada trecho grava apenas dados no ReplicatedStorage local em TesteBpy05. Conferir o tamanho retornado. A soma por nome deve bater com o comprimento Base64 impresso pelo empacotador. Executar tools/previa_enseada.luau no mesmo cliente. A transferência foi testada com os comandos equivalentes pelo MCP. Não instalar como scripts do jogo.
3. O leitor converte XYZ para X,Z,-Y, usa 0,28 m/stud na geração, coordenadas em milésimos de stud e UV com V invertido. Reconstrói EditableMesh, EditableImage e SurfaceAppearance. Três malhas visuais sem colisão, 14 colisores simples, efeitos reaproveitados. Apenas o cliente desloca a arquitetura anterior para fora da cena. Parar Play descarta tudo. Conferir Edit e git diff --exit-code -- game/Ilhas.rbxlx. Não salvar a simulação sobre o mapa.
4. Não houve upload. O MCP retornou PLACE_NOT_PUBLISHED ao consultar permissões. Importação permanente exige consentimento separado, destino do criador, permissões e verificação de escala, orientação, texturas, moderação e colisão. Não publicar o jogo para viabilizar a prova.

## Medições da prova

Studio Play local, 1736 × 764, 1,3 s de espera e 2 s de RenderStepped por vista. Fachada (-39,24,220) mirando (-58,26,190), interior (-50,23,196) mirando (-65,22.7,189). Médias de Stats.SceneTriangleCount e SceneDrawcallCount da cena inteira. Rodada curta, sem conclusão para celular.

| Vista | FPS base → prova | Triângulos da cena | Chamadas de desenho |
|---|---|---|---|
| Fachada | 60 → 60 | 441.509 → 450.087 | 455 → 394 |
| Interior | 60 → 60 | 545.479 → 548.500 | 493 → 428 |

Forja com entorno em Workspace de 355 para 80 descendentes ativos (53 preservados + 27 da prova, sem contar raízes). A versão anterior permanece em memória no cliente durante a comparação. Não inferir economia de RAM. FBX de 16.080 triângulos em Ardosia 8.352, Oficina 5.484 e Fornalha 2.244, todos abaixo de 20 mil por malha. Largura do telhado de 32,315 studs. Contagem isolada de triângulos da forja antiga indisponível. Passagem central livre, bloqueios na bigorna e janela e dez pontos percorridos com 100 de vida. Sem teste de telhado, servidor ou aparelho físico.

## Reuso proposto

Separar casca, cobertura e interior por material e distância de leitura. Para armas, definir pivô na pega e validar escala na mão. Para armaduras, testar folgas e deformação no rig. Para embarcações, usar origem na linha de água e casco de colisão separado. Adaptar o leitor a cada caso. Esta prova estática não valida rig, física naval ou persistência.

## Quebra-mar (31/12/2026)

Gerar com `tools/molhe.py` e saída em `.evidencias-alpha05.tmp/Molhe` (`--render` cria três prévias; `molhe.json` traz centro e medida). Mar em z = 0 e avanço para −Y. O ponto (x, y, z) do Blender vira (−x, z, y) no Studio, em volta de (129,24; 0; 414,68), olhando para (0,28; 0; 0,96). A malha da vara é uma só, repetida três vezes. Colisão em peças simples na pasta `Colisores`; as rochas usam a própria malha.

| Malha | Triângulos | Asset |
| --- | ---: | --- |
| Molhe_Corpo | 12.476 | 78463462694887 |
| Molhe_Escada | 1.532 | 92612149337496 |
| Molhe_Rochas | 5.928 | 116553825450941 |
| Molhe_Apetrechos | 3.076 | 77024887187254 |
| Molhe_Vara | 384 | 79876108365889 |

## Aparência (31/12/2026)

Gerar primeiro os rostos com `python tools/rostos.py .evidencias-alpha05.tmp/Aparencia` e depois `tools/aparencia.py` com a mesma saída (`--render` cria prévias; `--so=Nome,Nome` exporta só algumas malhas). Todas têm menos de 7 mil triângulos.

Medidas para uma cabeça de 1,2 stud, com o centro dela na origem. O importador entrega as malhas com escala 0,28 e viradas 180° em Y: dividir tamanho e posição por 0,28 e girar 180°. Por isso o desenho do rosto usa `Face = Back`. Os moldes ficam em `ReplicatedStorage."Aparência da Vigília"`, um Model, porque pastas entram no Script Sync e geram avisos. Os cabelos longos se afastam atrás para cair por cima da capa.

| Peça | Asset |
| --- | --- |
| Cabeca | 75514390111355 |
| Cabelo_Curto | 125420076930783 |
| Cabelo_Baguncado | 120198655637061 |
| Cabelo_Comprido | 117392682274893 |
| Cabelo_Rabo | 79324261448026 |
| Cabelo_Tranca | 83255141959847 |
| Cabelo_Coque | 137728588603576 |
| Cabelo_Guerreiro | 97618527435447 |
| Cabelo_Cacheado | 118063008903299 |
| Barba_Bigode | 86863418007348 |
| Barba_Cavanhaque | 114122268792186 |
| Barba_Cheia | 75399385430703 |
| Barba_Longa | 83395235134720 |
| Espelho_Moldura | 128583850200373 |
| Espelho_Ferragem | 132251840462162 |
| Espelho_Vidro | 85618419751794 |
| Rosto_Sereno (imagem) | 98783227103561 |
| Rosto_Decidido (imagem) | 110372556925464 |
| Rosto_Gentil (imagem) | 136597977214801 |
| Rosto_Marcado (imagem) | 75364653533678 |

## Cajado (31/12/2026)

Gerar com `tools/cajado.py` e saída em `.evidencias-alpha05.tmp/Cajado`. Reaproveita as funções de `tools/armas.py`. Origem no centro da pega e cristal para cima. O importador entrega em escala 0,28 e virado 180° em Y, como nas outras peças. O molde fica em `ServerStorage."Modelos da Vigília".Armas.Cajado`; as cores de cada cajado ficam em `Trajes.luau`.

| Malha | Triângulos | Asset |
| --- | ---: | --- |
| Cajado_Haste | 5.516 | 100113368246547 |
| Cajado_Cabo | 1.040 | 94040610528559 |
| Cajado_Ferragem | 1.612 | 96230463414846 |
| Cajado_Cristal | 152 | 134989195534547 |

## Lobo com ossos

`tools/lobo.luau` dá 21 ossos à malha do lobo (original 71889892617290) e guarda o resultado na conta (77978784067278). Roda no Studio, em Edit, e não faz parte do jogo. Só é preciso de novo se a malha ou os ossos mudarem.

1. Abrir o lugar publicado. O MCP precisa da permissão `asset:write`.
2. Criar um ModuleScript temporário com o conteúdo do arquivo e carregar com `require`.
3. `publicar(corpo, nome)` recebe um MeshPart com a malha **original**, no tamanho original, e devolve o corpo novo. Cada chamada cria uma malha na conta.
4. `trocar(molde, corpoNovo, -0.203)` substitui o `Corpo` de `ServerStorage."Modelos da Vigília"."Bicho lobo"`.
5. Apagar o ModuleScript temporário, testar em Play e salvar o mapa.

`Bichos.luau` espera os 21 ossos com os mesmos nomes. Se a lista mudar, ajustar `OSSOS` e a animação.
