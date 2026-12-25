# Estado atual do RPG

Atualizado em 25/12/2026. A Ponta da Vigília é a primeira ilha de As Ilhas do Sino Partido, um RPG medieval original para PC e celular.

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A versão original da Ilha Tropical está no histórico Git. A Ponta da Vigília tem praia, rochas, vegetação costeira, nascimento em solo firme, farol e cais com acesso pelo gramado ou pela praia.
- **Código** — `src/CameraDaVigilia.client.luau` está integrado em StarterPlayerScripts e enquadra o farol no nascimento. Travessias, equipamentos e técnicas continuam como módulos de regras em `src/`, com testes históricos fora do Studio. Sua integração ao jogo está pendente.
- **Testes confirmados** — nascimento, renascimento, ida ao farol, ida e volta pelas duas rotas do cais, teclado no PC e controle de toque no Galaxy A06 emulado. A rota direta foi verificada com o emulador na horizontal e na vertical. O enquadramento final foi conferido no PC e no emulador na vertical. O jogo ainda precisa de teste em aparelho físico.
- **Próxima etapa** — executar o plano em `docs/jogo.md`. Integrar uma vigia, uma missão, um saqueador e o combate básico. Fechar o ciclo com XP, moedas e uma peça garantida que o jogador possa equipar.
- **Planejado** — atributos e persistência, catálogo de equipamentos, baús de gameplay, barco e novas ilhas. Os valores e as chances em `docs/jogo.md` são propostas. O mapa segue sem publicação no Roblox.
