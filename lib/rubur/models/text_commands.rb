# frozen_string_literal: true

module Rubur
  module Models
    # Editor commands mixed into Document (needs @buffer, @language and the
    # selection/offset helpers). Each command is one undo step.
    module TextCommands
      TAB = "\t"

      def insert_text(text)
        compound(:insert) do
          @buffer.delete_selection(true, true)
          @buffer.insert_at_cursor(text, -1)
        end
      end

      # Enter key: keeps the indentation and opens a level after `{`, `do`...
      def insert_newline
        before = line_prefix
        extra = @language.indent_after&.match?(before) ? @language.indent : ''
        insert_text("\n#{before[/\A[ \t]*/]}#{extra}")
      end

      def duplicate_line
        first, last = selected_lines
        copy = text_between(line_start(first), line_end(last))
        cursor = cursor_offset
        compound { insert_at(line_end(last), "\n#{copy}") }
        @buffer.place_cursor(iter_at(cursor + copy.length + 1))
      end

      def delete_line
        first, last = selected_lines
        from, to = line_bounds(first, last)
        compound { replace_range(from, to, '') }
      end

      def toggle_comment
        prefix = @language.comment
        return unless prefix

        rewrite_lines { |lines| CommentToggle.new(prefix).apply(lines) }
      end

      def indent_lines(unit = @language.indent)
        rewrite_lines { |lines| lines.map { |l| l.empty? ? l : unit + l } }
      end

      def unindent_lines
        pattern = /\A(?:\t| {1,#{@language.indent.length}})/
        rewrite_lines { |lines| lines.map { |line| line.sub(pattern, '') } }
      end

      # Tab key: inserts a real tab character, or one at the start of every
      # selected line when the selection spans several lines.
      def insert_tab
        first, last = selected_lines
        return indent_lines(TAB) if last > first

        insert_text(TAB)
      end

      def replace_range(from, to, text)
        @buffer.delete(iter_at(from), iter_at(to))
        insert_at(from, text)
      end

      def replace_all_text(new_text)
        cursor = cursor_offset
        compound(:replace) { replace_range(0, @buffer.char_count, new_text) }
        @buffer.place_cursor(iter_at(cursor.clamp(0, @buffer.char_count)))
      end

      # Selects +length+ characters of line +line+ (counted from 1) from +column+.
      def select_match(line, column, length)
        from = @buffer.get_iter_at_line((line - 1).clamp(0, line_count - 1))
        from.forward_chars(column)
        to = from.copy
        to.forward_chars(length)
        @buffer.select_range(to, from)
      end

      private

      def insert_at(offset, text) = @buffer.insert(iter_at(offset), text, -1)

      def line_prefix
        text_between(line_start(cursor_line), cursor_offset)
      end

      def line_start(line) = @buffer.get_iter_at_line(line).offset

      def line_end(line)
        iter = @buffer.get_iter_at_line(line)
        # On an empty line the iterator already is at the end: moving again
        # would jump to the end of the next line.
        iter.forward_to_line_end unless iter.ends_line
        iter.offset
      end

      def line_bounds(first, last)
        return [line_start(first), line_start(last + 1)] if last + 1 < line_count
        return [line_start(first), line_end(last)] if first.zero?

        [line_end(first - 1), line_end(last)]
      end

      # Lines touched by the selection (or the cursor line).
      def selected_lines
        range = selection || [cursor_offset, cursor_offset]
        first, last = range.map { |offset| iter_at(offset).line }
        last -= 1 if last > first && iter_at(range.last).line_offset.zero?
        [first, last]
      end

      # Replaces the selected lines with the block's result, as one step.
      def rewrite_lines
        first, last = selected_lines
        from = line_start(first)
        to = line_end(last)
        updated = yield(text_between(from, to).split("\n", -1)).join("\n")
        compound { replace_range(from, to, updated) }
        select_range(from, from + updated.length)
      end
    end
  end
end
