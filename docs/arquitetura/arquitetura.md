# Arquitetura — Sentinela

> Monitoramento Orbital de Queimadas · Global Solution 1º semestre 2026 — turma 3SIOA, Grupo 46.
> Documento coerente com [`SPEC.md`](../SPEC.md) §7 (Arquitetura) e §10 (Estrutura do repositório).

O Sentinela é um aplicativo **híbrido (Android, iOS e Web)** escrito em **Flutter/Dart**,
organizado em uma **arquitetura em camadas (layered / clean-ish)** com gerência de estado
por `provider` (`ChangeNotifier`). O dado de satélite real (NASA FIRMS) é traduzido em
alerta local e priorizado seguindo o eixo **órbita → dado → alerta → ação**.

O diagrama renderizado está em [`arquitetura.svg`](./arquitetura.svg). Abaixo, a versão
Mermaid (renderiza no GitHub) e a descrição textual de cada camada.

---

## Visão em camadas (Mermaid)

```mermaid
flowchart TB
    %% ---------- Fontes externas ----------
    subgraph EXT["Fontes externas"]
        direction TB
        FIRMS[("NASA FIRMS API<br/>MODIS · VIIRS · CSV")]
        OSM[("OpenStreetMap<br/>tiles do mapa")]
        PREFS[("shared_preferences<br/>armazenamento local")]
        ASSET[("assets/sample_hotspots.json<br/>dataset embarcado")]
    end

    %% ---------- UI ----------
    subgraph UI["UI — screens + widgets"]
        direction LR
        MAP["MapScreen"]
        DASH["OverviewScreen"]
        REG["RegionsScreen"]
        DC["DefesaCivilScreen"]
        DETAIL["HotspotDetailSheet"]
    end

    %% ---------- State ----------
    subgraph STATE["State — ChangeNotifier providers"]
        direction LR
        SET["SettingsProvider"]
        HOT["HotspotsProvider"]
        RGP["RegionsProvider"]
    end

    %% ---------- Repository ----------
    subgraph REPO["Repository"]
        HR["HotspotRepository<br/>ao vivo → fallback amostra"]
    end

    %% ---------- Data sources ----------
    subgraph DS["Data sources"]
        direction LR
        API["FirmsApi<br/>HTTP"]
        SAMPLE["SampleData<br/>asset JSON"]
        STORE["RegionStore<br/>shared_preferences"]
    end

    %% ---------- Models + Utils ----------
    subgraph DOMAIN["Models + Utils — domínio"]
        direction LR
        MHOT["Hotspot"]
        MREG["MonitoredRegion"]
        MALERT["RegionAlert"]
        MRISK["RiskLevel"]
        GEO["Geo · haversine"]
        RISK["RiskClassifier"]
    end

    %% ---------- Fluxo entre camadas ----------
    UI -->|observa| STATE
    HOT -->|refresh · usa| HR
    HR -->|usa| API
    HR -->|fallback| SAMPLE
    RGP <-->|persiste regiões| STORE
    SET -.->|MAP_KEY/tema| STORE
    API -->|normaliza| MHOT
    SAMPLE -->|normaliza| MHOT
    HOT -->|classifica| RISK
    RGP -->|cruza regiões × focos| GEO
    RGP --> MALERT
    MREG --> MALERT

    %% ---------- Conexões externas ----------
    API <-->|GET /api/area/csv| FIRMS
    SAMPLE -->|load| ASSET
    STORE <--> PREFS
    MAP -.->|tiles| OSM

    %% ---------- Estilos (paleta dark) ----------
    classDef ext     fill:#161B22,stroke:#58A6FF,stroke-width:1px,color:#E6EDF3,stroke-dasharray:4 3;
    classDef ui      fill:#21262D,stroke:#58A6FF,stroke-width:1px,color:#E6EDF3;
    classDef state   fill:#21262D,stroke:#F0883E,stroke-width:1px,color:#E6EDF3;
    classDef repo    fill:#21262D,stroke:#58A6FF,stroke-width:1.5px,color:#E6EDF3;
    classDef data    fill:#21262D,stroke:#3FB950,stroke-width:1px,color:#E6EDF3;
    classDef domain  fill:#0D1117,stroke:#30363D,stroke-width:1px,color:#E6EDF3;

    class FIRMS,OSM,PREFS,ASSET ext;
    class MAP,DASH,REG,DC,DETAIL ui;
    class SET,HOT,RGP state;
    class HR repo;
    class API,SAMPLE,STORE data;
    class MHOT,MREG,MALERT,MRISK,GEO,RISK domain;
```

> A dependência aponta sempre **de cima para baixo**: a UI observa o State, o State usa o
> Repository, o Repository usa as Data sources, e tudo se apoia nos Models/Utils do domínio.
> Nenhuma camada inferior conhece as superiores — isso sustenta a manutenibilidade e a
> testabilidade exigidas pelo RNF06.

---

## Camadas

### 1. UI — `screens/` + `widgets/`
Telas em Material 3 (dark mode por padrão, RNF04) que **apenas observam** os providers e
renderizam estado; não contêm regra de negócio.

- **MapScreen** — focos de calor em tempo real sobre tiles OpenStreetMap (tema escuro),
  coloridos por risco, com raios das regiões monitoradas e legenda (RF01).
- **OverviewScreen** — indicadores agregados em ledger ("Balanço Orbital": nº de focos, focos de
  risco alto, FRP total, regiões em alerta), barra de severidade empilhada (alto/médio/baixo),
  sparkline de "Atividade · 24 horas" (FRP agregado por hora, desenhada com `CustomPaint`) e chip
  de fonte (ao vivo/amostra) (RF06).
