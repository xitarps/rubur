# frozen_string_literal: true

module Rubur
  module Views
    # Where the spaces and tabs of a line are, worked out by arithmetic instead of
    # asking GTK about every character: in a monospaced font a character at
    # visual column N starts at N times the width of one. That is only true when
    # lines are not wrapped, the font is monospaced and the line has no wide
    # (CJK, emoji) characters; otherwise WhitespaceExact is used.
    class WhitespaceGrid
      WIDE = Regexp.union(
        [0x1100..0x115F, 0x2E80..0xA4CF, 0xAC00..0xD7A3, 0xF900..0xFAFF,
         0xFE30..0xFE6F, 0xFF00..0xFF60, 0x1F300..0x1FAFF].map do |range|
          Regexp.new("[\\u{#{range.first.to_s(16)}}-\\u{#{range.last.to_s(16)}}]")
        end
      )

      def initialize(view, tab_width)
        @view = view
        @tab_width = tab_width
        @cell = cell_width
        @origin_x, @origin_y = window_origin
        @line_height = nil
      end

      # True when the arithmetic is exact for this view.
      def usable?
        @cell.positive? && @view.wrap_mode == :none
      end

      def usable_for?(text) = !text.match?(WIDE)

      # Yields a WhitespaceMark for each space and tab of the line.
      def each_mark(line, text)
        top, height = line_box(line)
        column = 0
        text.each_char do |char|
          span = char == "\t" ? @tab_width - (column % @tab_width) : 1
          if WhitespaceMark::CHARS.include?(char)
            yield WhitespaceMark.new(char, @origin_x + (column * @cell),
                                     @origin_y + top, span * @cell, height)
          end
          column += span
        end
      end

      private

      # Lines are as tall as each other, so only the first one is asked about.
      def line_box(line)
        unless @line_height
          @first_line = line
          @top0, @line_height = @view.get_line_yrange(@view.buffer.get_iter_at_line(line))
        end
        [@top0 + ((line - @first_line) * @line_height), @line_height]
      end

      # Width of one character if the font is monospaced, else 0.
      def cell_width
        narrow = pixels('iiiiiiiiii')
        narrow == pixels('MMMMMMMMMM') ? narrow / 10.0 : 0
      end

      def pixels(text)
        @view.create_pango_layout(text).get_size.first.to_f / Pango::SCALE
      end

      def window_origin
        x, y = @view.buffer_to_window_coords(:text, @view.left_margin, 0)
        [x + @view.border_window_size(:left), y + @view.border_window_size(:top)]
      end
    end
  end
end
