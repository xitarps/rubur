# frozen_string_literal: true

module Rubur
  module Views
    # Splits the window between the file explorer and the editor area, with the
    # explorer on the left or on the right.
    class SidebarDock
      DEFAULT_WIDTH = 240

      attr_reader :widget

      def initialize(sidebar, content)
        @sidebar = sidebar
        @content = content
        @position = nil
        @width = DEFAULT_WIDTH
        @widget = Gtk::Paned.new(:horizontal)
        self.position = 'left'
      end

      def position=(position)
        return if position == @position

        @width = width
        @position = position
        @widget.children&.each { |child| @widget.remove(child) }
        pack
        place_divider_later
      end

      # The explorer's width in pixels, as the user left it by dragging.
      def width
        return @width unless @sidebar.visible && @widget.allocated_width > 1

        right? ? @widget.allocated_width - @widget.position : @widget.position
      end

      def width=(pixels)
        @width = pixels
        place_divider_later
      end

      private

      def right? = @position == 'right'

      def pack
        if right?
          @widget.pack1(@content, true, false)
          @widget.pack2(@sidebar, false, false)
        else
          @widget.pack1(@sidebar, false, false)
          @widget.pack2(@content, true, false)
        end
      end

      def place_divider_later
        @widget.position = @width if @position == 'left'
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          @widget.position = @widget.allocated_width - @width if @position == 'right'
          false
        end
      end
    end
  end
end
