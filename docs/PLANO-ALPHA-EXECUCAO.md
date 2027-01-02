# RPG medieval de ilhas (nome a definir) — Plano de execução da Alpha

**Consolidação dos três documentos do Claude: PLANO-COMPLETO.md, plano-alpha.md e AGENTS.md.**
Base remota consultada: V0.3, commit ca3c8ece028fd96c90b9915b6900007d6c733ae0, em 30/12/2026.
Repositório: https://github.com/NicolasGoulart18/roblox-rpg

Este é o plano operacional único. A visão de longo prazo permanece no GDD. O dono aprovou a direção geral do Claude; os pontos de aceite abaixo continuam exigindo teste e aprovação. Verifique a situação local antes de executar: o GitHub não comprova que o arquivo aberto no Studio contém as últimas mudanças.

**Situação em 01/01/2027.** Vale mais que os textos antigos de cada etapa, guardados como histórico. Detalhes no [checkpoint](estado-atual.md).

| Etapa | Situação |
| --- | --- |
| 00 a 04 | Prontas. Na 02, o vínculo dos scripts precisa ser refeito a cada vez que o mapa é reaberto |
| 05 Arte da ilha | Pronta e aprovada em 31/12/2026 |
| 05-C Classes e personalização | Pronta: três classes, oito raças por giro e aparência livre |
| 06 Interface | Pronta e aprovada. Não há menu de entrada |
| 07 Animações | Feita de outro jeito: os golpes são poses calculadas em código, e o resultado foi aprovado |
| 08 Inimigos e feedback | Pronta. O arqueiro bandido fica no posto do leste. A dificuldade do posto espera o proprietário |
| 09 Salvamento | Pronto e aprovado, com módulo próprio (`Salvamento.luau`) no lugar do ProfileStore. Falta testar com dois servidores reais |
| 10 Conteúdo | Três de quatro missões, baús e chefe prontos. [Proposta](proposta-conteudo.md) aprovada em três entregas; a A está feita |
| 11 Teste com convidados | Não começou |

Todo o trabalho desde a etapa 05 está em `etapa/05-porto-vila`. A `master` recebeu esse trabalho em 01/01/2027; cada nova integração precisa do aval do proprietário.

## 1. Objetivo e escopo

Entregar uma Alpha privada, com uma ilha medieval original, visualmente consistente e divertida por 15–25 minutos, jogável por teclado e toque. O jogador deve descobrir a missão, dominar as mecânicas de combate, evoluir, ganhar equipamentos e derrotar um chefe.

Preservar o progresso da V0.3: sete atributos existentes, habilidades (12 na V0.3; 39 na árvore pedida pelo proprietário em 31/12/2026), cinco categorias de equipamento, combos, riposta, esquiva, inventário, missão inicial e mapa atual como referência recuperável.

Até a Alpha, salvo revisão explícita de escopo pelo proprietário, não implementar segunda ilha acessível, navegação funcional, Leviatã, monetização, novas habilidades, novos atributos ou economia adicional de diamantes. Ilhas distantes podem ser cenográficas. Ocultar diamantes do HUD e simplificar a interface é mudança de apresentação da Alpha, não exclusão do dado ou abandono do GDD. Registrar exceção de escopo no GDD antes de alterar a interface; manter a visão futura. Não reduzir os sete atributos sem decisão específica do dono.

**Prioridade atual:** etapa 10, conteúdo, depois da aprovação da proposta. Tudo o que o proprietário autorizou em 31/12/2026 dentro da etapa 05 está pronto: árvore de 39 habilidades, giros de raça, aparência livre, três classes, interface no celular, HUD, bússola e salvamento. Outras classes, lojas, ilhas e vendas continuam sem autorização. Preservar a ronda e a arquitetura existente.

**Ordem aprovada em 31/12/2026, cumprida:** níveis dos inimigos, segunda missão, chefe com baú e raridades, acabamento do mapa e tela Evoluir. Continua valendo a regra de que cada missão sai com o visual do seu lugar.

## 2. Regras de execução e contexto

