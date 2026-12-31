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

## Estalagem do Sino Partido (31/12/2026)

Gerar com `tools/estalagem.py` e saída em `.evidencias-alpha05.tmp/Estalagem`. Frente em -Y, sem texturas no GLB, mesma SurfaceAppearance da forja e mesmo giro de 180° na importação. Térreo no nível 0, andar em 10,6 studs, paredes até 18,9 e cumeeira em 29.

| Malha | Triângulos | ID |
|---|---|---|
| Casca | 19.080 | 110359041113690 |
| Telhado | 8.660 | 86956638891935 |
| Interior | 5.132 | 111754700776515 |
| Moveis | 4.424 | 113650240560677 |

A câmera padrão ignora peças transparentes. Em construções com interior, usar peças opacas finas dentro das paredes no lugar de colisores invisíveis. Luzes internas fracas (0,28 de brilho), pois várias somadas estouram as cores.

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
