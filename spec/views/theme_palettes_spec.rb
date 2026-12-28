# frozen_string_literal: true

RSpec.describe Rubur::Views::ThemePalettes do
  let(:keys) { Rubur::Models::ThemeCatalog::KEYS }

  it 'has a palette and a label for every theme in the preferences' do
    names = Rubur::Models::Preferences.themes
    expect(described_class.all.keys).to match_array(names)
    expect(described_class.labels.keys).to match_array(names)
  end

  it 'defines every colour in every palette' do
    described_class.all.each do |name, (palette, _dark)|
      expect(palette.keys).to match_array(keys), "#{name} palette differs"
    end
  end

  it 'builds CSS for every theme' do
    described_class.all.each_key do |name|
      theme = Rubur::Views::Theme.named(name)
      expect(theme.css(11)).to include(theme.color(:background))
    end
  end

  it 'has readable status bar text on every accent colour' do
    described_class.all.each do |name, (palette, _dark)|
      accent = palette[:accent].delete('#').scan(/../).map { |c| c.to_i(16) }
      text = palette[:accent_fg].delete('#').scan(/../).map { |c| c.to_i(16) }
      expect((accent.sum - text.sum).abs).to be > 200, "#{name}: low contrast"
    end
  end
end
