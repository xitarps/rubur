# frozen_string_literal: true

module Rubur
  module Controllers
    # File and tab commands of ApplicationController (needs @workspace,
    # @window, @editors, #current_editor, #close_editor and #notice).
    module FileCommands
      def new_file = @workspace.new_document

      def open_file
        path = Views::Dialogs.choose_file(@window.window, :open)
        open_path(path) if path
      end

      def open_folder
        path = Views::Dialogs.choose_file(@window.window, :select_folder)
        @workspace.open_folder(path) if path
      end

      def open_path(path)
        File.directory?(path) ? @workspace.open_folder(path) : @workspace.open_file(path)
      rescue SystemCallError => e
        notice("Cannot open #{path}: #{e.message}")
      end

      def save
        editor = current_editor
        save_document(editor.document) if editor
      end

      def save_as
        editor = current_editor
        save_document(editor.document, ask: true) if editor
      end

      def close_tab
        editor = current_editor
        close_editor(editor) if editor
      end

      def quit = @window.window.close

      private

      # Saves a document (asking for a path if needed); false if cancelled.
      def save_document(document, ask: false)
        path = ask ? nil : document.path
        path ||= Views::Dialogs.choose_file(@window.window, :save, document.title)
        return false unless path

        document.save(path)
        notice("Saved #{path}")
        true
      rescue SystemCallError => e
        notice("Cannot save: #{e.message}")
        false
      end

      # Asks what to do with unsaved changes; false if the user cancels.
      def confirm_close(document)
        return true unless document.modified?

        case Views::Dialogs.confirm_unsaved(@window.window, document.title)
        when :save then save_document(document)
        when :discard then true
        else false
        end
      end
    end
  end
end
