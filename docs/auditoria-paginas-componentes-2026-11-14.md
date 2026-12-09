# Auditoria da organização das páginas de componentes (2026-11-14)

> **Atualização (2026-11-14), Fase A executada:**
> - **Links do HIG:** os 12 links usavam o caminho antigo (`/ios/...`) e todos davam 404. Por decisão do usuário, o link foi
>   **removido de todas as páginas** (cabeçalho na variante `Link=False`; título realinhado à esquerda em 13 páginas).
> - **Nomes:** "Tab bar" → "Tab Bar"; "FaceID" → "Face ID" (página e seção); camada "FaceID" do Keyboard → "Keyboard".
>   O quadro "FaceID" do Keyboard era só o título "Keyboard" com nome de camada errado, e o texto "Picker" do Date Picker é
>   o título do conjunto: nenhum dos dois era item solto.
> - **Páginas novas:** fundo `#E5E5E5` e seção com raio 16. **Rótulos** "Light / variante" no Spinner e no Skeleton
>   (Roboto Mono; as outras páginas usam SF Mono, indisponível para edição).
> - **Cover:** 104 componentes, 363 tokens (variáveis), 35 páginas. O contador de snapshots não foi alterado.
> - **Correção deste relatório:** o arquivo tem **40 páginas** (35 com conteúdo, sem 3 separadores e 2 títulos de grupo),
>   e não 42 e 37, como estava escrito.
>
> **Atualização (2026-11-14), Fase B executada (desacoplar):** as instâncias remotas dos cabeçalhos (`_Header`, `_Icon` e
> os chips `_Component Type`), cerca de 60 em 17 páginas, foram desacopladas e viraram quadros locais, sem mudança visual.
> Por decisão do usuário, os componentes locais reutilizáveis (Doc Header e chips) e a faixa de metadados foram para a
> Fase C: as fontes SF não estão disponíveis para edição na automação, então componentes novos teriam de usar outra fonte.
> Restam fora do arquivo apenas as teclas do Keyboard (biblioteca externa).
>
> **Atualização (2026-11-14), Fase C executada (ficha técnica):** 47 fichas, uma por componente público (sem ícones e sem
> internos com prefixo `_`), ao lado do título de cada componente. Blocos: status, Swift (nome e link do arquivo, ou a API
> nativa), propriedades (tipo, opções, padrão e parâmetro Swift), "Quando usar / não usar" (das Usage Guidelines, só onde há
> regra) e tokens usados. Status por fatos: 25 "No código", 11 "Referência de design", 6 "Parte de outro componente" e
> 5 "Sem uso". Ainda não há blocos de acessibilidade nem versão ("desde vX"), e a Fase D (Light e Dark lado a lado e
> agrupamento por categoria) segue pendente.
>
> **Atualização (2026-11-14), fontes SF:** com as fontes SF carregáveis na automação, as fichas e os rótulos do Spinner e
> do Skeleton foram migrados de Inter e Roboto Mono para SF Pro e SF Mono (nome e status usam os estilos de texto do
> arquivo). Os componentes locais reutilizáveis (Doc Header e chips) adiados na Fase B passam a ser possíveis.

> **Atualização (2026-11-30), Fase D1 executada (agrupamento):** as 26 páginas de COMPONENTS foram reordenadas em seis
> categorias, com uma página separadora nova por grupo ("── Ações ──", "── Entradas ──", "── Navegação ──",
> "── Exibição de dados ──", "── Feedback ──", "── Sistema iOS ──"). Nenhuma página foi renomeada ou apagada. Registrado
> no changelog como v1.63.0. A Fase D2 (Light e Dark lado a lado) segue pendente, com piloto proposto no Button.

