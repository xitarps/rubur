# frozen_string_literal: true

module Rubur
  module Models
    # Comments or uncomments a block of lines with a line-comment prefix.
    class CommentToggle
      def initialize(prefix)
        @prefix = prefix
      end

      def apply(lines)
        code = lines.reject { |line| line.strip.empty? }
        return lines if code.empty?

        code.all? { |line| commented?(line) } ? uncomment(lines) : comment(lines, code)
      end

      private

      def commented?(line) = line.lstrip.start_with?(@prefix)

      def uncomment(lines)
        pattern = /\A(\s*)#{Regexp.escape(@prefix)} ?/
        lines.map { |line| line.sub(pattern, '\1') }
      end

      def comment(lines, code)
        column = code.map { |line| line[/\A\s*/].length }.min
        lines.map do |line|
          next line if line.strip.empty?

          "#{line[0, column]}#{@prefix} #{line[column..]}"
        end
      end
    end
  end
end
