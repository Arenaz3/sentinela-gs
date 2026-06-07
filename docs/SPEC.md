# SPEC — Sentinela (fonte única de verdade)

> Documento canônico do projeto. Todos os demais artefatos (relatório, README,
> BPMN, mockups, scripts de vídeo, prompt de apresentação) devem ser coerentes
> com este arquivo. FIAP — Global Solution 1º semestre 2026 — turma 3SIOA, Grupo 46.

## 1. Identidade

- **Nome:** Sentinela
- **Subtítulo:** Monitoramento Orbital de Queimadas
- **Tagline:** *Da órbita à Defesa Civil — focos de calor em tempo real, alertas que salvam.*
- **Tema GS:** Space Connect — Tecnologia espacial aplicada ao monitoramento ambiental e climático.
- **Eixo escolhido:** Monitoramento de queimadas / apoio à Defesa Civil.

## 2. Problema

O Brasil enfrenta queimadas em escala massiva na Amazônia, no Pantanal e no
Cerrado, com perdas ambientais, econômicas, sanitárias (fumaça) e de vidas.
Os dados de satélite que detectam esses focos **existem e são públicos** (NASA
FIRMS), mas chegam em formato técnico, disperso e pouco acionável. O resultado
é detecção tardia → resposta lenta → dano maior. Falta uma camada que traduza o
dado orbital em **alerta local, simples e priorizado** para quem precisa agir:
produtores rurais, brigadistas, gestores ambientais, Defesa Civil e cidadãos.

## 3. Solução

Aplicativo **híbrido (mobile + web)** em **Flutter** que consome **dados reais de
focos de calor da NASA FIRMS** e entrega monitoramento, alertas inteligentes por
região e priorização de resposta.

### Conexão com a economia espacial
FIRMS (Fire Information for Resource Management System) distribui gratuitamente
as detecções dos sensores **MODIS** (satélites Terra e Aqua) e **VIIRS**
(satélites Suomi-NPP e NOAA-20) — o mesmo tipo de observação da Terra mobilizada
pela *International Charter: Space and Major Disasters*. O Sentinela transforma
esse produto orbital em decisão no solo: **órbita → dado → alerta → ação**.

### Público-alvo
Defesa Civil municipal/estadual, produtores rurais e agronegócio, gestores de
unidades de conservação, brigadas de incêndio, cidadãos em áreas de risco.

## 4. Funcionalidades / Telas

| Tela | Função |
|------|--------|
| **Mapa** | Focos de calor em tempo real sobre mapa OpenStreetMap (tema escuro), coloridos por risco; raios das regiões monitoradas; toque no foco abre detalhes. Legenda de risco. |
| **Visão Geral** | Indicadores em ledger "Balanço Orbital" (nº de focos, focos de risco alto, FRP total (MW), regiões em alerta); barra de severidade empilhada (alto/médio/baixo); sparkline de "Atividade · 24 horas" (FRP agregado por hora); chip indicando fonte do dado (ao vivo/amostra) e horário. Sem gráfico de pizza. |
| **Regiões** | CRUD de regiões monitoradas (nome, coordenada, raio em km); usar localização atual (GPS); cada região mostra status (focos no raio, distância do mais próximo, risco). |
| **Defesa Civil** | Lista de focos priorizada por severidade (risco + FRP); filtro por nível; banner de prioridade; toque abre detalhe. |
| **Detalhe do foco** (bottom sheet) | Coordenadas, data/hora UTC, satélite/sensor, dia/noite, confiança (%), FRP (MW), brilho (K), badge de risco. |
| **Configurações** (dialog) | Inserir MAP_KEY da FIRMS; alternar tema; salvar e atualizar. |

## 5. Requisitos Funcionais (RF)