> **Atualização (2026-12-01), piloto da D2 e auditoria de fontes:** criado o quadro "Light e Dark" na página Button
> (24 variantes nos dois temas; changelog v1.64.0). A auditoria de fontes achou Roboto (14 textos) e JetBrains Mono (14)
> nos componentes e Inter em 1.143 textos de documentação; tudo migrou para SF Pro e SF Mono (v1.65.0). Restam Raleway
> (2 textos de marca na Cover) e SF Compact Rounded (2 textos no Custom Card), mantidos até decisão.

> **Atualização (2026-12-01), Fase D2 executada (Light e Dark):** o quadro "Light e Dark" foi replicado em mais 22 páginas
> (23 no total, com o Button), com dois painéis por conjunto de componentes (changelog v1.66.0). Ficaram de fora Keyboard,
> o Picker, Status Bar, Home Indicator e Templates. Achado: no Custom Card, o "Description:" do Card Number + Two Fields usa
> preto e cinza fixos e quase some no Dark. Corrigido na v1.66.1: o texto passou a usar `color-text/primary` e
> `color-translucent/text-strong`.

> **Atualização (2026-12-01), layout de duas colunas:** em 25 páginas, as fichas técnicas saíram da seção dos componentes e
> ficam numa seção própria à direita ("Fichas técnicas / página"), empilhadas desde o topo. A seção principal manteve
> componentes, exemplos e o quadro Light e Dark (no fim). Table Views tem uma coluna por seção. Registrado na v1.67.0.
> Pendência antiga, não tratada: em Switches & Sliders o rótulo "Slider" se sobrepõe ao quadro do Switch.

> **Atualização (2026-12-01), Table Views reorganizada (v1.67.1):** as duas seções viraram uma, com cabeçalho, Atoms
> (TableRow-Leading), Molecules (TableRow e Table Row Group), Exemplos e Light e Dark, e uma coluna de fichas. As 18 variantes
> do TableRow, sobrepostas, foram dispostas em grade. Excluídos por estarem vazios: o quadro "TableRow" (só o rótulo), a
> seção "TableRow (novo)" e a segunda coluna de fichas.

> **Atualização (2026-12-01), fontes (v1.67.2):** Raleway na Cover (SF Pro Heavy) e SF Compact Rounded no valor do Custom
> Card (SF Pro Semibold) passaram para SF Pro; o arquivo todo usa só a família SF. O contador "0 SNAPSHOTS" da Cover foi
> removido pelo usuário.

