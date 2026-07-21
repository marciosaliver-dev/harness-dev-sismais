---
description: Fecha o ciclo depois do OK — merge, deploy, reconciliação do que subiu e limpeza da branch
---

Use a skill `fechar-deploy`.

Contexto extra do usuário: $ARGUMENTS

Confirme o OK humano antes de mergear. Depois do deploy, faça a reconciliação: toda migração do
repositório está aplicada no ambiente? Toda função que mudou foi publicada? Só declare "subiu"
com essa conferência feita, e só apague a branch se não restar pendência.

Nenhuma ação 🔴 sem aprovação explícita.
