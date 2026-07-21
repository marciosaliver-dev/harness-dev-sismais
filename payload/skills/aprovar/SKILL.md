---
name: aprovar
description: Use quando a pessoa disser "/aprovar", "aprovado", "pode", "manda ver", "executa" ou variações que autorizam executar o último plano apresentado pela skill fazer. Também com "/aprovar com ajuste: X". Executa o plano e roda a verificação ao final.
---

# aprovar — executa o plano aprovado

Só rode **depois** de a skill `fazer` ter apresentado um plano. Se não houver plano recente,
peça para a pessoa descrever o que quer e dispare `fazer` antes.

## Modos

- "aprovado" / "pode" / "vai" → executa o plano exatamente como apresentado.
- "com ajuste: <texto>" → aplica o ajuste e executa.
- "não" / "deixa pra lá" → descarta sem executar.

## Execução

1. **Implementar** seguindo exatamente o plano. Não adicione mudanças fora do escopo.
   Se a implementação revelar que o plano subestimou a complexidade, **pare** e proponha revisão.
2. **Verificar (obrigatório)** antes de declarar "pronto":
   - Se o projeto tiver lint/typecheck/testes, rode-os.
   - Corrija e revalide se algo falhar. **Nunca** marque como pronto com verificação vermelha.
3. **Reality check**: a entrega faz o que o plano dizia? Efeitos colaterais inesperados?
   Os princípios do `CLAUDE.md` foram respeitados?
4. **Resumo final**: o que mudou, verificações e próximos passos.

## Regras invioláveis

- **Nunca** rode `git commit`, `git push` ou abra PR sem pedido explícito depois do pronto.
- **Nunca** faça ações irreversíveis ou em produção sem confirmação.
