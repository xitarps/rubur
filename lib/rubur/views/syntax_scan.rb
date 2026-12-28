# frozen_string_literal: true

module Rubur
  module Views
    # The part of syntax colouring that depends on the whole document: comments
    # and strings spanning lines, and block keyword colours. It rescans the
    # document in the background (see BackgroundJob), after a delay that restarts
    # with every edit, and calls the block with each painted line whose colours
    # changed.
    class SyntaxScan
      def initialize(document, painted, &repaint)
        @blocks = BlockColors.new(document)
        @comments = TextRegions.new(document)
        @painted = painted
        @repaint = repaint
        @dirty = Set.new
      end

      # What the last scan found for +line+: the multi-line parts of it...
      def regions(line) = @comments.entries[line]

      # ...and its spans with the block keywords recoloured.
      def merge(line, spans) = @blocks.merge(line, spans)

      # Lines moved, so lines that were waiting to be repainted may not be those.
      def lines_moved
        @dirty.merge(@painted.lines) unless @dirty.empty?
      end

      def schedule(delay)
        @job&.cancel
        GLib::Source.remove(@timer) if @timer
        @timer = GLib.timeout_add(GLib::PRIORITY_DEFAULT, delay) do
          @timer = nil
          @job = BackgroundJob.new { |pause| scan(pause) }.start
          false
        end
      end

      private

      # Finds what changed and repaints the painted lines among them. Lines still
      # to do when a new edit cancels the job stay in @dirty for the next one.
      def scan(pause)
        @dirty.merge(@comments.rescan(pause))
        @dirty.merge(@blocks.rescan(@comments.entries, pause))
        pending = @dirty.to_a.sort
        until pending.empty?
          line = pending.shift
          @dirty.delete(line)
          @repaint.call(line) if @painted.include?(line)
          pause.call
        end
      end
    end
  end
end