- **RF01** — Visualizar focos de calor em tempo real sobre um mapa interativo.
- **RF02** — Filtrar focos por janela de tempo (24h / 48h / 7 dias).
- **RF03** — Cadastrar, listar e remover regiões de interesse (nome, coordenadas, raio).
- **RF04** — Gerar alerta quando houver foco dentro do raio de uma região monitorada.
- **RF05** — Exibir detalhes técnicos de um foco (satélite, sensor, data/hora, confiança, FRP, brilho).
- **RF06** — Apresentar dashboard com indicadores agregados e distribuição por risco.
- **RF07** — Listar focos priorizados por severidade para apoio à Defesa Civil, com filtro por risco.
- **RF08** — Permitir uso da localização atual (GPS) ao cadastrar uma região.
- **RF09** — Classificar automaticamente o risco de cada foco (baixo/médio/alto).
- **RF10** — Configurar a chave de API (MAP_KEY) e alternar tema claro/escuro.

## 6. Requisitos Não-Funcionais (RNF)

- **RNF01 — Portabilidade:** app híbrido (Android, iOS e Web) a partir de um único código Flutter.
- **RNF02 — Desempenho:** carregamento do mapa em < 3 s em rede 4G; limite de marcadores renderizados para fluidez.
- **RNF03 — Resiliência:** funcionar offline / sem chave usando dataset de amostra embarcado (fallback automático).
- **RNF04 — Usabilidade/Acessibilidade:** interface em pt-BR, dark mode por padrão, contraste adequado, ícones e cores semânticas de risco.
- **RNF05 — Dados abertos:** consumir dado de satélite real e gratuito (NASA FIRMS), sem dependência de API paga.
- **RNF06 — Manutenibilidade:** arquitetura em camadas, modular e testável (testes unitários de risco e geolocalização).
- **RNF07 — Privacidade:** geolocalização só com consentimento explícito do usuário.
- **RNF08 — Confiabilidade do dado:** detecções de baixa confiança não escalam para risco alto.

## 7. Arquitetura

Arquitetura em camadas (layered / clean-ish), com gerência de estado por
`provider` (ChangeNotifier):

```
UI (screens + widgets)
   ↓ observa
State (ChangeNotifier providers): SettingsProvider, RegionsProvider, HotspotsProvider
   ↓ usa
Repository: HotspotRepository (orquestra fonte ao vivo x amostra)
   ↓ usa
Data sources: FirmsApi (HTTP → NASA FIRMS), SampleData (asset JSON), RegionStore (shared_preferences)
   ↓ produz
Models: Hotspot, MonitoredRegion, RegionAlert, RiskLevel  +  Utils: Geo (haversine), RiskClassifier
```

### Fluxo de dados
1. `main()` carrega `SettingsProvider` (MAP_KEY) e `RegionsProvider` (regiões) persistidos.
2. `HomeScreen` dispara `HotspotsProvider.refresh(mapKey, dayRange)`.
3. `HotspotRepository` tenta `FirmsApi.fetchArea(...)`; em qualquer falha (sem chave, rede, quota, resposta inválida) recorre a `SampleData.load()`.
4. Focos são normalizados (MODIS/VIIRS) em `Hotspot` e classificados por `RiskClassifier`.
5. Telas observam os providers; `RegionsProvider.alerts(hotspots)` cruza regiões × focos via `Geo.distanceKm` (Haversine).

### Classificação de risco (heurística auditável)
Combina **FRP** (Fire Radiative Power, MW — intensidade) e **confiança** (%):
- `confiança < 40` → **baixo** (independente do FRP);
- `FRP ≥ 50` **ou** (`FRP ≥ 20` e `confiança ≥ 80`) → **alto**;
- `FRP ≥ 10` → **médio**;
- caso contrário → **baixo**.
- Risco de **cluster/região:** maior risco entre os focos; 5+ focos médios concentrados elevam para **alto**.

### Alerta por região
Para cada região, `RegionAlert.evaluate` mantém os focos cuja distância
Haversine ao centro ≤ raio (km); calcula risco agregado e distância do foco mais
próximo.

## 8. Tecnologias

