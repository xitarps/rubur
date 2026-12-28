# frozen_string_literal: true

module Rubur
  module Views
    # Where the spaces and tabs of a line are, asked of GTK character by character:
    # exact for any font, wrapping and character width, but slow.
    class WhitespaceExact
      def initialize(view)
        @view = view
      end

      # Yields a WhitespaceMark for each space and tab of the line.
      def each_mark(line, text)
        text.each_char.with_index do |char, column|
          yield WhitespaceMark.new(char, *char_box(line, column)) if mark?(char)
        end
      end

      private

      def mark?(char) = WhitespaceMark::CHARS.include?(char)

      # Position and size of a character in widget coordinates; a tab is as
      # wide as the distance to the character that follows it.
      def char_box(line, column)
        rect = location(line, column)
        following = location(line, column + 1)
        width = following.y == rect.y ? following.x - rect.x : rect.width
        x, y = @view.buffer_to_window_coords(:text, rect.x, rect.y)
        [x + @view.border_window_size(:left), y + @view.border_window_size(:top),
         width, rect.height]
      end

      def location(line, column)
        @view.get_iter_location(@view.buffer.get_iter_at_line_offset(line, column))
      end
    end
  end
end
