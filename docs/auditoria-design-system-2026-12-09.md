# Auditoria do Design System (2026-12-09)

Somente leitura: nada foi alterado no Figma nem no código. Escopo: arquivo Figma `NdxangiWk18nefmJvebkTW` (45 páginas, 101 componentes,
361 variáveis) e o pacote Swift (commit `867288f`, GitHub Actions #38 verde).

## O que está em ordem

- Contagens batem entre Figma e código: 91 primitivas de cor, 132 cores semânticas, 31 espaçamentos/raios, 43 números, 38 Text Styles.
- Todas as 132 cores semânticas estão ligadas a algum nó; todos os 101 componentes têm descrição.
- Componentes Medic (Button, TableRow, Card, Badge etc.) sem cor, texto, raio, padding ou gap soltos, exceto glifos de SF Symbols,
  moldura do sistema (Status Bar, Notch, Home Indicator) e os casos já decididos (kit Apple, Pill Button, Segmented).
- 49 ícones no Figma = 49 templates de Code Connect em `figma/icons`.

## Erros e inconsistências

| # | Achado | Onde | Gravidade |
|---|---|---|---|
| 1 | **Resolvido em 2026-12-09 (Figma v1.81.0):** token `sizing/icon-glyph` (22) criado e os 11 usos de 22 pt trocados por `MedicSizing.iconGlyph`; sobram 16, 15, 12 e 10 pt, registrados no README. Texto original: ícones usam `.font(.system(size: 22))` em 15 pontos de 10 arquivos (11 deles com 22 pt), contra a regra 1. `MedicSizing` tem `iconMd` 20 e `iconLg` 24, mas nenhum vale 22; os 7 tokens `sizing/icon-*` e `avatar-*` não são usados no Figma | Components/*.swift, Primitive/Spacing | Média |
| 2 | Sombras de componentes fora do sistema: Switch (12 nós), Slider (6), Custom Card (6), Pill Button usam efeitos avulsos; os 10 estilos `Elevation/*` não são usados por nenhum componente | Figma e `MedicCard`, `MedicSwitch`, `MedicSlider`, `MedicPillButton` | Média |
| 3 | O mesmo valor de elevação mora em três lugares sem ligação: as 18 variáveis `Primitive/Elevation`, os 10 estilos de efeito (valores fixos) e as linhas `E|` de `tokens-data.txt` | Figma, tokens | Média |
| 4 | Página Elevation & Motion: os exemplos usam alfa 0,45 e 0,08, que não batem com os estilos `Elevation/Level-1..4` (0,08/0,04 no claro; só borda no escuro). Verificar qual está certo | Figma | Baixa |
| 5 | Variáveis semânticas sem nenhum uso: `padding/component-xs`, `padding/screen-section`, `gap/stack-md`, `gap/stack-xl`, `gap/stack-2xl`, `gap/section`, `radius/none`, `radius/2xl` | Semantic/Spacing | Baixa |
| 6 | Primitivas sem uso no Figma: font-size 24/28/40, 5 letter-spacing, 7 line-height-px, spacing 12 a 15, 10 de sizing, 6 de safe-area, 6 de motion. Existem para o código, mas nada no Figma as consome | Primitive/* | Baixa |
| 7 | 1 variável com escopo "todos" e visível na publicação (96 estão ocultas) | Figma | Baixa |
| 8 | TabBar: rótulo de 10 pt sem Text Style (o menor estilo é Caption-2, 11 pt); Card Number: valor de 32 pt sem estilo | Figma, `MedicTabBar`, `MedicNumberCard` | Baixa |
| 9 | Acessibilidade: `MedicBadge`, `MedicTableRow`, `MedicTextField` e `MedicButton` não declaram rótulo, valor ou traço. Button e TextField herdam do sistema; TableRow e Badge combinam vários textos e ícones. Não verificado no VoiceOver | Components | Média |
| 10 | Os testes só geram PNG; nada falha se um token, uma cor ou um rótulo mudar. Nenhum teste compara `tokens-data.txt` com o Figma ou confere se os arquivos gerados estão atualizados | Tests, CI | Média |
| 11 | Governance: o título "4. Changelog (retroativo — esta consultoria)" ficou desatualizado (o changelog segue vivo, 84 entradas, ~8.400 px de altura); o checklist não tem número de seção | Figma | Baixa |

## Informações que faltam

- Tags do pacote: só existe `v1.0.0`; Elevation, remoção de Keyboard e tokens do Picker ainda não têm tag.
- Passo "publicar a biblioteca" no processo de contribuição da Governance (hoje não consta).
- Intenção de uso de cada token (descrições das variáveis são só nome e valor).
- Dynamic Type; estados de erro/vazio em Templates; Notification com Options.

## Informações desnecessárias ou a arquivar

- Changelog de 84 entradas na própria página Governance: arquivar as anteriores a uma data (ou em uma página própria) e deixar as últimas.
- Primitivas de tipografia (font-size, line-height-px) que nenhum Text Style consome.
- Conteúdo de exemplo da página WIP (mantido por decisão anterior).

## Próximos passos sugeridos

1. Fechar o item 1: criar `sizing/icon-glyph` (22) no Figma e no `tokens-data.txt`, ou adotar 20/24, e trocar os 15 pontos por `MedicIcon`/token.
2. Decidir a política de sombras (itens 2 a 4): ligar Switch, Slider e Card a `Elevation/*` ou criar níveis próprios; ligar as variáveis `Primitive/Elevation` aos estilos; alinhar os exemplos da página Elevation & Motion.
3. Testes e CI (item 10): passo no workflow que roda `generate-tokens.ps1` e falha se houver diferença (`git diff --exit-code`); teste de acessibilidade básica nos componentes; exportar as variáveis do Figma e comparar com `tokens-data.txt`.
4. Acessibilidade (item 9): revisar Badge e TableRow e acrescentar os traços; conferir no VoiceOver quando houver Mac.
5. Limpeza dos tokens (itens 5 a 7): decidir entre usar ou remover os 8 espaçamentos semânticos sem uso; marcar escopos e ocultar o que sobrar.
6. Governança: renomear o título do changelog, numerar o checklist, arquivar entradas antigas, acrescentar o passo de publicação da biblioteca.
7. Versionamento: criar a tag `v1.1.0` (Elevation) quando o lote estiver aprovado.
8. Manutenção contínua: auditoria trimestral (vínculos, variáveis sem uso, textos desatualizados) e publicar a biblioteca a cada lote.
