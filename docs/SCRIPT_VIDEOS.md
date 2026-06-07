# Roteiros de Vídeo — Sentinela

> Global Solution 1º semestre 2026 — turma 3SIOA, Grupo 46.
> Dois vídeos, cada um com no máximo 3 minutos.

## Como usar este roteiro

- **Cronometre.** Cada faixa de tempo é uma meta; o ritmo previsto é de ~145 palavras por minuto em pt-BR. Os dois roteiros têm folga proposital para não estourar 3:00.
- **Narre naturalmente.** O texto da coluna "Narração" é o que será falado, mas leia com entonação própria — não soe robótico. Respire nas quebras de cena.
- **Grave a demo na ordem das cenas.** No Vídeo 2, capture a tela do app seguindo exatamente a sequência Visão Geral → Mapa → Regiões/alerta → Defesa Civil para que narração e imagem casem.
- Faça um ensaio cronometrado antes da gravação final. Se passar de 3:00, corte adjetivos, não conteúdo técnico.

---

## VÍDEO 1 — Pitch Comercial (Entrega 1)

**Objetivo:** impacto, inovação e viabilidade — apresentar o Sentinela como um produto real.
**Tom:** energético e inspirador.

| Tempo | Cena / Visual | Narração |
|-------|---------------|----------|
| 0:00–0:20 | Tela preta. Imagens de satélite de fumaça cobrindo a Amazônia e o Pantanal; números surgem em laranja sobre o vídeo. | A cada estação seca, o Brasil arde. Amazônia, Pantanal e Cerrado somam dezenas de milhares de focos de queimada por ano — em dias críticos, passam de mil só no Pantanal. São florestas destruídas, prejuízo de bilhões no agronegócio, hospitais lotados por causa da fumaça e, no limite, vidas perdidas. E quase sempre a resposta chega tarde demais. |
| 0:20–0:44 | Animação de um satélite em órbita captando um foco; o dado vira uma planilha técnica confusa numa tela de computador. | Mas existe uma virada: o dado que detecta esse fogo já existe. Os satélites da NASA enxergam cada foco de calor do espaço, de graça, várias vezes ao dia. O problema não é falta de informação — é que ela chega em formato técnico, disperso e ilegível. O satélite vê. Quem precisa agir, não consegue ler. |
| 0:44–1:20 | Logo do Sentinela surge. Transição para o app: mapa escuro com pontos coloridos de fogo sobre o Brasil. | É por isso que criamos o Sentinela: monitoramento orbital de queimadas, no seu bolso. O Sentinela pega o dado bruto do satélite e transforma no que qualquer pessoa entende — um mapa em tempo real, com cada foco colorido pelo nível de risco. Você cadastra a sua região: a fazenda, a cidade, a unidade de conservação. E recebe um alerta no instante em que o fogo entra no seu raio de monitoramento. |
| 1:20–1:54 | Sequência rápida: visão geral com indicadores em ledger, barra de severidade, tela da Defesa Civil com focos priorizados. | Nosso diferencial é a economia espacial aplicada de ponta a ponta — da órbita à Defesa Civil. O Sentinela usa as detecções dos sensores MODIS e VIIRS, da rede NASA FIRMS, e classifica e prioriza automaticamente os focos mais severos. Assim, as equipes de resposta sabem exatamente onde agir primeiro. O dado da órbita vira decisão no solo, em segundos. |
| 1:54–2:26 | Ícones de Android, iOS e Web; selo "dado aberto e gratuito"; mockups nos três formatos. | E é viável hoje, não daqui a dez anos. O dado de satélite é público e gratuito — sem API paga, sem custo de imagem. O app é híbrido: roda em Android, iOS e Web a partir de um único código em Flutter. E funciona mesmo offline, com uma base de focos embarcada. Tecnologia de ponta, com custo de operação próximo de zero. |
| 2:26–2:50 | Tagline na tela: "Da órbita à Defesa Civil — focos de calor em tempo real, alertas que salvam." | Produtores rurais, brigadistas, gestores ambientais e a Defesa Civil dependem de uma coisa: tempo de reação. Cada minuto a menos na detecção é menos hectare queimado, menos fumaça, menos prejuízo. O Sentinela entrega esse tempo. |
| 2:50–3:00 | Logo Sentinela + chamada final e identificação do Grupo 46. | Sentinela. Da órbita à Defesa Civil. Vamos transformar o que o espaço já enxerga em ação que salva. |

**Contagem de palavras (narração Vídeo 1): 362 palavras** (~2:30 a 145 ppm — dentro do limite de 3:00 com folga para pausas e transições).

---

## VÍDEO 2 — Apresentação Técnica (Entrega 2)

