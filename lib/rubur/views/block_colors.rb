# frozen_string_literal: true

module Rubur
  module Views
    # Colours `end`, `else`, `rescue`... (and closing braces in C-like
    # languages) like the keyword that opened their block. The whole document is
    # rescanned in the background after edits (see SyntaxPainter), which repaints
    # the lines whose colours changed.
    class BlockColors
      GROUP = %i[keyword keyword_def keyword_flow].freeze
      SCANNERS = { 'ruby' => Models::BlockScanner, 'elixir' => Models::DoEndScanner,
                   'braces' => Models::BraceScanner }.freeze

      def initialize(document)
        @document = document
        @map = {}
      end

      # Spans of a line with the block keywords (and braces) recoloured.
      def merge(line, spans)
        found = @map.fetch(line, []).to_h { |from, to, style| [from, [to, style]] }
        return spans if found.empty?

        merged = spans.map { |from, to, style| [from, to, restyle(found, from, style)] }
        merged + found.reject { |from, _| spans.any? { |span| span[0] == from } }
                      .map { |from, (to, style)| [from, to, style] }
      end

      # Rescans the document; returns the lines whose keyword colours changed.
      def rescan(comments, pause = nil)
        language = @document.language
        kind = SCANNERS[language.blocks]
        before = @map
        @map = kind ? scanner(language, kind).scan(lines, comments, pause) : {}
        Models::LineDiff.between(before, @map)
      end

      private

      def restyle(found, from, style)
        GROUP.include?(style) && found.key?(from) ? found[from].last : style
      end

      def lines = @document.text.lines(chomp: true)

      def scanner(language, kind)
        @scanner = nil unless @language.equal?(language)
        @language = language
        @scanner ||= kind.new(Models::Highlighter.new(language))
      end
    end
  end
end
