# 🛰️ Sentinela — Monitoramento Orbital de Queimadas

> *Da órbita à Defesa Civil — focos de calor em tempo real, alertas que salvam.*

![Flutter](https://img.shields.io/badge/Flutter-3.27%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6%2B-0175C2?logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-3fb950)

Aplicativo **híbrido (mobile + web)** desenvolvido em **Flutter** que consome **dados reais de focos de calor da NASA FIRMS** e os transforma em monitoramento, alertas por região e priorização de resposta para apoio à Defesa Civil. Projeto da **Global Solution 1º semestre 2026** — tema *Space Connect* (tecnologia espacial aplicada ao monitoramento ambiental).

## 📌 Sobre o projeto

O Brasil enfrenta queimadas em escala massiva na Amazônia, no Pantanal e no Cerrado, com perdas ambientais, econômicas, sanitárias (fumaça) e de vidas. Os dados de satélite que detectam esses focos **existem e são públicos** (NASA FIRMS), mas chegam em formato técnico, disperso e pouco acionável. O resultado é detecção tardia → resposta lenta → dano maior.

O **Sentinela** preenche essa lacuna. Ele consome as detecções dos sensores **MODIS** (satélites Terra e Aqua) e **VIIRS** (satélites Suomi-NPP e NOAA-20), distribuídas gratuitamente pelo **FIRMS (Fire Information for Resource Management System)** — o mesmo tipo de observação da Terra mobilizada pela *International Charter: Space and Major Disasters* — e traduz esse produto orbital em **alerta local, simples e priorizado**. É a economia espacial aplicada à decisão no solo: **órbita → dado → alerta → ação**, ao alcance de produtores rurais, brigadistas, gestores ambientais, Defesa Civil e cidadãos em áreas de risco.

## ✨ Funcionalidades

- **🗺️ Mapa** — focos de calor em tempo real sobre mapa OpenStreetMap (tema escuro), coloridos por nível de risco; raios das regiões monitoradas e legenda; toque no foco abre os detalhes.
- **📊 Visão Geral** — indicadores agregados em ledger ("Balanço Orbital": nº de focos, focos de risco alto, FRP total em MW, regiões em alerta), barra de severidade empilhada (alto/médio/baixo), sparkline de "Atividade · 24 horas" (FRP agregado por hora) e chip indicando a fonte do dado (ao vivo/amostra) com horário.
- **📍 Regiões** — CRUD de regiões monitoradas (nome, coordenada, raio em km), uso da localização atual via GPS e status por região (focos no raio, distância do mais próximo e risco agregado).
- **🚨 Defesa Civil** — lista de focos priorizada por severidade (risco + FRP), filtro por nível e banner de prioridade.
- **🔥 Detalhe do foco** — bottom sheet com coordenadas, data/hora UTC, satélite/sensor, dia/noite, confiança (%), FRP (MW), brilho (K) e badge de risco.
- **⚙️ Configurações** — inserir a MAP_KEY da FIRMS, alternar tema e atualizar os dados.

## 🖼️ Telas (mockups)

| Visão Geral | Mapa | Regiões |
|-------------|------|---------|
| ![Visão Geral](docs/mockups/01-visao.png) | ![Mapa](docs/mockups/02-mapa.png) | ![Regiões](docs/mockups/03-regioes.png) |

| Defesa Civil | Detalhe do foco |
|--------------|-----------------|
| ![Defesa Civil](docs/mockups/04-defesa-civil.png) | ![Detalhe do foco](docs/mockups/05-detalhe-foco.png) |

## 🏗️ Arquitetura

Arquitetura em **camadas** (layered / clean-ish), com gerência de estado por `provider` (`ChangeNotifier`):

```
UI (screens + widgets)
   ↓ observa
State (providers): SettingsProvider, RegionsProvider, HotspotsProvider
   ↓ usa
Repository: HotspotRepository (orquestra fonte ao vivo × amostra)
   ↓ usa
Data sources: FirmsApi (HTTP → NASA FIRMS), SampleData (asset JSON), RegionStore (shared_preferences)
   ↓ produz
Models: Hotspot, MonitoredRegion, RegionAlert, RiskLevel  +  Utils: Geo (haversine), RiskClassifier
```

O `HotspotRepository` tenta primeiro a API da FIRMS; em qualquer falha (sem chave, rede, quota ou resposta inválida) recorre automaticamente ao **dataset de amostra embarcado**, garantindo que a demonstração sempre funcione. A classificação de risco é uma heurística auditável que combina **FRP** (intensidade) e **confiança** da detecção.

> Diagrama completo: [`docs/arquitetura/arquitetura.svg`](docs/arquitetura/arquitetura.svg) · Detalhamento: [`docs/RELATORIO_TECNICO.md`](docs/RELATORIO_TECNICO.md)

## 🧰 Tecnologias

- **Flutter** (Dart) + **Material 3**, dark mode — SDK Dart `>=3.6.0 <4.0.0`, Flutter `>=3.27.0`.
- **flutter_map** `^7.0.2` + **latlong2** `^0.9.1` — mapa interativo com tiles OpenStreetMap (sem chave paga).
- **geolocator** `^13.0.1` — localização do usuário, com consentimento.
- **http** `^1.2.2` — chamadas à API NASA FIRMS.
- **provider** `^6.1.2` — gerência de estado.
- **shared_preferences** `^2.3.2` — persistência local (regiões e MAP_KEY).
- **google_fonts** — tipografia da linguagem visual (Bricolage Grotesque + JetBrains Mono).
- **intl** `^0.19.0` — formatação de datas/números em pt-BR.
- **cupertino_icons** `^1.0.8` — ícones.
- **flutter_lints** `^4.0.0` + **flutter_test** — qualidade de código e testes.

## 🚀 Como executar

**1. Pré-requisitos**

Instale o [Flutter SDK](https://docs.flutter.dev/get-started/install) **>= 3.27** (inclui o Dart). Verifique o ambiente:

```bash
flutter --version
flutter doctor
```

**2. Clone o repositório**

```bash
git clone https://github.com/Arenaz3/sentinela-gs.git
```

**3. Entre na pasta do projeto**

```bash
cd sentinela-gs
```

**4. Gere as plataformas** ⚠️ **IMPORTANTE**

As pastas de plataforma (`android/`, `ios/`, `web/`) **não são versionadas**. Rode o comando abaixo dentro da pasta para regenerá-las a partir do código existente:

```bash
flutter create .
```

**5. Instale as dependências**

```bash
flutter pub get
```

**6. Execute o app**

```bash
# Mobile (emulador ou dispositivo conectado)
flutter run

# Web (Chrome)
flutter run -d chrome
```

**7. (Opcional) Configure a MAP_KEY da NASA FIRMS**

Obtenha uma **MAP_KEY gratuita** em [firms.modaps.eosdis.nasa.gov/api/map_key](https://firms.modaps.eosdis.nasa.gov/api/map_key) e insira em **Configurações** dentro do app para consumir dados ao vivo. **Sem a chave, o app usa automaticamente um dataset de amostra embarcado** (fallback), permanecendo totalmente funcional para demonstração.

## 📁 Estrutura do projeto

```
lib/
├── main.dart                       # bootstrap: carrega providers persistidos
├── app.dart                        # MaterialApp, tema e rota inicial
├── theme/
│   ├── app_theme.dart              # tema Material 3 (dark mode)
│   └── app_type.dart               # tipografia (Bricolage Grotesque + JetBrains Mono)
├── models/
│   ├── hotspot.dart                # foco de calor normalizado
│   ├── monitored_region.dart       # região monitorada (nome, coord, raio)
│   ├── region_alert.dart           # alerta agregado por região
│   └── risk_level.dart             # enum de nível de risco
├── data/
│   ├── firms_api.dart              # cliente HTTP da NASA FIRMS
│   ├── sample_data.dart            # leitura do dataset de amostra (asset)
│   ├── hotspot_repository.dart     # orquestra fonte ao vivo × amostra
│   └── region_store.dart           # persistência (shared_preferences)
├── state/
│   ├── settings_provider.dart      # MAP_KEY, tema
│   ├── hotspots_provider.dart      # focos + ciclo de atualização
│   └── regions_provider.dart       # regiões + cálculo de alertas
├── screens/
│   ├── home_screen.dart            # navegação principal
│   ├── map_screen.dart             # mapa de focos
│   ├── overview_screen.dart        # visão geral (ledger, severidade, sparkline)
│   ├── regions_screen.dart         # CRUD de regiões
│   ├── defesa_civil_screen.dart    # lista priorizada
│   └── hotspot_detail_sheet.dart   # detalhe do foco (bottom sheet)
├── widgets/
│   └── precision.dart              # componentes da linguagem visual (CustomPaint: sparkline e barra de severidade)
└── utils/
    ├── geo.dart                    # distância Haversine
    └── risk.dart                   # classificador de risco
```

## 🧪 Testes

Testes unitários cobrem o classificador de risco e o cálculo de geolocalização:

```bash
flutter test
```

## 📄 Documentação

- 📘 [Relatório Técnico](docs/RELATORIO_TECNICO.md) — fundamentação, arquitetura, requisitos e decisões.
- 📐 [Diagramas BPMN](docs/bpmn/) — processo "Monitorar região e emitir alerta de queimada".
- 🖼️ [Mockups](docs/mockups/) — telas do aplicativo.
- 🎬 [Script dos vídeos](docs/SCRIPT_VIDEOS.md) — roteiros do pitch e do vídeo técnico.
- 📑 [Especificação canônica (SPEC)](docs/SPEC.md) — fonte única de verdade do projeto.

## 👥 Equipe — Grupo 46 (turma 3SIOA)

| Integrante | E-mail |
|------------|--------|
| Júlia Alves Dias | alvesdias.julia18@gmail.com |
| João Domingos Góes Filho | jgoes28@gmail.com |
| Frederico Enrique Garcia da Silva Passos | Freedpassos@outlook.com |
| Pedro Henrique Arenas Negri | pedronegri@me.com |
| Vinícius Miranda Baptista | vinimb07@gmail.com |

## 📜 Licença

Distribuído sob a licença **MIT**. Consulte o arquivo `LICENSE` para mais detalhes.
