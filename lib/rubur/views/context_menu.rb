# frozen_string_literal: true

module Rubur
  module Views
    # A right-click menu: a popover attached to +parent+ and pointing at the
    # click, so it appears right there whatever the window manager thinks.
    # Items are [label, action] pairs, or :separator.
    class ContextMenu
      def initialize(parent)
        @parent = parent
        @popover = Gtk::Popover.new(parent)
        @popover.position = :bottom
        @popover.style_context.add_class('rubur-popup')
      end

      def popup(x, y, items)
        @popover.children&.each { |child| @popover.remove(child) }
        @popover.pointing_to = point_at(x, y)
        @popover.add(box(items))
        @popover.popup
      end

      private

      def point_at(x, y)
        Gdk::Rectangle.new.tap do |rect|
          rect.x = x
          rect.y = y
          rect.width = 1
          rect.height = 1
        end
      end

      def box(items)
        Gtk::Box.new(:vertical, 2).tap do |box|
          box.border_width = 6
          items.each { |item| box.pack_start(widget_for(item), false, false, 0) }
          box.show_all
        end
      end

      def widget_for(item)
        return Gtk::Separator.new(:horizontal) if item == :separator

        label, action = item
        Gtk::Button.new_with_label(label).tap do |button|
          button.relief = :none
          button.child.xalign = 0.0
          button.signal_connect('clicked') do
            @popover.popdown
            action.call
          end
        end
      end
    end
  end
end