- Flávia (Codex) e Sabrina (Claude Code) são orquestradoras e se revezam, uma por vez, conforme o AGENTS.md (decisão do proprietário em 31/12/2026). Cada uma trabalha sozinha por padrão, com até um subagente simultâneo: Mundo_UI ou Revisor. Os nove perfis antigos ficam recuperáveis no Git; não mantê-los ativos em paralelo.
- Mundo_UI: Terrain, modelos, iluminação e interface. Revisor: somente leitura, no máximo cinco problemas concretos, obrigatório em alterações de remotes, dano/recompensas, inventário e persistência. A função de auditor não é uma garantia técnica de isolamento: quando necessário, use modo de leitura apropriado.
- Não gastar turnos com nomes no Habblaud. Se o papel personalizado não carregar, registrar o bloqueio em uma linha; não reiniciar investigações extensas.
- Executar uma etapa por vez. No início, plano curto de até dez linhas. A autorização para a etapa corrente permite implementar, testar e corrigir sem perguntar a cada detalhe. Parar nos gates explícitos de aceite, necessidade de ação manual, risco fora do escopo, alterações locais inesperadas ou repetição de falha após duas tentativas.
- Consultar AGENTS.md, o checkpoint curto e somente a etapa atual. Consultar trechos relevantes do GDD. Máximo de duas skills por tarefa. Não despejar logs/árvores enormes, nem abrir o XML inteiro do mapa ou módulos gigantes Acervo/AcervoVila no contexto; usar inspeções seletivas, scripts de verificação e contagens.
- Servidor autoritativo para dano, XP, moedas, itens, recompensas, fôlego e salvamento. Validar tipos, limites, estado, posse, distância e frequência nos remotes, conforme cada ação.
- Números ajustáveis em configuração. Nada de bibliotecas/scripts de terceiros sem origem, licença e autorização confirmadas. Assets Quaternius CC0 e ícones aprovados, com registro e créditos.
- Script Sync automático após reabrir permanece pendente; integração temporária pelo MCP autorizada na etapa 02. Conferir game/README.md, manter fontes e Studio correspondentes e não editar simultaneamente por dois fluxos. Se o Script Sync vier a ser validado de forma estável, os fontes serão a única origem das alterações sincronizadas.
- Um branch por etapa; commits pequenos em português, seleção explícita dos arquivos. Não usar git add ., push forçado, reset destrutivo ou tools/registrar.sh (a menos que ele seja revisado em tarefa futura). Merge e push para master somente depois do APROVADO. Não publicar jogo publicamente. Experiência privada para teste só com autorização e confirmação da identidade correta.
- Não afirmar testes executados quando não foram. Separar emulador, aparelho físico e multiplayer. Capturas reais nos mesmos ângulos. Não pedir relatórios extensos.
- 20% de cota: finalizar o lote aberto; 10%: checkpoint; 5%: encerrar. Quando não puder consultar cota, respeitar o aviso do dono e salvar após cada marco. Checkpoint: salvar mapa no Studio, preservar fontes e alterações incompletas, commit de checkpoint no branch quando seguro (sem merge), atualizar docs/estado-atual.md em uma página, indicar pendência e próximo passo.

### Convenção única de aceite

Ao final de uma etapa: apresentar o que mudou, o que foi testado, o que não foi testado, evidências visuais quando necessárias, e um roteiro curto para o dono. O dono responde APROVADO ou descreve o problema. Após APROVADO, registrar, revisar status, comitar, integrar master e enviar ao GitHub, confirmar hash; retomar a próxima etapa somente mediante comando "continue o plano" (ou autorização explícita para continuar). Não interpretar silêncio como aprovação.

## 3. Etapas executáveis

