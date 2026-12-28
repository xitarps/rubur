# frozen_string_literal: true

module Rubur
  module Controllers
    # Window-level controller: tabs, files, menus, find bar and status bar.
    class ApplicationController
      include FileCommands
      include ViewCommands
      include ZoomCommands
      include PreferenceApplication
      include ConfigCommands
      include Connections
      include ProjectSearchCommands
      include TabManagement
      include PathCommands

      COMMANDS = MenuSpec::MENUS.values.flatten.grep(MenuSpec::Command).map(&:id).freeze
      EDITOR_COMMANDS = EditorController::DOCUMENT_COMMANDS.keys +
                        %i[cut copy paste select_all]

      (EDITOR_COMMANDS - [:undo]).each do |name|
        define_method(name) { current_editor&.public_send(name) }
      end

      def initialize(workspace:, window:, preferences:, style:,
                     recent: Models::RecentFiles.new)
        @workspace = workspace
        @recent = recent
        @window = window
        @preferences = preferences
        @style = style
        @editors = []
        @find = FindController.new(window.find_bar) { current_editor }
        connect_all
      end

      def start(paths)
        connect_config
        paths.each { |path| open_path(path) }
        @workspace.new_document if @editors.empty?
      end

      # Ctrl+Z takes back a file operation while the explorer has the focus, and
      # an edit otherwise.
      def undo
        @window.sidebar.focused? ? @explorer.undo : current_editor&.undo
      end

      def find = @find.open
      def replace = @find.open(replace: true)
      def find_next = @find.step(:next)
      def find_previous = @find.step(:previous)

      def go_to_line
        editor = current_editor
        return unless editor

        text = Views::Dialogs.prompt(@window.window, 'Go to Line', 'Line number:')
        number = Integer(text, exception: false) if text
        editor.go_to_line(number) if number
      end

      private

      def execute(command)
        public_send(command) if COMMANDS.include?(command)
      end

      def current_editor
        index = @window.notebook.current_page
        @editors[index] if index >= 0
      end

      def notice(text) = @window.status_bar.show_message(text)

      # Runs the block when GTK is idle (after pending signals settle).
      def later
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          yield
          false
        end
      end
    end
  end
end
