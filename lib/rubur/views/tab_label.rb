# frozen_string_literal: true

module Rubur
  module Views
    # The header of a notebook tab: title, modified dot and close button. A right
    # click opens a menu with the items given to #menu_items.
    class TabLabel
      RIGHT_BUTTON = 3

      attr_reader :widget

      def initialize(title, &on_close)
        @title = title
        @label = Gtk::Label.new(title)
        @widget = Gtk::EventBox.new
        @widget.visible_window = false
        @widget.add(row(on_close))
        @menu = ContextMenu.new(@widget)
        @widget.signal_connect('button-press-event') { |_, event| pressed(event) }
        @widget.show_all
      end

      # The block returns the menu's [label, action] items (none: no menu).
      def menu_items(&items) = @items = items

      def update(title, modified)
        @label.text = modified ? "#{title} \u25CF" : title
      end

      private

      def row(on_close)
        Gtk::Box.new(:horizontal, 6).tap do |box|
          box.pack_start(@label, false, false, 0)
          box.pack_start(close_button(on_close), false, false, 0)
        end
      end

      # GTK expects true when the click was consumed (it is not a predicate).
      def pressed(event) # rubocop:disable Naming/PredicateMethod
        return false unless event.button == RIGHT_BUTTON

        items = @items&.call
        @menu.popup(event.x, event.y, items) if items&.any?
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
