# Referência Ascendia Online · análise e direção

Pedido do proprietário em 31/12/2026: usar o [Ascendia Online](https://www.roblox.com/games/99739404483021/Ascendia-Online) como referência de estilo, animação de luta, efeitos, interface, classes e tela inicial, sem a estética de anime e com identidade medieval própria.

Base da análise: dez capturas e dois vídeos do proprietário (24 s e 20 s a 30 FPS), examinados a cada 1 s e, na luta com o javali, a cada 0,1 s. Sem análise do áudio. Sem jogar o título. Tempos são leituras aproximadas dos quadros. As imagens ficam fora do Git. Regras de jogo complementares vêm de guias de terceiros ([guia](https://allthings.how/ascendia-online-beginner-guide/), [chefes](https://allthings.how/ascendia-online-boss-locations/)) e podem estar desatualizadas.

As colunas "nosso" são **propostas**. Nenhuma autoriza implementação antes dos gates do [plano](PLANO-ALPHA-EXECUCAO.md).

## Luta e efeitos

| O que se vê na referência | Nosso hoje | Proposta para nós |
| --- | --- | --- |
| Área do golpe inimigo no chão. Um anel vermelho fecha sobre o setor laranja em cerca de 0,5 s e clareia no contato | Aviso sobre a cabeça e contorno por 0,87 s | Marca no chão no formato real do golpe, sincronizada com o relógio do servidor, em tom de brasa. Forma e movimento além da cor |
| Aparo no tempo certo com aro dourado, luz no chão e recarga numérica no ícone | Guarda de 0,95 s, aparo e riposta sem luz | Clarão curto de metal e faíscas de aço no aparo. Recarga visível no botão |
| Cada estocada tem rastro claro e longo por 0,1 a 0,2 s, com linhas de ar | Rastro da lâmina por cerca de 0,26 s | Rastro mais nítido no contato, com peso diferente por arma. Sem riscos exagerados de anime |
| O alvo clareia, solta fragmentos e mostra o dano sobre ele | Cinco faíscas, recuo e dano em texto na tela | Número de dano no alvo, clarão breve, poeira e lascas. Crítico com forma própria |
| Na derrota, clarão e fichas de XP e moeda que voam até o jogador | Valores mudam no painel | Moedas e centelhas recolhidas pelo jogador, só como apresentação do crédito já feito no servidor |
| Esquiva com rastro nos pés | Rolamento sem efeito | Poeira ou folhas conforme o piso |

O que evitar: nos vídeos, copas cobrem a câmera por completo em alguns momentos, o capim alto esconde parte da marca no chão e o clarão da derrota encobre o personagem. Na nossa mata, manter corredores de combate limpos, capim baixo nas arenas e copas que não bloqueiem a câmera.

Os scripts do projeto ainda não têm som, partículas ou AnimationTracks. As poses são calculadas no cliente. Som próprio ou autorizado entra junto com os efeitos.

## Interface

- Vida, energia, nível e XP compactos no alto à esquerda, missões logo abaixo e só duas habilidades visíveis no início.
- Barras curvas de vida e energia junto do personagem, legíveis sem desviar o olhar da luta.
- Seta no chão até o objetivo, bússola e uma instrução curta por vez, no momento de usar.
- Cartões para escolher a primeira arma, com modelo 3D, papel da arma e um botão.
- Defeitos a não repetir: textos sobrepostos e idiomas misturados.

Proposta de identidade: madeira escura, ferro, bronze envelhecido, verde profundo. Símbolo do jogo a definir junto com o novo nome. Títulos com serifa medieval legível. Evitar os botões inclinados dourados, a fonte futurista e o círculo de constelações, que são a assinatura visual deles.

## Tela inicial e criação do personagem

Fluxo observado: carregamento com dica, menu com o mundo ao fundo, vaga de personagem, personalização com prévia 3D, mundo, escolha de arma e aparência da armadura.

Proposta: câmera lenta sobre a Ponta da Vigília ao entardecer, com farol, cais e névoa. Jogar, Personagem e Opções. Depois classe, raça, cabelo e cores da roupa, com prévia 3D e os bônus de cada raça visíveis.

## Classes

O Ascendia sorteia raça, linhagem e bênção e desenvolve armas em árvores de maestria. Para nós, a raça também sai em **giros com raridades**, com 5 grátis, conforme o proprietário definiu em 31/12/2026. Linhagem e bênção não foram pedidas. Falta decidir se as classes de combate serão sorteadas.

Proposta para avaliar em 05-C: começar a Alpha com três classes, aproveitando as armas existentes, e deixar as demais para depois.

| Classe | Arma atual | Sensação |
| --- | --- | --- |
| Guerreiro | Espada e escudo, machado | Peso, guarda e riposta |
| Arqueiro | Arco | Distância e posicionamento |
| Assassino | Adaga | Velocidade, esquiva e golpe preciso |

Mago, bruxa e ninja exigem armas, efeitos e regras novas. Os sete atributos e as doze habilidades continuam.

## Onde entra no plano

- Etapa 05, agora: corredores de combate, câmera livre, praça com marco central e quadro de missões como ponto de encontro da vila.
- 05-C: classes, personalização e fluxo de entrada.
- 06: interface. 07: animações. 08: avisos no chão, impactos e som.
- Primeira prova sugerida depois do mapa: uma luta contra um saqueador com um golpe de espada, um aviso no chão, um aparo e som, para aprovar o padrão antes de repetir.
