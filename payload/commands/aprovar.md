---
description: Executa o último plano apresentado por /fazer — com verificação obrigatória ao final
argument-hint: [opcional: "com ajuste: ..."]
---

# /aprovar — executa o plano aprovado

Argumento opcional: $ARGUMENTS — se vazio, executa o plano como apresentado. Se contiver
"com ajuste: ..." ou texto descritivo, aplica o ajuste antes de executar.

Pré-requisito: deve haver um plano apresentado por `/fazer` na conversa. Se não houver,
peça para a pessoa descrever o que quer.

Invoque a skill `aprovar` e siga o protocolo:

1. **Implementar** exatamente o que o plano descreve — nada fora do escopo.
2. **Verificar** ao final: se o projeto tiver testes/lint/checagem, rode e corrija até passar.
   Nunca declare "pronto" com verificação vermelha.
3. **Reality check**: a entrega faz o que o plano dizia? Efeitos colaterais? Princípios respeitados?
4. **Resumo final**: o que mudou, verificações e próximos passos sugeridos.

**Nunca** rode `git commit`, `git push` ou abra PR sem a pessoa pedir explicitamente depois do pronto.
