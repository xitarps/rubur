# frozen_string_literal: true

module Rubur
  module Models
    # An open file. The text lives in a Gtk::TextBuffer (GTK's own text
    # model); this class adds the path, language, undo history and events:
    # :edited(first_line, last_line), :cursor_moved, :modified_changed, :saved,
    # :relocated.
    class Document
      include Rubur::Observable
      include TextCommands
      include BufferEvents

      Snapshot = Struct.new(:text, :cursor)
      # Undo keeps whole texts; past this much memory the oldest steps are dropped.
      HISTORY_BYTES = 64_000_000

      attr_reader :buffer, :path, :language

      def self.open(path) = new(path: path, text: FileStore.read(path))

      def initialize(path: nil, text: '')
        @path = path
        @language = Language.for_path(path)
        @history = History.new(budget: HISTORY_BYTES) { |state| state.text.bytesize }
        @buffer = Gtk::TextBuffer.new(nil)
        @restoring = false
        @grouped = false
        load_text(text)
        connect_signals
      end

      def title = @path ? File.basename(@path) : 'untitled'
      def modified? = @buffer.get_modified
      def line_count = @buffer.line_count
      def cursor_offset = @buffer.cursor_position
      def text = text_between(0, @buffer.char_count)

      def text_between(from, to)
        @buffer.get_text(iter_at(from), iter_at(to), true)
      end

      def cursor_line = cursor_iter.line
      def cursor_column = cursor_iter.line_offset

      # [from, to] offsets of the selection, or nil when nothing is selected.
      def selection
        found, from, to = @buffer.selection_bounds
        [from.offset, to.offset] if found
      end

      def selected_text
        range = selection
        range && text_between(*range)
      end

      def select_range(from, to)
        @buffer.select_range(iter_at(to), iter_at(from))
      end

      def go_to_line(number)
        line = (number - 1).clamp(0, line_count - 1)
        @buffer.place_cursor(@buffer.get_iter_at_line(line))
      end

      def save(new_path = @path)
        FileStore.write(new_path, text)
        @path = new_path
        @language = Language.for_path(new_path)
        @buffer.set_modified(false)
        @saved_text = text
        emit(:saved)
      end

      # The file was renamed or moved on disk: keep the text, follow the path.
      def relocate(new_path)
        @path = new_path
        @language = Language.for_path(new_path)
        emit(:relocated)
      end

      # Takes in what another program wrote to the file, unless there are unsaved
      # edits here (those win).
      def refresh_from_disk
        return if @path.nil? || modified?

        text = FileStore.read(@path)
        return if text == self.text

        @saved_text = text
        restore(Snapshot.new(text, 0))
      rescue SystemCallError
        nil
      end

      def undo_edit = restore(@history.step_back(snapshot))
      def redo_edit = restore(@history.step_forward(snapshot))

      private

      def load_text(text)
        @buffer.set_text(text, -1)
        @buffer.place_cursor(iter_at(0))
        @buffer.set_modified(false)
        @saved_text = text
      end

      def iter_at(offset) = @buffer.get_iter_at_offset(offset)
      def cursor_iter = @buffer.get_iter_at_mark(@buffer.get_insert)
      def snapshot = Snapshot.new(text, cursor_offset)

      def restore(state)
        return unless state

        @restoring = true
        @buffer.set_text(state.text, -1)
        @buffer.place_cursor(iter_at(state.cursor))
        @buffer.set_modified(state.text != @saved_text)
      ensure
        @restoring = false
      end

      def record(kind)
        @history.record(snapshot, kind) unless @restoring || @grouped
      end

      # Runs several buffer changes as a single undo step.
      def compound(kind = :edit)
        record(kind)
        @grouped = true
        yield
      ensure
        @grouped = false
      end
    end
  end
end
