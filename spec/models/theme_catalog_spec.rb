# frozen_string_literal: true

RSpec.describe Rubur::Models::ThemeCatalog do
  let(:dir) { Dir.mktmpdir }
  let(:path) { File.join(dir, 'themes.yaml') }
  let(:built_in_names) { described_class.load(File.join(dir, 'none.yaml')).names }

  after { FileUtils.rm_rf(dir) }

  it 'offers the built-in themes when there is no user file' do
    expect(built_in_names.first(3)).to eq(%w[dark light ruby])
  end

  it 'adds a theme that starts from another and changes some colours' do
    File.write(path, <<~YAML)
      night:
        label: Night
        extends: dark
        colors:
          background: "#000000"
    YAML
    catalog = described_class.load(path)
    night = catalog.fetch('night')
    expect([night.label, night.colors[:background], night.colors[:foreground]])
      .to eq(['Night', '#000000', catalog.fetch('dark').colors[:foreground]])
    expect(catalog.names.last).to eq('night')
  end

  it 'lets the user change a built-in theme' do
    File.write(path, "dark:\n  colors:\n    keyword: \"#ff0000\"\n")
    catalog = described_class.load(path)
    expect(catalog.fetch('dark').colors[:keyword]).to eq('#ff0000')
    expect(catalog.names).to eq(built_in_names)
  end

  it 'ignores colours that are not #rrggbb and unknown colour names' do
    File.write(path, "bad:\n  colors:\n    background: red\n    made_up: \"#123456\"\n")
    expect(described_class.load(path).fetch('bad').colors[:background])
      .to eq(described_class.load(path).fetch('dark').colors[:background])
  end

  it 'skips entries with odd names and keeps going on a broken file' do
    File.write(path, "\"a b; c\":\n  label: x\n")
    expect(described_class.load(path).names).to eq(built_in_names)
    File.write(path, "dark: [unclosed\n")
    catalog = described_class.load(path)
    expect([catalog.names, catalog.error]).to match([built_in_names, a_kind_of(String)])
  end

  it 'writes the built-in themes for the user to edit, once' do
    described_class.ensure_user_file(path)
    text = File.read(path)
    expect(text).to include('Rubur colour themes', "\ndark:\n")
    File.write(path, "mine: {}\n")
    described_class.ensure_user_file(path)
    expect(File.read(path)).to eq("mine: {}\n")
  end
end
