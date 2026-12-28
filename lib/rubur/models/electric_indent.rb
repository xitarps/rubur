# frozen_string_literal: true

module Rubur
  module Models
    # Pulls a closing word or bracket (`end`, `else`, `}`...) back to the
    # indentation of the line that opened its block, as soon as it is typed.
    #
    # The opener is the nearest line above that is indented less than the line
    # being typed. Nothing is done when the previous line is indented deeper than
    # this one: the person has already placed the line by hand.
    class ElectricIndent
      LOOKBACK = 5000
      INDENT = /\A[ \t]*/

      def initialize(language) = @language = language

      # The indentation the line should get, or nil to leave it alone. +prefix+ is
      # the line up to the cursor and +previous+ the lines above, nearest first.
      def indent_for(prefix, previous)
        return unless @language.dedent_on&.match?(prefix)

        current = prefix[INDENT]
        opener = opener_indent(current, previous)
        opener if opener && opener.length < current.length
      end

      private

      def opener_indent(current, previous)
        deeper = nil
        previous.take(LOOKBACK).each do |line|
          next if line.strip.empty?

          indent = line[INDENT]
          deeper = indent.length > current.length if deeper.nil?
          return nil if deeper

          return indent if indent.length < current.length
        end
        nil
      end
    end
  end
end
