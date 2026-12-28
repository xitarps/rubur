# frozen_string_literal: true

module Rubur
  module Views
    # What sits beside the editor: the file explorer or the search, with two
    # buttons to switch between them. Event: :mode(:files or :search).
    class SidePanel
      include Observable

      MODES = { files: 'Files', search: 'Search' }.freeze

      attr_reader :widget, :mode

      def initialize(files, search)
        @mode = :files
        @buttons = MODES.to_h { |mode, label| [mode, build_button(mode, label)] }
        @stack = build_stack(files, search)
        @widget = build_widget
        hide_until_shown
      end

      # Shows the explorer or the search.
      def mode=(mode)
        return if mode == @mode

        @mode = mode
        @stack.visible_child_name = mode.to_s
        @buttons.each { |name, button| button.active = (name == mode) }
        emit(:mode, mode)
      end

      private

      def build_button(mode, label)
        Gtk::ToggleButton.new_with_label(label).tap do |button|
          button.style_context.add_class('rubur-side-tab')
          button.active = (mode == :files)
          button.signal_connect('clicked') { clicked(mode, button) }
        end
      end

      # A button that is already showing cannot be switched off.
      def clicked(mode, button)
        return self.mode = mode if button.active

        button.active = true if mode == @mode
      end

      # The panel appears when the window asks for it (a folder is opened).
      def hide_until_shown
        @widget.show_all
        @widget.hide
        @widget.no_show_all = true
      end

      def build_stack(files, search)
        Gtk::Stack.new.tap do |stack|
          files.show
          search.show_all
          stack.add_named(files, 'files')
          stack.add_named(search, 'search')
          stack.visible_child_name = 'files'
        end
      end

      def build_widget
        row = Gtk::Box.new(:horizontal, 0)
        row.homogeneous = true
        @buttons.each_value { |button| row.pack_start(button, true, true, 0) }
        Gtk::Box.new(:vertical, 0).tap do |box|
          box.pack_start(row, false, false, 0)
          box.pack_start(@stack, true, true, 0)
        end
      end
    end
  end
end
