---
name: fechar-deploy
description: Use depois do OK humano no PR, para fechar o ciclo com segurança — merge, deploy, conferência de que migração e função realmente subiram, e limpeza da branch. Triggers — "/fechar-deploy", "fecha o deploy", "pode mergear", "sobe pra produção", "confere se subiu tudo". NÃO usar antes do review estar fechado (use /pr-pronto) nem para ação 🔴 de banco sem aprovação.
---

# Fechar deploy — só termina quando estiver comprovado que subiu

O erro clássico não é errar o deploy, é **achar** que deu certo. Aqui todo passo termina
com prova.

## Pré-condições (sem elas, não começa)
- PR com CI verde e review fechado.
- OK humano explícito pra mergear.
- Portão de qualidade rodado agora, não "de manhã".

## Passo a passo

### 1. Merge
```bash
gh pr checks        # confirme verde AGORA
gh pr merge --squash --delete-branch=false
```
Não apague a branch ainda.

### 2. Deploy
Rode o processo de deploy do projeto. Capture a saída — ela é a prova, não a sua memória.

### 3. Reconciliar (a parte que quase ninguém faz)
Compare **o que o repositório diz** com **o que o ambiente tem**:

- **Migrações:** liste as do repositório e as aplicadas no banco. Toda migração do repo
  aparece no ambiente? A que faltou, aplique respeitando o risco — 🟢 e 🟡 direto, 🔴 para
  e pede aprovação.
- **Funções/serviços:** cada função que mudou foi publicada? Confira versão e horário da
  publicação, não só o "deploy concluído".
- **Variáveis de ambiente:** o que o código novo lê existe no ambiente?

Achou diferença, resolva e reconcilie de novo. Só siga quando as duas listas baterem.

### 4. Fumaça
Abra o caminho crítico do produto e confirme que funciona. Um clique de verdade vale mais
que dez logs verdes.

### 5. Follow-up
O que ficou pendente vira **PR novo**, um tema por PR, só o que é seguro e claro. Nada de
enfiar correção solta direto na branch principal.

### 6. Limpeza
Apague a branch **somente** se não restou nenhuma pendência aberta. Sobrou algo? A branch
fica e você diz o que falta.

## Regras invioláveis
- Nenhuma ação 🔴 (apagar tabela/coluna com dado, limpar tabela, abrir acesso, mexer em
  autenticação ou cobrança) sem aprovação humana explícita, com SQL e plano de rollback à vista.
- Nunca declare "subiu" sem a reconciliação da etapa 3.
- Se algo falhar no meio, **pare e avise** com a saída do erro. Deploy pela metade é pior
  que deploy adiado.
- Nunca delegue esta skill pro modelo barato ou pro OpenCode — o custo do erro é alto demais.
