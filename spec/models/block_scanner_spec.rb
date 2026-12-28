# frozen_string_literal: true

RSpec.describe Rubur::Models::BlockScanner do
  def scan(source)
    language = Rubur::Models::Language.for_path('a.rb')
    scanner = described_class.new(Rubur::Models::Highlighter.new(language))
    lines = source.lines(chomp: true)
    scanner.scan(lines).to_h do |line, found|
      [line, found.map { |from, to, style| [lines[line][from...to], style] }]
    end
  end

  it 'gives `end` the style of the keyword that opened its block' do
    result = scan("class A\n  def x\n    if y\n      1\n    end\n  end\nend\n")
    expect(result).to eq(4 => [['end', :keyword_flow]], 5 => [['end', :keyword_def]],
                         6 => [['end', :keyword_def]])
  end

  it 'colours else and rescue like the block they belong to' do
    result = scan("def a\n  1\nrescue\n  2\nend\nif x\n  1\nelse\n  2\nend\n")
    expect(result.values.flatten(1)).to eq(
      [['rescue', :keyword_def], ['end', :keyword_def],
       ['else', :keyword_flow], ['end', :keyword_flow]]
    )
  end

  it 'ignores modifier if/unless and endless defs' do
    result = scan("def a(x) = x + 1\nputs 1 if x\nfoo unless y\ndef b\nend\n")
    expect(result).to eq(4 => [['end', :keyword_def]])
  end

  it 'opens blocks for assignments and do blocks, but not for loop `do`' do
    result = scan("y = if x then 1 else 2 end\nwhile z do\nend\nlist.each do |i|\nend\n")
    expect(result.values.flatten(1).map(&:last)).to eq(%i[keyword_flow] * 3)
  end

  it 'ignores keywords used as method or key names' do
    expect(scan("x.end\nh = { if: 1, end: 2 }\n")).to eq({})
  end

  it 'does not fail on an unmatched end' do
    expect(scan("end\n")).to eq(0 => [['end', :keyword]])
  end
end

RSpec.describe Rubur::Models::BlockScanner, 'inside multi-line comments' do
  it 'does not count an `end` written inside =begin/=end' do
    language = Rubur::Models::Language.for_path('a.rb')
    highlighter = Rubur::Models::Highlighter.new(language)
    lines = ['def a', '=begin', 'end', '=end', 'end']
    comments = Rubur::Models::RegionScanner.for(language).scan(lines)
    found = described_class.new(highlighter).scan(lines, comments)
    expect(found.keys).to eq([4])
  end
end