- **RegionsScreen** — CRUD de regiões monitoradas; uso de GPS para a localização atual (RF03, RF08).
- **DefesaCivilScreen** — lista priorizada por severidade (risco + FRP) com filtro por nível (RF07).
- **HotspotDetailSheet** — bottom sheet com detalhes técnicos do foco (coordenadas, data/hora UTC,
  satélite/sensor, dia/noite, confiança, FRP, brilho, badge de risco) (RF05).

Widgets reutilizáveis: `precision` (componentes da linguagem visual "Instrumento de Precisão":
ledger, barra de severidade e sparkline em `CustomPaint`). Design system em `theme/app_type.dart`
(tipografia Bricolage Grotesque + JetBrains Mono via `google_fonts`) e `widgets/precision.dart`.

### 2. State — `state/` (providers `ChangeNotifier`)
Camada de orquestração de UI e estado da aplicação.

- **SettingsProvider** — guarda MAP_KEY da FIRMS, tema e janela de tempo (24h/48h/7d) (RF02, RF10).
- **HotspotsProvider** — expõe `refresh(mapKey, dayRange)`, mantém a lista de focos e dispara a
  classificação de risco.
- **RegionsProvider** — mantém as regiões persistidas e calcula `alerts(hotspots)` cruzando
  regiões × focos (RF04).

### 3. Repository — `data/hotspot_repository.dart`
- **HotspotRepository** — orquestra a obtenção de focos. Tenta a fonte **ao vivo**
  (`FirmsApi.fetchArea`) e, em **qualquer falha** (sem chave, rede, quota, resposta inválida),
  recorre automaticamente ao **dataset de amostra** (`SampleData.load`). É o ponto único que
  decide a fonte ativa em tempo de execução — base da resiliência do RNF03.

### 4. Data sources — `data/`
- **FirmsApi** — cliente HTTP da NASA FIRMS:
  `GET /api/area/csv/{MAP_KEY}/{SOURCE}/{BBOX}/{DAY_RANGE}` (fontes `VIIRS_NOAA20_NRT`,
  `VIIRS_SNPP_NRT`, `MODIS_NRT`; bbox Brasil `-74,-34,-34,6`). Dado aberto e gratuito (RNF05).
- **SampleData** — carrega o asset `assets/sample_hotspots.json` (fallback offline, RNF03).
- **RegionStore** — persistência local via `shared_preferences` (regiões e MAP_KEY).

### 5. Models + Utils — `models/` + `utils/` (domínio)
Núcleo puro e testável, sem dependência de UI nem de I/O.

- **Models:** `Hotspot` (foco normalizado de MODIS/VIIRS), `MonitoredRegion` (nome, coordenada,
  raio em km), `RegionAlert` (resultado do cruzamento região × focos) e `RiskLevel`
  (`baixo`/`médio`/`alto`).
- **Utils:** `Geo` (distância **Haversine**, `distanceKm`) e `RiskClassifier` (heurística de risco).
  Ambos cobertos por testes unitários (`test/geo_test.dart`, `test/risk_test.dart`, RNF06).

---

## Fluxo de dados (SPEC §7)

1. `main()` carrega `SettingsProvider` (MAP_KEY) e `RegionsProvider` (regiões) persistidos via
   `shared_preferences`.
2. `HomeScreen` dispara `HotspotsProvider.refresh(mapKey, dayRange)`.
3. `HotspotRepository` tenta `FirmsApi.fetchArea(...)`; em qualquer falha recorre a
   `SampleData.load()` (fallback automático — RNF03).
4. Os focos são **normalizados** (MODIS/VIIRS → `Hotspot`) e **classificados** por
   `RiskClassifier`.
5. As telas observam os providers; `RegionsProvider.alerts(hotspots)` cruza regiões × focos via
   `Geo.distanceKm` (Haversine), produzindo `RegionAlert` com risco agregado e distância do foco
   mais próximo.

Resumo do eixo espacial: **órbita** (satélites MODIS/VIIRS) → **dado** (FIRMS CSV) → **alerta**
(classificação + cruzamento por região) → **ação** (priorização para a Defesa Civil).

---

## Heurística de classificação de risco (auditável)

Implementada em `RiskClassifier`, combina **FRP** (Fire Radiative Power, em MW — intensidade do
foco) e **confiança** (%) da detecção. A regra é determinística e auditável:

| Ordem | Condição | Resultado |
|-------|----------|-----------|
| 1 | `confiança < 40` | **baixo** (independente do FRP — RNF08) |
| 2 | `FRP ≥ 50` **ou** (`FRP ≥ 20` **e** `confiança ≥ 80`) | **alto** |
| 3 | `FRP ≥ 10` | **médio** |
| 4 | caso contrário | **baixo** |

A avaliação ocorre **em ordem**: a primeira condição satisfeita define o nível. A regra 1 garante
o **RNF08 (confiabilidade do dado)** — detecções de baixa confiança nunca escalam para risco alto.

### Risco de cluster / região
- O risco de uma região é o **maior risco** entre os focos dentro do seu raio.
- **5 ou mais** focos médios concentrados elevam a região para **alto** (concentração indica
  evento em propagação).

### Alerta por região
Para cada região, `RegionAlert.evaluate` mantém os focos cuja **distância Haversine** ao centro é
**≤ raio (km)**, calcula o risco agregado e a distância do foco mais próximo — alimentando o
status exibido em RegionsScreen, os indicadores da Visão Geral (OverviewScreen) e a fila
priorizada da Defesa Civil.
