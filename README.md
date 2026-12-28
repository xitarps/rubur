# Rubur - Ruby Bur

Editor de texto gráfico em Ruby (GTK 3), organizado em MVC.

![Rubur com o tema Ruby: explorador de arquivos, abas e realce de sintaxe](docs/screenshot.png)

    bin/rubur                 # abre um arquivo novo
    bin/rubur arquivo.rb      # abre arquivos
    bin/rubur meu_projeto/    # abre uma pasta na barra lateral

## Indentação ao digitar

Ao digitar `end`, `else`, `elsif`, `when`, `rescue`, `ensure` (Ruby; `end`, `else`,
`rescue`, `catch`, `after` no Elixir; `else:`, `elif:`, `except:`, `finally:` no Python;
`fi`, `done`, `esac`... no Shell) ou `}`, `]`, `)` (C, Java, Go, Rust, Zig, JavaScript,
JSON), a linha volta para a indentação de quem abriu o bloco. A regra de cada linguagem é
o campo `dedent_on` de `languages.yaml`.

## Menu da aba

Clique direito numa aba: **Close**, **Close Others** (só com mais de uma aba),
**Close to the Right** (só com abas à direita), **Close All** e, para um arquivo
salvo, **Reveal in Explorer** (abre o explorador e seleciona o arquivo; só para arquivos
dentro da pasta aberta), **Open in File Manager** (abre a pasta do arquivo no gerenciador
de arquivos do sistema, via `xdg-open`) e os dois itens de copiar caminho abaixo.

## Copiar caminho

No explorador, o clique direito também tem **Open in File Manager**: abre a pasta do
arquivo, a própria pasta, ou a pasta raiz quando o clique é no espaço vazio.

Clique direito numa aba de arquivo ou num arquivo/pasta do explorador: **Copy Path**
(caminho completo) e **Copy Relative Path** (a partir da pasta aberta no explorador; `.`
para a própria pasta).

## Desempenho em arquivos grandes

- O realce é preguiçoso: só as linhas na tela (mais uma margem) são coloridas, e o resto
  é colorido ao rolar.
- Comentários e strings de várias linhas e as cores do `end`/`}` são calculados em segundo
  plano, em fatias de poucos milissegundos, e recomeçam a cada edição.
- Números de linha e marcas de espaço usam posições calculadas, sem perguntar ao GTK por
  cada linha.
- O histórico de desfazer tem limite de memória (64 MB de textos).

## Licença

MIT, em `LICENSE`. © 2026 Rodrigo Pimentel Satyro. A licença também aparece em
Help → About.

## Requisitos

- Ruby 3.x e `bundle install` (instala `gir_ffi-gtk`, Ruby puro sobre FFI).
- GTK 3 com os typelibs (`gir1.2-gtk-3.0`), que o Ubuntu desktop já traz.
- `libharfbuzz-gobject0`. Se faltar, o editor usa a cópia em `vendor/lib/`.
  Para instalar no sistema: `sudo apt install libharfbuzz-gobject0`.

Atalho (opcional):

    ln -s "$PWD/bin/rubur" ~/.local/bin/rubur
    printf '[Desktop Entry]\nType=Application\nName=rubur\nExec=%s/bin/rubur %%F\nIcon=text-editor\nCategories=Utility;TextEditor;\n' "$PWD" \
      > ~/.local/share/applications/rubur.desktop

## Configuração em arquivos

Tudo fica em `~/.config/rubur/`:

- `configs.yaml`: as configurações. É o mesmo que a janela Settings: mudou lá, o
  arquivo é reescrito; editou o arquivo (aqui ou em qualquer programa), o editor
  aplica na hora. Serve para backup e para mexer à mão. Apagar uma linha volta ao
  padrão. Em Settings, o link "configs.yaml" no topo abre o arquivo numa aba. Se o
  YAML ficar inválido, o editor avisa na barra de baixo e mantém o que já tinha. Um
  arquivo quebrado na abertura é guardado como `configs.yaml.bak`.
- `themes.yaml`: os temas de cores. Na primeira execução recebe uma cópia dos temas
  embutidos; dá para mudar um tema (mesmo nome) ou acrescentar outro no fim, com
  `extends: dark` se quiser só trocar algumas cores. Ao salvar, os temas são relidos.
- `recent.json`: os arquivos recentes (File → Open Recent).

As configurações do nome antigo (`~/.config/rbedit/settings.json`) são lidas uma vez
para criar o `configs.yaml`.

## Recursos

