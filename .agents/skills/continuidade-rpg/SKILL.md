---
name: continuidade-rpg
description: Preserve e retome o estado essencial do RPG entre sessões ou quando o usuário pedir um checkpoint.
---

# Continuidade do RPG

Use no fim de uma etapa, antes de trocar de sessão ou quando solicitado. Leia docs/estado-atual.md e confira somente as fontes necessárias para a tarefa. O estado atual dos arquivos e do Studio prevalece sobre o resumo quando divergirem.

1. Confira o branch, as alterações relevantes e o último commit. Se o Studio estiver envolvido, confira o estado e a cópia local quando estiverem disponíveis.
2. Atualize docs/estado-atual.md com o objetivo, decisões, progresso confirmado, testes com resultado, pendências, arquivos relevantes e o próximo passo. Diferencie propostas de funcionalidades testadas.
3. Mantenha o resumo curto, atualize o conteúdo existente e referencie os arquivos em vez de duplicar código ou histórico. Nunca inclua senhas, chaves, dados pessoais ou credenciais no repositório público.
4. Siga as instruções de commit do projeto. Se não houve mudança real no estado, não crie um commit vazio. Ao retomar, verifique se o resumo está atualizado e prossiga com o pedido do usuário sem exigir uma confirmação adicional desnecessária.

Para preservar contexto, procure arquivos por nome ou trechos antes de ler arquivos extensos. Limite logs ao necessário para diagnóstico e amplie a inspeção quando o trabalho exigir. Rode testes relevantes e não sacrifique verificação para economizar tokens. Não crie subagentes, integrações ou serviços apenas para reduzir custo.
