# Prompt para gerar a apresentação de slides — Sentinela

> Como usar: copie **um dos blocos abaixo** (entre as linhas de cerca de código) e cole
> numa conversa nova com o Claude, usando o recurso de **artefato / design**. Todo o
> conteúdo dos slides já está embutido no prompt e é coerente com `docs/SPEC.md`
> (fonte única de verdade). O Claude só precisa **estruturar e estilizar** — não deve
> inventar números nem alterar o conteúdo.
>
> - Use o **BLOCO PRINCIPAL** para o **vídeo Pitch** (apresentação comercial).
> - Use o **BLOCO ALTERNATIVO** para o **vídeo Técnico**.

---

## BLOCO DE PROMPT PRINCIPAL — Apresentação comercial / Pitch

```text
Você é um designer de apresentações sênior. Crie uma apresentação de slides VISUALMENTE
IMPRESSIONANTE sobre o produto "Sentinela", como um único artefato HTML autocontido
(use Reveal.js via CDN ou HTML+CSS estático com um slide por seção; navegação por
setas), proporção 16:9, pronto para apresentar em tela cheia e exportar.

CONTEXTO (não altere, não invente números além destes):
"Sentinela — Monitoramento Orbital de Queimadas" é um app híbrido (mobile + web) feito em
Flutter que consome dados REAIS de focos de calor da NASA FIRMS e entrega monitoramento,
alertas inteligentes por região e priorização de resposta para a Defesa Civil. Projeto da
FIAP Global Solution 2026 (tema "Space Connect"), turma 3SIOA, Grupo 46. A lógica central é:
órbita → dado → alerta → ação. Idioma: pt-BR.

REGRAS DE CONTEÚDO:
- Use EXATAMENTE o conteúdo dos slides abaixo (títulos e textos). Pode reescrever levemente
  para caber no slide, mas sem mudar fatos, números ou nomes.
- Não invente métricas de mercado, preços ou estatísticas que não estejam aqui.
- Mantenha o nome do produto "Sentinela" e a tagline em todos os lugares cabíveis.

DIREÇÃO DE DESIGN — estética "Instrumento de Precisão" (siga rigorosamente):
- Tema escuro "instrumento de precisão": sensação de painel de observação orbital, leitura de
  dados de satélite, mapa de calor noturno. NADA de glassmorphism, blur ou fundos "aurora".
- Paleta (dark mode), use exatamente estes HEX:
  - Carvão (fundo): #06080C
  - Superfície (cards): #161B22
  - Superfície alternativa: #21262D
  - Borda/hairline: #30363D
  - Texto principal: #E6EDF3
  - Texto suave/secundário: #8B949E
  - Brasa (fogo/alerta): #F0883E
  - Azul-frio (dado/satélite): #58A6FF
  - Vermelho (risco alto): #F85149
  - Verde (estável/baixo risco): #3FB950
- Tipografia via Google Fonts: Bricolage Grotesque para títulos e números (grandes,
  marcantes, com numerais tabulares); JetBrains Mono para rótulos, dados, eyebrows e código.
- Eyebrows em CAIXA ALTA com bastante espaçamento entre letras (tracking) acima dos títulos.
- Divisórias hairline de 1px (#30363D) separando blocos; nada de sombras pesadas ou glows.
- Numerais tabulares e alinhados; sensação de "ledger" (livro-razão de dados) nas listas.
- Detalhes de instrumento: micro-marcas nos cantos dos cards, régua de latitude vertical,
  ticks e marcações finas — como um aparelho de medição.
- Use ícones discretos (SVG inline) para satélite, fogo, mapa, alerta, escudo.
- Estética: alta densidade visual mas LIMPA e sóbria — grids, cards com borda sutil (#30363D),
  acentos pontuais de brasa/azul-frio, sem gradientes chamativos. Visual de painel técnico.
- Use cores semânticas de risco de forma consistente: verde = baixo, brasa = médio,
  vermelho = alto.
- Inclua rodapé discreto nos slides internos: "Sentinela · Grupo 46 · 3SIOA · FIAP GS 2026".

ESTRUTURE EXATAMENTE ESTES SLIDES (11 slides):

SLIDE 1 — CAPA
- Título grande: "Sentinela"
- Subtítulo: "Monitoramento Orbital de Queimadas"
- Tagline em destaque: "Da órbita à Defesa Civil — focos de calor em tempo real, alertas que salvam."
- Linha de identidade: "FIAP Global Solution 2026 · Tema Space Connect · Grupo 46 · Turma 3SIOA"
- Visual: starfield sutil, glow laranja sugerindo foco de calor, órbita azul ao redor de um globo estilizado.

SLIDE 2 — O PROBLEMA
- Título: "O Brasil queima — e a resposta chega tarde"
- Bullets:
  - Queimadas em escala massiva na Amazônia, no Pantanal e no Cerrado.
  - Perdas ambientais, econômicas, sanitárias (fumaça) e de vidas.
  - Detecção tardia → resposta lenta → dano maior.
  - Falta uma camada que traduza o dado bruto em alerta local e acionável.
- Visual: mapa do Brasil escuro com pontos quentes laranja/vermelho dispersos.

SLIDE 3 — O DADO JÁ EXISTE
- Título: "O dado de satélite já existe — e é público"
- Bullets:
  - NASA FIRMS distribui GRATUITAMENTE as detecções de focos de calor.
  - Sensores MODIS (satélites Terra e Aqua) e VIIRS (Suomi-NPP e NOAA-20).
  - O mesmo tipo de observação da Terra usado na International Charter: Space and Major Disasters.
  - Problema: chega em formato técnico, disperso e pouco acionável.
- Destaque: "Economia espacial → impacto no solo."
- Visual: ícones de satélite com trilhas de órbita azul, "fluxo" de dados caindo do espaço para a Terra.

SLIDE 4 — A SOLUÇÃO
- Título: "Sentinela: do dado orbital ao alerta local"
- Texto: "App híbrido (mobile + web) em Flutter que consome dados reais da NASA FIRMS e entrega monitoramento, alertas inteligentes por região e priorização de resposta."
- Pilares (3 cards):
  - "Monitorar" — focos de calor em tempo real sobre o mapa.
  - "Alertar" — aviso automático quando um foco entra no raio de uma região monitorada.
  - "Priorizar" — fila de severidade para a Defesa Civil agir primeiro onde mais importa.
- Público-alvo (linha): "Defesa Civil, produtores rurais e agro, gestores de unidades de conservação, brigadas de incêndio e cidadãos em áreas de risco."

SLIDE 5 — COMO FUNCIONA
- Título: "Órbita → Dado → Alerta → Ação"
- Fluxo horizontal em 4 etapas com ícones:
  1. "Órbita" — satélites MODIS/VIIRS detectam focos de calor.
  2. "Dado" — NASA FIRMS publica as detecções (CSV) gratuitamente.
  3. "Alerta" — Sentinela normaliza, classifica o risco e cruza com as regiões monitoradas (Haversine).
  4. "Ação" — Defesa Civil recebe os focos priorizados e despacha equipe.
- Nota de resiliência: "Sem chave ou sem rede? O app usa um dataset de amostra embarcado — a demonstração nunca quebra."

SLIDE 6 — TELAS E FUNCIONALIDADES
- Título: "Tudo numa interface dark, em pt-BR"
- Grid de 6 cards (uma linha por tela):
  - "Mapa" — focos em tempo real sobre OpenStreetMap (tema escuro), coloridos por risco; raios das regiões; toque abre detalhes; legenda de risco.
  - "Visão Geral" — ledger "Balanço Orbital" (nº de focos, focos de risco alto, FRP total em MW, regiões em alerta); barra de severidade empilhada (alto/médio/baixo) e sparkline "Atividade · 24 horas" (FRP por hora), desenhados com CustomPaint; chip de fonte (ao vivo/amostra) e horário.
  - "Regiões" — CRUD de regiões (nome, coordenada, raio em km); usar localização atual (GPS); status por região.
  - "Defesa Civil" — lista de focos priorizada por severidade; filtro por nível; banner de prioridade.
  - "Detalhe do foco" — coordenadas, data/hora UTC, satélite/sensor, dia/noite, confiança (%), FRP (MW), brilho (K), badge de risco.
  - "Configurações" — inserir MAP_KEY da FIRMS, alternar tema, salvar e atualizar.
- Sugestão visual: molduras de smartphone (mockups) lado a lado, com os acentos da paleta.

SLIDE 7 — ARQUITETURA E TECNOLOGIAS
- Título: "Uma base, todas as telas — Flutter"
- Coluna esquerda "Arquitetura em camadas":
  - UI (telas + widgets)
  - Estado (provider / ChangeNotifier): Settings, Hotspots, Regions
  - Repositório (HotspotRepository: orquestra ao vivo × amostra)
  - Fontes de dados (FirmsApi via HTTP, SampleData em JSON, RegionStore em shared_preferences)
  - Models + Utils (Geo/Haversine, RiskClassifier)
- Coluna direita "Stack" (chips): Flutter + Dart · Material 3 · flutter_map + latlong2 (OpenStreetMap) · geolocator · http · provider · shared_preferences · google_fonts (Bricolage Grotesque + JetBrains Mono) · CustomPaint (sparkline de atividade 24h + barra de severidade) · intl · API NASA FIRMS.
- Rodapé do slide: "Sem API paga · funciona Android, iOS e Web a partir de um único código."

SLIDE 8 — CLASSIFICAÇÃO DE RISCO
- Título: "Risco auditável, não caixa-preta"
- Texto curto: "Heurística que combina FRP (intensidade, em MW) e confiança (%) do sensor."
- Regras (lista com cores semânticas):
  - Confiança < 40% → BAIXO (verde), independentemente do FRP.
  - FRP ≥ 50, OU (FRP ≥ 20 e confiança ≥ 80%) → ALTO (vermelho).
  - FRP ≥ 10 → MÉDIO (laranja).
  - Caso contrário → BAIXO (verde).
  - Cluster/região: assume o maior risco entre os focos; 5+ focos médios concentrados elevam para ALTO.
- Selo: "Confiável: detecções de baixa confiança não escalam para risco alto."

SLIDE 9 — IMPACTO E VIABILIDADE
- Título: "Impacto real, custo de operação baixo"
- Bullets:
  - Encurta a janela detecção → ação: o alerta chega priorizado a quem decide.
  - Dado aberto e gratuito (NASA FIRMS) — sem dependência de API paga.
  - Um único código Flutter cobre Android, iOS e Web (portabilidade).
  - Funciona offline com dataset de amostra (resiliência) e respeita privacidade (GPS só com consentimento).
  - Pronto para escalar: arquitetura modular e testável (testes de risco e geolocalização).

SLIDE 10 — DIFERENCIAIS E ROADMAP
- Título: "Por que o Sentinela se destaca"
- Coluna "Diferenciais":
  - Traduz dado orbital cru em alerta local e acionável.
  - Classificação de risco transparente e auditável.
  - Foco na priorização para a Defesa Civil, não só visualização.
  - Demonstração à prova de falhas (fallback de amostra).
- Coluna "Roadmap (evolução)":
  - Proxy fino + notificações push reais (FCM) e agendamento.
  - Notificação local de alerta.
  - Expansão de fontes e histórico de focos.
- (Coerente com o escopo de 15 dias: hoje os alertas são in-app; backend/push são evolução.)

SLIDE 11 — ENCERRAMENTO
- Título grande: "Da órbita à Defesa Civil. Em tempo real."
- Reforço da tagline: "Focos de calor em tempo real, alertas que salvam."
- Equipe — Grupo 46 (turma 3SIOA):
  - Júlia Alves Dias
  - João Domingos Góes Filho
  - Frederico Enrique Garcia da Silva Passos
  - Pedro Henrique Arenas Negri
  - Vinícius Miranda Baptista
- Contato/links (placeholders, deixe como estão): Repositório: github.com/Arenaz3/sentinela-gs · Vídeo Pitch: LINK_PITCH · Vídeo Técnico: LINK_TECNICO
- Visual: capa "fechando o ciclo" — globo com órbita azul e um glow laranja se apagando para verde (estável).

ENTREGA:
- Produza o artefato HTML completo e renderizável, com todos os 11 slides, navegação e a
  paleta acima aplicada. Capriche no slide de capa e no de encerramento. Não use texto
  branco puro sobre fundo claro; tudo em dark mode com os HEX especificados.
```

