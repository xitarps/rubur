# frozen_string_literal: true

module Rubur
  module Models
    # Wires Gtk::TextBuffer signals into Document: undo recording and the
    # :edited, :cursor_moved and :modified_changed events (needs @buffer,
    # @history, #record and #emit).
    module BufferEvents
      private

      def connect_signals
        connect_edit_signals
        @buffer.signal_connect_after('mark-set') { |_, _, mark| mark_moved(mark) }
        %w[notify::cursor-position notify::has-selection].each do |signal|
          @buffer.signal_connect_after(signal) { emit(:cursor_moved) }
        end
        @buffer.signal_connect('modified-changed') { emit(:modified_changed) }
      end

      def connect_edit_signals
        @buffer.signal_connect('insert-text') { |_, at, text, _| inserting(at, text) }
        @buffer.signal_connect_after('insert-text') { |_, at, _, _| inserted(at) }
        @buffer.signal_connect('delete-range') { |_, from, to| deleting(from, to) }
        @buffer.signal_connect_after('delete-range') { |_, from, _| deleted(from) }
      end

      def inserting(at, text)
        @edit_line = at.line
        @typed = text.length == 1 && text != "\n"
        record(@typed ? :typing : :insert)
      end

      def inserted(at)
        emit(:edited, @edit_line, at.line)
        electric_dedent if @typed && !@restoring && !@grouped
      end

      # A closing word typed on a line still indented like the block's body goes
      # back to the indentation of the line that opened the block. Not an undo
      # step of its own: undoing takes back the typing and this together.
      def electric_dedent
        line = cursor_line
        prefix = line_prefix
        indent = ElectricIndent.new(@language).indent_for(prefix, lines_above(line))
        return unless indent

        @grouped = true
        reindent(line, prefix[ElectricIndent::INDENT].length, indent)
      ensure
        @grouped = false
      end

      def reindent(line, old_length, indent)
        from = line_start(line)
        @buffer.delete(iter_at(from), iter_at(from + old_length))
        insert_at(from, indent)
      end

      def lines_above(line)
        (line - 1).downto(0).lazy.map do |index|
          text_between(line_start(index), line_end(index))
        end
      end

      def deleting(from, to)
        @edit_line = from.line
        record(to.offset - from.offset == 1 ? :deleting : :delete)
      end

      def deleted(from) = emit(:edited, [@edit_line, from.line].min, from.line)

      # An explicit cursor move (click, arrows) ends the current typing group.
      def mark_moved(mark)
        @history.break_group if mark.name == 'insert'
      end
    end
  end
end
