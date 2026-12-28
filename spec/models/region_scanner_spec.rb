# frozen_string_literal: true

RSpec.describe Rubur::Models::RegionScanner do
  it 'calls the pause proc once per line' do
    calls = 0
    scanner = described_class.new(Rubur::Models::Language.for_path('a.rb'))
    scanner.scan(%w[a b c], -> { calls += 1 })
    expect(calls).to eq(3)
  end

  def scan(source, path)
    language = Rubur::Models::Language.for_path(path)
    scanner = described_class.for(language)
    scanner.scan(source.lines(chomp: true)).transform_values(&:ranges)
  end

  it 'marks every line of a /* */ comment that continues from above' do
    result = scan("int a; /* start\nmiddle\nend */ int b;\nint c;\n", 'a.c')
    expect(result).to eq(0 => [[7, 15, :comment]], 1 => [[0, 6, :comment]],
                         2 => [[0, 6, :comment]])
  end

  it 'ignores regions that start and end on one line, or sit in strings and comments' do
    expect(scan("x = 1; /* one */ y;\ns = \"/* not\";\nz;\n", 'a.js')).to eq({})
    expect(scan("// a /* b\nnext\n", 'a.js')).to eq({})
  end

  it 'lets a new comment start after the one that just ended' do
    result = scan("/* a\nb */ c(); /* d\ne\n*/\nf;\n", 'a.c')
    expect(result.keys).to eq([0, 1, 2, 3])
    expect(result[1]).to eq([[0, 4, :comment], [10, 14, :comment]])
  end

  it 'handles Ruby =begin / =end blocks' do
    result = scan("x = 1\n=begin\nnotes\n=end\ny = 2\n", 'a.rb')
    expect(result.keys).to eq([1, 2, 3])
    expect(result[2]).to eq([[0, 5, :comment]])
  end

  it 'handles Python triple-quoted strings, even with quotes inside' do
    source = <<~PYTHON
      def f():
          """Doc with "quotes" and 'apostrophes'
          more
          """
          return 1
    PYTHON
    result = scan(source, 'a.py')
    expect(result.keys).to eq([1, 2, 3])
    expect(result[3]).to eq([[0, 7, :string]])
  end

  it 'handles JavaScript template literals and Go raw strings' do
    expect(scan("const a = `x\n  ${y}\n`;\nlet b;\n", 'a.js').keys).to eq([0, 1, 2])
    expect(scan("s := `a\\\nb`\nx := 1\n", 'a.go').keys).to eq([0, 1])
  end

  it 'handles heredocs in Ruby and Shell' do
    ruby = "x = <<~SQL\n  select 1\n  SQL\ny = 2\n"
    expect(scan(ruby, 'a.rb').keys).to eq([1, 2])
    expect(scan("cat <<EOF\nhello\nEOF\necho done\n", 'a.sh').keys).to eq([1, 2])
  end

  it 'does not take shifts or appends for heredocs' do
    expect(scan("x = 1 << 2\ny = a << CONST\nz = 3 <<2\n", 'a.rb')).to eq({})
  end

  it 'handles Zig backslash strings line by line' do
    source = "const s =\n    \\\\line one\n    \\\\line two\n;\n"
    expect(scan(source, 'a.zig')).to eq(1 => [[4, 14, :string]], 2 => [[4, 14, :string]])
  end

  it 'does not apply to languages without multi-line constructs' do
    expect(described_class.for(Rubur::Models::Language.for_path('a.rs'))).not_to be_nil
    expect(described_class.for(Rubur::Models::Language.for_path('a.json'))).to be_nil
  end

  describe 'plain quoted strings' do
    it 'runs a Ruby string over several lines' do
      result = scan("x = \"one\ntwo # not a comment\nthree\" + y\nz = 1\n", 'a.rb')
      expect(result).to eq(0 => [[4, 8, :string]], 1 => [[0, 19, :string]],
                           2 => [[0, 6, :string]])
    end

    it 'runs strings of Elixir, Shell and Rust over several lines' do
      %w[a.ex a.sh a.rs].each do |path|
        result = scan("a = \"one\ntwo\"\nb = 1\n", path)
        expect(result).to eq(0 => [[4, 8, :string]], 1 => [[0, 4, :string]]), path
      end
    end

    it 'treats single quotes as multi-line in Ruby but not in Rust lifetimes' do
      ruby = scan("a = 'one\ntwo'\n", 'a.rb')
      expect(ruby).to eq(0 => [[4, 8, :string]], 1 => [[0, 4, :string]])
      expect(scan("fn f<'a>(x: &'a str) {\n  x\n}\n", 'a.rs')).to eq({})
    end

    it 'continues a Python or JS string only when a backslash ends the line' do
      %w[a.py a.js].each do |path|
        result = scan("s = 'one \\\ntwo' + t\nu = 'open\nv = 1\n", path)
        expect(result).to eq(0 => [[4, 10, :string]], 1 => [[0, 4, :string]]), path
      end
    end

    it 'also continues C and Java strings after a backslash but not Go or Zig' do
      source = "s = \"one \\\ntwo\"\n"
      expect(scan(source, 'a.c')).to eq(0 => [[4, 10, :string]], 1 => [[0, 4, :string]])
      expect(scan(source,
                  'a.java')).to eq(0 => [[4, 10, :string]], 1 => [[0, 4, :string]])
      expect(scan(source, 'a.go')).to eq({})
    end

    it 'ignores quotes inside comments' do
      expect(scan("# it's fine\nx = 1\n", 'a.rb')).to eq({})
    end
  end
end
