---
name: ux-ui
description: Use ao criar, redesenhar, revisar, criticar ou ajustar telas, layout, formulário, listagem, modal, wizard ou fluxo. Também quando mencionar UX, usabilidade, carga cognitiva, heurísticas Nielsen, Steve Krug, "não me faça pensar", feedback visual, estados vazios/loading/erro, navegação confusa, responsividade, mobile, PWA, offline. Dispare em "critica essa tela", "revisa o fluxo", "reduz cliques", "essa tela está confusa". Para tokens visuais (cor, tipografia, espaçamento, tamanho), o árbitro é a skill `design-system`.
---

# UX/UI — princípios de decisão de tela

Filtro de usabilidade para qualquer decisão de interface. Aqui você decide **o que a tela
comunica** e **como o usuário a entende**. Para cor, tipografia, tamanho e espaçamento, o árbitro
é a skill `design-system` — não invente token, consulte lá.

## A regra que vale mais que todas

**Uma criança de 10 anos usa sem manual, sem treino, sem perguntar.** Se ela pensa mais de 2
segundos "o que faço aqui?", a tela está errada. Não é simplificar o conteúdo, é tirar o atrito
de entender o caminho.

## Heurísticas que filtram decisão duvidosa

Nielsen + Krug, na prática. Quando estiver na dúvida entre duas telas, a que **faz o usuário
pensar menos** vence — a menos que a outra tenha um ganho operacional claro que compense.

1. **Visibilidade do estado.** O usuário sempre sabe onde está, o que o sistema está fazendo e o
   que vem depois. Nada acontece em silêncio.
2. **Linguagem do usuário, não do sistema.** Palavras do negócio, não jargão técnico interno.
   "Salvar cliente", não "Persistir entidade".
3. **Controle e liberdade.** Saída clara de qualquer estado; desfazer quando viável; confirmação
   antes de ação destrutiva.
4. **Consistência.** O mesmo padrão faz a mesma coisa em toda a tela. Não reinvente um botão que
   já existe.
5. **Prevenir erro antes de tratar erro.** Validação enquanto digita, campo com formato claro,
   opção impossível desabilitada. Melhor não deixar errar do que explicar o erro depois.
6. **Reconhecer, não lembrar.** O que o usuário precisa está à vista; ele não decora passos entre
   telas.
7. **Ação principal evidente.** Uma ação em destaque por tela. Dois botões com o mesmo peso =
   nenhum é o principal.
8. **Feedback imediato.** Toda ação responde na hora — sucesso, erro ou carregando. Nunca
   surpresa depois do clique.

## Estados são telas de verdade, não sobra

Toda listagem, formulário ou painel cobre, no mínimo:

- **Carregando** — esqueleto ou indicador, não a tela em branco.
- **Vazio** — explica o que aparece ali e como criar o primeiro item (com a ação à mão).
- **Erro** — diz o que fazer, não só o que quebrou. Oferece tentar de novo.
- **Sucesso** — confirmação visível do que aconteceu.
- **Offline / sincronizando** (quando aplicável) — o usuário sabe que está desconectado e o que
  fica pendente.

## Mobile e PWA são requisito, não opcional

Toda tela nova funciona bem no desktop **e** no celular — e mobile não é o desktop encolhido.

- **Toque:** alvo de no mínimo 44×44px, espaçamento que evita clique errado, ação principal ao
  alcance do polegar.
- **Teclado virtual:** não pode tapar o campo ativo nem o botão de enviar; o tipo de teclado casa
  com o campo (numérico, e-mail).
- **Viewport e rolagem:** nada de rolagem horizontal na página; tabela larga rola dentro dela
  mesma.
- **Interrupção:** ligação, troca de app ou tela bloqueada não podem perder o que o usuário
  digitou.
- **PWA:** não prometa comportamento nativo que a web não sustenta com confiabilidade. Instalável,
  offline básico e app-like, sim; "igual app da loja" em tudo, não.

## Antipadrões — evite

- UI "bonita" sem justificativa operacional.
- Quebrar um padrão que já existe sem ganho claro.
- Depender da memória do usuário entre telas.
- Esconder ou empatar a ação principal.
- Ignorar estado vazio, erro, loading, offline ou reconexão.
- Tratar mobile como redução visual do desktop.
- Mudar componente base pra resolver um caso pontual — ajuste no ponto de uso.
- Tooltip pra explicar o que a tela deveria dizer sozinha. Precisou de tooltip, redesenhe.

## Formato de resposta (quando pedirem proposta ou crítica de tela)

1. objetivo da tela ou fluxo;
2. ação principal;
3. estrutura recomendada (listagem / formulário / wizard / modal e por quê);
4. estados essenciais (carregando, vazio, erro, offline quando aplicável);
5. impacto em mobile/PWA, se houver;
6. trade-offs ou riscos, com a recomendação e o motivo.

## Checklist antes de entregar

- [ ] A ação principal está evidente e o usuário sabe onde está e o que vem depois?
- [ ] Uma criança de 10 anos entende o que fazer em 2 segundos?
- [ ] Linguagem do negócio, sem jargão técnico vazando pro usuário?
- [ ] Estados carregando, vazio e erro existem (e offline, se aplicável)?
- [ ] Funciona no celular sem rolagem lateral e com o teclado virtual aberto?
- [ ] Ação destrutiva tem confirmação e, quando dá, desfazer?
- [ ] Usou os tokens da skill `design-system` em vez de inventar cor/tamanho?