- Mouse completo: clicar, arrastrar, duplo/triplo clique, rolagem (é um `Gtk::TextView`).
- Abas com indicador de alteração, fechar com ✕ ou Ctrl+W, confirmação ao sair.
- Barra lateral com a árvore de arquivos da pasta aberta (carregamento sob demanda).
- Números de linha, linha atual destacada, realce de sintaxe (Ruby, Python,
  JavaScript/TypeScript, C/C++, Java, Go, Rust, Shell, JSON; veja `models/languages.yaml`).
- Buscar e substituir (Aa = maiúsculas, `.*` = regex), com contador, destaque e
  borda vermelha quando não há resultado. A seta à esquerda mostra ou esconde o Replace.
- Desfazer/refazer, auto-indentação, Tab/Shift+Tab, comentar, duplicar/apagar linha.
- Palavras reservadas em três cores (definições como `class`/`def`, fluxo como
  `if`/`return`, e as demais). Em Ruby, o `end` (e `else`, `rescue`...) usa a cor
  de quem abriu o bloco; em JavaScript, C, Java, Go, Rust e Zig, o `}` segue a cor de
  `function`, `if`, `for`... (`blocks: ruby` ou `blocks: braces` em `languages.yaml`).
- Comentários de bloco em várias linhas (`/* … */` e `=begin … =end`).
- Linguagens: Ruby, Python, JavaScript/TypeScript, C/C++, Java, Go, Rust, Zig,
  Elixir, Shell e JSON (`lib/rubur/models/languages.yaml`).
