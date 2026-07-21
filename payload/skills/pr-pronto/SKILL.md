---
name: pr-pronto
description: Use quando existir um PR aberto (ou uma branch pronta pra virar PR) e a meta for deixá-lo seguro pra merge — roda um painel de review em paralelo, aplica as correções e só para quando os 8 critérios de merge-safety estiverem verdes. Triggers — "/pr-pronto", "revisa o PR", "deixa o PR pronto", "finaliza o PR", "esse PR pode entrar?", "review e corrige". NÃO usar para abrir PR do zero nem para review só de leitura sem aplicar nada.
---

# PR pronto — review multiagente até ficar seguro pra merge

Objetivo: sair de "acho que está bom" para "está verificado". Sem travar merge por
detalhe cosmético.

## Os 8 critérios de merge-safety

Um PR só está pronto quando todos passam:

1. **CI verde** — nenhuma checagem falhando ou pendente.
2. **Review sem bloqueio** — todo apontamento sério foi resolvido ou respondido.
3. **Branch atualizada** com a base, sem conflito.
4. **Testes do que mudou** — comportamento novo tem teste; bug corrigido tem teste que
   falhava antes.
5. **Migração segura** — reversível, com rollback escrito. Nada 🔴 sem aprovação humana.
6. **Sem segredo** — nenhuma chave, token, senha ou webhook no diff.
7. **Escopo controlado** — o diff faz o que o título promete e nada além.
8. **Reversível** — dá pra desfazer com um revert sem quebrar o resto.

## Passo a passo

### 1. Ler o terreno
```bash
gh pr view --json title,body,files,statusCheckRollup
gh pr diff
```
Se não houver PR, trabalhe com `git diff <base>...HEAD`.

### 2. Painel de review em paralelo
Dispare os revisores ao mesmo tempo, cada um com uma lente. Modelo diferente erra
diferente — variar ajuda mais que repetir.

| Lente | O que procura |
|---|---|
| Bugs | erro de lógica, caso de borda, nulo, condição invertida |
| Segurança | injeção, controle de acesso, dado exposto, segredo no código |
| Testes | o que mudou está coberto? teste que sempre passa? |
| Performance | consulta N+1, laço caro, render desnecessário |
| UX | microcopy, estado vazio/erro, acessibilidade, contraste |

**Segurança nunca sai do modelo mais forte.** Volume mecânico pode ir pro modelo barato
ou pro OpenCode (veja a skill `roteador-opencode`).

### 3. Verificar antes de corrigir
Cada apontamento passa por uma pergunta: **qual entrada concreta quebra isso?** Se não dá
pra escrever o cenário de falha, o apontamento morre ali. Isso mata o achado bonito e falso.

### 4. Aplicar
- Corrija o que é real e está **dentro do escopo do PR**.
- O que é bom mas foge do escopo vira **outro PR** — anote e siga.
- Rode o portão de qualidade (lint, typecheck, teste) depois de cada rodada.

### 5. Fechar
Mostre o resumo: o que foi apontado, o que foi corrigido, o que virou follow-up, e os 8
critérios com ✅ ou ❌. **Pare aqui e espere o OK humano** antes de mergear.

## Regras invioláveis
- Nunca mergeie, faça push forçado ou deploy sem o OK explícito.
- Nunca declare verde sem ter rodado a verificação e visto a saída.
- Nunca "corrija" alargando o escopo do PR.
- Achado sem cenário de falha concreto não vira correção.
