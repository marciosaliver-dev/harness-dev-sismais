---
description: Manda a execução da tarefa pro OpenCode (Kimi Code ou GLM) — o Claude planeja, confere e assume no final
---

Use a skill `roteador-opencode`.

Pedido do usuário: $ARGUMENTS

Faça nesta ordem:
1. Confirme que o `opencode` responde (`opencode models`). Se não responder, avise em uma linha e execute no Claude mesmo.
2. Monte o plano no Claude (arquivos, critério de aceite, portão de qualidade).
3. Escreva `.claude/handoff-opencode.md` autocontido, com os guardrails.
4. Delegue com `opencode run`, escolhendo o modelo pela tabela da skill.
5. Reassuma: leia o diff, rode o portão de qualidade você mesmo e faça o review final.

Nunca delegue ação irreversível (deploy, merge, apagar dado, cobrança).