- Strings de várias linhas: `"""`, crases, heredocs de Ruby e Shell, `\\` do Zig,
  aspas comuns em Ruby, Elixir, Shell e Rust, e continuação com `\` no fim da linha
  em Python, JavaScript, C e Java.
- Terminal integrado (VTE): clique em "Terminal" na barra de baixo ou use Ctrl+J.
  Fica embaixo, em cima, à esquerda ou à direita do editor (Settings). Vários
  terminais em abas: o botão "+" ou Ctrl+Shift+J cria um, duplo clique no nome renomeia
  (Enter confirma, Esc cancela), o x fecha, e as abas rolam quando são muitas.
  Clique direito numa aba: **Rename**, **Close** e **Reopen Closed Terminal**, que também
  está em View. Reabrir abre um shell novo, com o mesmo nome e na mesma pasta (o que
  estava na tela não volta); os 10 últimos fechados ficam na lista.
- Zoom em porcentagem (30% a 400%) sobre o tamanho da fonte: Ctrl + roda do mouse,
  Ctrl+= / Ctrl+- ou o número na barra de baixo, que abre um menu com "voltar ao
  padrão (100%)" e 50, 75, 100, 125, 150, 175 e 200%.
- O explorador de arquivos fica à esquerda ou à direita (Settings) e tem zoom próprio:
  Ctrl + roda do mouse sobre ele. O terminal também (Ctrl + roda sobre ele). A barra de baixo mostra
  os três zooms ("Editor", "Explorer" e "Terminal"), e cada um abre seu menu de níveis.
- A janela reabre com o tamanho (e o estado maximizado) que tinha ao fechar, e com a
  largura do explorador e a altura do terminal; dá para desligar em Settings
  ("Reopen with the window size it had"). Os três zooms também são editáveis em Settings.
- Explorador de arquivos: clique direito em pasta, arquivo ou espaço vazio abre o menu
  (New File, New Folder, Open in File Manager, Copy Path, Rename, Delete). F2 renomeia e Delete apaga o item
  selecionado. Arraste um item para uma pasta (ou para o espaço vazio, que é a raiz)
  para movê-lo. Apagar manda para a lixeira (`gio trash`); se ela não estiver disponível
  (disco externo, `/tmp`), o editor oferece apagar de vez, depois de confirmar. Os
  arquivos abertos acompanham renomear e mover. Ctrl+Z, com o explorador em foco, desfaz
  o último renomear, mover ou apagar (o apagar volta da lixeira); com o editor em foco,
  desfaz a edição. O explorador acompanha sozinho o que muda nas pastas abertas, mesmo
  quando a mudança vem de outro programa.
- Ctrl+Shift+F (Search → Find in Files) troca o explorador pela busca no projeto: um
  termo, ou parte dele, é procurado nos nomes de pastas e arquivos e dentro dos arquivos
  de texto (a pasta aberta, ou a do arquivo atual), com a opção "Match case". Os
  resultados aparecem agrupados por arquivo; clicar numa linha abre o arquivo com o
  trecho selecionado, e clicar numa pasta a mostra no explorador. Os botões "Files" e
  "Search" no topo alternam entre os dois.
  A caixa **Regex** troca o termo por uma expressão regular (Ruby), sempre linha a
  linha. Na substituição, `\1`, `\k<nome>` e `\&` valem pelo que casou; sem Regex o
  texto é literal. Regex inválida mostra o erro no painel, e um padrão lento demais
  (mais de meio segundo numa linha) interrompe a busca em vez de travar a janela.
  Com o campo "Replace with" e o botão **Replace All** a busca vira substituição: o
  termo é trocado em todos os arquivos listados (o texto vale literalmente; com ou sem
  "Match case", como na busca). Antes de gravar, o editor pergunta, informando o
  número de arquivos. A troca vai direto para o disco e não tem desfazer. Arquivos
  abertos com edições não salvas são pulados, os abertos sem edições se atualizam, e
  arquivos que não são UTF-8 válido ficam intactos. Pula `.git`, `node_modules` e semelhantes,
  binários e arquivos acima de 2 MB, e para em 1000 resultados.
- File → Open Recent lista os arquivos abertos há pouco, com "Clear Recent History".
- Help → About mostra o nome, a versão, as versões de Ruby e GTK e os links do projeto
  (GitHub) e do autor (LinkedIn).
- Settings também define o tamanho da janela (largura × altura em pixels).
- Réguas verticais só visuais (Settings → Vertical ruler): em 90 caracteres, em 120
  e em uma coluna à escolha, cada uma ligada por uma caixa de seleção.
- Temas: Dark, Light e um por linguagem (Ruby, Python, JavaScript, Go, Rust, Zig,
  Elixir, Java e C/C++), escolhidos em Settings; zoom, quebra de linha, tab. As preferências ficam em
  `~/.config/rubur/configs.yaml` (veja "Configuração em arquivos").

## Atalhos

| Atalho                      | Ação                          |
|-----------------------------|-------------------------------|
| Ctrl+N / O / Shift+O        | Novo / Abrir / Abrir pasta    |
| Ctrl+S / Ctrl+Shift+S       | Salvar / Salvar como          |
| Ctrl+W / Ctrl+Q             | Fechar aba / Sair             |
| Ctrl+Z / Ctrl+Y             | Desfazer / Refazer            |
| Ctrl+C / X / V / A          | Copiar / Recortar / Colar / Selecionar tudo |
| Ctrl+F / Ctrl+H             | Buscar / Substituir           |
| F3 / Shift+F3               | Próxima / anterior ocorrência |
| Ctrl+G                      | Ir para a linha               |
| Ctrl+/                      | Comentar/descomentar          |
| Ctrl+] / Ctrl+[             | Indentar / remover indentação |
| Ctrl+Shift+D / Ctrl+Shift+K | Duplicar / apagar linha       |
| Ctrl+B                      | Mostrar/ocultar barra lateral |
| Ctrl+= / Ctrl+- / Ctrl+0    | Zoom + / - / padrão           |
| Ctrl+Shift+W                | Mostrar/ocultar espaços (·) e tabs (—) |
| Ctrl+,                      | Settings (tema, fonte, tab, quebra, terminal) |
| Ctrl+J                      | Mostrar/ocultar o terminal |
| Ctrl+Shift+J                | Novo terminal |
| Alt+Z / Ctrl+Shift+T        | Quebra de linha / próx. tema |

## Estrutura (MVC)

    lib/rubur/models/       Document (texto + desfazer), TextCommands, Workspace,
                             Highlighter, Language(+languages.yaml), Search, History,
                             FileTree, FileOperations, FileStore, Preferences, CommentToggle
    lib/rubur/views/        MainWindow, EditorView, Gutter, SyntaxPainter, Tags,
                             FindBarView, SidebarView (+SidebarStore, SidebarDrag,
                             ContextMenu), MenuBarView, StatusBarView,
                             TabLabel, Dialogs, Theme, AppStyle
    lib/rubur/controllers/  ApplicationController (+FileCommands, ViewCommands,
                             TabManagement), EditorController, FindController,
                             ExplorerController, MenuSpec
    lib/rubur/application.rb  monta tudo (composition root)

O texto vive num `Gtk::TextBuffer` (o modelo de texto do próprio GTK), encapsulado
pelo `Document`, que acrescenta caminho, linguagem, histórico e eventos. Models só
notificam por eventos (`Observable`); views não conhecem controllers; os controllers
ligam os dois lados. Tokenizador, busca, histórico e linguagens são Ruby puro e
testáveis sem GTK.

## Desenvolvimento

    bundle exec rspec     # testes (os marcados :gtk precisam de um display)
    bundle exec rubocop   # estilo: linhas <= 90 colunas, métodos <= 10 linhas

## Limitações

- O pareamento de blocos (cor do `end` e do `}`) é uma heurística, não um parser.
- Comentários de bloco aninhados do Rust (`/* /* */ */`) não são tratados.
- Sem múltiplos cursores, minimapa nem dobra de código.
- A substituição trata o texto como literal (sem `\1` de grupos da regex).
