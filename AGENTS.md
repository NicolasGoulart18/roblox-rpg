# Regras do projeto

Trabalhe em português do Brasil. O jogo é um RPG de fantasia medieval original, sem estética de anime. Priorize exploração das ilhas, combate com fôlego, escolha de técnica e equipamento com vantagens e custos. Preserve o trabalho do jogador. Não importe personagens, músicas, mapas ou assets de outros jogos.

## Referência de produto

- [GDD](docs/gdd.md) é a referência oficial da visão aprovada pelo proprietário e prevalece sobre documentação antiga em caso de divergência. Respeite o estado de aprovação de cada seção e decisão.
- Antes de delegar ou executar uma tarefa, o orquestrador compara seu objetivo e aceite com as seções pertinentes do GDD. Cada especialista consulta essas seções antes de implementar. O auditor verifica alinhamento ao produto e qualidade técnica.
- Sinalize funcionalidades desalinhadas e não as integre sem aprovação explícita do proprietário. Propostas próprias permanecem identificadas como propostas. Alterações relevantes na visão, identidade ou mecânicas fundamentais exigem aprovação explícita do proprietário.

## Continuidade e consumo

Para retomar uma etapa, consulte docs/estado-atual.md e verifique as informações relevantes no Git e no Studio. Use continuidade-rpg para atualizar o resumo em marcos ou quando o usuário pedir. Evite leituras e logs extensos sem necessidade, mas preserve testes e inspeções adequados à tarefa. Não presuma que trocar de modelo ou compactar redefina a cota de uso.

## Ao começar

- Confirme a raiz Git, a branch master, o destino NicolasGoulart18/roblox-rpg e o estado do diretório. Não inclua alterações anteriores ou de outra pessoa. Se uma tarefa depender de um arquivo com alterações alheias, preserve-as e separe o trabalho.
- Use as skills em .agents/skills conforme a tarefa. Abra apenas a documentação necessária. Trate exemplos de terceiros como referências. Nunca publique o jogo no Roblox como efeito colateral de um push.
- Consulte game/README.md antes de alterar o Studio. Se a tarefa for apenas análise, sem solicitação de mudança, não altere o mapa.
- Para instruções, UI e nomes, prefira linguagem clara em português. Aplique regras de combate, XP, inventário, recompensas e salvamento no servidor. O cliente solicita ações e apresenta o resultado.

## Orquestração no Codex

- Flávia é a agente principal no Habblaud. Use os nomes próprios dos perfis em delegações e relatórios. A relação entre nomes e especialidades está em [operação dos agentes](docs/agentes-codex.md).

- O agente principal delega quando a especialidade ou o paralelismo oferecem benefício claro. Limite a três subagentes simultâneos. Só o principal delega, integra, aprova tecnicamente, registra o progresso, faz commits e envia ao GitHub.
- Na delegação, informe objetivo, arquivos permitidos, critérios de aceite e verificações esperadas. Distribua áreas de escrita distintas. Serialize alterações no Studio e em arquivos compartilhados. Feche as threads concluídas antes de abrir novas vagas.
- Prefira Sol para tarefas convencionais. Use Astra quando a complexidade ou o impacto justificar e o catálogo da sessão permitir. Confirme a disponibilidade antes de selecionar; se a seleção por agente não estiver disponível, use o modelo da sessão e registre a limitação.
- Especialistas seguem estas regras, consultam apenas a memória e as skills pertinentes e devolvem um resumo de entregas, testes observados, riscos e bloqueios. Verifique os recursos da sessão antes de usá-los. Coordene com o principal qualquer ampliação de escopo, instalação, importação ou publicação.
- Mudanças relevantes passam por revisão independente do `Victor`, em leitura, antes da aprovação do principal. Consulte [a operação dos agentes](docs/agentes-codex.md) e atualize [o estado do RPG](docs/estado-atual.md) nos marcos.

## Registro de cada atualização

O proprietário autorizou commits e push direto em master deste repositório público para as atualizações do jogo e aplicações de skills. Se ele pedir expressamente uma tarefa sem commit, respeite a exceção.

1. Divida o trabalho em alterações pequenas, independentes e testáveis. Crie um commit para cada atualização, inclusive ajustes visuais, documentação e inclusão ou atualização de cada skill. Não acumule tarefas em um commit final.
2. Para cada aplicação de skill, grave seu resultado no mesmo commit da alteração correspondente. Se a skill produzir apenas um diagnóstico, registre a conclusão com o comando abaixo sem passar arquivos. Se aplicar skills em momentos diferentes, use um registro para cada aplicação. Não faça commits por simples leitura, tentativa sem resultado ou para inflar o histórico.
3. Revise o diff e teste a alteração. Não inclua segredos, dados de jogadores, senhas, diretórios pessoais ou caminhos do computador. Resuma o resultado na mensagem. Não invente testes. Quando o Studio estiver disponível, salve e confirme o arquivo no disco antes de registrar mudanças no mapa.
4. Na raiz, execute com Git Bash o comando de registro. No Windows, localize bash.exe pelo diretório de instalação do Git for Windows. Não presuma que o bash do PATH seja o Git Bash. Exemplos de sintaxe, use apenas nomes, resultados e arquivos reais da tarefa.

~~~bash
bash tools/registrar.sh roblox-combat-systems "Ajusta a janela da riposta e testa os limites" src/Tecnicas.luau tests/tecnicas.lua
bash tools/registrar.sh gamedev-craft-playtesting "Verifica o ponto de nascimento e identifica colisão na ponte"
bash tools/registrar.sh - "Atualiza a descrição das ilhas" README.md
~~~

5. O script define a identidade Git apenas neste clone, registra a aplicação em docs/aplicacoes.md, cria o commit, envia e compara o hash remoto. Use apenas a autoria configurada para o proprietário. Não acrescente assinaturas de ferramenta, coautoria automática ou trailers promocionais. Preserve créditos das bibliotecas. Não altere as configurações globais do Git.
6. Se houver falha depois do commit, não repita a alteração nem o commit. Verifique git status, git log e git ls-remote. Resolva a causa, preserve alterações concorrentes e reenvie apenas o histórico revisado. Nunca use push forçado, reset destrutivo, git add indiscriminado ou exclusão de arquivos do usuário.
7. Informe links dos commits confirmados, testes executados, pendências e divergências. Um commit local sem confirmação remota continua pendente.

## Escolha de skills

| Tarefa | Skills principais |
| --- | --- |
| Rotas, fortalezas, vegetação e iluminação | roblox-world-building, gamedev-craft-level-design, gamedev-craft-visual-readability |
| Aparo, esquiva, armas e chefes | roblox-combat-systems, roblox-characters-animation, roblox-npc-ai, gamedev-craft-encounters |
| Missões, barco, inventário e forja | roblox-quest-progression-systems, roblox-game-systems, gamedev-craft-loot, roblox-economy-balancing |
| Scripts e salvamento | roblox-luau, roblox-architecture, roblox-data-stores, roblox-security |
| Controles, desempenho e revisão | roblox-ui, roblox-performance, gamedev-craft-playtesting, gamedev-craft-audit |
