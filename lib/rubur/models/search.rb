# frozen_string_literal: true

module Rubur
  module Models
    # Finds a query in a text. Offsets are character offsets, like GTK's.
    class Search
      LIMIT = 5000

      attr_reader :error

      def initialize(text, query, case_sensitive: false, regex: false)
        @text = text
        @pattern = build_pattern(query, case_sensitive, regex)
      end

      # Array of [start, stop] pairs (empty when the query is invalid).
      def matches
        @matches ||= @pattern ? scan : []
      end

      # The first match starting at or after offset (wraps around).
      def next_from(offset)
        matches.find { |start, _| start >= offset } || matches.first
      end

      # The last match starting before offset (wraps around).
      def previous_before(offset)
        matches.reverse.find { |start, _| start < offset } || matches.last
      end

      def replace_all(replacement)
        @pattern ? @text.gsub(@pattern) { replacement } : @text
      end

      private

      def build_pattern(query, case_sensitive, regex)
        return if query.empty?

        source = regex ? query : Regexp.escape(query)
        Regexp.new(source, case_sensitive ? nil : Regexp::IGNORECASE)
      rescue RegexpError => e
        @error = e.message
        nil
      end

      def scan
        @text.to_enum(:scan, @pattern).filter_map do
          match = Regexp.last_match
          [match.begin(0), match.end(0)] if match.end(0) > match.begin(0)
        end.first(LIMIT)
      end
    end
  end
end