### 00 — Proteção da V0.3 e simplificação dos agentes
Modelo sugerido: Sol Medium.
1. Confirmar raiz C:\Users\Usuario\roblox-rpg, branch, status, remotos e HEAD. Confirmar qual mapa/experiência está aberta pelo MCP. Não descartar nem sobrescrever alterações da V0.3 que ainda estejam só no PC.
2. Com o dono, salvar Ilhas.rbxlx em Edit, fazer cópia de segurança do projeto completo em pasta fora do repositório e preservar arquivos ignorados relevantes; não copiar chaves/configurações privadas para o Git.
3. Confirmar o último checkpoint estável. Criar a tag v0.3-antes-do-plano apontando para esse commit anterior a qualquer alteração do plano; não mover tag existente. Se precisar salvar alterações não comitadas, manter checkpoint separado e declarar o que está preservado.
4. Criar branch etapa/00-preparacao. Colocar este plano em docs/PLANO-ALPHA-EXECUCAO.md. Encurtar AGENTS.md existente para referenciar este arquivo, preservando políticas relevantes do projeto. Atualizar docs/agentes-codex.md e resumir o estado atual; não criar fontes concorrentes de instrução.
5. Criar os dois perfis Mundo_UI e Revisor com os papéis acima. Remover da configuração ativa os nove anteriores somente após confirmação de que a recuperação pelo histórico/backup está disponível. Configurar máximo de um subagente. Manter Flávia no papel principal; não há necessidade de criar um terceiro perfil.
6. Confirmar MCP em leitura e caminho do mapa. Não executar alterações no jogo nesta etapa.
**Aceite:** backup identificado, tag verificada, configuração simples, MCP respondendo, nenhuma alteração do mapa. Revisão do dono antes de integrar.

### 01 — Correções essenciais e teste-base
Modelo: Sol Medium. Branch etapa/01-bugs.
- Confirmar se HUD de vida nativo está duplicado; se necessário desativar apenas CoreGui Health, preservando HUD próprio e demais controles.
- Corrigir NPCs com nome incorreto, especialmente duplicatas de Vigia do cais, sem confundir nomes de outros NPCs.
- Testar a ronda do cais, recompensa única, respawn, controles, Stats/Habilidades e inventário. Testar dois jogadores no Studio. Fornecer roteiro para celular físico em experiência privada distinta, se autorizado.
**Aceite:** HUD sem duplicação, NPCs corretos, missão completa, sem regressão e sem atacar área segura. Registrar resultados reais de PC/emulador; marcar teste físico ou multiplayer pendente se não executado.

### 02 — Fonte única para scripts
Modelo: Sol Medium; Astra se integração exigir. Branch etapa/02-sync.
- Inventariar mapeamento real de serviços e 17 fontes registradas no checkpoint. Separar src/shared, src/server e src/client conforme ReplicatedStorage, ServerScriptService e StarterPlayerScripts/GUI, preservando caminhos de require, remotes, configurações e testes.
- Verificar disponibilidade e comportamento do Script Sync na versão instalada do Studio com documentação oficial e teste pequeno. Se indisponível ou incompatível, parar com opções verificadas, não migrar às cegas.
- Orientar o dono nos passos necessários em Sync to... de acordo com o mapeamento real. Conferir duplicatas antes de remover. Testar edição controlada e reversível, salvar, fechar e reabrir.
**Aceite:** fontes e Studio correspondem, um exemplar de cada script ativo, testes e ciclo jogável preservados; registrar o mapeamento. Não substituir a sincronização por alteração direta simultânea.

### 03 — Cenário visível em Edit e Play
Modelo: Astra Medium. Branch etapa/03-arte.
- Atualmente o checkpoint V0.3 informa que a geometria Quaternius aparece em Play via Acervo, AcervoVila e Cenario.client. Confirmar se isso continua verdadeiro.
- Conferir origem em docs/assets-v03.md, identificar modelos e marcadores ArteVigilia e baixar apenas kits oficiais licenciados. Se necessário, orientar download e extração em assets-fonte/ ignorado pelo Git. Não copiar arquivos de licença restrita.
- Importar um lote pequeno pelo 3D Importer, verificar escala, textura, pivot, colisão, permissões e orçamento de malhas. Guardar protótipos em ServerStorage/Kit; instanciar modelos definitivos no Workspace durante Edit, com pivô/posição/rotação equivalentes aos marcadores.
- Comparar Edit e Play, salvar, reabrir e testar. Só substituir/remover Cenario.client, Acervo e AcervoVila depois de demonstrar equivalência; preservar recuperação pelo Git. Se alguma malha não puder ser importada corretamente, parar sem destruir o cenário funcional.
**Aceite:** mapa visível em Edit e Play sem geração de arte obrigatória no cliente, mesmos objetos e rotas, sem peças flutuantes e com permissões verificadas.

### 04 — Graybox da ilha ampliada
Modelo: Sol Medium ou Astra se Terrain/integração complexos. Branch etapa/04-graybox.

