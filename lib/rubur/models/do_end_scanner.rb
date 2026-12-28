# frozen_string_literal: true

module Rubur
  module Models
    # Pairs Elixir `do` / `fn` with the `end` that closes them. An `end` gets
    # the style of its opener: definitions (`def ... do`, `defmodule ... do`)
    # use the definition colour, everything else the control-flow colour.
    # #scan returns { line_index => [[from, to, style]] }.
    class DoEndScanner
      CANDIDATE = /\b(?:do|fn|end|else|rescue|catch|after)\b/
      MIDDLES = %w[else rescue catch after].freeze
      WORDS = (%w[do fn end] + MIDDLES).freeze
      STATEMENT_START = /(?:\A|[;(])\s*\z/

      def initialize(highlighter)
        @highlighter = highlighter
      end

      def scan(lines, comments = {}, pause = nil)
        @comments = comments
        @stack = []
        @found = Hash.new { |hash, line| hash[line] = [] }
        lines.each_with_index do |text, line|
          pause&.call
          scan_line(text, line) if text.match?(CANDIDATE)
        end
        @found
      end

      private

      def scan_line(text, line)
        spans = @highlighter.spans(text, @comments[line])
        @line_style = line_style(spans)
        spans.each do |from, to, style|
          next if %i[comment string].include?(style)
          next unless WORDS.include?(text[from...to]) && keyword?(text, from, to)

          handle(text, line, [from, to], style)
        end
      end

      def line_style(spans)
        spans.any? { |*, style| style == :keyword_def } ? :keyword_def : :keyword_flow
      end

      # `do:` and `else:` are keyword-list keys, `x.end` a function call.
      def keyword?(text, from, to)
        text[from - 1] != '.' && !(text[to] == ':' && text[to + 1] != ':')
      end

      def handle(text, line, (from, to), style)
        case text[from...to]
        when 'do' then @stack.push(@line_style)
        when 'fn' then @stack.push(style)
        when 'end' then record(line, from, to, @stack.pop || :keyword)
        else middle(text, line, from, to)
        end
      end

      def middle(text, line, from, to)
        return unless text[0...from].match?(STATEMENT_START) && @stack.any?

        record(line, from, to, @stack.last)
      end

      def record(line, from, to, style) = @found[line] << [from, to, style]
    end
  end
end
