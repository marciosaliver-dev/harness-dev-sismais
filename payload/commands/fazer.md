---
description: Refina um pedido em linguagem natural, mostra um plano enxuto e aguarda /aprovar
argument-hint: [descreva o que você quer]
---

# /fazer — do pedido ao plano (sem executar nada)

Argumento: $ARGUMENTS — descrição livre do que você quer.

Se vazio, pergunte: **"O que você quer fazer? Descreva como falaria com um colega."**

Invoque a skill `fazer` e siga o protocolo dela:

1. **Refinar** o pedido (mentalmente).
2. **Ler** o `CLAUDE.md` do projeto/pasta para respeitar contexto, idioma e princípios.
3. **Explorar** o material relevante (somente leitura).
4. **Apresentar um plano enxuto**: 📌 O que entendi · 🎯 O que vai mudar · 📁 Onde · 🛡️ Riscos · ⏱️ Esforço · 🚀 até 5 melhorias óbvias · ✅ Próximo passo.
5. **PARAR** e aguardar `/aprovar`.

Esta skill **nunca escreve, edita ou executa** nada — apenas lê, pensa e propõe.
