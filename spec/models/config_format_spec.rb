# frozen_string_literal: true

RSpec.describe Rubur::Models::ConfigFormat do
  it 'writes a commented, grouped file that reads back the same' do
    values = { theme: 'ruby', font_size: 12, word_wrap: true, zoom: 125,
               terminal_size: nil }
    text = described_class.dump(values)
    expect(text).to include('# Look', 'theme: ruby', '# Zoom (percent)')
    expect(described_class.parse(text)).to include(
      'theme' => 'ruby', 'font_size' => 12, 'word_wrap' => true, 'zoom' => 125
    )
  end

  it 'reads an empty file as no settings' do
    expect(described_class.parse('')).to eq({})
    expect(described_class.parse("# only a comment\n")).to eq({})
  end

  it 'refuses text that is not a list of settings' do
    expect { described_class.parse('- just a list') }
      .to raise_error(described_class::Invalid)
    expect { described_class.parse("theme: [unclosed\n") }
      .to raise_error(described_class::Invalid)
  end

  it 'does not build arbitrary objects from the file' do
    expect { described_class.parse("a: !ruby/object:Object {}\n") }
      .to raise_error(described_class::Invalid)
  end
end
