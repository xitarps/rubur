# frozen_string_literal: true

module Rubur
  module Models
    # Which lines of a document already have their colours (lines are counted from
    # 0). Colours stay with the text, so when lines are added or removed the
    # numbers of the lines below must move with them.
    class PaintedLines
      attr_reader :lines

      def initialize
        @lines = Set.new
      end

      def include?(line) = @lines.include?(line)
      def add(line) = @lines << line
      def clear = @lines.clear

      # Lines first..last got new text and are not painted any more.
      def forget(first, last) = @lines.subtract(first..last)

      # The runs [first, last] of lines from..to that are not painted.
      def unpainted_runs(from, to)
        (from..to).reject { |line| include?(line) }
                  .slice_when { |a, b| b != a + 1 }.map { |run| [run.first, run.last] }
      end

      # +delta+ lines were added (positive) or removed (negative) after line +first+.
      def shift(first, delta)
        gone_to = first + [-delta, 0].max
        @lines = @lines.filter_map { |line| moved(line, first, gone_to, delta) }.to_set
      end

      private

      def moved(line, first, gone_to, delta)
        return line if line <= first

        line + delta if line > gone_to
      end
    end

    # The lines that differ between two hashes keyed by line number.
    module LineDiff
      def self.between(before, after)
        (before.keys | after.keys).reject do |line|
          before.fetch(line, nil) == after.fetch(line, nil)
        end
      end
    end
  end
end