---

## BLOCO DE PROMPT ALTERNATIVO — Apresentação técnica (vídeo técnico)

```text
Você é um designer de apresentações técnicas. Crie uma apresentação de slides ENXUTA e
TÉCNICA sobre o app "Sentinela", como um único artefato HTML autocontido (Reveal.js via CDN
ou HTML+CSS estático, um slide por seção, navegação por setas), proporção 16:9, dark mode.
Público: avaliadores técnicos da FIAP Global Solution 2026 (turma 3SIOA, Grupo 46). Idioma: pt-BR.

CONTEXTO (não invente; use só estes fatos):
"Sentinela" é um app híbrido em Flutter (Android, iOS, Web a partir de um único código) que
consome dados reais de focos de calor da NASA FIRMS, classifica risco e gera alertas por região.
Lógica: órbita → dado → alerta → ação.

DIREÇÃO DE DESIGN — estética "Instrumento de Precisão" (igual ao pitch, mais sóbrio):
- Dark mode "instrumento de precisão"; NADA de glassmorphism, blur ou fundos "aurora".
  Paleta exata (HEX): carvão (fundo) #06080C, superfície #161B22, superfície alt #21262D,
  borda/hairline #30363D, texto #E6EDF3, texto suave #8B949E, brasa #F0883E, azul-frio #58A6FF,
  vermelho #F85149, verde #3FB950.
- Tipografia via Google Fonts: Bricolage Grotesque para títulos e números (numerais tabulares);
  JetBrains Mono para rótulos, eyebrows, nomes de classes/arquivos/código.
- Eyebrows em CAIXA ALTA espaçada, divisórias hairline de 1px, numerais tabulares, sensação de
  "ledger" nas listas, micro-marcas nos cantos dos cards e régua de latitude/ticks como aparelho.
- Visual técnico: diagramas de blocos, setas de fluxo, chips de stack, blocos de código curtos.
  Menos "marketing", mais clareza de engenharia. Cores de risco: verde/brasa/vermelho.
- Rodapé: "Sentinela · Grupo 46 · 3SIOA".

ESTRUTURE EXATAMENTE ESTES SLIDES (7 slides):

SLIDE 1 — CAPA TÉCNICA
- Título: "Sentinela — visão técnica"
- Subtítulo: "Monitoramento Orbital de Queimadas · Flutter + NASA FIRMS"
- Linha: "Grupo 46 · Turma 3SIOA · FIAP GS 2026 · Tema Space Connect"

SLIDE 2 — STACK
- Título: "Stack e dependências"
- Chips/lista: Flutter (Dart) + Material 3, dark mode · flutter_map 7 + latlong2 (tiles OpenStreetMap,
  sem chave paga) · geolocator 13 (GPS) · http 1.2 (chamadas FIRMS) · provider 6 (estado) ·
  shared_preferences 2 (persistência) · google_fonts (Bricolage Grotesque + JetBrains Mono) ·
  CustomPaint (sparkline de atividade 24h + barra de severidade) · intl 0.19 (datas) ·
  flutter_lints + flutter_test (qualidade e testes).
- Nota: "API NASA FIRMS: GET /api/area/csv/{MAP_KEY}/{SOURCE}/{BBOX}/{DAY_RANGE}; fontes
  VIIRS_NOAA20_NRT, VIIRS_SNPP_NRT, MODIS_NRT; bbox Brasil -74,-34,-34,6."

SLIDE 3 — ARQUITETURA EM CAMADAS
- Título: "Arquitetura em camadas (provider / ChangeNotifier)"
- Diagrama de cima para baixo, com setas:
  - UI (screens + widgets)
  - → observa → State (ChangeNotifier): SettingsProvider, RegionsProvider, HotspotsProvider
  - → usa → Repository: HotspotRepository (orquestra fonte ao vivo × amostra)
  - → usa → Data sources: FirmsApi (HTTP → NASA FIRMS), SampleData (asset JSON), RegionStore (shared_preferences)
  - → produz → Models: Hotspot, MonitoredRegion, RegionAlert, RiskLevel + Utils: Geo (haversine), RiskClassifier
- Nota lateral: "Arquitetura modular e testável (RNF06)."

SLIDE 4 — FLUXO DE DADOS
- Título: "Fluxo de dados com fallback"
- Passos numerados:
  1. main() carrega SettingsProvider (MAP_KEY) e RegionsProvider (regiões) persistidos.
  2. HomeScreen dispara HotspotsProvider.refresh(mapKey, dayRange).
  3. HotspotRepository tenta FirmsApi.fetchArea(...).
  4. Gateway: qualquer falha (sem chave, rede, quota, resposta inválida) → SampleData.load() (fallback automático).
  5. Focos normalizados (MODIS/VIIRS) em Hotspot e classificados por RiskClassifier.
  6. RegionsProvider.alerts(hotspots) cruza regiões × focos via Geo.distanceKm (Haversine).
- Destaque: "Resiliência (RNF03): o app nunca fica sem dado para exibir."

SLIDE 5 — CLASSIFICAÇÃO DE RISCO (com código)
- Título: "RiskClassifier — heurística auditável"
- Texto: "Combina FRP (MW) e confiança (%)."
- Bloco de pseudocódigo (monoespaçado, cores semânticas):
    se confiança < 40            → BAIXO
    se FRP ≥ 50  OU (FRP ≥ 20 e confiança ≥ 80) → ALTO
    se FRP ≥ 10                  → MÉDIO
    senão                        → BAIXO
    cluster: maior risco entre focos; 5+ médios concentrados → ALTO
- Nota: "RNF08 — detecções de baixa confiança não escalam para risco alto. Coberto por teste unitário (test/risk_test)."

SLIDE 6 — DEMO E TESTES
- Título: "Demonstração e qualidade"
- Roteiro de demo (bullets):
  - Mapa com focos reais coloridos por risco (ou amostra como fallback).
  - Cadastro de região com GPS e raio em km → alerta quando há foco dentro do raio.
  - Visão Geral com ledger "Balanço Orbital" (focos, risco alto, FRP total, regiões em alerta), barra de severidade e sparkline de atividade 24h (CustomPaint).
  - Fila da Defesa Civil priorizada por severidade; detalhe do foco em bottom sheet.
- Qualidade: "Testes unitários em test/risk_test e test/geo_test (classificação de risco e Haversine);
  flutter_lints; arquitetura em camadas para manutenibilidade."

SLIDE 7 — ENCERRAMENTO TÉCNICO
- Título: "Recapitulando"
- Bullets: "Dado aberto (NASA FIRMS) · um código Flutter para Android/iOS/Web · risco auditável ·
  resiliência por fallback · pronto para evoluir (proxy fino + push/FCM)."
- Repositório: github.com/Arenaz3/sentinela-gs · Vídeo Técnico: LINK_TECNICO
- Equipe — Grupo 46 (3SIOA): Júlia Alves Dias · João Domingos Góes Filho ·
  Frederico Enrique Garcia da Silva Passos · Pedro Henrique Arenas Negri · Vinícius Miranda Baptista

ENTREGA:
- Produza o artefato HTML completo e renderizável, com os 7 slides, navegação e a paleta acima.
  Priorize legibilidade técnica: diagramas claros, blocos de código curtos, sem excesso de efeito.
```
