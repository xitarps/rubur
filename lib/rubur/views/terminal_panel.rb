# frozen_string_literal: true

module Rubur
  module Views
    # Several terminals as notebook tabs. Tabs scroll when there are many,
    # can be renamed (double click) and closed; a "+" button adds one. A closed
    # terminal can be reopened (a new shell with the same name and folder). Emits
    # :empty when the last terminal goes away.
    class TerminalPanel
      include Observable

      Entry = Struct.new(:terminal, :tab, :directory)
      Closed = Struct.new(:name, :directory)
      CLOSED_LIMIT = 10

      attr_reader :widget

      def initialize
        @entries = []
        @closed = []
        @count = 0
        @widget = build_notebook
      end

      def empty? = @entries.empty?
      def size = @entries.size

      # Adds a terminal running a shell in +directory+ and brings it forward.
      def add(directory, name: nil)
        terminal = TerminalView.new
        apply_style(terminal)
        entry = Entry.new(terminal, nil, directory)
        entry.tab = TerminalTabLabel.new(name || next_name) { close(entry) }
        entry.tab.menu_items { tab_menu(entry) }
        terminal.on(:exited) { close(entry) }
        terminal.on(:zoom) { |step| emit(:zoom, step) }
        show_entry(entry)
        start_later(terminal, directory)
      end

      def close(entry)
        return unless @entries.delete(entry)

        remember_closed(entry)
        @widget.remove_page(@widget.page_num(entry.terminal.widget))
        entry.terminal.stop
        emit(:empty) if empty?
      end

      def reopenable? = !@closed.empty?

      # Opens the terminal closed last again, as a new shell in the same folder
      # with the same name; returns what was reopened, nil when nothing was.
      def reopen
        closed = @closed.pop
        add(closed.directory, name: closed.name) if closed
        closed
      end

      def focus = current&.terminal&.focus

      def theme=(theme)
        @theme = theme
        @entries.each { |entry| entry.terminal.theme = theme }
      end

      def font=(description)
        @font = description
        @entries.each { |entry| entry.terminal.font = description }
      end

      def stop_all = @entries.dup.each { |entry| entry.terminal.stop }

      def names = @entries.map { |entry| entry.tab.title }

      private

      def remember_closed(entry)
        closed = Closed.new(entry.tab.title, entry.directory)
        @closed = [*@closed, closed].last(CLOSED_LIMIT)
      end

      # The right-click menu of a terminal tab.
      def tab_menu(entry)
        items = [['Rename', -> { entry.tab.begin_edit_later }],
                 ['Close', -> { close(entry) }]]
        items += [:separator, ['Reopen Closed Terminal', -> { reopen }]] if reopenable?
        items
      end

      # Tabs can be dragged around, so the entry is found through its page.
      def current
        page = @widget.current_page
        @entries.find { |entry| @widget.page_num(entry.terminal.widget) == page }
      end

      def build_notebook
        Gtk::Notebook.new.tap do |notebook|
          notebook.scrollable = true
          notebook.set_action_widget(add_button, :end)
        end
      end

      def add_button
        Gtk::Button.new_with_label('+').tap do |button|
          button.style_context.add_class('rubur-new-terminal')
          button.tooltip_text = 'New terminal (Ctrl+Shift+J)'
          button.signal_connect('clicked') { emit(:new_requested) }
          button.show_all
        end
      end

      def next_name
        @count += 1
        "Terminal #{@count}"
      end

      def apply_style(terminal)
        terminal.theme = @theme if @theme
        terminal.font = @font if @font
      end

      def show_entry(entry)
        @entries << entry
        index = @widget.append_page(entry.terminal.widget, entry.tab.widget)
        @widget.set_tab_reorderable(entry.terminal.widget, true)
        entry.terminal.widget.show_all
        @widget.set_current_page(index)
      end

      # The shell starts once the tab has a size, so it reads real dimensions.
      def start_later(terminal, directory)
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          terminal.start(directory)
          terminal.focus
          false
        end
      end
    end
  end
end
