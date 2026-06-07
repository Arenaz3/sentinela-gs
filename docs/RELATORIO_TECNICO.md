# Sentinela — Monitoramento Orbital de Queimadas

**Relatório Técnico — Global Solution 1º semestre 2026**

---

## 1. Identificação

| Campo | Conteúdo |
|-------|----------|
| **Título do projeto** | Sentinela — Monitoramento Orbital de Queimadas |
| **Tagline** | *Da órbita à Defesa Civil — focos de calor em tempo real, alertas que salvam.* |
| **Evento** | Global Solution — 1º semestre de 2026 |
| **Tema** | Space Connect — Tecnologia espacial aplicada ao monitoramento ambiental e climático |
| **Eixo escolhido** | Monitoramento de queimadas / apoio à Defesa Civil |
| **Turma** | 3SIOA |
| **Grupo** | 46 |

### Equipe — Grupo 46 (turma 3SIOA)

| Integrante | E-mail |
|------------|--------|
| Júlia Alves Dias | alvesdias.julia18@gmail.com |
| João Domingos Góes Filho | jgoes28@gmail.com |
| Frederico Enrique Garcia da Silva Passos | Freedpassos@outlook.com |
| Pedro Henrique Arenas Negri | pedronegri@me.com |
| Vinícius Miranda Baptista | vinimb07@gmail.com |

---

## 2. Sumário

