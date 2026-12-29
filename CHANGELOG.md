# Changelog

Todas as mudanças notáveis do Rubur ficam aqui. O formato segue o
[Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem o
[Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Não lançado]

### Adicionado
- Menu de clique direito nas abas do terminal, com **Rename** (o mesmo do duplo
  clique) e **Close**.
- **Reopen Closed Terminal**, no menu da aba e em View: reabre o último terminal
  fechado com o mesmo nome e na pasta em que foi aberto. O editor guarda os 10 últimos
  fechados, que são esquecidos ao sair. O conteúdo da tela e o histórico do shell não
  voltam.
- Screenshot do editor no topo do README.

### Corrigido
- Ao fechar o último terminal, o painel só se esconde se continuar vazio. Antes,
  reabrir um terminal logo em seguida fazia o painel sumir de novo.

## [1.0.0] - 2026-12-28

Primeira versão estável: um editor de texto gráfico (GTK 3) escrito em Ruby, com
arquitetura MVC, no estilo do Sublime e do VS Code, para Linux (Ubuntu e derivados).

### Editor
- Mouse completo (clicar, arrastar, duplo e triplo clique, rolagem), seleção, copiar,
  recortar e colar com o clipboard do sistema.
- Desfazer e refazer (o histórico tem limite de 64 MB de textos), auto-indentação ao
  dar Enter e Tab que insere um caractere de tab de verdade.
- **Indentação ao digitar:** `end`, `else`, `elsif`, `when`, `rescue`, `ensure`, `}`, `]`,
  `)` e equivalentes (Python, Elixir, Shell) voltam para a indentação de quem abriu o
  bloco. Desfazer toma de volta a digitação e o realinhamento juntos.
- Comentar e descomentar, duplicar e apagar linha, indentar e remover indentação de
  várias linhas, ir para a linha, quebra de linha (word wrap).
- Números de linha, linha atual destacada e cursor visível em todos os temas.
- Marcas de espaço (`·`) e de tab (`—`) esmaecidas, ligadas e desligadas com
  Ctrl+Shift+W.
- Réguas verticais só visuais em 90 caracteres, em 120 e em uma coluna à escolha.
- Zoom em porcentagem (30% a 400%) com Ctrl + roda, Ctrl+= / Ctrl+- / Ctrl+0 ou pelo
  indicador da barra de baixo, que abre um menu (voltar a 100%, 50% a 200%).

### Realce de sintaxe
- Ruby, Python, JavaScript/TypeScript, C/C++, Java, Go, Rust, Zig, Elixir, Shell e JSON,
  definidas em `languages.yaml`.
- Palavras reservadas em três cores: definições (`class`, `def`, `function`), fluxo
  (`if`, `return`, `try`) e as demais (`self`, `nil`, `null`).
- O `end` do Ruby e do Elixir e o `}` das linguagens com chaves seguem a cor de quem
  abriu o bloco, inclusive `else`, `rescue` e `ensure`.
- Comentários de bloco em várias linhas (`/* … */`, `=begin … =end`) e strings de várias
  linhas (`"""`, crases, heredocs, aspas comuns em Ruby, Elixir, Shell e Rust,
  continuação com `\` em Python, JavaScript, C e Java e strings `\\` do Zig).
- Colorido preguiçoso: só as linhas visíveis são pintadas na hora. O resto é calculado em
  segundo plano.

### Busca e substituição
- Barra de buscar e substituir no arquivo (Ctrl+F, Ctrl+H) com contador, destaque,
  maiúsculas e minúsculas, regex e indicação de erro.
- **Busca no projeto** (Ctrl+Shift+F): procura nomes de pastas e arquivos e o texto dentro
  dos arquivos, com resultados agrupados por arquivo e clicáveis. Alterna com o
  explorador pelos botões Files e Search.
- **Substituir no projeto** (Replace All): com confirmação, gravação segura por arquivo
  temporário, arquivos com edição não salva pulados e suporte a `\1`, `\k<nome>` e `\&`
  com regex.

### Explorador de arquivos
- Árvore da pasta aberta, à esquerda ou à direita, com zoom próprio (Ctrl + roda).
- Atualiza sozinho quando algo muda, até por outros programas.
- Clique direito em arquivo, pasta ou espaço vazio: New File, New Folder, Open in File
  Manager, Copy Path, Copy Relative Path, Rename e Delete.
- Arrastar para mover, F2 para renomear, Delete para apagar (vai para a lixeira) e Ctrl+Z
  para desfazer apagar, renomear e mover. Os arquivos abertos acompanham.

### Abas
- Indicador de alteração e confirmação ao fechar com mudanças não salvas.
- Clique direito: Close, Close Others, Close to the Right, Close All, Reveal in Explorer,
  Open in File Manager, Copy Path e Copy Relative Path.
- File → Open Recent, com "Clear Recent History".

### Terminal integrado
- Terminal VTE embaixo, em cima, à esquerda ou à direita do editor, aberto com Ctrl+J ou
  pela barra de baixo.
- Vários terminais em abas: criar (botão **+ New** ou Ctrl+Shift+J), renomear com duplo
  clique, fechar e rolar quando são muitos. Zoom próprio (Ctrl + roda).

### Configuração
- **Settings** (Ctrl+,): tema, tab, fonte e família da fonte, quebra de linha, zooms,
  réguas, posição do explorador e do terminal, tamanho da janela e se a janela reabre com
  o tamanho que tinha.
- Onze temas: Dark, Light e um por linguagem (Ruby, Python, JavaScript, Go, Rust, Zig,
  Elixir, Java e C/C++), com as cores de cada uma.
- `~/.config/rubur/configs.yaml` fica sincronizado nos dois sentidos com o Settings, e
  `~/.config/rubur/themes.yaml` permite alterar temas ou criar novos (`extends:`).
- A janela reabre com o tamanho, o estado maximizado, a largura do explorador e a altura
  do terminal da última vez.

### Janela
- Barra de menus (File, Edit, Search, View, Help), Help → About com versão, autor,
  licença MIT e links, e barra de status com posição do cursor e os três zooms.

### Desempenho
- Abre arquivos de dezenas de milhares de linhas em cerca de 0,1 s e rola sem travadas
  perceptíveis. Marcas de espaço, números de linha e colorido foram reescritos para não
  consultar o GTK linha por linha.

### Limitações conhecidas
- O pareamento de blocos do `end` e do `}` é uma heurística por linha, não um parser.
- Comentários de bloco aninhados do Rust (`/* /* */ */`) não são tratados.
- Sem múltiplos cursores, minimapa nem dobra de código.
- A substituição no projeto grava direto no disco e não tem desfazer.

[1.0.0]: https://github.com/xitarps/rubur/releases/tag/v1.0.0
