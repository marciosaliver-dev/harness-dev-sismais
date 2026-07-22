---
name: design-system
description: Use antes de criar ou alterar qualquer interface, página HTML, slide, e-mail, landing page, dashboard ou material visual. Define paleta, tipografia, escala de tamanho, espaçamento e regras de layout que evitam os erros clássicos (texto pequeno demais, cor fora da marca, elemento sobreposto). Triggers — "cria uma tela", "monta uma landing", "faz um HTML", "ajusta o layout", "revisa o visual", "que cor usar", "não está com cara da marca", "melhora essa página".
---

# Design System

Tudo que aparece na tela usa estes tokens. Se algo não estiver aqui, não invente: pergunte.

> **Trocando pela sua marca?** Mexa só na seção **Tokens** abaixo e no arquivo
> `tokens.css`. O resto do documento (escala, layout, regras) vale pra qualquer marca.

## Tokens

| Papel | Cor | Uso |
|---|---|---|
| Primária | `#10293F` (navy) | fundo de cabeçalho, texto de título, base da marca |
| Secundária | `#45E5E5` (cyan) | destaque, link, ícone, borda ativa, palavra em destaque no título |
| Destaque | `#FFB800` (yellow) | **só** botão principal e selo. Nunca em bloco grande |
| Texto | `#1A2632` sobre claro · `#FFFFFF` sobre navy | corpo |
| Texto suave | `#5A6B7A` | legenda, apoio |
| Fundo | `#FFFFFF` · alternado `#F5F8FA` | seções |
| Borda | `#E1E8ED` | cartão, divisória |
| Sucesso `#0E9F6E` · Atenção `#F59E0B` · Erro `#DC2626` | | apenas estado do sistema |

**Fontes:** Poppins (títulos, 600/700) + Inter (corpo, 400/500).

**Proibido:** vermelho puro `#FF0000`, verde claro tipo `#00FF00`, dourado, gradiente
genérico roxo-rosa, cor fora desta tabela. Amarelo é a **terceira** opção — o destaque
padrão de um título é o cyan, não o amarelo.

## Escala de tamanho — pense em telão de reunião

Erro mais comum é fonte pequena. Mínimos, não sugestões:

| Elemento | Tamanho |
|---|---|
| Corpo de texto | **18px** (nunca abaixo de 16px) |
| Título de página | **30px+** |
| Título de seção | 24px |
| Número de indicador (KPI) | **46px+** |
| Célula de tabela | 16–17px |
| Legenda / rodapé | 14px (mínimo absoluto) |
| Área clicável | **40×40px** no mínimo |

Altura de linha: 1.5 no corpo, 1.2 em título. Largura de leitura: 65–75 caracteres.

## Espaçamento

Escala de 4: `4 · 8 · 12 · 16 · 24 · 32 · 48 · 64 · 96`. Nada de valor solto tipo 13px.
Respiro entre seções: 64px no desktop, 40px no celular.

## Regras de layout

1. **Hero sem sobreposição.** Cabeçalho com `padding-bottom: 48px`. O primeiro cartão que
   sobe por cima usa `margin-top: -28px` e `z-index: 3`. No celular, **sem** sobreposição —
   empilha normal.
2. **Hierarquia visível em 2 segundos.** Título grande, uma ação principal em destaque, o
   resto secundário. Dois botões com o mesmo peso = nenhum é o principal.
3. **Botão parece botão.** Fundo sólido, canto 8px, altura 44px, texto que diz o que
   acontece ("Salvar cliente", não "Salvar").
4. **Estado sempre visível.** Vazio, carregando e erro são telas de verdade, não um
   espaço em branco. Erro fala o que fazer, não só o que quebrou.
5. **Validação na hora**, no campo, enquanto digita. Nunca surpresa depois do clique.
6. **Zero tooltip.** Se precisa de tooltip pra entender, redesenhe.
7. **Tabela larga rola dentro dela mesma** (`overflow-x: auto`). A página nunca rola
   pro lado.
8. **Contraste mínimo 4.5:1** em texto. Cyan sobre branco não passa — use navy no texto e
   cyan só como acento ou sobre navy.

## Modo claro e escuro

Se a tela tem tema escuro, o fundo é o navy `#10293F`, o texto vira branco e o cyan ganha
força. Nunca inverta só o filtro — ajuste cor por cor.

## Mobile e PWA

Toda tela funciona no desktop **e** no celular — mobile não é o desktop encolhido.

1. **Alvo de toque 44×44px** no mínimo, com respiro entre eles pra não errar o clique.
2. **Teclado virtual não tapa** o campo ativo nem o botão de enviar. Tipo de teclado casa com o
   campo (numérico, e-mail).
3. **Sem rolagem horizontal na página.** Conteúdo largo (tabela, gráfico) rola dentro do próprio
   bloco (`overflow-x: auto`).
4. **Respiro entre seções:** 64px no desktop, 40px no celular.
5. **PWA:** instalável e app-like, sim; não prometa comportamento nativo que a web não sustenta.

## Estados de tela (nunca deixe em branco)

Vazio, carregando e erro são telas de verdade. **Vazio** explica o que aparece ali e traz a ação
de criar o primeiro item. **Carregando** usa esqueleto ou indicador. **Erro** diz o que fazer,
não só o que quebrou, e oferece tentar de novo. Para o detalhe de UX de cada estado, fluxo e
heurística, o árbitro é a skill `ux-ui`.

## Arquivos prontos

- `tokens.css` — variáveis CSS, é só importar
- `tailwind.preset.js` — preset do Tailwind com as mesmas cores e fontes

## Antes de entregar, confira

- [ ] Cor fora da tabela? Nenhuma.
- [ ] Corpo de texto com 18px?
- [ ] Uma ação principal clara na tela?
- [ ] Estados vazio, carregando e erro existem?
- [ ] Funciona no celular sem rolagem lateral?
- [ ] Uma criança de 10 anos entende o que fazer em 2 segundos?
