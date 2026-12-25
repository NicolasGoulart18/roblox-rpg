# Estado atual do RPG

Atualizado em 25/12/2026. A Ponta da Vigília é a primeira ilha de As Ilhas do Sino Partido, um RPG medieval original para PC e celular.

- **Mapa** — `game/Ilhas.rbxlx` é a cópia local vinculada ao Studio. A versão original da Ilha Tropical está no histórico Git. A Ponta da Vigília tem praia, rochas, vegetação costeira, nascimento em solo firme, farol e cais com acesso pelo gramado ou pela praia.
- **Código** — A câmera enquadra o farol ao nascer. `src/Combate.luau` controla no servidor a espada, o fôlego, a guarda, a esquiva e o saqueador na costa oeste. O cliente oferece atalhos e botões de combate. Os módulos de travessias, equipamentos e técnicas continuam disponíveis para integração conforme o escopo.
- **Testes confirmados** — nascimento, renascimento, ida ao farol, ida e volta pelas duas rotas do cais, teclado no PC e controle de toque no Galaxy A06 emulado. A rota direta foi verificada com o emulador na horizontal e na vertical. O enquadramento final foi conferido no PC e no emulador na vertical. O jogo ainda precisa de teste em aparelho físico.
- **Combate verificado** — no PC, atalho de ataque, defesa com redução de dano, esquiva de 4,6 studs e derrota em três golpes válidos. No Galaxy A06 emulado, os três botões enviaram as ações. O teste integrado da missão ainda está pendente.
- **Próxima etapa** — integrar a vigia, a primeira missão, a recompensa única de XP, moedas e botas e o inventário em `docs/jogo.md`.
- **Planejado** — atributos e persistência, catálogo de equipamentos, baús de gameplay, barco e novas ilhas. Os valores e as chances em `docs/jogo.md` são propostas. O mapa segue sem publicação no Roblox.
