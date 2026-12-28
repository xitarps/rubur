# frozen_string_literal: true

module Rubur
  module Views
    # Applies the highlighter's spans to a buffer as colour tags. Only the lines
    # on screen (and a few around them) are painted, as they come into view, so
    # opening or scrolling a huge file costs nothing. What depends on the rest of
    # the document (comments and strings spanning lines, block keyword colours)
    # is worked out in the background after edits, and the lines it changes are
    # repainted.
    class SyntaxPainter
      MARGIN = 40
      # An edit touching more lines than this (a paste, an undo) is not painted at
      # once: the lines on screen are, the others when they scroll into view.
      BULK = 300
      EDIT_DELAY_MS = 150

      # +visible+ tells the first and last line on screen.
      def initialize(document, tags, visible:)
        @document = document
        @buffer = document.buffer
        @tags = tags
        @visible = visible
        @painted = Models::PaintedLines.new
        @scan = SyntaxScan.new(document, @painted) { |line| paint(line, line) }
        @line_count = @buffer.line_count
      end

      # Forgets what was painted and starts again (a file was just opened or saved).
      def paint_all
        @painted.clear
        @line_count = @buffer.line_count
        paint_visible
        @scan.schedule(0)
      end

      # Paints the lines in view that are not painted yet.
      def paint_visible
        first, last = @visible.call
        from = [first - MARGIN, 0].max
        to = [last + MARGIN, @buffer.line_count - 1].min
        @painted.unpainted_runs(from, to).each { |run| paint(*run) }
      end

      # After an edit: paint the touched lines now; the rest follows in the
      # background.
      def repaint(first, last)
        shift_painted(first)
        paint_edit(first, last)
        @scan.schedule(EDIT_DELAY_MS)
      end

      private

      def paint_edit(first, last)
        return paint(first, last) if last - first < BULK

        @painted.forget(first, last)
        paint_visible
      end

      def paint(first, last)
        last = [last, @buffer.line_count - 1].min
        return if first > last

        clear(first, last)
        (first..last).each do |line|
          paint_line(line)
          @painted.add(line)
        end
      end

      # Lines after an edit that added or removed lines moved with their tags.
      def shift_painted(first)
        delta = @buffer.line_count - @line_count
        return if delta.zero?

        @line_count = @buffer.line_count
        @scan.lines_moved
        @painted.shift(first, delta)
      end

      def highlighter
        language = @document.language
        @highlighter = nil unless @language.equal?(language)
        @language = language
        @highlighter ||= Models::Highlighter.new(language)
      end

      def clear(first, last)
        from = @buffer.get_iter_at_line(first)
        to = line_end(last)
        @tags.syntax.each { |tag| @buffer.remove_tag(tag, from, to) }
      end

      def line_end(line)
        iter = @buffer.get_iter_at_line(line)
        iter.forward_to_line_end unless iter.ends_line
        iter
      end

      def paint_line(line)
        text = @buffer.get_text(@buffer.get_iter_at_line(line), line_end(line), false)
        spans = highlighter.spans(text, @scan.regions(line))
        @scan.merge(line, spans).each do |from, to, style|
          @buffer.apply_tag(@tags[style], at(line, from), at(line, to))
        end
      end

      def at(line, column) = @buffer.get_iter_at_line_offset(line, column)
    end
  end
end
