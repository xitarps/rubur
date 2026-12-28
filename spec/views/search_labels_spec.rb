# frozen_string_literal: true

RSpec.describe Rubur::Views::SearchLabels do
  let(:match_class) { Rubur::Models::ProjectSearch::Match }

  it 'shows the path from the searched folder with an icon' do
    file = match_class.new(:file, '/p/lib/a.rb')
    folder = match_class.new(:folder, '/p/lib')
    expect([described_class.name(file, '/p'), described_class.name(folder, '/p')])
      .to eq(['📄 lib/a.rb', '📁 lib'])
  end

  it 'puts the term in bold inside the line, whatever the indentation' do
    match = match_class.new(:line, '/p/a.rb', 2, 6, '# a widget here', 2, 6)
    expect(described_class.line(match))
      .to eq("<span alpha='60%'>2</span>  # a <b>widget</b> here")
  end

  it 'escapes markup in file names and text' do
    match = match_class.new(:line, '/p/a.rb', 1, 0, '<b> & "x"', 0, 3)
    expect(described_class.line(match))
      .to include('<b>&lt;b&gt;</b> &amp; &quot;x&quot;')
  end
end
