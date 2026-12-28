# frozen_string_literal: true

RSpec.describe Rubur::Models::DoEndScanner do
  def scan(source)
    language = Rubur::Models::Language.for_path('a.ex')
    scanner = described_class.new(Rubur::Models::Highlighter.new(language))
    scanner.scan(source.lines(chomp: true)).values.flatten(1).map(&:last)
  end

  it 'is selected for Elixir files' do
    expect(Rubur::Models::Language.for_path('lib/a.ex').blocks).to eq('elixir')
    expect(Rubur::Models::Language.for_path('a.exs').name).to eq('Elixir')
  end

  it 'gives end the colour of defmodule/def (definition) or flow openers' do
    source = "defmodule A do\n  def f(x) do\n    if x do\n      1\n    end\n  end\nend\n"
    expect(scan(source)).to eq(%i[keyword_flow keyword_def keyword_def])
  end

  it 'handles fn blocks, else and keyword-list do:' do
    source = <<~ELIXIR
      def g do
        list |> Enum.map(fn x ->
          x
        end)
        if a, do: 1, else: 2
        if b do
          1
        else
          2
        end
      end
    ELIXIR
    expect(scan(source)).to eq(%i[keyword_def keyword_flow keyword_flow keyword_def])
  end
end
