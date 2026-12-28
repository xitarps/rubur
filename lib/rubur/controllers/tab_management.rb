# frozen_string_literal: true

module Rubur
  module Controllers
    # Tab handling of ApplicationController (needs @editors, @workspace,
    # @window, @preferences, @find, #current_editor and #confirm_close).
    module TabManagement
      private

      def build_view(document)
        options = { word_wrap: @preferences.word_wrap, tab_width: @preferences.tab_width,
                    whitespace: @preferences.show_whitespace }
        Views::EditorView.new(document, theme, **options).tap do |view|
          view.on(:zoom) { |step| zoom(step) }
          view.rulers = @preferences.rulers.columns
        end
      end

      def add_editor(document)
        view = build_view(document)
        editor = nil
        tab = Views::TabLabel.new(document.title) { close_editor(editor) }
        tab.menu_items { tab_menu(editor) }
        editor = build_editor(document, view, tab)
        @editors << editor
        index = @window.notebook.append_page(view.widget, tab.widget)
        view.widget.show_all
        @window.notebook.set_current_page(index)
        view.focus
      end

      def build_editor(document, view, tab)
        EditorController.new(document, view, tab).tap do |editor|
          editor.on(:status) { |info| show_status(editor, info) }
          editor.on(:title) { show_title if editor.equal?(current_editor) }
        end
      end

      def select_editor(document)
        index = @editors.index { |editor| editor.document.equal?(document) }
        @window.notebook.set_current_page(index) if index
      end

      def close_editor(editor)
        return unless confirm_close(editor.document)

        index = @editors.index(editor)
        @editors.delete_at(index)
        @window.notebook.remove_page(index)
        @workspace.close(editor.document)
        @workspace.new_document if @editors.empty?
      end

      # Closes these tabs one by one, stopping at the first one kept open.
      def close_editors(editors)
        editors.each do |editor|
          close_editor(editor)
          break if @editors.include?(editor)
        end
      end

      # The right-click menu of a tab: closing, then the file's paths.
      def tab_menu(editor)
        paths = path_menu(editor.document.path)
        items = close_items(editor)
        items + (paths.empty? ? [] : [:separator, *paths])
      end

      def close_items(editor)
        others = @editors.reject { |other| other.equal?(editor) }
        right = @editors.drop(@editors.index(editor) + 1)
        items = [['Close', -> { close_editor(editor) }]]
        items << ['Close Others', -> { close_editors(others) }] if others.any?
        items << ['Close to the Right', -> { close_editors(right) }] if right.any?
        items << ['Close All', -> { close_editors(@editors.dup) }]
      end

      def tab_changed
        editor = current_editor
        return unless editor

        show_title
        show_status(editor, editor.status)
        @find.refresh
      end

      def show_status(editor, info)
        @window.status_bar.show_info(**info) if editor.equal?(current_editor)
      end

      def show_title
        document = current_editor.document
        flag = document.modified? ? " \u25CF" : ''
        @window.title = "#{document.title}#{flag} - rubur"
      end
    end
  end
end