Trabalhar em game/Ilhas-graybox.rbxlx, cópia do mapa, sem substituir o original. Preservar o graybox anterior (aproximadamente 612 × 612 studs, 288 mil studs² de terra seca, relatado no Gate A). A referência experimental revisada é cerca de 900 × 900 studs de extensão; não é dimensão obrigatória de terra seca nem promessa de desempenho. Ajustar conforme distâncias reais, densidade e playtest. Não ampliar objetos e personagens proporcionalmente.

| Região principal | Conteúdo e função | Identidade |
|---|---|---|
| Porto e vila | Nascimento, vigia, missão inicial, comerciantes e serviços | Núcleo seguro de madeira e pedra integrado à mata |
| Bosque costeiro | Exploração, trilhas alternativas, encontros, recursos futuros | Floresta medieval predominante, riachos, raízes e relevo |
| Território dos saqueadores | Acampamento, encontros, arena futura do chefe | Clareiras hostis e paliçada integrada à floresta |

O farol é um marco de orientação, não uma quarta região. Reservar local para o futuro Santuário da Vigília (escolha de classe posterior); não implementar sua lógica agora. Pequenas ruínas são pontos de interesse subordinados; grandes complexos e biomas distintos ficam para futuras ilhas.

Priorizar costa orgânica, caminhos transitáveis, rio e pontes, diferenças de altitude, áreas de combate livres, separação segura entre NPCs e hostis, espaço de crescimento do porto/vila e futuras rotas marítimas. Ilhotas distantes apenas cenográficas. Usar volumes cinza provisórios nesta etapa.

**Gate A:** mostrar vista aérea, spawn e rotas; medir extensão, terra seca, tempos reais, passagens, inclinações e colisões. O proprietário aprova forma, distâncias, relevo e distribuição das três regiões antes de avançar. A revisão do layout anterior exige novo aceite.
**Gate B:** transferir spawn, NPCs, zonas, missão e sistemas existentes para a cópia aprovada; testar a ronda do início ao fim e regressões dos sistemas preservados. Só promover a cópia a Ilhas.rbxlx após aprovação.

### 05 — Arte da ilha, área por área

Manter diversidade arquitetônica, fundações e interiores acessíveis, baús detalhados, barris com aros, costuras e suportes nas tendas, lenha, brasas e pedras nas fogueiras. Comparar custo e leitura em celular. Para equipamentos e NPCs futuros, reduzir formas quadradas e preservar encaixes e articulações R15.

Modelo: Sol Medium; Astra para modelagem/integração complexa; Mundo_UI quando necessário.
Subetapas/branches 05-porto-vila, 05-bosque e 05-acampamento. Farol, pequenas ruínas e reserva do santuário entram na região correspondente. Uma área por sessão. A prova florestal já existe; preservar os resultados e elevar o padrão arquitetônico antes de expandir. Seguir o checkpoint mais recente, não reiniciar a ilha.

- Direção obrigatória: fantasia medieval costeira semirrealista e estilizada; floresta predominante densa, misteriosa e levemente sombria, mas legível no combate e em celular. Imagens de Skyrim são referências de atmosfera, vegetação, luz e naturalidade, não autorização para copiar seu mapa, modelos ou arquitetura específica. Blox Fruits é referência apenas de escala, navegação e identidade distinta por ilha.
- Evitar aparência blocada: árvores altas com troncos, raízes, galhos e copas volumétricas irregulares; vegetação em camadas; rochas naturais, musgo, riachos, margens e relevo orgânicos. Esferas/cones empilhados, caixas e placas aparentes não são acabamento final. Preservar corredores e visibilidade da câmera.
- Construções integradas ao terreno com proporções naturais, telhados e vigas com profundidade, madeira envelhecida, pedra e tecidos coerentes. Redes, cordas e embarcação cenográfica; tendas com volume e dobras; baús, barris e fogueiras convincentes. Farol e reserva do Santuário com leitura visual e caminhos claros, sem sistemas de classe ou navegação.
- Usar MeshParts de qualidade e SurfaceAppearance/PBR quando adequado. Pesquisar assets (Creator Store, Poly Haven, Sketchfab, Quaternius ou outros) e verificar origem, licença, atribuição, permissões, escala, geometria, texturas, colisões, peso e scripts suspeitos antes de importar. Não inventar IDs nem alegar importação de candidatos. Guardar referências privadas localmente; não enviar imagens de terceiros ao Git sem autorização de redistribuição.
- Colisão simples nos sólidos, decoração não colidível quando adequado, estruturas ancoradas e fundações apoiadas. Névoa leve, luz filtrada pelas copas e fontes quentes nas zonas seguras. Reutilizar malhas e medir custo em dispositivos de referência.
- Para cada área, apresentar comparações reais por ângulos equivalentes, percurso e FPS observado com equipamento/condições de teste anotados. Marcar teste físico como pendente se não realizado.
#### 05-porto-vila — revisão de qualidade antes da expansão (histórico, concluído)