**Objetivo:** arquitetura, tecnologias, funcionalidades e demonstração.
**Tom:** didático e objetivo.

| Tempo | Cena / Visual | Narração |
|-------|---------------|----------|
| 0:00–0:18 | Tela de abertura com logo Sentinela e subtítulo "Monitoramento Orbital de Queimadas". | Este é o Sentinela, um aplicativo híbrido de monitoramento de queimadas que consome dados reais de satélite. Vou mostrar a arquitetura, as tecnologias e uma demonstração das telas em funcionamento. |
| 0:18–0:48 | Diagrama de camadas: UI → State (providers) → Repository → Data sources → Models/Utils. | O app é feito em Flutter, com Dart e Material 3, e roda em Android, iOS e Web a partir de um único código. A arquitetura é em camadas: a interface observa providers de estado via ChangeNotifier; esses providers usam um repositório, que orquestra as fontes de dados; abaixo ficam os modelos e os utilitários de geolocalização e risco. O estado é gerenciado com o pacote provider, mantendo a interface reativa e desacoplada da lógica. |
| 0:48–1:20 | Animação do fluxo: chamada HTTP à NASA FIRMS; gateway "sucesso?"; fallback para amostra; classificação por cor. | A integração de dados usa a API NASA FIRMS, com os sensores MODIS e VIIRS sobre o Brasil. O repositório tenta buscar os focos ao vivo; se a chave falha, a rede cai ou a quota esgota, ele recorre automaticamente a um dataset de amostra embarcado — a demonstração nunca quebra. Cada foco é normalizado e classificado por risco combinando FRP e confiança da detecção: confiança baixa nunca escala para risco alto. |
| 1:20–1:44 | DEMO — Tela Visão Geral (aba inicial): indicadores em ledger "Balanço Orbital", barra de severidade empilhada, sparkline "Atividade · 24 horas", chip de fonte (ao vivo / amostra) e horário. | Vamos à demonstração. A aba inicial é a Visão Geral. No ledger "Balanço Orbital" ficam os indicadores agregados: total de focos, focos de risco alto, FRP total e regiões em alerta. Abaixo, uma barra de severidade empilhada divide os focos em alto, médio e baixo, e o sparkline "Atividade · 24 horas" mostra o FRP por hora. O chip no topo indica se o dado é ao vivo ou de amostra e o horário da última atualização. |
| 1:44–2:08 | DEMO — Tela Mapa: mapa escuro OpenStreetMap, pontos coloridos, toque em um foco abre o bottom sheet de detalhe. | Esta é a tela de Mapa: focos de calor sobre o OpenStreetMap, coloridos por risco, com os raios das regiões monitoradas. Ao tocar num foco, abrem os detalhes — coordenadas, satélite, sensor, confiança, FRP e o badge de risco. |
| 2:08–2:34 | DEMO — Tela Regiões: cadastro com GPS, raio em km; aparece um alerta de foco dentro do raio. | Na tela de Regiões o usuário cadastra áreas de interesse por coordenada ou pelo GPS, com consentimento, e define o raio. O app cruza regiões e focos com a fórmula de Haversine e dispara um alerta quando há fogo dentro do raio, indicando a distância do foco mais próximo. |
| 2:34–2:50 | DEMO — Tela Defesa Civil: lista priorizada por severidade, filtro por nível, banner de prioridade. | A tela da Defesa Civil lista os focos priorizados por severidade, combinando risco e FRP, com filtro por nível e um banner de prioridade para apoiar o despacho das equipes. |
| 2:50–3:00 | Tela de testes (flutter test verde) e fechamento com logo e Grupo 46. | E a qualidade é sustentada por testes unitários de risco e geolocalização. Sentinela: da órbita à Defesa Civil. |

**Contagem de palavras (narração Vídeo 2): 390 palavras** (~2:41 a 145 ppm — dentro do limite de 3:00 com folga para pausas e transições).

---

## Checklist de gravação

- [ ] Ensaiar cada roteiro cronometrado, confirmando que cada vídeo fica abaixo de 3:00.
- [ ] Vídeo 2: gravar a captura de tela do app na ordem das cenas (Visão Geral → Mapa → Regiões/alerta → Defesa Civil).
- [ ] Gravar áudio em ambiente silencioso, narrando naturalmente em pt-BR.
- [ ] Exportar em 1080p, com legendas opcionais.
- [ ] Publicar os dois vídeos no YouTube como **NÃO LISTADO** (não privado, não público).
- [ ] Colar o link do Pitch no campo `LINK_PITCH` do relatório.
- [ ] Colar o link do Técnico no campo `LINK_TECNICO` do relatório.
- [ ] Conferir que os links abrem em janela anônima (visibilidade não listada funciona sem login).
