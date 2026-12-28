# frozen_string_literal: true

module Rubur
  module Views
    # Gives a widget a right-click menu. The block is asked for the menu's
    # [label, action] items (or :separator) each time, and no items means no menu.
    class RightClick
      RIGHT_BUTTON = 3

      def initialize(widget, &items)
        @items = items
        @menu = ContextMenu.new(widget)
        widget.signal_connect('button-press-event') { |_, event| pressed(event) }
      end

      private

      # GTK expects true when the click was consumed (it is not a predicate).
      def pressed(event) # rubocop:disable Naming/PredicateMethod
        return false unless event.button == RIGHT_BUTTON

        items = @items.call
        @menu.popup(event.x, event.y, items) if items&.any?
        true
      end
    end
  end
end