- Conferir branch, HEAD, alterações locais e Studio em Edit; reconciliar a revisão documental com o trabalho local sem sobrescrever câmera, mapa ou fontes. Usar o checkpoint 7c93c11 como referência recuperável, não como obrigação de reset.
- Registrar vistas reais próximas ao personagem da Casa da Ronda, Armazém da Maré, Forja da Enseada, Cais das Lanternas e mata; diagnosticar silhueta, escala, materiais, repetição, fundações, interiores, integração com a encosta e trilhas. Identificar o que preservar.
- Antes de construir a estalagem ou replicar casas, escolher **uma** construção existente como prova representativa (preferência: Casa da Ronda ou Forja, conforme diagnóstico). Fazer uma revisão visual de alta qualidade, com arquitetura própria, materiais coerentes, detalhes tridimensionais e integração do entorno. Sem simplesmente empilhar mais Parts. Avaliar Blender local para criar ou ajustar malhas; só utilizar fluxo testado, autorizado e reversível. Se indisponível, registrar limitação e usar malhas licenciadas ou modelagem apropriada no Studio; não ocultar a limitação.
- Planejar kit modular autoral com variação de telhados, fachadas, estruturas, materiais e acessórios; reutilização otimizada sem criar construções visualmente idênticas. Comparar custo antes/depois (triângulos, draw calls, FPS, instâncias e condições quando disponíveis). Não importar scripts externos. Registrar créditos e fontes; não publicar assets/jogo sem autorização quando necessária.
- Mostrar imagens reais antes/depois em Edit e Play, fachada, interior e perspectiva do jogador. Verificar circulação, apoios, colisão, câmera, acesso à Vigia e integridade dos 15 scripts em relação ao checkpoint, sem alterar gameplay. Manter o restante da ilha intacto neste lote. Salvar, checkpoint, commit e push na branch atual; parar no aceite visual.
- Depois do aceite da prova, continuar por lotes do porto/vila (encosta, trilhas, construções restantes e estalagem), depois bosque e acampamento com o mesmo padrão e marcos integrados. Substituir volumes cinza apenas na região trabalhada. Cada região deve ser aprovada antes de avançar. Não iniciar classes, HUD ou combate durante a etapa 05.

**Aceite por área:** aprovação visual do dono, circulação livre, sem flutuação, sem perda de missão/combate e desempenho registrado. Só seguir após aprovação do padrão artístico inicial. O mapa completo deve ser aprovado antes de discutir classes e novos sistemas.

### 05-C — Classes e personalização (histórico, concluído)
Autorizada, feita e aprovada em 31/12/2026. Ver [proposta](proposta-classes.md) e checkpoint. O texto abaixo é o planejamento original. Após o aceite integral da etapa 05, apresentar plano curto para estrutura extensível do personagem, fluxo de personalização (cabelo, cores das roupas e outras opções), seleção de classe e seleção de raça com bônus de atributos. Sem história, conforme o GDD de 31/12/2026. Candidatos: guerreiro, arqueiro, mago, bruxa, assassino e ninja; quantidade inicial, regras, ordem, habilidades, balanceamento e inclusão na Alpha dependem de aceite específico. Não pressupor que as três ramificações atuais sejam classes. Preservar sete atributos, 12 habilidades, inventário e progressão. Estudar também a referência Ascendia para onboarding (menu cinematográfico original, carregamento, slots sujeitos a aprovação, prévia 3D, escolha de equipamentos, tutorial contextual), interface, animações e VFX; não copiar layout ou regras. Avaliar armadura 3D e modos visuais leves como proposta. Definir critérios de aceitação e dados extensíveis antes de persistência. Avaliar se classes e suas dependências exigem reordenar 06–10; implementação ou revisão de escopo da Alpha só após autorização explícita.

