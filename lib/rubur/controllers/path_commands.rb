# frozen_string_literal: true

module Rubur
  module Controllers
    # Copying the path of a file to the clipboard, in full or from the folder open
    # in the explorer (needs @workspace and #notice).
    module PathCommands
      private

      def copy_path(path, relative)
        text = relative ? Models::PathNames.relative(path, @workspace.root) : path
        Views::TextClipboard.copy(text)
        notice("Copied #{text}")
      end

      # The menu items of a file, none when there is no file (a new document).
      # Revealing needs the file to be inside the folder the explorer shows.
      def path_menu(path)
        return [] unless path

        [*reveal_item(path), *file_manager_item(path),
         ['Copy Path', -> { copy_path(path, false) }],
         ['Copy Relative Path', -> { copy_path(path, true) }]]
      end

      def reveal_item(path)
        return [] unless revealable?(path)

        [['Reveal in Explorer', -> { show_in_explorer(path) }]]
      end

      def file_manager_item(path)
        return [] unless Models::FileManager.showable?(path)

        [['Open in File Manager', -> { open_in_file_manager(path) }]]
      end

      def open_in_file_manager(path)
        @file_manager ||= Models::FileManager.new
        notice('Could not open the file manager') unless @file_manager.show(path)
      end

      def revealable?(path)
        root = @workspace.root
        !root.nil? && Models::PathNames.relative(path, root) != path
      end
    end
  end
end
