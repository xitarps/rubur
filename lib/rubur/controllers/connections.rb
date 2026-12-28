# frozen_string_literal: true

module Rubur
  module Controllers
    # Who listens to whom: wires the window, the sidebar, the terminal, the
    # workspace and the recent-files list to the ApplicationController.
    module Connections
      private

      def connect_all
        connect_window
        connect_workspace
        apply_preferences
        manage_window_size
      end

      def connect_window
        @window.menu_bar.on(:command) { |command| execute(command) }
        @window.on(:tab_changed) { later { tab_changed } }
        connect_terminal
        connect_sidebar
        @window.allow_close_when { @editors.dup.all? { |e| confirm_close(e.document) } }
      end

      def connect_sidebar
        @window.sidebar.on(:open_file) { |path| open_path(path) }
        @window.sidebar.on(:zoom) { |step| zoom(step, :sidebar) }
        @window.sidebar.on(:copy_path) { |path, relative| copy_path(path, relative) }
        @window.sidebar.on(:open_in_file_manager) { |path| open_in_file_manager(path) }
        connect_search
        @explorer = ExplorerController.new(window: @window, workspace: @workspace,
                                           open_file: method(:open_path),
                                           notify: method(:notice))
      end

      # Reopens the window as it was closed (when the setting is on) and notes
      # its size again when it closes.
      def manage_window_size
        @window.on(:closing) { |*state| @preferences.save_window(*state) }
        saved = @preferences.window
        return unless saved.remember?

        @window.restore_size(saved[:window_width], saved[:window_height],
                             saved[:window_maximized])
        @window.restore_panels(saved[:sidebar_width], saved[:terminal_size])
      end

      def connect_zoom
        bar = @window.status_bar
        bar.on(:zoom_selected) { |area, percent| zoom_to(percent, area) }
        @window.terminal.on(:zoom) { |step| zoom(step, :terminal) }
      end

      def connect_terminal
        @window.status_bar.on(:terminal_clicked) { toggle_terminal }
        connect_zoom
        @window.terminal.on(:empty) do
          later { @window.hide_terminal if @window.terminal.empty? }
        end
        @window.terminal.on(:new_requested) { new_terminal }
      end

      def connect_workspace
        @workspace.on(:opened) { |document| add_editor(document) }
        @workspace.on(:focused) { |document| select_editor(document) }
        connect_recent
        @workspace.on(:folder_opened) { |root| show_folder(root) }
      end

      # Opened files go to File > Open Recent, which shows the list as it is.
      def connect_recent
        menu = @window.menu_bar
        %i[opened focused].each { |event| @workspace.on(event) { |doc| remember(doc) } }
        @recent.on(:changed) { menu.recent = @recent.paths }
        menu.on(:open_recent) { |path| open_path(path) }
        menu.on(:clear_recent) { @recent.clear }
        menu.recent = @recent.paths
      end

      def remember(document) = (@recent.add(document.path) if document.path)

      def show_folder(root)
        @window.sidebar.load(root)
        @window.show_sidebar
      end
    end
  end
end