### 06 — Interface responsiva
Modelo: Sol Medium. Branch etapa/06-ui.
- Usar Ascendia como referência de polimento, não de layout. Projetar visual próprio medieval marítimo e, se aprovado em 05-C, menu inicial, prévia 3D, carregamento e fluxo de entrada. Criar módulo Tema para cores, fontes, espaçamento. Esboçar primeiro o HUD: nível, vida, fôlego, XP compactos no alto à esquerda; missão separada; mochila e evolução no alto à direita. Ações embaixo no PC; no celular, ataque em destaque à direita, outras ações em arco.
- Ocultar retrato e diamantes no HUD da Alpha conforme decisão de escopo, sem apagar informações do perfil. Manter os sete atributos e a árvore de 39 habilidades.
- Ícones ImageLabel licenciados com atribuição (Lorc ou aprovados), atalhos existentes, áreas seguras do Roblox, alvo de toque mínimo de 56 px na escala testada, analógico e pulo livres.
**Gate A:** esboço aprovado. **Gate B:** capturas e testes de PC, celular pequeno e tablet (identificar emulação), menu Stats, habilidades, mochila e ações realmente funcionais.

### 07 — Animações reais
Modelo: Astra Medium. Branch etapa/07-animacoes.
- Usar os vídeos do Ascendia como referência de legibilidade e acabamento, não para copiar movimentos ou extrair assets. Preparar estilos distintos por arma e classe após aprovação de escopo. Identificar rig e animações atuais. Substituir movimentos procedurais por AnimationTracks em R15 onde compatível. Usar Universal Animation Library (versão gratuita adequada) ou recursos autorizados. Nunca inventar asset IDs; verificar licença, retargeting e permissões.
- Primeiro um único ataque leve, com postura, antecipação, golpe, recuperação, arma corretamente presa e marcador Impacto. Validar importação/publicação de animação separadamente, com aprovação do dono quando necessária; não publicar o jogo.
- O servidor valida ação, janela de acerto, alcance e dano; o marcador é referência de sincronização e feedback, não autorização de dano do cliente.
- Após aprovação, integrar postura/locomoção, combo de três, pesado, guarda, esquiva, dano e morte, preservando riposta, rolamento e arqueiro/disparo existentes quando aplicável.
**Aceite:** gravação de combate, golpe e dano sincronizados, transições limpas, espada visível, sem sobreposição exagerada ou quebra de equipamentos.

### 08 — Inimigos e feedback de combate
Modelo: Sol/Astra Medium. Branch etapa/08-inimigos.
- Saqueador: ataque rápido bloqueável e forte que exija esquiva, com avisos distintos em pose, cor/efeito, som original ou autorizado, e janela experimental 0,4–0,8 s. Não depender só de cor.
- Feedback de impacto com som original/autorizado, rastros de armas, partículas, faísca, recarga e números de dano legíveis, sem ocultar personagem; sincronizar com os eventos validados da ação, com intensidade ajustável para mobile. Adicionar arqueiro com comportamento e distância próprios.
- Balanceamento em configuração. Revisão somente leitura pelo Revisor, incluindo segurança, dano, recompensas e encontros.
**Aceite:** dono luta e distingue os ataques; zona segura respeitada; bloqueio/esquiva têm efeitos reais; multiplayer testado ou pendência explícita.

### 09 — Persistência do personagem
Modelo: Astra Medium. Branch etapa/09-salvamento.
- Revisar perfil v2 existente antes de alterar. Confirmar fonte oficial, licença, versão fixada e compatibilidade do ProfileStore antes de instalá-lo. Dependência sujeita à autorização do dono; não substituir por pacote semelhante sem consulta.
- Implementar em experiência privada de teste autorizada, com armazenamento separado de produção, migração versionada, bloqueio de sessão, tratamento de erro/retry e fechamento do servidor. Nunca sobrescrever progresso com perfil vazio se o carregamento falhar.
- Persistir XP, nível, atributos, pontos, habilidades, moedas/diamantes já existentes, inventário, equipamentos e estados de missão. Servidor controla todas as alterações. Revisão obrigatória pelo Revisor.
**Aceite:** testes de sair/voltar, troca de servidor, encerramento, duas sessões concorrentes e falha de carregamento simulada; nenhuma perda ou duplicação. Não utilizar dados reais de jogadores para simular falhas.

