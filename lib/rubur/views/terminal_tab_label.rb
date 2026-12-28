# frozen_string_literal: true

module Rubur
  module Views
    # The header of a terminal tab: a name that turns into an entry on double
    # click (Enter or leaving the field keeps it, Escape cancels) and a close
    # button. A right click opens the menu given to #menu_items.
    class TerminalTabLabel
      attr_reader :widget, :title

      def initialize(title, &on_close)
        @title = title
        @label = Gtk::Label.new(title)
        @entry = build_entry
        @stack = build_stack
        @widget = Gtk::EventBox.new
        @widget.visible_window = false
        @widget.add(row(on_close))
        RightClick.new(@widget) { @items&.call }
        @widget.show_all
      end

      # The block returns the menu's [label, action] items (none: no menu).
      def menu_items(&items) = @items = items

      def editing? = @stack.visible_child_name == 'entry'

      def begin_edit
        @entry.text = @title
        @stack.visible_child_name = 'entry'
        @entry.grab_focus
        @entry.select_region(0, -1)
      end

      # For use from a menu: once the menu has closed, or it takes the focus back
      # and ends the edit.
      def begin_edit_later
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          begin_edit
          false
        end
      end

      # Keeps +text+ as the name unless it is blank.
      def finish_edit(text)
        name = text.strip
        rename(name) unless name.empty?
        @stack.visible_child_name = 'label'
      end

      def cancel_edit = @stack.visible_child_name = 'label'

      private

      def row(on_close)
        Gtk::Box.new(:horizontal, 6).tap do |box|
          box.pack_start(@stack, false, false, 0)
          box.pack_start(close_button(on_close), false, false, 0)
        end
      end

      def rename(name)
        @title = name
        @label.text = name
      end

      def build_stack
        box = Gtk::EventBox.new
        box.add(@label)
        box.signal_connect('button-press-event') do |_, event|
          begin_edit if event.type == :double_button_press
          false
        end
        Gtk::Stack.new.tap do |stack|
          stack.add_named(box, 'label')
          stack.add_named(@entry, 'entry')
        end
      end

      def build_entry
        Gtk::Entry.new.tap do |entry|
          entry.width_chars = 12
          entry.signal_connect('activate') { finish_edit(entry.text) if editing? }
          entry.signal_connect('focus-out-event') do
            finish_edit(entry.text) if editing?
            false
          end
          entry.signal_connect('key-press-event') { |_, event| escape?(event) }
        end
      end

      # Escape cancels the edit; returns true when it handled the key.
      def escape?(event)
        return false unless Gdk.keyval_name(event.keyval) == 'Escape'

        cancel_edit
        true
      end

      def close_button(on_close)
        Gtk::Button.new.tap do |button|
          button.image = Gtk::Image.new_from_icon_name('window-close-symbolic', :menu)
          button.relief = :none
          button.focus_on_click = false
          button.signal_connect('clicked') { on_close.call }
        end
      end
    end
  end
end
