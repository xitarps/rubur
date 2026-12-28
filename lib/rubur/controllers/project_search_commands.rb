# frozen_string_literal: true

module Rubur
  module Controllers
    # Find in Files (Ctrl+Shift+F): searches the open folder, or the folder of the
    # current file, for a term in the names and the text, and lists what it finds
    # in the panel that replaces the explorer until the user switches back.
    module ProjectSearchCommands
      def find_in_files = @window.show_search

      private

      def connect_search
        @replacer = ReplaceController.new(window: @window, workspace: @workspace,
                                          notify: method(:notice))
        @search = SearchController.new(view: @window.search, root: method(:search_root),
                                       replace: @replacer.method(:replace_all?))
        @window.search.on(:open) { |*match| open_match(*match) }
        @window.search.on(:zoom) { |step| zoom(step, :sidebar) }
        @window.search.on(:folder) { |path| show_in_explorer(path) }
      end

      def search_root
        return @workspace.root if @workspace.root

        path = current_editor&.document&.path
        File.dirname(path) if path
      end

      def show_in_explorer(path)
        @window.show_files
        @window.sidebar.reveal(path)
      end

      # Opens the file of a result and selects the text found, when it is text.
      def open_match(path, line, column, length)
        open_path(path)
        editor = current_editor
        return unless line.positive? && editor&.document&.path == path

        later { editor.show_match(line, column, length) }
      end
    end
  end
end
