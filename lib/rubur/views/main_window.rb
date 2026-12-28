# frozen_string_literal: true

module Rubur
  module Views
    # The top-level window: menu, sidebar, tabs, find bar and status bar.
    class MainWindow
      include Observable

      attr_reader :window, :menu_bar, :sidebar, :search, :notebook, :find_bar,
                  :status_bar, :terminal

      def initialize(menus)
        @window = Gtk::Window.new(:toplevel)
        @size = WindowSizeKeeper.new(@window) { |*size| emit(:resized, *size) }
        build_parts(menus)
        @window.add(layout)
        @close_allowed = -> { true }
        @window.signal_connect('delete-event') { !close_allowed? }
      end

      # The block decides whether closing the window may go ahead.
      def allow_close_when(&check)
        @close_allowed = check
      end

      # Reopens at a saved size (see WindowSizeKeeper#restore); before #show.
      def restore_size(*saved) = @size.restore(*saved)

      # The window's size now (its normal size while maximized): [width, height].
      def size = @size.state.first(2)

      def resize_to(width, height) = @size.resize(width, height)

      # Reopens the explorer and the terminal with the widths/sizes they had.
      def restore_panels(sidebar_width, terminal_size)
        @split.width = sidebar_width
        @dock.size = terminal_size
      end

      def title=(text)
        @window.title = text
      end

      def show
        @window.show_all
        @find_bar.close
      end

      def show_sidebar = @side_panel.widget.show

      def toggle_sidebar
        @side_panel.widget.visible = !@side_panel.widget.visible
      end

      def sidebar_visible? = @side_panel.widget.visible

      # Puts the search where the explorer is, with the cursor in its field.
      def show_search
        show_sidebar
        @side_panel.mode = :search
        @search.focus_term
      end

      # Puts the explorer back where the search was.
      def show_files
        show_sidebar
        @side_panel.mode = :files
      end

      def terminal_visible? = @dock.visible?

      # position: 'bottom', 'top', 'left' or 'right' of the editor area.
      def terminal_position=(position)
        @dock.position = position
      end

      # Shows the panel, with a first terminal if there is none yet.
      def show_terminal(directory)
        @dock.show
        @terminal.empty? ? @terminal.add(directory) : @terminal.focus
      end

      # Adds a terminal in +directory+, or, with none, brings back the one closed
      # last (showing the panel first when it is hidden).
      def new_terminal(directory = nil)
        @dock.show unless @dock.visible?
        directory ? @terminal.add(directory) : @terminal.reopen
      end

      def hide_terminal = @dock.hide

      # 'left' or 'right' of the editor area.
      def sidebar_position=(position)
        @split.position = position
      end

      private

      def panel_sizes = { sidebar_width: @split.width, terminal_size: @dock.size }

      def close_allowed?
        allowed = @close_allowed.call
        emit(:closing, *@size.state, panel_sizes) if allowed
        allowed
      end

      def build_parts(menus)
        @menu_bar = MenuBarView.new(menus, @window)
        @sidebar = SidebarView.new
        @search = SearchView.new
        @side_panel = SidePanel.new(@sidebar.widget, @search.widget)
        @notebook = build_notebook
        @find_bar = FindBarView.new
        @status_bar = StatusBarView.new
        @terminal = TerminalPanel.new
        @dock = TerminalDock.new(editor_column, @terminal)
        @split = SidebarDock.new(@side_panel.widget, @dock.widget)
      end

      def build_notebook
        Gtk::Notebook.new.tap do |notebook|
          notebook.scrollable = true
          notebook.signal_connect('switch-page') do |_, _, index|
            emit(:tab_changed, index)
          end
        end
      end

      def layout
        column = Gtk::Box.new(:vertical, 0)
        column.pack_start(@menu_bar.widget, false, false, 0)
        column.pack_start(@split.widget, true, true, 0)
        column.pack_start(@status_bar.widget, false, false, 0)
        column
      end

      def editor_column
        Gtk::Box.new(:vertical, 0).tap do |box|
          box.pack_start(@notebook, true, true, 0)
          box.pack_start(@find_bar.widget, false, false, 0)
        end
      end
    end
  end
end