> **Atualização (2026-12-02), ajustes finais (v1.68.1):** o traço do check do Face ID usa `color-text/on-primary`; a
> Typography diz 38 Text Styles (todos vinculados às variáveis); a Governance ganhou a seção 2.1 "Checklist de página de
> componente". Varredura de cores fixas: o restante é moldura do iOS (status bar, notch, bateria, Home Indicator), contorno
> quase invisível do Segmented Picker e cinzas da roda do Picker (sem token equivalente), mantidos. Face ID (v1.68.2): o glifo do
> Prompting usava `surface/elevated` (igual ao fundo) e o check do Success usava `text/on-primary` (semântica errada);
> os dois passaram para `translucent/text-strong`, e os ícones aparecem no Light e no Dark.
>
> **Atualização (2026-12-02), fichas com Versão e Acessibilidade (v1.69.0):** 34 fichas ganharam o bloco ACESSIBILIDADE
> (texto tirado dos modificadores do código Swift; componentes sem modificador próprio ou nativos do sistema levam a nota
> correspondente) e 28 fichas de componentes Medic ganharam o bloco VERSÃO ("No código desde v1.0.0"). Como o repositório
> não tinha versionamento, a tag `v1.0.0` marca o estado inicial e o critério (MAJOR, MINOR, PATCH) foi registrado no
> `AGENTS.md`. Fichas sem componente próprio ficaram como estavam; as seções foram reempilhadas e redimensionadas.
>
> **Atualização (2026-12-02), Doc Kit (v1.70.0):** os 17 cabeçalhos ("Header + Icon") e os 28 rótulos de tipo
> ("_Component Type") das páginas eram cópias soltas; agora são instâncias de `Doc / Header` (Label, Link, Mostrar link,
> Ícone) e `Doc / Section Label` (Tipo), guardados na seção "Doc Kit" da Governance junto com 17 ícones `Doc Icon`.
> Aberto: o link e o glifo de Iconography, Face ID e Keyboard repetem os de Notifications, e os de Custom Card os de
> Navigation Bars; precisam do link correto da HIG.
>
> **Atualização (2026-12-02), cabeçalho nas demais páginas (v1.71.0):** o link da HIG foi removido do `Doc / Header`
> (o aberto acima deixa de valer) e o título ocupa a largura disponível. Button, TextField, Checkbox, Radio, Badge,
> Section Header, Empty State, Spinner e Skeleton ganharam o cabeçalho. Como não tinham ícone, usam o de uma página da
> mesma família (decisão do usuário), trocável pela propriedade Ícone. Colors, Typography, Grid, Elevation & Motion e
> Templates ficaram de fora (têm cabeçalho próprio ou não seguem o padrão de página de componente).
>
> **Atualização (2026-12-02), página Templates (v1.72.0):** a página passou ao padrão de duas colunas: seção principal com
> `Doc / Header`, as 6 telas em Light e uma cópia de cada em Dark, e a seção de fichas com uma ficha por tela
> (composição lida do Figma, componentes Swift a compor e tokens; sem texto de "quando usar" inventado). O ícone do
> cabeçalho é o do Status Bar, por falta de ícone próprio.
>
> **Decisão (2026-12-02), página WIP:** mantida como está (4 telas de exemplo de clínica, sem fichas nem Light e Dark),
> por escolha do usuário.
>
> **Atualização (2026-12-02), Picker (v1.73.0):** decisão do usuário: criar tokens. Seis tokens `color-picker/*`
> (text-selected, text-near, text-mid, text-far, text-faint, divider) em Semantic/Color, vinculados aos 140 nós que
> tinham cor fixa, e painel Picker em Light e Dark na página Date Picker (variante Column=3). Os valores Dark são os
> cinzas escuros da Apple (systemGray); o divisor Dark (#545458 a 65%) e o alfa de 36% do Light estão a confirmar com o
> design. Tokens também em `tools/tokens-data.txt`, `MedicColor.swift` e `tokens.json`. Não compilado (sem Mac).
>
> **Decisão (2026-12-02), Keyboard (v1.74.0):** o usuário autorizou excluir a página `-> Keyboard` (61 componentes
> locais e a ficha; 1.758 instâncias da biblioteca externa da Apple; nenhuma outra página dependia dela), sem capturas
> arquivadas. A coleção Semantic/Keyboard (8 variáveis) foi mantida. Restauração só pelo histórico de versões do Figma.
> As menções anteriores a Keyboard neste relatório descrevem o estado da época. `AGENTS.md` e `README.md` atualizados.
>
> **Atualização (2026-12-02), páginas Foundation (v1.75.0):** o `Doc / Header` ganhou a propriedade Mostrar ícone.
> Colors, Typography, Grid e Elevation & Motion passaram a usá-lo (ícone desligado, título original, linha "Fonte"
> mantida abaixo) e a Iconography teve o ícone de Face ID desligado. Decisões do usuário: ícone opcional e subtítulo mantido.
>
> **Auditoria de tokens (2026-12-03, v1.76.0):** paridade Figma e repositório conferida (140 cores e 31 tokens de espaço
> semânticos). Corrigidos, por decisão do usuário: 24 textos do Picker Column=4 (tokens de borda → `color-picker/*`), 12
> textos do Calendar (`translucent/divider` → `translucent/text-tertiary`), 6 títulos destrutivos do Table Views
> (`action/destructive/bg` → `action/destructive/text-subtle`) e escopos de `action/primary/text`, `border/default`,
> `border/subtle` e `translucent/text-strong`. Em aberto: ~300 valores de espaço e raio sem token (TableRow, TextField,
> Custom Card, Skeleton; o kit da Apple fica de fora), 2 textos do Pill Button com `surface/secondary`, limpeza do Doc Kit
> (Doc Icon / Keyboard e / Iconography sem uso, sem descrições, sem ficha) e a coleção Semantic/Keyboard sem uso.
>
> **Espaço e raio (2026-12-03, v1.77.0):** por decisão do usuário, 42 gaps, 92 paddings e 5 raios dos componentes Medic
> (TextField, TableRow e grupo, Custom Card, Skeleton, Slider, SearchField, overlay do Pill Button) foram ligados a tokens
> semânticos, e a primitivos onde não há semântico (`spacing/kit-11`, `spacing/5`); nenhum valor mudou. Sem token, mantidos:
> raio 2, 28, 40, 1 e 1,85, padding 15, gap 100 e gap 5. Kit da Apple fora do escopo. Isso resolve o item de ~300 valores
> da auditoria acima, exceto o kit.
>
> **Limpeza do Doc Kit e Keyboard (2026-12-03, v1.78.0):** por decisão do usuário, excluídos `Doc Icon / Keyboard` e
> `Doc Icon / Iconography` (sem instâncias; restam 15) e escritas as descrições dos Doc Icon, do `Doc / Header` e do
> `Doc / Section Label`; sem ficha nova. A coleção Semantic/Keyboard (8 variáveis) foi excluída no Figma e os tokens
> `color-keyboard/*` saíram de `tools/tokens-data.txt`, `MedicColor.swift` e `tokens.json` (132 cores semânticas no código;
> nenhum uso em Swift). A contagem de 140 cores semânticas citada acima era anterior a esta limpeza.
>
> **Governança: Cover, checklist e versionamento (2026-12-03, v1.79.0):** atualizados na página Governance, sem pedir
> confirmação (autorização do usuário para informações de governança). A Cover passou a "101 componentes, 361 tokens,
> 34 páginas" (42 conjuntos + 59 componentes avulsos fora da Governance; 361 variáveis; 34 páginas com conteúdo). No
> checklist de página, o item 2 cita o `Doc / Header`, os rótulos `Doc / Section Label` e o quadro "Light e Dark"; o item 3
> inclui os blocos Versão e Acessibilidade. Nova nota abaixo da tabela de versões: a numeração do Changelog (v1.x) versiona
> o arquivo Figma e é independente das tags `vX.Y.Z` do pacote Swift (a ficha técnica usa a tag do pacote).
>
> **Ajustes estruturais (2026-12-03, v1.80.0):** por decisão do usuário, (1) o Doc Kit saiu da Governance para a página
> própria "🧩 Doc Kit" (logo após a Governance; ids e instâncias mantidos); (2) Templates saiu de "Sistema iOS" para o novo
> grupo "── Modelos ──"; checklist item 1 e Cover (35 páginas) atualizados na Governance. (3) Elevation entrou no pacote
> Swift: linhas `E|` em `tools/tokens-data.txt` (valores lidos dos 10 estilos `Elevation/Level-0..4` e `/Dark`),
> `MedicElevation.swift` gerado, `.medicElevation(_:cornerRadius:)` e teste de snapshot; tokens.json ganhou o grupo
> `shadow`. Aproximação: raio = blur/2, sombras em cadeia, sombra interna do Dark como borda interna; não compilado.
> (4) Biblioteca: "Design System - iOS" consta como biblioteca de time ligada ao arquivo (existe publicação), mas daqui não
> dá para saber se a última versão foi publicada; publicar pelo menu Libraries do Figma depois de aprovar as mudanças.
>
> **Token do ícone (2026-12-09, v1.81.0):** nova auditoria em `docs/auditoria-design-system-2026-12-09.md`. Por decisão do
> usuário, criada a variável `sizing/icon-glyph` = 22 (Primitive/Spacing, escopo largura e altura, com descrição) e a linha
> `N|sizing/icon-glyph|22` em `tools/tokens-data.txt`; os 11 usos de `.font(.system(size: 22))` viraram
> `MedicSizing.iconGlyph`. A variável não está ligada a nós: o glifo é texto que se ajusta ao conteúdo (larguras de 13 a
> 28 pt nos 49 Icon / *). Ficam soltos, por decisão: 16, 15, 12 e 10 pt (registrados no README). Cover: 362 tokens.

Somente leitura (no momento da auditoria): **nada foi alterado no Figma.** Escopo: as 26 páginas do grupo COMPONENTS (mais Iconography e Templates)
do arquivo `NdxangiWk18nefmJvebkTW`.

## 1. Diagnóstico: duas gerações de página

| Aspecto | Páginas antigas (16 + Iconography, do kit da Apple) | Páginas novas (9 + Templates, criadas na consultoria) |
|---|---|---|
| Fundo da página | `#E5E5E5` | `#F5F5F5` |
| Seção | branca, raio 16 | branca, **raio 2** |
| Cabeçalho | `Header + Icon`: ícone, título e link para o HIG | **nenhum** |
| Nível atômico | chips `_Component Type` (Atoms, Molecules, Templates), instâncias da biblioteca externa | **nenhum** |
| Moldura do componente | quadro tracejado roxo com nome em fonte mono e rótulos "Light / variante" | componente solto + quadro "Exemplos" |
| Exemplos de uso | não tem | tem (instâncias das variantes principais) |
| Descrição no componente | tem (todos, adicionadas na Fase 3) | tem (todos) |

Páginas novas: Button, TextField, Badge, Section Header, Empty State, Checkbox, Radio, Spinner, Skeleton. Spinner e Skeleton
não têm nenhum rótulo de texto.

## 2. Inconsistências página a página

| Página | Problema |
|---|---|
| Custom Card | Cartões soltos na seção, sem moldura nem rótulo; os dois chips (Atoms e Molecules) ficam seguidos, sem nada entre eles; **link do HIG aponta para "Navigation Bars"** |
| Pill Button | Componentes soltos; **link do HIG aponta para "Sliders, Switches"**; mistura Pill Button, Header Filter e Pill Button Collection |
| Switches & Sliders | Só o chip Atoms, mas reúne 4 famílias (Switch, Slider, Pagination, Select); quadros genéricos ("Action", "Frame 871", "Frame 872"); link com texto, **sem URL** |
| Messages | Só o chip Atoms, mas contém o MessageBubble (molécula); **sem link do HIG** |
| FaceID | Título "Face ID", seção e página "FaceID"; chip "Templates"; **sem link** |
| Keyboard | Quadro solto "FaceID" 92×24, instância remota "Picker Keyboard", chip "Templates"; **sem link** |
| Date Picker | Texto solto "Picker" e o conjunto Picker sem moldura |
| Table Views | Dois chips "Molecules" seguidos; TableRow-Leading (átomo) fica dentro do quadro do TableRow |
| Tab bar | Página "Tab bar", seção "Tab Bar" (maiúscula diferente) |
| Iconography | Sem chips nem link (esperado), mas sem padrão de cabeçalho com descrição |
| Páginas novas (9) | Sem cabeçalho, chips, link do HIG e padrão de moldura; seção com raio 2 |

Nomes de página que não correspondem ao conteúdo: **Switches & Sliders** (tem Pagination e Select), **Date Picker** (Calendar e
Picker), **Navigation Bar** (TopNavigation e SearchField), **Table Views** (TableRow e Table Row Group), **Pill Button**
(Header Filter e Collection). As páginas seguem a ordem de criação (antigas primeiro, novas depois), sem agrupamento por categoria.

Os links do HIG usam o caminho antigo `.../ios/...`. Verifique se ainda abrem (a Apple reorganizou o site).

## 3. Capa (Cover) desatualizada
A capa diz "101 COMPONENTES • 386 TOKENS • 31 PÁGINAS • 0 SNAPSHOTS". Hoje são **104 componentes**, **363 variáveis** e **40 páginas**
(35 com conteúdo, mais 3 separadores e 2 títulos de grupo; os números 42 e 37 acima estavam errados). A contagem de "snapshots" também não existe mais.

## 4. O que falta em TODAS as páginas (informação que já existe e não aparece)

| Informação | Onde já existe | Valor |
|---|---|---|
| Nome do componente em Swift e link para o arquivo no GitHub | `README.md`, Code Connect | A pessoa de design vê o equivalente no código sem sair do Figma |
| Quando usar / quando não usar | página Usage Guidelines e descrição do componente | Evita ir e voltar entre páginas |
| Tabela de propriedades (nome, tipo, opções, padrão, parâmetro Swift) | propriedades do componente + templates em `figma/` | Hoje só se vê abrindo o painel do Figma |
| Variantes e estados em Light e Dark lado a lado | tokens Light/Dark | As páginas só mostram o Light |
| Tokens usados (cores, espaçamento, raio, texto) | ligações de variáveis | Ajuda a auditar e a trocar tokens |
| Acessibilidade (área de toque 44 pt, traços, contraste) | código Swift e `AGENTS.md` | Hoje não está documentado no Figma |
| Status e versão ("estável", "reserva", "desde v1.xx") | changelog na Governance | Mostra a maturidade de cada componente |
| Dependências (quais componentes ele usa por dentro) | instâncias aninhadas | Mostra o impacto de mudar um átomo |
| Classificação atômica correta e consistente | chips existentes (com erros) | Um critério único (átomo, molécula, template) |

## 5. Padrão proposto para toda página de componente

1. **Canvas e seção:** um estilo só (sugestão: o das antigas, fundo `#E5E5E5`, seção branca com raio 16, mesmo recuo de 64).
2. **Cabeçalho local** (componente próprio, não a biblioteca externa): ícone, título, descrição de uma linha, e uma faixa com
   Status, Nível atômico, "Desde vX", link do HIG (verificado), link do Swift (`MedicX`) e referência às Usage Guidelines.
3. **Blocos em ordem fixa:** Visão geral (quando usar e quando não) → Anatomia e propriedades (tabela) → Variantes e estados
   (Light e Dark) → Exemplos → Tokens → Acessibilidade → Código (trecho Swift) → Histórico (versões do changelog).
4. **Moldura padrão** em cada componente: quadro tracejado com o nome em mono e rótulos "Light / variante".
5. **Nomes:** página = nome do componente em código; uma família por página, ou um índice dentro da página quando houver várias;
   capitalização única (por exemplo, "Tab Bar" e "Face ID" em todo lugar).
6. **Índice e ordem:** agrupar COMPONENTS por categoria (Ações, Entradas, Navegação, Exibição de dados, Feedback, Sistema iOS)
   e atualizar os números da Cover.
7. **Checklist de contribuição:** novo item no processo da Governance exigindo esse modelo em toda página nova.

## 6. Fases sugeridas (da menos arriscada à mais trabalhosa)

- **A. Correções (sem estrutura nova):** links do HIG (Custom Card, Pill Button, Switches & Sliders, Messages, FaceID, Keyboard),
  texto solto e quadro solto (Date Picker, Keyboard), maiúsculas, rótulos de Spinner e Skeleton, números da Cover,
  raio e fundo nas páginas novas.
- **B. Cabeçalho padrão:** criar os componentes locais (Doc Header, chip de nível, chip de status) e aplicar nas 26 páginas,
  trocando também os 57 itens da biblioteca externa dos cabeçalhos.
- **C. Conteúdo novo por página:** tabela de propriedades, link e nome do Swift, tokens usados, acessibilidade.
- **D. Light e Dark lado a lado** e reorganização por categoria.
