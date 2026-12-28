# frozen_string_literal: true

RSpec.describe Rubur::Models::ProjectSearch do
  let(:root) { Dir.mktmpdir }

  before do
    FileUtils.mkdir_p(File.join(root, 'lib', 'Widget'))
    FileUtils.mkdir_p(File.join(root, 'node_modules', 'dep'))
    File.write(File.join(root, 'lib', 'widget.rb'),
               "class Widget\n  # a widget here\nend\n")
    File.write(File.join(root, 'lib', 'Widget', 'notes.txt'), "nothing\n")
    File.write(File.join(root, 'node_modules', 'dep', 'x.js'), "widget\n")
    File.binwrite(File.join(root, 'image.bin'), "widget\0\1\2")
    File.write(File.join(root, 'main.rb'), "puts 'WIDGET'\n")
  end

  after { FileUtils.rm_rf(root) }

  def run(term, **)
    search = described_class.new(root, term, **)
    results = []
    results.concat(search.next_batch(5)) until search.done?
    results
  end

  def rel(match) = match.path.delete_prefix("#{root}/")

  it 'finds names of folders and files and the text inside files' do
    kinds = run('widget').map { |match| [match.kind, rel(match)] }
    expect(kinds).to include([:folder, 'lib/Widget'], [:file, 'lib/widget.rb'],
                             [:line, 'lib/widget.rb'], [:line, 'main.rb'])
  end

  it 'gives the line number, the column and the text of a match' do
    match = run('widget', case_sensitive: true).find { |m| m.kind == :line }
    expect([rel(match), match.line, match.column, match.text, match.indent])
      .to eq(['lib/widget.rb', 2, 6, '# a widget here', 2])
  end

  it 'ignores case unless asked not to' do
    expect(run('WIDGET').count { |m| m.kind == :line }).to eq(3)
    expect(run('WIDGET', case_sensitive: true).map { |m| [m.kind, rel(m)] })
      .to eq([[:line, 'main.rb']])
  end

  it 'skips ignored folders and binary files' do
    paths = run('widget').map { |match| rel(match) }
    expect(paths).not_to include('node_modules/dep/x.js', 'image.bin')
  end

  it 'reads a regular expression and reports how much of the line matched' do
    match = run('wid\\w+', regex: true).find { |m| m.kind == :line && m.line == 2 }
    expect([match.column, match.span]).to eq([6, 6])
  end

  it 'stops when the pattern is too slow' do
    File.write(File.join(root, 'slow.txt'), "#{'a' * 40}!\n")
    search = described_class.new(root, '(a*)*\\1$', regex: true)
    search.next_batch(50) until search.done?
    expect(search.timed_out).to be(true)
  end

  it 'refuses an invalid regular expression' do
    expect { described_class.new(root, '(oops', regex: true) }.to raise_error(RegexpError)
  end

  it 'finds a part of a word' do
    expect(run('idg').map(&:kind)).to include(:line)
  end

  it 'stops at the limit and says it was cut' do
    stub_const("#{described_class}::LIMIT", 2)
    search = described_class.new(root, 'widget')
    found = []
    found.concat(search.next_batch(1)) until search.done?
    expect([found.size, search.truncated?]).to eq([2, true])
  end

  it 'finds nothing for a term that is not there' do
    expect(run('zzzz-not-here')).to eq([])
  end
end
