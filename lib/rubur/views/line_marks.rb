# frozen_string_literal: true

module Rubur
  module Views
    # The current line and the search matches, shown with tags of the buffer (needs
    # @buffer, @tags and @document).
    module LineMarks
      def mark_current_line
        remove_tag(:current_line)
        line = @document.cursor_line
        @buffer.apply_tag(@tags[:current_line], line_start(line), line_after(line))
      end

      def highlight_matches(matches, current = nil)
        clear_matches
        matches.each_with_index do |(from, to), index|
          name = index == current ? :current_match : :match
          @buffer.apply_tag(@tags[name], at(from), at(to))
        end
      end

      def clear_matches
        remove_tag(:match)
        remove_tag(:current_match)
      end

      private

      def at(offset) = @buffer.get_iter_at_offset(offset)
      def line_start(line) = @buffer.get_iter_at_line(line)

      def line_after(line)
        line + 1 < @buffer.line_count ? line_start(line + 1) : @buffer.end_iter
      end

      def remove_tag(name)
        @buffer.remove_tag(@tags[name], @buffer.start_iter, @buffer.end_iter)
      end
    end
  end
end
