# Resumo da pausa (02/01/2027, Sabrina)

Leia este arquivo primeiro ao voltar. Os detalhes estão no [estado atual](estado-atual.md). Apague este arquivo quando a retomada terminar.

## Onde parou

- O proprietário pausou porque o limite de uso ia acabar. **Ele ainda vai decidir se aprova as telas novas.** Não tratar como aprovado.
- Tudo salvo no mapa e enviado ao GitHub na branch `etapa/05-porto-vila`. O trabalho está no commit `e79e6f5`. A master continua em `fad6364`.
- Nenhuma tarefa ficou pela metade. O mapa foi salvo sem perfil de teste e fora do modo Play.

## Esperando a resposta do proprietário

1. **Telas novas:** carregamento, raça com roleta, festa da classe e loja.
2. **Itens e preços da loja, em Robux:** Refazer a árvore 39, Arma em brasa 59, Capa do Farol 79, Segunda raça 99, 5 giros de raça 99, Traje de Corsário 149, Apoiador 199, Cavalo 249. São proposta da Sabrina. Ele confirmou que a loja é em Robux, nunca em moedas do jogo; a tela já diz isso.
3. **Menu e configurações** (commit `489d802`): ele viu e pediu as mudanças que viraram as telas novas. Falta o aceite final.
4. **Nova progressão** (commit `caead6f`): evoluções nos níveis 30, 100, 200 e 350, segundo golpe e pedidos do vigia. Falta ele jogar e aceitar.
5. **Juntar na master:** só com autorização dele, pedida na hora.

## Próximo passo

- **Se ele aprovar:** registrar o aceite no estado atual e no GDD, perguntar se junta na master e seguir para o que resta da Entrega C, na [proposta de conteúdo](proposta-conteudo.md).
- **Se ele pedir mudanças:** ajustar antes de começar qualquer coisa nova.
- **Se ele aprovar os itens da loja:** eles ainda não existem no jogo, só a prévia. Criar produtos na conta e publicar exigem autorização própria. Antes de vender: entrega validada no servidor, checagem de restrição por jogador nos giros, chances visíveis e Revisor.

## Não testado

Sons, controle, movimento reduzido, celular de verdade, internet lenta, lugar publicado e dois jogadores. No iPhone simulado e no computador as telas passaram, e os doze testes automáticos rodados também.

## Cuidados ao retomar

- Conferir branch, status e remoto, e religar o Script Sync, que não voltou ao reabrir o mapa. A última edição da loja foi copiada pelo MCP. O [guia do mapa](../game/README.md) explica como retomar se estiver pausado.
- `ReplicatedFirst.Carregamento` não é sincronizado. Copiar o texto pelo MCP depois de editar o arquivo.
- As salas de cartas e da raça ficam logo acima do mapa, entre 260 e 350 de altura. Não construir nada ali. Longe do jogador, as luzes demoram segundos para acender.
- Para testar com progresso no mapa local, usar o atributo `PerfilDeTeste` do `ServerStorage` e limpar antes de salvar.
- `Ilhas.rbxlx` tem 50,5 MB. O GitHub avisa acima de 50 e recusa acima de 100.
- `tools/__pycache__/` não entra nos commits.
