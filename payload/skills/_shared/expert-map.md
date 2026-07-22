# Mapa tarefa → especialista (fonte compartilhada)

Fonte única de "qual agente ou skill especialista carregar por tipo de tarefa". As skills
`/auto`, `/auto-smart`, `/prosseguir`, `/pr-pronto` e `/fechar-deploy` referenciam **este
arquivo** — não duplicam o mapa. Editar aqui vale pra todas de uma vez.

Regra de ouro: **todo agente que implementa ou decide carrega o especialista da linha antes
de codar/decidir** (via a tool `Skill` para skills, ou disparando o agente via `Task`/`Agent`),
pra aplicar a boa prática do domínio como obrigação, não sugestão. Tarefa que cruza domínios
carrega o primário + os secundários.

## Mapa (usa os agentes e skills deste pacote)

| Domínio da tarefa | Agente / skill a carregar | Aplica em |
|---|---|---|
| **Frontend / componente / tela / estado** | agente `frontend-developer` (+ skill `design-system` e `ux-ui` se toca UI visível) | telas, componentes, hooks, wiring de front |
| **UX / usabilidade / layout / fluxo / redesign** | skill `ux-ui` + skill `design-system` | qualquer mudança visível ao usuário |
| **Backend / API / lógica de negócio / worker** | agente `backend-developer` | serviços, contratos, regra de negócio, integração |
| **Banco / schema / migração / índice / query lenta** | agente `dba` | DDL, políticas de acesso, migrations versionadas, tuning |
| **Segurança / auth / dado sensível / rate limit** | agente `security-analyst` | tudo que toca dado sensível, auth, controle de acesso |
| **Mobile (Android / iOS / multiplataforma)** | agente `android-developer` · `ios-developer` · `cross-platform-mobile` | app nativo e híbrido |
| **Desktop** | agente `desktop-developer` | aplicação desktop |
| **Performance / render / memory leak / escala** | agente `tech-lead` (+ `dba` se for query) | front lento, memória, tráfego alto |
| **DevOps / CI/CD / container / deploy / ambiente** | agente `devops-engineer` | pipeline, Docker, ambiente |
| **Observabilidade / log / métrica / trace / alerta** | agente `observability-engineer` | monitoramento e telemetria |
| **Custo de nuvem / de modelo** | agente `finops-engineer` | orçamento de infra e de IA |
| **Refatorar / reduzir acoplamento / arquitetura** | agente `tech-lead` | reorganização estrutural sem mudar comportamento |
| **Teste / automação / regressão** | agente `qa-engineer` | plano de teste, cobertura, e2e |
| **Documentação / README / changelog** | agente `tech-writer` | docs e notas de versão |
| **Escopo / requisito / ritmo do time** | agente `product-manager` · `business-analyst` · `scrum-master` | recorte de produto e processo |
| **Acessibilidade (auditoria de UI)** | subagente `wcag-auditor` — **criar sob demanda** (não vem registrado) | fan-out de UI: contraste, foco, teclado, `aria-*`, alvo de toque |
| **Lote mecânico** (rename, boilerplate, docs, lint-fix) | nenhum especialista (pode rodar no modelo barato) | trabalho repetitivo sem decisão de design |

## Lentes de review (fan-out sempre em paralelo)

O `/pr-pronto` usa a taxonomia **bugs / segurança / testes / performance / UX** — cada lente
vira um revisor independente que tenta refutar a entrega.

| Lente | Agente | Modelo |
|---|---|---|
| Correção / bugs / manutenção | agente `code-reviewer` | o mais forte da sessão |
| Segurança + verificação adversarial | agente `security-analyst` | **o mais forte, sempre** |
| Cobertura de teste | agente `qa-engineer` | herda a sessão |
| Performance (N+1, render, query pesada) | agente `tech-lead` / `dba` | herda a sessão / barato na rota OpenCode |
| UX (só se toca UI) | skill `ux-ui` + agente `ux-designer` | herda a sessão / executor |

## Regras invioláveis do mapa

- **Só carregar agente ou skill que EXISTE** no ambiente. O `wcag-auditor` é a única exceção:
  é **criado sob demanda** (subagente novo em `.claude/agents/wcag-auditor.md`) antes de usar —
  nunca dispare um `agentType` que não está registrado.
- **Review e segurança nunca descem de modelo.** No Claude Code (padrão), o mais forte da
  sessão sempre. A rota barata (OpenCode/GLM) só entra em volume mecânico ou segunda opinião,
  nunca na segurança.
- Tarefa sem domínio claro → explore o que já existe + levante 2–3 opções antes de decidir o
  especialista.
- Este arquivo é a fonte da verdade: as skills referenciam, não copiam.
