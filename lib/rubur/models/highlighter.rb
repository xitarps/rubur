# frozen_string_literal: true

module Rubur
  module Models
    # Turns one line of source into [start, stop, style] spans (char offsets).
    # Tokenising is per line, so constructs spanning lines are not tracked.
    class Highlighter
      NUMBER = /(?<number>\b0[xX][\h_]+\b|\b\d[\d_]*(?:\.\d+)?\b)/
      WORD = /(?<word>[@$]{0,2}[[:alpha:]_][[:word:]]*[?!]?)/
      SYMBOL = /(?<symbol>(?<!:):[[:alpha:]_][[:word:]]*[?!]?)/

      def initialize(language)
        @language = language
        @token = build_token
      end

      # entry: optional RegionScanner::Entry when part of the line belongs to a
      # construct spanning several lines; the rest is tokenised as usual.
      def spans(line, entry = nil)
        return plain_spans(line) unless entry

        (entry.ranges + gap_spans(line, entry.ranges)).sort_by(&:first)
      end

      private

      def plain_spans(line)
        line.to_enum(:scan, @token).filter_map { span_for(Regexp.last_match, line) }
      end

      # Tokenises each stretch of the line not covered by the entry's ranges.
      def gap_spans(line, ranges)
        position = 0
        gaps = ranges.sort_by(&:first).map do |from, to, _|
          gap = [position, from]
          position = to
          gap
        end
        (gaps << [position, line.length]).flat_map do |from, to|
          tokens_between(line, from, to)
        end
      end

      def tokens_between(line, from, to)
        return [] if to <= from

        plain_spans(line[from...to]).map { |a, b, style| [a + from, b + from, style] }
      end

      def build_token
        parts = [comment_part, block_part, string_part, symbol_part, NUMBER, WORD]
        Regexp.union(parts.compact)
      end

      def comment_part
        prefix = @language.comment
        prefix && /(?<comment>#{Regexp.escape(prefix)}.*)/
      end

      def block_part
        @language.block_comment ? %r{(?<block>/\*.*?(?:\*/|\z))} : nil
      end

      def string_part
        quotes = @language.quotes.map { |quote| string_pattern(Regexp.escape(quote)) }
        /(?<string>#{quotes.join('|')})/
      end

      def string_pattern(quote) = "#{quote}(?:\\\\.|(?!#{quote})[^\\\\])*#{quote}?"

      def symbol_part = @language.symbols ? SYMBOL : nil

      def span_for(match, line)
        style = style_for(match, line)
        [match.begin(0), match.end(0), style] if style
      end

      def style_for(match, line)
        kind = match.names.find { |name| match[name] }
        return :comment if kind == 'block'
        return word_style(match[0], line[match.end(0)]) if kind == 'word'

        kind.to_sym
      end

      def word_style(word, next_char)
        return @language.keyword_style(word) if @language.keyword?(word)
        return :variable if word.start_with?('@', '$')
        return :constant if word.match?(/\A[A-Z]/)

        :function if next_char == '('
      end
    end
  end
end