1. [Identificação](#1-identificação)
2. [Sumário](#2-sumário)
3. [Introdução e contexto ambiental](#3-introdução-e-contexto-ambiental)
4. [Descrição do problema](#4-descrição-do-problema)
5. [Proposta de solução](#5-proposta-de-solução)
6. [Requisitos Funcionais e Não-Funcionais](#6-requisitos-funcionais-e-não-funcionais)
7. [Arquitetura da aplicação](#7-arquitetura-da-aplicação)
8. [Diagrama BPMN do processo principal](#8-diagrama-bpmn-do-processo-principal)
9. [Mockups das telas principais](#9-mockups-das-telas-principais)
10. [Tecnologias e ferramentas](#10-tecnologias-e-ferramentas)
11. [Análise de impacto e viabilidade](#11-análise-de-impacto-e-viabilidade)
12. [Trabalhos futuros / evolução](#12-trabalhos-futuros--evolução)
13. [Links](#13-links)
14. [Referências](#14-referências)

---

## 3. Introdução e contexto ambiental

### 3.1 As queimadas no Brasil

O Brasil concentra alguns dos biomas mais sensíveis do planeta — a **Amazônia**, o **Pantanal** e o **Cerrado** — e, ano após ano, esses ecossistemas figuram entre os mais afetados por incêndios florestais e queimadas de grande escala. A combinação de períodos prolongados de estiagem, uso do fogo no manejo agropecuário, desmatamento e eventos climáticos extremos cria um cenário de risco recorrente, com sazonalidade marcada nos meses secos (tipicamente de julho a outubro na maior parte do território).

A **Amazônia** sofre com a relação direta entre desmatamento e fogo: áreas recém-desmatadas são frequentemente queimadas para "limpeza" do terreno, e o fogo escapa para a floresta primária, que não evoluiu para conviver com incêndios. O **Pantanal**, a maior planície alagável do mundo, viveu temporadas catastróficas nos últimos anos, quando o fogo consumiu proporções inéditas de sua área, dizimando fauna e comprometendo o ciclo hidrológico. O **Cerrado**, embora seja um bioma adaptado ao fogo em sua dinâmica natural, hoje enfrenta uma frequência e intensidade de queimadas muito acima do regime ecológico saudável, o que degrada solos, reduz a recarga de aquíferos e ameaça a biodiversidade.

### 3.2 Impactos das queimadas

Os impactos das queimadas são múltiplos e se reforçam mutuamente:

- **Ambientais:** perda de biodiversidade, destruição de habitats, emissão massiva de gases de efeito estufa (CO₂ e material particulado), degradação de solos e comprometimento de serviços ecossistêmicos como a regulação do clima e do ciclo da água.
- **Sanitários e de saúde pública:** a fumaça transporta material particulado fino (PM2.5) por centenas de quilômetros, agravando doenças respiratórias e cardiovasculares, sobrecarregando o sistema de saúde e afetando populações urbanas distantes do foco.
- **Econômicos:** perdas de produção agropecuária, danos a propriedades e infraestrutura, custos de combate ao fogo, interrupção de transportes (aeroportos e rodovias fechados por fumaça) e impacto sobre o turismo.
- **Sociais e humanos:** risco direto à vida de moradores, brigadistas e produtores rurais, deslocamento de comunidades e perda de meios de subsistência, com efeitos desproporcionais sobre populações tradicionais e ribeirinhas.

### 3.3 Economia espacial e observação da Terra

Paralelamente a esse desafio ambiental, vive-se uma expansão sem precedentes da **economia espacial**. A observação da Terra (Earth Observation) deixou de ser domínio exclusivo de grandes potências e tornou-se um insumo estratégico global: constelações de satélites monitoram continuamente a superfície terrestre, gerando dados de sensoriamento remoto sobre cobertura vegetal, temperatura, umidade, qualidade do ar e — crucialmente para este projeto — **focos de calor (anomalias térmicas)** associados ao fogo ativo.

Diversas agências sustentam esse ecossistema de dados:

- A **NASA** (National Aeronautics and Space Administration) opera satélites de observação da Terra e mantém o sistema **FIRMS** (Fire Information for Resource Management System), que distribui gratuitamente detecções de fogo ativo em quase tempo real.
- A **ESA** (European Space Agency / Agência Espacial Europeia) conduz o programa **Copernicus**, com a família de satélites Sentinel, oferecendo dados abertos de monitoramento ambiental e climático.
- A **AEB** (Agência Espacial Brasileira) coordena a Política Nacional de Desenvolvimento das Atividades Espaciais, articulando o uso de sensoriamento remoto para aplicações estratégicas nacionais, inclusive ambientais.

Quando um desastre de grande magnitude ocorre, há ainda um mecanismo internacional de cooperação: a **International Charter: Space and Major Disasters**, um acordo entre agências espaciais que disponibiliza imagens de satélite de forma coordenada para apoiar a resposta a catástrofes (incêndios, enchentes, terremotos). Esse arranjo evidencia o princípio que orienta o Sentinela: **o dado orbital tem valor máximo quando é traduzido em ação no solo**.

### 3.4 O Sentinela neste contexto

O projeto Sentinela se posiciona exatamente na ponte entre o **dado orbital aberto** e a **decisão local**. Em vez de propor o lançamento de novos sensores — algo fora do escopo e do alcance de um mini-challenge —, a solução aproveita a infraestrutura espacial já existente e gratuita (NASA FIRMS, alimentada por sensores MODIS e VIIRS) e resolve o "último quilômetro" do problema: transformar planilhas técnicas em **alertas simples, georreferenciados e priorizados** para quem precisa agir.

---

## 4. Descrição do problema

O Brasil enfrenta queimadas em escala massiva na Amazônia, no Pantanal e no Cerrado, com perdas ambientais, econômicas, sanitárias (fumaça) e de vidas. Os dados de satélite que detectam esses focos **existem e são públicos** (NASA FIRMS), mas chegam em formato técnico, disperso e pouco acionável.

O resultado dessa lacuna é uma cadeia perversa: **detecção tardia → resposta lenta → dano maior**. O dado bruto está disponível, mas:

- É distribuído em formatos técnicos (CSV/JSON com colunas como `frp`, `brightness`, `confidence`, `bright_ti4`), exigindo conhecimento especializado para interpretação.
- Cobre o território inteiro de forma indiferenciada, sem priorização por proximidade a regiões de interesse ou por severidade.
- Não oferece, nativamente, um mecanismo de **alerta local** — não diz ao produtor rural, ao brigadista ou ao gestor da Defesa Civil "há um foco de alto risco a X km da sua área".
- Não traduz a intensidade física do fogo (FRP, em megawatts) e a confiança da detecção em uma classificação de risco compreensível.

Em síntese: **falta uma camada que traduza o dado orbital em alerta local, simples e priorizado** para quem precisa agir — produtores rurais, brigadistas, gestores ambientais, Defesa Civil e cidadãos em áreas de risco. É essa lacuna que o Sentinela ataca.

---

## 5. Proposta de solução

### 5.1 Visão geral

O Sentinela é um **aplicativo híbrido (mobile + web)** desenvolvido em **Flutter**, a partir de uma única base de código, que consome **dados reais de focos de calor da NASA FIRMS** e entrega três valores centrais:

1. **Monitoramento** — visualização dos focos de calor em tempo real sobre um mapa interativo, coloridos por nível de risco.
2. **Alertas inteligentes por região** — o usuário cadastra regiões de interesse (com coordenada e raio), e o app dispara alertas sempre que há foco dentro do raio monitorado.
3. **Priorização de resposta** — uma visão dedicada à Defesa Civil organiza os focos por severidade, combinando risco e intensidade física do fogo, para apoiar o despacho de equipes.

### 5.2 Conexão com a economia espacial

O coração da proposta é o aproveitamento direto da infraestrutura espacial pública. O **FIRMS** (Fire Information for Resource Management System) distribui gratuitamente as detecções de fogo ativo captadas por dois conjuntos de sensores a bordo de satélites em órbita:

| Sensor | Satélites | Operador |
|--------|-----------|----------|
| **MODIS** (Moderate Resolution Imaging Spectroradiometer) | **Terra** e **Aqua** | NASA |
| **VIIRS** (Visible Infrared Imaging Radiometer Suite) | **Suomi-NPP** e **NOAA-20** | NASA / NOAA |

Esses são os mesmos tipos de produto de observação da Terra mobilizados, em escala maior, pela *International Charter: Space and Major Disasters*. O Sentinela transforma esse produto orbital em decisão concreta no solo, materializando a cadeia de valor:

> **órbita → dado → alerta → ação**

O satélite detecta a anomalia térmica em órbita; a API FIRMS distribui o dado; o Sentinela classifica e cruza com as regiões monitoradas, gerando o alerta; e o usuário (ou a Defesa Civil) toma a ação de resposta. Essa é a tradução prática do tema **Space Connect**: tecnologia espacial conectada a uma necessidade socioambiental urgente.

### 5.3 Público-alvo

A solução foi desenhada para um conjunto de atores complementares na prevenção e combate a queimadas:

- **Defesa Civil municipal e estadual** — priorização e despacho de equipes de resposta.
- **Produtores rurais e agronegócio** — proteção de propriedades, plantações e rebanhos.
- **Gestores de unidades de conservação** — monitoramento de parques, reservas e áreas protegidas.
- **Brigadas de incêndio** — apoio operacional à decisão de onde atuar primeiro.
- **Cidadãos em áreas de risco** — consciência situacional e alerta precoce.

---

## 6. Requisitos Funcionais e Não-Funcionais

### 6.1 Requisitos Funcionais (RF)

| Código | Requisito Funcional |
|--------|---------------------|
| **RF01** | Visualizar focos de calor em tempo real sobre um mapa interativo. |
| **RF02** | Filtrar focos por janela de tempo (24h / 48h / 7 dias). |
| **RF03** | Cadastrar, listar e remover regiões de interesse (nome, coordenadas, raio). |
| **RF04** | Gerar alerta quando houver foco dentro do raio de uma região monitorada. |
| **RF05** | Exibir detalhes técnicos de um foco (satélite, sensor, data/hora, confiança, FRP, brilho). |
| **RF06** | Apresentar a Visão Geral com indicadores agregados e distribuição por risco. |
| **RF07** | Listar focos priorizados por severidade para apoio à Defesa Civil, com filtro por risco. |
| **RF08** | Permitir uso da localização atual (GPS) ao cadastrar uma região. |
| **RF09** | Classificar automaticamente o risco de cada foco (baixo/médio/alto). |
| **RF10** | Configurar a chave de API (MAP_KEY) e alternar tema claro/escuro. |

### 6.2 Requisitos Não-Funcionais (RNF)

| Código | Categoria | Requisito Não-Funcional |
|--------|-----------|--------------------------|
| **RNF01** | Portabilidade | App híbrido (Android, iOS e Web) a partir de um único código Flutter. |
| **RNF02** | Desempenho | Carregamento do mapa em < 3 s em rede 4G; limite de marcadores renderizados para fluidez. |
| **RNF03** | Resiliência | Funcionar offline / sem chave usando dataset de amostra embarcado (fallback automático). |
| **RNF04** | Usabilidade/Acessibilidade | Interface em pt-BR, dark mode por padrão, contraste adequado, ícones e cores semânticas de risco. |
| **RNF05** | Dados abertos | Consumir dado de satélite real e gratuito (NASA FIRMS), sem dependência de API paga. |
| **RNF06** | Manutenibilidade | Arquitetura em camadas, modular e testável (testes unitários de risco e geolocalização). |
| **RNF07** | Privacidade | Geolocalização só com consentimento explícito do usuário. |
| **RNF08** | Confiabilidade do dado | Detecções de baixa confiança não escalam para risco alto. |

---

## 7. Arquitetura da aplicação

![Arquitetura](arquitetura/arquitetura.svg)

### 7.1 Visão geral em camadas

O Sentinela adota uma **arquitetura em camadas** (layered / clean-ish), com gerência de estado baseada no padrão `provider` (`ChangeNotifier`). Cada camada tem responsabilidade bem definida e depende apenas da camada imediatamente abaixo, favorecendo testabilidade e manutenção (RNF06).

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

**Camadas:**

- **UI (apresentação):** telas (`screens`, com a `OverviewScreen` como Visão Geral) e componentes reutilizáveis (`widgets`, incluindo `precision.dart` — o kit do design system "Instrumento de Precisão" — e o `app_type.dart` com a tipografia Bricolage Grotesque + JetBrains Mono). A barra de severidade e a sparkline de atividade são desenhadas com `CustomPaint`. A UI apenas observa o estado e dispara ações; não contém regra de negócio.
- **State (estado):** três providers baseados em `ChangeNotifier` — `SettingsProvider` (MAP_KEY e tema), `RegionsProvider` (regiões monitoradas e cálculo de alertas) e `HotspotsProvider` (focos de calor e ciclo de atualização). Notificam a UI quando há mudança.
- **Repository:** o `HotspotRepository` é o ponto de orquestração que decide entre a fonte de dados ao vivo e o fallback de amostra. Abstrai a origem do dado para as camadas superiores.
- **Data sources (fontes de dados):** `FirmsApi` (chamadas HTTP à NASA FIRMS), `SampleData` (carregamento do dataset de amostra embarcado em asset JSON) e `RegionStore` (persistência local via `shared_preferences`).
- **Models e Utils:** os modelos de domínio (`Hotspot`, `MonitoredRegion`, `RegionAlert`, `RiskLevel`) e os utilitários transversais — `Geo` (cálculo de distância por Haversine) e `RiskClassifier` (heurística de classificação de risco).

### 7.2 Fluxo de dados

1. `main()` carrega o `SettingsProvider` (MAP_KEY) e o `RegionsProvider` (regiões) a partir do estado persistido.
2. A `HomeScreen` dispara `HotspotsProvider.refresh(mapKey, dayRange)`.
3. O `HotspotRepository` tenta `FirmsApi.fetchArea(...)`; em **qualquer falha** (sem chave, falha de rede, estouro de quota ou resposta inválida) recorre automaticamente a `SampleData.load()` — garantindo a resiliência exigida pelo RNF03.
4. Os focos retornados são **normalizados** (independentemente de virem de MODIS ou VIIRS) em objetos `Hotspot` e classificados pelo `RiskClassifier`.
5. As telas observam os providers; o `RegionsProvider.alerts(hotspots)` cruza regiões × focos usando `Geo.distanceKm` (fórmula de Haversine).

### 7.3 Heurística de classificação de risco

A classificação de risco é **auditável** e combina dois atributos físicos do foco: o **FRP** (Fire Radiative Power, em megawatts — proxy da intensidade do fogo) e a **confiança** da detecção (%). A regra é determinística:

| Condição | Risco resultante |
|----------|------------------|
| `confiança < 40` | **Baixo** (independentemente do FRP) |
| `FRP ≥ 50` **ou** (`FRP ≥ 20` **e** `confiança ≥ 80`) | **Alto** |
| `FRP ≥ 10` | **Médio** |
| Caso contrário | **Baixo** |

A primeira regra implementa diretamente o **RNF08**: detecções de baixa confiança (< 40%) **nunca** escalam para risco alto, evitando falsos positivos que comprometeriam a credibilidade dos alertas.

**Risco de cluster/região:** o risco agregado de uma região é o **maior risco** entre os focos contidos no seu raio; adicionalmente, a concentração de **5 ou mais focos médios** eleva o risco da região para **alto**, capturando a noção de que muitos focos médios próximos representam uma ameaça superior à de um único foco médio isolado.

### 7.4 Alerta por região (Haversine)

Para cada região monitorada, o método `RegionAlert.evaluate`:

1. Calcula a distância **Haversine** de cada foco ao centro da região (`Geo.distanceKm`).
2. Mantém os focos cuja distância seja **≤ raio (km)** da região.
3. Calcula o **risco agregado** da região (conforme regra de cluster acima).
4. Determina a **distância do foco mais próximo**, dado relevante para a priorização e para a percepção de urgência.

A fórmula de Haversine é a escolha adequada porque calcula a distância de grande círculo entre duas coordenadas geográficas (latitude/longitude) sobre a superfície esférica da Terra, com precisão suficiente para os raios de monitoramento na escala de quilômetros usados na aplicação — sem a complexidade de modelos elipsoidais.

---

## 8. Diagrama BPMN do processo principal

![BPMN](bpmn/processo-principal.svg)

O processo de negócio modelado em BPMN é **"Monitorar região e emitir alerta de queimada"**. Ele organiza a colaboração entre quatro atores (raias / *lanes*) e contém três pontos de decisão (gateways) que determinam o caminho do fluxo.

### 8.1 As quatro raias (lanes)

| Raia | Papel no processo |
|------|-------------------|
| **Usuário / Cidadão** | Cadastra a região de interesse (nome, coordenada, raio) — entrada do processo. |
| **App Sentinela** | Núcleo operacional: requisita os dados, decide o fallback, normaliza e classifica os focos, avalia alertas por região e severidade, e direciona os focos prioritários. |
| **NASA FIRMS (satélites)** | Os sensores MODIS/VIIRS detectam os focos em órbita e a API retorna os dados (CSV) ao app. |
| **Defesa Civil** | Avalia a prioridade dos focos encaminhados e despacha equipe / aciona a resposta — saída acionável do processo. |

### 8.2 Fluxo completo

1. **(Usuário)** Cadastra região de interesse (nome, coordenada, raio).
2. **(App)** Em cada atualização, requisita focos de calor à NASA FIRMS para o período selecionado.
3. **(FIRMS)** Satélites MODIS/VIIRS detectam focos e a API retorna os dados (CSV).
4. **(App)** *Gateway 1:* **dado recebido com sucesso?** → **Não:** usa dataset de amostra. **Sim:** segue.
5. **(App)** Normaliza e classifica o risco de cada foco.
6. **(App)** *Gateway 2:* **há foco dentro do raio de alguma região?** → **Não:** aguarda o próximo ciclo de atualização. **Sim:** segue.
7. **(App)** Emite alerta in-app / notificação ao usuário e calcula a severidade da região.
8. **(App)** *Gateway 3:* **severidade = alta?** → **Não:** registra no painel. **Sim:** encaminha foco priorizado ao painel da Defesa Civil.
9. **(Defesa Civil)** Avalia a prioridade e despacha equipe / aciona resposta.
10. **Fim.**

### 8.3 Os três gateways

| Gateway | Decisão | Caminho "Não" | Caminho "Sim" |
|---------|---------|----------------|----------------|
| **Gateway 1** | Dado recebido com sucesso? | Usa dataset de amostra (fallback — RNF03) | Segue com o dado ao vivo |
| **Gateway 2** | Há foco dentro do raio de alguma região? | Aguarda próximo ciclo de atualização | Emite alerta e calcula severidade |
| **Gateway 3** | Severidade = alta? | Registra no painel | Encaminha foco priorizado à Defesa Civil |

Os gateways expressam, respectivamente, a **resiliência** do sistema (Gateway 1), a **relevância geográfica** do alerta (Gateway 2) e a **priorização por severidade** (Gateway 3) — os três pilares funcionais do Sentinela.

---

## 9. Mockups das telas principais

A seguir, as cinco telas centrais da aplicação, cada uma com sua descrição funcional. Todas seguem a linguagem visual **"Instrumento de Precisão"**: tema **escuro (dark-only)** sobre paleta carvão (#06080C) com acentos brasa (#F0883E) e azul-frio (#58A6FF), tipografia **Bricolage Grotesque** (títulos e numerais) combinada com **JetBrains Mono** (rótulos e dados), *eyebrows* em CAIXA ALTA espaçada, divisórias *hairline* de 1px, numerais tabulares, micro-marcas nos cantos e régua de latitude de assinatura. Interface em **pt-BR** e **cores semânticas de risco** (RNF04).

### 9.1 Visão Geral

![Visão Geral](mockups/01-visao.png)

A tela **Visão Geral** é o painel de instrumentos do Sentinela. Os indicadores são apresentados em formato **ledger** — o "Balanço Orbital" —, com cada métrica (total de focos, focos de risco alto, **FRP total em MW** e regiões em alerta) alinhada em linhas hairline com numerais tabulares, à maneira de um extrato técnico. A distribuição por risco aparece como uma **barra de severidade** empilhada (alto/médio/baixo), substituindo o antigo gráfico de pizza por uma leitura proporcional imediata da gravidade do cenário. Logo abaixo, a **sparkline "Atividade · 24 horas"** desenha o FRP agregado por hora, dando o pulso recente da atividade de fogo. Um *eyebrow* indica a **fonte do dado** (ao vivo ou amostra) e o horário da última atualização, reforçando a transparência sobre a procedência da informação. Atende ao **RF06** (indicadores agregados e distribuição por risco).

### 9.2 Mapa

![Mapa](mockups/02-mapa.png)

A tela **Mapa** exibe os focos de calor em tempo real sobre um mapa interativo baseado em tiles do **OpenStreetMap** com tema escuro, emoldurado por um **HUD** de instrumento — eyebrows em caixa alta, micro-marcas nos cantos e a régua de latitude de assinatura. Cada foco é um marcador colorido conforme seu nível de risco (baixo, médio, alto), e os raios das regiões monitoradas aparecem desenhados sobre o mapa, permitindo perceber de imediato a proximidade entre focos e áreas de interesse. Uma **legenda de risco** em JetBrains Mono orienta a leitura das cores, e o toque sobre qualquer foco abre o detalhe técnico (bottom sheet). Atende diretamente aos requisitos **RF01** (visualização em tempo real) e **RF02** (filtro por janela de tempo).

### 9.3 Regiões

![Regiões](mockups/03-regioes.png)

A tela **Regiões** oferece o CRUD das áreas monitoradas: o usuário cadastra cada região informando nome, coordenada e raio (em km), podendo **usar a localização atual (GPS)** para preencher as coordenadas automaticamente. Cada região é listada como uma ficha de instrumento — rótulos em caixa alta, numerais tabulares e divisórias hairline — exibindo seu status em tempo real: número de focos dentro do raio, distância do foco mais próximo e o risco agregado da região. Atende aos requisitos **RF03** (cadastrar, listar e remover regiões) e **RF08** (uso do GPS), observando o **RNF07** (geolocalização só com consentimento explícito).

### 9.4 Defesa Civil

![Defesa Civil](mockups/04-defesa-civil.png)

A tela **Defesa Civil** é a visão operacional de resposta. Apresenta os focos como uma **fila numerada** e **priorizada por severidade** (combinação de risco e FRP), com um **banner de prioridade** destacando a situação mais crítica e um **filtro por nível** de risco para refinar a triagem. Cada linha traz o índice de prioridade, o risco e os dados do foco em numerais tabulares, e o toque sobre o item abre o detalhe completo. É a materialização do "último elo" da cadeia órbita → ação, fornecendo ao agente de Defesa Civil exatamente a informação necessária para decidir onde atuar primeiro. Atende ao **RF07** (listagem priorizada com filtro por risco).

### 9.5 Detalhe do foco

![Detalhe do foco](mockups/05-detalhe-foco.png)

O **Detalhe do foco** é exibido como um *bottom sheet* acionado ao tocar em um foco no mapa ou nas listas. Apresenta todos os dados técnicos da detecção em layout de instrumento — rótulos em JetBrains Mono e valores em numerais tabulares: coordenadas, data/hora em UTC, satélite e sensor de origem, indicação dia/noite, **confiança (%)**, **FRP (MW)**, **brilho (K)** e um *badge* indicando o nível de risco classificado. É a transparência técnica completa sobre cada detecção orbital, atendendo ao **RF05** (detalhes técnicos do foco).

---

## 10. Tecnologias e ferramentas

A seleção tecnológica foi orientada por três princípios: **portabilidade** (um código, três plataformas), **custo zero de operação** (dados e tiles gratuitos, sem API paga) e **simplicidade adequada ao prazo** de 15 dias.

| Tecnologia / Ferramenta | Papel | Justificativa da escolha |
|-------------------------|-------|---------------------------|
| **Flutter (Dart) + Material 3** | Framework de UI e linguagem | Permite gerar Android, iOS e Web a partir de uma única base de código (RNF01); Material 3 já entrega dark mode e componentes acessíveis (RNF04). |
| **flutter_map 7 + latlong2** | Mapa interativo | Renderiza tiles do OpenStreetMap **sem chave paga** (RNF05); `latlong2` fornece o tipo de coordenada e suporte geográfico. |
| **geolocator 13** | Geolocalização | Obtém a localização atual do usuário para o cadastro de regiões (RF08), com solicitação de permissão explícita (RNF07). |
| **http 1.2** | Cliente HTTP | Realiza as chamadas à API NASA FIRMS de forma simples e leve, sem dependências pesadas. |
| **provider 6** | Gerência de estado | Padrão `ChangeNotifier` simples e idiomático em Flutter, alinhado à arquitetura em camadas (RNF06); evita complexidade desnecessária para o escopo. |
| **shared_preferences 2** | Persistência local | Armazena regiões monitoradas e a MAP_KEY localmente, sem necessidade de backend (RF03, RF10). |
| **google_fonts** | Tipografia | Fornece **Bricolage Grotesque** (títulos e numerais) e **JetBrains Mono** (rótulos e dados) que sustentam a linguagem visual "Instrumento de Precisão" (RNF04). |
| **CustomPaint (Flutter SDK)** | Visualização de dados | Desenha a barra de severidade empilhada e a sparkline de atividade 24h da Visão Geral diretamente no canvas, sem dependência de biblioteca de gráficos (RF06). |
| **intl 0.19** | Internacionalização / datas | Formatação de datas e valores em pt-BR (RNF04). |
| **flutter_lints + flutter_test** | Qualidade e testes | Linting padrão e testes unitários da heurística de risco e da geolocalização (RNF06). |
| **API NASA FIRMS** | Fonte de dados orbital | Dado de satélite **real e gratuito** (RNF05); endpoint `GET /api/area/csv/{MAP_KEY}/{SOURCE}/{BBOX}/{DAY_RANGE}`, fontes `VIIRS_NOAA20_NRT`, `VIIRS_SNPP_NRT` e `MODIS_NRT`, com bbox do Brasil `-74,-34,-34,6`. |

---

## 11. Análise de impacto e viabilidade

### 11.1 Impacto ambiental

Ao reduzir o tempo entre a detecção orbital e a resposta no solo, o Sentinela contribui para o **combate precoce ao fogo**, quando o incêndio ainda é pequeno e controlável. Cada hora economizada na resposta significa menos hectares queimados, menos biodiversidade perdida e menor emissão de gases de efeito estufa. O foco em regiões de interesse permite proteger especificamente unidades de conservação e áreas sensíveis.

### 11.2 Impacto social

A ferramenta democratiza o acesso a um dado que hoje é técnico e restrito a especialistas. Produtores rurais, comunidades em áreas de risco e brigadas voluntárias passam a contar com informação acionável em linguagem simples e em pt-BR. Isso fortalece a capacidade de resposta local e reduz a assimetria de informação entre grandes operações e pequenos atores.

### 11.3 Impacto econômico

A detecção precoce reduz perdas de produção agropecuária, danos a propriedades e infraestrutura e os altos custos de combate a incêndios já alastrados. Por ser construído sobre dados e ferramentas gratuitas, o próprio Sentinela tem **custo de operação próximo de zero**, viabilizando adoção mesmo por municípios e organizações com orçamento limitado.

### 11.4 Impacto na saúde pública

A redução da extensão e duração das queimadas diminui a emissão de fumaça e material particulado fino (PM2.5), atenuando o agravamento de doenças respiratórias e cardiovasculares e aliviando a sobrecarga sobre o sistema de saúde, especialmente nas temporadas secas.

### 11.5 Viabilidade técnica

A viabilidade técnica é alta e foi comprovada pela própria entrega do mini-challenge:

- **Multiplataforma com Flutter:** um único código atende Android, iOS e Web (RNF01), reduzindo drasticamente o esforço de desenvolvimento.
- **Dado aberto e gratuito:** a NASA FIRMS fornece o insumo principal sem custo e sem API paga (RNF05); os tiles de mapa vêm do OpenStreetMap, também gratuito.
- **Resiliência por design:** o dataset de amostra embarcado garante que a aplicação funcione mesmo sem chave ou sem rede (RNF03), o que também assegura uma demonstração sempre funcional.
- **Sem backend próprio:** no escopo atual, o app consome a FIRMS diretamente, eliminando a necessidade de infraestrutura de servidor.

### 11.6 Viabilidade econômica

Com dados, mapa e ferramentas todos gratuitos, e sem necessidade de infraestrutura de backend no escopo atual, o custo marginal de operação é mínimo. Isso torna a solução economicamente viável tanto para o setor público (Defesa Civil municipal) quanto para o privado (produtores rurais).

### 11.7 Viabilidade de prazo

O escopo foi deliberadamente calibrado para o **mini-challenge de 15 dias**. Decisões conscientes de recorte — sem backend próprio, alertas in-app (não SMS/push remoto), dataset de amostra para garantir a demonstração — permitiram entregar um produto funcional, coerente e demonstrável dentro do prazo, deixando claramente delimitado o que fica para evolução futura.

### 11.8 Matriz SWOT

| | **Ajuda ao objetivo** | **Atrapalha o objetivo** |
|---|------------------------|---------------------------|
| **Origem interna** | **Forças (Strengths)**<br>• Multiplataforma com um só código (Flutter)<br>• Custo de operação próximo de zero<br>• Heurística de risco auditável e transparente<br>• Resiliência por fallback de amostra<br>• Interface em pt-BR com foco em usabilidade | **Fraquezas (Weaknesses)**<br>• Sem backend próprio no escopo atual<br>• Alertas apenas in-app (sem push remoto)<br>• Dependência de uma única fonte de dados (FIRMS)<br>• Sem persistência em nuvem / multiusuário |
| **Origem externa** | **Oportunidades (Opportunities)**<br>• Crescimento da economia espacial e do dado aberto<br>• Demanda crescente por monitoramento ambiental<br>• Integração futura com alertas oficiais e Defesa Civil<br>• Evolução para ML de previsão de propagação | **Ameaças (Threats)**<br>• Mudanças nas políticas de acesso/quota da API FIRMS<br>• Latência intrínseca da passagem dos satélites<br>• Falsos positivos/negativos na detecção orbital<br>• Concorrência de plataformas oficiais já estabelecidas |

---

## 12. Trabalhos futuros / evolução

O recorte de 15 dias preservou um conjunto claro de evoluções para versões futuras:

- **Backend / proxy fino:** introduzir um serviço intermediário entre o app e a FIRMS, capaz de proteger a MAP_KEY, fazer cache, agendar coletas periódicas e centralizar a lógica de alerta — abrindo caminho para multiusuário e persistência em nuvem.
- **Push remoto via FCM:** substituir/complementar os alertas in-app por notificações push remotas (Firebase Cloud Messaging), permitindo avisar o usuário mesmo com o app fechado e em tempo real.
- **Machine Learning para previsão de propagação:** modelar a propagação do fogo a partir de variáveis como vento, umidade, relevo e tipo de vegetação, antecipando para onde o incêndio tende a avançar e ampliando o valor preditivo dos alertas.
- **Integração com alertas oficiais:** conectar o Sentinela a canais oficiais de Defesa Civil e órgãos ambientais, fechando o ciclo entre a detecção e a resposta institucional formal.

---

## 13. Links

| Entregável | Link |
|------------|------|
| **Vídeo Pitch** (≤ 3 min, YouTube não listado) | LINK_PITCH |
| **Vídeo Técnico** (≤ 3 min, YouTube não listado) | LINK_TECNICO |
| **Repositório GitHub** | https://github.com/Arenaz3/sentinela-gs |

---

## 14. Referências

AGÊNCIA ESPACIAL BRASILEIRA (AEB). **Página institucional.** Disponível em: https://www.gov.br/aeb/pt-br. Acesso em: 7 jun. 2026.

EUROPEAN SPACE AGENCY (ESA). **Observing the Earth.** Disponível em: https://www.esa.int/Applications/Observing_the_Earth. Acesso em: 7 jun. 2026.

INTERNATIONAL CHARTER: SPACE AND MAJOR DISASTERS. **The International Charter Space and Major Disasters.** Disponível em: https://disasterscharter.org. Acesso em: 7 jun. 2026.

NATIONAL AERONAUTICS AND SPACE ADMINISTRATION (NASA). **NASA — Official Website.** Disponível em: https://www.nasa.gov. Acesso em: 7 jun. 2026.

NATIONAL AERONAUTICS AND SPACE ADMINISTRATION (NASA). **FIRMS — Fire Information for Resource Management System.** Disponível em: https://firms.modaps.eosdis.nasa.gov. Acesso em: 7 jun. 2026.

NATIONAL AERONAUTICS AND SPACE ADMINISTRATION (NASA). **FIRMS API — Area and Country Web Services.** Disponível em: https://firms.modaps.eosdis.nasa.gov/api/area. Acesso em: 7 jun. 2026.