- **Flutter** (Dart) + **Material 3**, dark mode.
- **google_fonts** — tipografia Bricolage Grotesque (títulos/números) + JetBrains Mono (rótulos/dados).
- **flutter_map** 7 + **latlong2** — mapa com tiles OpenStreetMap (sem chave paga).
- **geolocator** 13 — localização do usuário (RF08, RNF07).
- **http** 1.2 — chamadas à API NASA FIRMS.
- **provider** 6 — gerência de estado.
- **shared_preferences** 2 — persistência local (regiões, MAP_KEY).
- **CustomPaint** — sparkline de atividade e barra de severidade.
- **intl** 0.19 — formatação de datas.
- **flutter_lints** + **flutter_test** — qualidade e testes.
- **API NASA FIRMS** — `GET /api/area/csv/{MAP_KEY}/{SOURCE}/{BBOX}/{DAY_RANGE}` (fontes VIIRS_NOAA20_NRT, VIIRS_SNPP_NRT, MODIS_NRT; bbox Brasil `-74,-34,-34,6`).

## 9. Processo principal (para o BPMN)

**Processo:** "Monitorar região e emitir alerta de queimada".
**Raias (lanes):** Usuário/Cidadão · App Sentinela · NASA FIRMS (satélites) · Defesa Civil.

Fluxo:
1. (Usuário) Cadastra região de interesse (nome, coordenada, raio).
2. (App) Em cada atualização, requisita focos de calor à NASA FIRMS para o período selecionado.
3. (FIRMS) Satélites MODIS/VIIRS detectam focos e a API retorna os dados (CSV).
4. (App) **Gateway:** dado recebido com sucesso? Não → usa dataset de amostra. Sim → segue.
5. (App) Normaliza e classifica o risco de cada foco.
6. (App) **Gateway:** há foco dentro do raio de alguma região? Não → aguarda próximo ciclo de atualização. Sim → segue.
7. (App) Emite alerta in-app/notificação ao usuário e calcula severidade da região.
8. (App) **Gateway:** severidade = alta? Não → registra no painel. Sim → encaminha foco priorizado ao painel da Defesa Civil.
9. (Defesa Civil) Avalia a prioridade e despacha equipe / aciona resposta.
10. Fim.

## 10. Estrutura do repositório

```
sentinela-gs/
├── lib/
│   ├── main.dart, app.dart
│   ├── theme/ (app_theme, app_type)
│   ├── models/ (hotspot, monitored_region, region_alert, risk_level)
│   ├── data/ (firms_api, sample_data, hotspot_repository, region_store)
│   ├── state/ (settings_provider, hotspots_provider, regions_provider)
│   ├── screens/ (home, map, overview, regions, defesa_civil, hotspot_detail_sheet)
│   ├── widgets/ (precision)
│   └── utils/ (geo, risk)
├── assets/sample_hotspots.json
├── test/ (risk_test, geo_test)
├── docs/ (SPEC, RELATORIO_TECNICO, bpmn/, mockups/, arquitetura/, SCRIPT_VIDEOS, PROMPT_APRESENTACAO)
├── pubspec.yaml, analysis_options.yaml, README.md
```
Plataformas (`android/`, `ios/`, `web/`) são geradas com `flutter create .` (ver README).

## 11. Escopo de 15 dias (decisões)

- Sem backend próprio: o app chama a FIRMS diretamente; push real/agendamento fica como evolução (proxy fino + FCM).
- Alertas são in-app (e notificação local como evolução), não SMS/push remoto.
- Dataset de amostra garante demonstração sempre funcional.

## 12. Entregáveis da GS e placeholders

- Entrega 1 — Vídeo Pitch (≤3 min, YouTube não listado): `LINK_PITCH`
- Entrega 2 — Vídeo Técnico (≤3 min, YouTube não listado): `LINK_TECNICO`
- Entrega 3 — Relatório Técnico (este conjunto de docs)
- Entrega 4 — Repositório GitHub: `https://github.com/Arenaz3/sentinela-gs`

## 13. Equipe — Grupo 46 (turma 3SIOA)

- Júlia Alves Dias — alvesdias.julia18@gmail.com
- João Domingos Góes Filho — jgoes28@gmail.com
- Frederico Enrique Garcia da Silva Passos — Freedpassos@outlook.com
- Pedro Henrique Arenas Negri — pedronegri@me.com
- Vinícius Miranda Baptista — vinimb07@gmail.com
