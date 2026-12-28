# frozen_string_literal: true

RSpec.describe Rubur::Models::BraceScanner do
  def scan(source)
    language = Rubur::Models::Language.for_path('a.js')
    scanner = described_class.new(Rubur::Models::Highlighter.new(language))
    lines = source.lines(chomp: true)
    scanner.scan(lines).to_h do |line, found|
      [line, found.map { |from, to, style| [lines[line][from...to], style] }]
    end
  end

  it 'colours the closing brace like the keyword that opened the block' do
    result = scan("function f() {\n  if (a) {\n    b();\n  }\n}\n")
    expect(result).to eq(3 => [['}', :keyword_flow]], 4 => [['}', :keyword_def]])
  end

  it 'handles `} else {` and arrow functions' do
    result = scan("if (a) {\n} else {\n}\nconst f = () => {\n}\n")
    expect(result.values.flatten(1).map(&:last))
      .to eq(%i[keyword_flow keyword_flow keyword_def])
  end

  it 'leaves object literals uncoloured' do
    expect(scan("const o = {\n  a: 1,\n};\nreturn { b: 2 };\nfoo({ c: 3 });\n")).to eq({})
  end

  it 'ignores braces inside strings, template literals and comments' do
    expect(scan("const s = '{' + `${x}`; // }\n")).to eq({})
  end
end

RSpec.describe Rubur::Models::BraceScanner, 'in other C-like languages' do
  def scan(source, path)
    language = Rubur::Models::Language.for_path(path)
    scanner = described_class.new(Rubur::Models::Highlighter.new(language))
    lines = source.lines(chomp: true)
    scanner.scan(lines).values.flatten(1).map(&:last)
  end

  it 'is enabled for C, Java, Go and Rust' do
    %w[a.c A.java a.go a.rs].each do |path|
      expect(Rubur::Models::Language.for_path(path).blocks).to eq('braces')
    end
  end

  it 'colours C functions and loops' do
    expect(scan("int main(void) {\n  while (1) {\n  }\n  return 0;\n}\n", 'a.c'))
      .to eq(%i[keyword_flow keyword_def])
  end

  it 'colours Go funcs, struct types and initialisers correctly' do
    source = "type T struct {\n}\nfunc f() {\n  x := []int{1}\n  if x != nil {\n  }\n}\n"
    expect(scan(source, 'a.go')).to eq(%i[keyword_def keyword_flow keyword_def])
  end

  it 'colours Rust fns and impls and survives lifetimes' do
    source = "impl Foo {\n  fn f<'a>(x: &'a str) -> &'a str {\n    x\n  }\n}\n"
    expect(scan(source, 'a.rs')).to eq(%i[keyword_def keyword_def])
  end

  it 'colours Java methods and lambdas' do
    source = "class A {\n  void f() {\n    run(x -> {\n    });\n  }\n}\n"
    expect(scan(source, 'A.java')).to eq(%i[keyword_def keyword_def keyword_def])
  end
end

RSpec.describe Rubur::Models::BraceScanner, 'inside multi-line comments' do
  it 'ignores braces written inside /* */' do
    language = Rubur::Models::Language.for_path('a.js')
    highlighter = Rubur::Models::Highlighter.new(language)
    lines = ['function f() {', '/*', '}', '*/', '}']
    comments = Rubur::Models::RegionScanner.for(language).scan(lines)
    expect(described_class.new(highlighter).scan(lines, comments).keys).to eq([4])
  end
end
