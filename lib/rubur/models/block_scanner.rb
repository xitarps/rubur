# frozen_string_literal: true

module Rubur
  module Models
    # Pairs Ruby block openers (class, def, if, do...) with the keywords that
    # continue or close them (else, rescue, end...). #scan returns, per line,
    # [from, to, style] spans whose style is the style of the opener, so that
    # `end` can be drawn in the colour of the keyword that opened its block.
    class BlockScanner
      CANDIDATE = /\b(?:class|module|def|begin|case|do|while|until|for|if|unless|
                       end|else|elsif|when|rescue|ensure)\b/x
      WORDS = %w[class module def begin case do while until for if unless end
                 else elsif when rescue ensure].freeze
      CONDITIONALS = %w[if unless while until].freeze
      LOOPS = %w[while until for].freeze
      MIDDLES = %w[else elsif when rescue ensure].freeze
      STATEMENT_START = /(?:\A|[=(\[,;|&!])\s*\z/
      ENDLESS_DEF = /\bdef\s+[\w.]+[?!=]?(?:\([^)]*\))?\s*=(?![=~>])/

      def initialize(highlighter)
        @highlighter = highlighter
      end

      # lines: Array of String. Returns { line_index => [[from, to, style]] }.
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
        @loop_pending = false
        @endless = text.match?(ENDLESS_DEF)
        @highlighter.spans(text, @comments[line]).each do |from, to, style|
          next if %i[comment string].include?(style)
          next unless WORDS.include?(text[from...to]) && keyword?(text, from, to)

          handle(text, line, from, to, style)
        end
      end

      # `x.end` and `if:` are method and hash key names, not keywords.
      def keyword?(text, from, to)
        text[from - 1] != '.' && !(text[to] == ':' && text[to + 1] != ':')
      end

      def handle(text, line, from, to, style)
        word = text[from...to]
        statement = text[0...from].match?(STATEMENT_START)
        if word == 'end' then record(line, from, to, @stack.pop || :keyword)
        elsif MIDDLES.include?(word) then middle(line, from, to, statement)
        else opener(word, style, statement)
        end
      end

      def middle(line, from, to, statement)
        record(line, from, to, @stack.last) if statement && @stack.any?
      end

      def opener(word, style, statement)
        return @loop_pending = false if word == 'do' && @loop_pending
        return if word == 'def' && @endless
        return if CONDITIONALS.include?(word) && !statement

        @loop_pending = LOOPS.include?(word)
        @stack.push(style)
      end

      def record(line, from, to, style) = @found[line] << [from, to, style]
    end
  end
end
