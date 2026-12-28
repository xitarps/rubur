# frozen_string_literal: true

module Rubur
  module Models
    # Pairs `{` with `}` for C-like languages. A closing brace gets the style of
    # the keyword that opened the block (function, if, for...), so that it is
    # drawn like `end` is in Ruby. Object literals get no colour at all.
    # #scan returns { line_index => [[from, to, style]] }.
    class BraceScanner
      BLOCK_WORDS = %w[function class if else for while do switch try catch finally
                       with struct enum union interface trait impl namespace func fn
                       mod loop match test].freeze
      LITERAL_CONTEXT = /(?:[=(\[,:?&|!]|\breturn|\bcase|\byield)\z/
      KEYWORD_STYLES = %i[keyword_def keyword_flow].freeze
      HIDDEN_STYLES = %i[string comment].freeze

      def initialize(highlighter)
        @highlighter = highlighter
      end

      def scan(lines, comments = {}, pause = nil)
        @comments = comments
        @stack = []
        @found = Hash.new { |hash, line| hash[line] = [] }
        lines.each_with_index do |text, line|
          pause&.call
          scan_line(text, line) if text.match?(/[{}]/)
        end
        @found
      end

      private

      def scan_line(text, line)
        @spans = @highlighter.spans(text, @comments[line])
        @text = text
        text.each_char.with_index do |char, column|
          next unless brace?(char, column)

          char == '{' ? push_opener(column) : close(line, column)
        end
      end

      # A brace outside strings and comments.
      def brace?(char, column)
        return false unless %w[{ }].include?(char)

        @spans.none? do |from, to, style|
          HIDDEN_STYLES.include?(style) && (from...to).cover?(column)
        end
      end

      def push_opener(column)
        @stack.push(opener_style(@text[0...column].rstrip))
      end

      def close(line, column)
        style = @stack.pop
        @found[line] << [column, column + 1, style] if style
      end

      def opener_style(before)
        return :keyword_def if before.end_with?('=>', '->')
        return if before.match?(LITERAL_CONTEXT)

        keyword_style || (:keyword_def if before.end_with?(')'))
      end

      def keyword_style
        found = @spans.find do |from, to, style|
          KEYWORD_STYLES.include?(style) && BLOCK_WORDS.include?(@text[from...to])
        end
        found&.last
      end
    end
  end
end
