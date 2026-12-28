# frozen_string_literal: true

RSpec.describe Rubur::Models::Highlighter do
  def spans(line, path = 'a.rb')
    language = Rubur::Models::Language.for_path(path)
    found = described_class.new(language).spans(line)
    found.map { |from, to, style| [line[from...to], style] }
  end

  it 'classifies Ruby tokens' do
    result = spans('def Foo(x, :sym, "str", 42) # note').to_h
    expect(result).to include('def' => :keyword_def, 'Foo' => :constant,
                              ':sym' => :symbol, '"str"' => :string, '42' => :number,
                              '# note' => :comment)
  end

  it 'gives definitions, control flow and other keywords their own style' do
    result = spans('def a; return self if x; end').to_h
    expect(result).to include('def' => :keyword_def, 'return' => :keyword_flow,
                              'self' => :keyword, 'if' => :keyword_flow)
  end

  it 'tokenises the parts of a line outside the ranges of a multi-line construct' do
    line = "it's done */ int x"
    entry = Rubur::Models::RegionScanner::Entry.new([[0, 12, :comment]])
    language = Rubur::Models::Language.for_path('a.c')
    found = described_class.new(language).spans(line, entry)
    expect(found.map { |from, to, style| [line[from...to], style] })
      .to eq([["it's done */", :comment], ['int', :keyword]])
  end

  it 'highlights calls and instance variables' do
    result = spans('@x = compute(1)').to_h
    expect(result).to include('@x' => :variable, 'compute' => :function)
  end

  it 'does not treat a hash inside a string as a comment' do
    expect(spans('"a # b"')).to eq([['"a # b"', :string]])
  end

  it 'does not colour the scope operator as a symbol' do
    expect(spans('Foo::Bar').to_h).to include('Bar' => :constant)
  end

  it 'handles C-like comments and strings' do
    result = spans('int x = 1; // hi "no"', 'a.c').to_h
    expect(result).to include('int' => :keyword, '// hi "no"' => :comment)
  end

  it 'handles block comments on one line' do
    expect(spans('a /* b */ c', 'a.c')).to include(['/* b */', :comment])
  end

  it 'only colours keywords of the file language' do
    expect(spans('def x', 'a.txt')).to eq([])
  end
end