### 10 — Conteúdo Alpha
Modelo: Sol Medium. Branch etapa/10-conteudo.
**Gate A:** apresentar uma tabela minuto a minuto para 15–25 minutos (ação, lugar, aprendizado, recompensa, XP). O dono aprova antes da implementação.
- Quatro missões, um baú de bronze, três itens com diferenças perceptíveis de gameplay e um chefe com três ataques legíveis. Definir missões, inimigos e recompensas como dados. Manter a ronda existente e integrar a sequência sem duplicar recompensa.
- Uma missão por commit. Revisor obrigatório para recompensas e inventário. Ajustar dificuldade com playtests, não com inflação arbitrária de XP.
**Aceite:** sessão completa do spawn à vitória do chefe, progressão compreensível e recompensas únicas. Não adicionar mais ilhas/chefes antes da Alpha.

### 11 — Teste Alpha privado e polimento
Modelo: Sol Medium, Astra para defeitos complexos. Branch etapa/11-alpha.
- Com autorização, convidar 5–10 pessoas para a experiência privada. Observar sem explicar a solução: onde se perdem, se entendem defesa/esquiva, se completam o chefe e se jogariam de novo.
- Meta de 30 FPS em celular físico de referência; medir e registrar as condições reais. Emulador não comprova FPS real.
- Classificar feedback em bloqueadores, incômodos e ideias futuras. Corrigir bloqueadores primeiro, um commit por correção. Observar falhas de save, UI, segurança e progressão.
**Aceite:** roteiro completável, sem perda de dados observada, sem bloqueadores conhecidos e limites documentados. O dono decide futuras etapas e eventual publicação.

## 4. Comandos de continuidade

**Primeiro comando ao Codex (Flávia):**

> Leia docs/PLANO-ALPHA-EXECUCAO.md. Esta é a direção aprovada da Alpha. Confirme estado local e mapa ativo, preserve a V0.3 e execute somente a etapa 00. Não abra XML gigante nem reanalise os planos do Claude. Pare no aceite. Preserve a identidade da Flávia como principal, simplifique a equipe conforme o plano e não altere gameplay nesta etapa.

**Retomar após aprovação:**

> APROVADO. Registre a etapa, faça os commits seguros, integre master, envie ao GitHub e confirme o hash. Continue o plano na próxima etapa, respeitando os gates.

**Retomar após limite ou sessão nova:**

> Continue o plano a partir de docs/estado-atual.md. Confira git status, branch e Studio. Preserve o checkpoint e não repita tarefas concluídas. Execute apenas a etapa pendente.

**Se houver problema:**

> Não aprovado. Fiz [passos]. Esperava [resultado]. Aconteceu [erro]. Segue o print/Output. Corrija apenas isso.

**Se a cota estiver acabando:**

> Inicie checkpoint agora. Salve mapa e trabalho local, registre o que falta e faça commit seguro no branch sem juntar em master. Não inicie novas tarefas.

## 5. Decisões de consolidação

- Os três arquivos originais tinham números de etapas diferentes e comandos contraditórios sobre pausa/aprovação. Este roteiro usa uma única numeração 00–11 e gates de aceite explícitos.
- A tag da V0.3 deve apontar para a base anterior às mudanças; não criar depois da migração usando o HEAD novo.
- A Flávia permanece como principal, mas a quantidade de agentes ativos diminui para economizar contexto. A remoção dos antigos perfis é reversível por backup/Git.
- O GDD não é descartado. Restrições de Alpha são temporárias; não apagar diamantes, atributos ou funcionalidades futuras.
- A referência experimental de 900 × 900 substitui a meta inicial de 600 × 600; não é promessa de terra seca, escala final ou desempenho. O layout de três regiões substitui o de seis.
- Instruções técnicas específicas do Studio, CLI e terceiros devem ser conferidas na versão instalada quando forem executadas. O presente plano não confirma que Script Sync, ProfileStore, importação ou testes físicos já foram realizados.
- A revisão documental de 30/12/2026 não altera mapa, fontes de gameplay ou Studio; validar o estado local antes de retomar.
