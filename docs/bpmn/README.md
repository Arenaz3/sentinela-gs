# Processo principal (BPMN) — Sentinela

> **Processo:** *Monitorar região e emitir alerta de queimada*
> Modelagem do fluxo central do **Sentinela — Monitoramento Orbital de Queimadas**, coerente com a [SPEC §9](../SPEC.md).
> Global Solution 2026/1 · turma **3SIOA** · **Grupo 46**.

Este diretório contém o processo de negócio principal do Sentinela em três formatos coerentes entre si:

| Arquivo | Formato | Uso |
|---|---|---|
| [`processo-principal.svg`](./processo-principal.svg) | SVG (dark mode) | Diagrama pronto para o relatório técnico e apresentação. |
| [`processo-principal.bpmn`](./processo-principal.bpmn) | BPMN 2.0 XML | Abre/edita no [bpmn.io](https://demo.bpmn.io) e no Camunda Modeler. |
| `README.md` | Markdown + Mermaid | Documentação e diagrama que renderiza direto no GitHub. |

---

## Raias (lanes)

O processo é colaborativo e distribui as atividades entre quatro participantes (SPEC §9):

| Raia | Papel |
|---|---|
| **Usuário / Cidadão** | Define o que monitorar — cadastra a região de interesse. |
| **App Sentinela** | Núcleo automatizado: requisita dados, aplica fallback, classifica risco, avalia raio/severidade e dispara alertas. |
| **NASA FIRMS (satélites)** | Fonte orbital de dados abertos — sensores MODIS (Terra/Aqua) e VIIRS (Suomi-NPP/NOAA-20) detectam focos e a API retorna CSV. |
| **Defesa Civil** | Recebe focos priorizados de alta severidade e aciona a resposta no solo. |

Eixo conceitual: **órbita → dado → alerta → ação**.

---

## Fluxo passo a passo

1. **(Usuário)** Cadastra a região de interesse — nome, coordenada e raio (RF03/RF08).
2. **(App)** A cada ciclo de atualização, requisita os focos de calor à NASA FIRMS para o período selecionado (24h/48h/7d — RF01/RF02).
3. **(FIRMS)** Os satélites MODIS/VIIRS detectam focos e a API retorna os dados em CSV (RNF05 — dados abertos).
4. **(App) — Gateway 1 · `Dado recebido com sucesso?`**
   - **Não** → usa o **dataset de amostra** embarcado (fallback offline — RNF03).
   - **Sim** → segue.
5. **(App)** Normaliza os focos (MODIS/VIIRS) e **classifica o risco** de cada um — baixo/médio/alto pela heurística FRP × confiança (RF09, RNF08).
6. **(App) — Gateway 2 · `Foco dentro do raio de alguma região?`**
   - **Não** → **aguarda o próximo ciclo** de atualização (volta ao passo 2).
   - **Sim** → segue.
7. **(App)** Emite **alerta in-app/notificação** ao usuário e calcula a **severidade** agregada da região (RF04).
8. **(App) — Gateway 3 · `Severidade = alta?`**
   - **Não** → apenas **registra no painel** (dashboard agregado — RF06) e encerra o ciclo.
   - **Sim** → **encaminha o foco priorizado** ao painel da Defesa Civil (RF07).
9. **(Defesa Civil)** Avalia a prioridade e **despacha a equipe / aciona a resposta**.
10. **Fim.**

> Os três gateways são **exclusivos (XOR)**: exatamente um ramo de saída é seguido em cada decisão.

---

## Diagrama (Mermaid)

```mermaid
flowchart LR
  subgraph U["Usuário / Cidadão"]
    START((Início))
    T1["Cadastrar região de interesse<br/>(nome, coordenada, raio)"]
  end

  subgraph APP["App Sentinela"]
    T2["Requisitar focos à NASA FIRMS<br/>(período selecionado)"]
    G1{"Dado recebido<br/>com sucesso?"}
    TA["Usar dataset de amostra<br/>(fallback offline)"]
    T4["Normalizar e<br/>classificar risco"]
    G2{"Foco dentro do raio<br/>de alguma região?"}
    TW["Aguardar próximo<br/>ciclo de atualização"]
    T5["Emitir alerta e<br/>calcular severidade"]
    G3{"Severidade<br/>= alta?"}
    TP["Registrar no painel<br/>(dashboard)"]
    T6["Encaminhar foco<br/>priorizado"]
  end

  subgraph FIRMS["NASA FIRMS (satélites)"]
    T3["Detectar focos MODIS/VIIRS<br/>e retornar CSV"]
  end

  subgraph DC["Defesa Civil"]
    T7["Avaliar prioridade e<br/>despachar equipe / resposta"]
    END(((Fim)))
  end

  START --> T1 --> T2 --> T3 --> G1
  G1 -- Sim --> T4
  G1 -- Não --> TA --> T4
  T4 --> G2
  G2 -- Não --> TW --> T2
  G2 -- Sim --> T5 --> G3
  G3 -- Não --> TP --> END
  G3 -- Sim --> T6 --> T7 --> END
```

---

## Notação BPMN utilizada

- **Evento de início** (círculo fino) na raia do Usuário — cadastro da região dispara o ciclo.
- **Tarefas** (retângulos arredondados) — atividades de cada participante.
- **Gateways exclusivos** (losangos com `×`) — três decisões binárias (Sim/Não).
- **Evento de fim** (círculo grosso) na raia da Defesa Civil.
- **Fluxos de sequência** (setas) — ordem de execução; ramos de gateway rotulados com **Sim/Não**.
- O laço **G2 → "Aguardar próximo ciclo" → "Requisitar focos"** representa o monitoramento contínuo.

## Paleta (dark mode)

`#0D1117` fundo · `#161B22` superfície · `#21262D` superfície alt · `#30363D` borda · `#E6EDF3` texto · `#8B949E` texto suave · `#F0883E` fogo/alerta · `#58A6FF` dado/satélite · `#F85149` risco alto · `#3FB950` estável.

---

## Como abrir / editar

- **Visualizar:** abra `processo-principal.svg` no navegador ou veja o Mermaid acima direto no GitHub.
- **Editar o modelo:** importe `processo-principal.bpmn` em [demo.bpmn.io](https://demo.bpmn.io) ou no **Camunda Modeler**.

## Rastreabilidade com os requisitos

| Etapa do processo | Requisitos (SPEC) |
|---|---|
| Cadastrar região | RF03, RF08, RNF07 |
| Requisitar focos / período | RF01, RF02, RNF05 |
| Detectar focos (MODIS/VIIRS → CSV) | RNF05 |
| Gateway 1 → dataset de amostra | RNF03 |
| Classificar risco | RF09, RNF08 |
| Gateway 2 → alerta por região | RF04 |
| Registrar no painel | RF06 |
| Gateway 3 → foco priorizado | RF07 |
| Avaliar e despachar (Defesa Civil) | RF07 |
