# frozen_string_literal: true

module Rubur
  module Models
    # What the project search looks for: a plain term (taken literally) or a
    # regular expression, with or without case. Only text within a line is
    # matched, and empty matches do not count. A pattern that takes too long on a
    # text raises Regexp::TimeoutError, and an invalid one raises RegexpError.
    class TermPattern
      TIMEOUT = 0.5
      REFERENCE = /\\(?:(\d)|k<(\w+)>|(&)|(\\))/

      def initialize(term, case_sensitive: false, regex: false)
        @regex = regex
        source = regex ? term : Regexp.escape(term)
        flags = case_sensitive ? 0 : Regexp::IGNORECASE
        @pattern = Regexp.new(source, flags, timeout: TIMEOUT)
      end

      # The first non-empty MatchData in +text+, or nil.
      def first(text) = each_match(text).first

      # [text with every match replaced, how many there were]. In regex mode the
      # replacement may use \1, \k<name>, \& and \\ ; otherwise it is literal.
      def replace(text, replacement)
        out = +''
        from = 0
        count = 0
        each_match(text) do |match|
          out << text[from...match.begin(0)] << expand(match, replacement)
          from = match.end(0)
          count += 1
        end
        [out << text[from..], count]
      end

      private

      def each_match(text)
        return enum_for(:each_match, text) unless block_given?

        at = 0
        while at <= text.length && (match = @pattern.match(text, at))
          yield match unless match[0].empty?
          at = match.end(0) + (match[0].empty? ? 1 : 0)
        end
      end

      def expand(match, replacement)
        return replacement unless @regex

        replacement.gsub(REFERENCE) do
          number, name, whole, slash = Regexp.last_match.captures
          reference(match, number, name, whole, slash)
        end
      end

      def reference(match, number, name, whole, slash)
        return slash && '\\' if slash
        return match[0] if whole

        match[number ? number.to_i : name].to_s
      rescue IndexError
        ''
      end
    end
  end
end
