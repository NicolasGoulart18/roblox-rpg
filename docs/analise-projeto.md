# Análise geral do projeto

Feita em 01/01/2027 pela Sabrina, a pedido do proprietário, com quatro subagentes somente leitura (documentos, números do jogo, telas e pesquisa de mercado) e medição do mapa no Studio. Nada no jogo mudou. O que fazer com ela está na [proposta de conteúdo](proposta-conteudo.md).

**[C]** é conta exata com números do código. **[E]** é estimativa, sem cronômetro.

## O projeto bate com o primeiro plano?

**Sim, e em alguns pontos passou dele.** A situação por etapa está no [plano](PLANO-ALPHA-EXECUCAO.md).

| Tema | Primeiro plano | Hoje |
| --- | --- | --- |
| Tamanho da ilha | 956 × 920 studs, 635.888 studs² de terra | 952 × 912 studs, 634.688 studs², em malha de 8 studs |
| Regiões | Porto e vila, bosque, território dos bandidos | As três, com farol, santuário, arena e quebra-mar |
| Classes, raças, aparência | Só depois da Alpha | Prontas, por decisão do proprietário |
| Salvamento | Etapa 09 | Pronto, testado e aprovado |
| História do sino e três ilhas com chefes nomeados | Base da primeira proposta | Descartada pelo proprietário |
| Missões | Quatro | Três |
| Inimigos | Saqueador e arqueiro | Bandido, guarda, chefe, lobo e slime. Falta o arqueiro |

**Esquecido no caminho:** diamantes sem uso nem fonte, armaduras acima de Comum, equipamento com vantagem e custo, menu de entrada e o teste com dois jogadores.

**Mapa:** metade do lado leste fica a mais de 100 studs de qualquer coisa para fazer. No resto da ilha são 12%. A trilha e a mata do leste já estão prontas e vazias.

## O que já prende

- Subir de nível, abrir baú e forjar têm festa forte na tela.
- A corrente lutar → arma → três iguais → forja → lutar mais forte funciona.
- O combate tem aviso, defesa no tempo certo, três classes e golpe especial.

## Por que a pessoa pararia de jogar

1. **O jogo acaba cedo.** Missões em 15 a 25 minutos [E]. Melhor arma do tipo e árvore inteira por volta de 40 a 50 minutos [E].
2. **Depois do chefe não há objetivo.** A tela só diz que ele volta em 60 segundos. Não há pedidos, coleção, conquistas nem recordes.
3. **O jogador cresce e o mundo não.** Nível sem teto, e nenhum inimigo passa do 10. Com a melhor espada e 16 pontos de Força, o bandido cai em um golpe [C].
4. **O melhor XP é o do inimigo mais fraco.** A costa rende mais por vida tirada que o acampamento e o chefe [C].
5. **O prêmio mais raro decepciona.** O Machado do chefe (2% de chance) faz 27,1 de dano por segundo. A Lâmina do mestre, da forja, faz 31,8 [C].
6. **Momentos grandes passam quietos.** Entregar missão só toca um som. Vencer o chefe tem a mesma festa que vencer um slime.
7. **Moeda perde a graça.** Só serve para forjar e trocar de classe. Bandidos da patrulha não dão nenhuma.
8. **A sorte é escondida.** O épico garantido na 60ª vitória e a arma garantida na 8ª existem, mas o jogador não vê.
9. **A árvore só soma números.** Nenhuma das 39 habilidades muda o jeito de jogar.
10. **Ninguém vê a conquista do outro.** Nível, baú do chefe e giro de raça só aparecem para quem ganhou.

## Defeitos achados no código

- Os nomes dos botões de luta somem antes da primeira luta: os 25 segundos correm durante as telas de aparência e raça (`Combate.local.luau:271`).
- A bússola não ensina a mostrar o caminho justamente na primeira entrada (`Bussola.local.luau:316`).
- Bandido vencido antes de aceitar a missão, ou entre o terceiro e a entrega, não paga nada e não avisa (`ProgressoVigilia.luau:431-438`).
- Diamantes aparecem sempre com 0 no HUD, sem forma de ganhar.
- O salvamento não conta inimigos vencidos, peixes nem dias jogados. Sem isso, conquistas futuras não valem para trás.

## O que a pesquisa mostra

- O Roblox recomenda jogos pelo número de dias em que a pessoa volta e conta no máximo [60 minutos por jogador por dia](https://create.roblox.com/docs/discovery). Sair antes de 3 minutos pesa contra. **A meta útil é uma sessão boa de 30 a 60 minutos e vontade de voltar amanhã**, não o dia inteiro.
- Entre jogos grandes do Roblox, a mediana de volta no dia seguinte é 10,3%, e a sessão mediana dura 9,8 minutos ([GameAnalytics, 2026](https://www.gameanalytics.com/reports/2026-roblox-report)). Não há recorte de RPG.
- O que mais segura: diversão nos primeiros 5 minutos, próximo objetivo sempre à vista, coleção, chefe repetível que muda, evento no mundo e amigos.
- O que cansa: repetição sem novidade, prêmio que zera se a pessoa faltar, sorte demais e pagar para vencer.

## Cuidados antes de abrir ou vender

- **Giros de raça por Robux.** No Brasil, item sorteado pago é proibido para menores de 18 anos ([Roblox](https://en.help.roblox.com/hc/en-us/articles/48706630819476-Brazil-Digital-ECA-Updates), [resumo jurídico da Lei 15.211/2025, art. 20](https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/estatuto-digital-da-crianca-e-do-adolescente-lei-n-15-211-2025-entra-em-vigor-em-17-de-marco-de-2026)). Vale também para moeda comprada com Robux. Recomendação: giros ganhos jogando. Não é parecer jurídico.
- **Público com menos de 16 anos.** O jogo começa só para maiores de 16 com idade verificada. Para os menores, precisa de conta verificada, taxa devolvível ou assinatura e [avaliação com 100 jogadores](https://create.roblox.com/docs/production/publishing/kids-and-select).
- **Crianças jogam.** Evitar sequência que zera, última chance falsa e prêmio por ficar conectado. Festa na tela deve celebrar uma conquista de verdade.

## Limites desta análise

Ninguém jogou nem cronometrou a sessão inteira. Conforto no celular, som e dois jogadores juntos só dá para saber testando.
