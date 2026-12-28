# frozen_string_literal: true

module Rubur
  module Controllers
    # Connects one Document to its EditorView and tab. Events: :status(info)
    # when the cursor or selection changes and :title when the name changes.
    class EditorController
      include Observable

      DOCUMENT_COMMANDS = {
        undo: :undo_edit, redo: :redo_edit, duplicate_line: :duplicate_line,
        delete_line: :delete_line, toggle_comment: :toggle_comment,
        indent_lines: :indent_lines, unindent_lines: :unindent_lines
      }.freeze
      KEY_COMMANDS = {
        'Return' => :insert_newline, 'KP_Enter' => :insert_newline,
        'Tab' => :insert_tab, 'ISO_Left_Tab' => :unindent_lines
      }.freeze

      attr_reader :document, :view

      def initialize(document, view, tab)
        @document = document
        @view = view
        @tab = tab
        @refresh_pending = false
        connect_document
        view.on_key_press { |key, state| key_pressed(key, state) }
        view.paint_all
        refresh_cursor
      end

      DOCUMENT_COMMANDS.each do |name, command|
        define_method(name) { run(command) }
      end

      %i[cut copy paste select_all].each do |name|
        define_method(name) { @view.public_send(name) }
      end

      def go_to_line(number)
        @document.go_to_line(number)
        @view.scroll_to_cursor
        @view.focus
      end

      # Shows a search match: the text is selected and in view.
      def show_match(line, column, length)
        @document.select_match(line, column, length)
        @view.scroll_to_cursor
        @view.focus
      end

      def refresh_tab
        @tab.update(@document.title, @document.modified?)
        emit(:title)
      end

      def status
        selected = @document.selected_text.to_s.length
        { line: @document.cursor_line + 1, column: @document.cursor_column + 1,
          selected: selected, language: @document.language.name }
      end

      private

      def run(command)
        @document.public_send(command)
        @view.scroll_to_cursor
      end

      def connect_document
        @document.on(:edited) { |first, last| edited(first, last) }
        @document.on(:cursor_moved) { schedule_refresh }
        @document.on(:modified_changed) { refresh_tab }
        @document.on(:saved) { saved }
        @document.on(:relocated) { saved }
      end

      def edited(first, last)
        @view.repaint(first, last)
        @view.clear_matches
      end

      def saved
        @view.paint_all
        refresh_tab
      end

      # GTK emits several cursor notifications per action; refresh once.
      def schedule_refresh
        return if @refresh_pending

        @refresh_pending = true
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          @refresh_pending = false
          refresh_cursor
          false
        end
      end

      def refresh_cursor
        @view.mark_current_line
        emit(:status, status)
      end

      # GTK expects true when the key was consumed (it is not a predicate).
      def key_pressed(keyval, state) # rubocop:disable Naming/PredicateMethod
        command = KEY_COMMANDS[Gdk.keyval_name(keyval)]
        return false if command.nil? || state[:control_mask] || state[:mod1_mask]

        run(command)
        true
      end
    end
  end
end
