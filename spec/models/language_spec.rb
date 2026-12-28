# frozen_string_literal: true

RSpec.describe Rubur::Models::Language do
  it 'detects languages by extension and file name' do
    expect(described_class.for_path('/a/b.rb').name).to eq('Ruby')
    expect(described_class.for_path('Gemfile').name).to eq('Ruby')
    expect(described_class.for_path('x.py').name).to eq('Python')
    expect(described_class.for_path('lib.rs').name).to eq('Rust')
    expect(described_class.for_path('main.zig').name).to eq('Zig')
    expect(described_class.for_path('lib/a.ex').name).to eq('Elixir')
  end

  it 'falls back to plain text' do
    expect(described_class.for_path('notes.txt').name).to eq('Plain Text')
    expect(described_class.for_path(nil).name).to eq('Plain Text')
  end

  it 'loads keywords, comments and indentation rules from the catalog' do
    ruby = described_class.for_path('a.rb')
    expect(ruby).to be_keyword('def')
    expect([ruby.comment, ruby.indent]).to eq(['#', '  '])
    expect(described_class.for_path('a.go').indent).to eq("\t")
  end

  it 'shares settings through YAML anchors' do
    expect(described_class.for_path('a.java').comment).to eq('//')
  end
end
