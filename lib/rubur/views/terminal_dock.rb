# frozen_string_literal: true

module Rubur
  module Views
    # Holds the editor area and, when shown, the terminal beside it: below,
    # above, left or right of the editor (a Gtk::Paned the user can drag).
    class TerminalDock
      VERTICAL = %w[top bottom].freeze
      LEADING = %w[top left].freeze
      MIN_SIZE = 80

      attr_reader :widget

      def initialize(editor_area, terminal)
        @editor_area = editor_area
        @terminal = terminal
        @position = 'bottom'
        @size = nil
        @split = nil
        @widget = Gtk::Box.new(:vertical, 0)
        @widget.pack_start(editor_area, true, true, 0)
      end

      def visible? = !@split.nil?

      def position=(position)
        @position = position
        show if visible?
      end

      # The terminal's length in pixels along the divider's axis (its height when
      # it is above or below the editor), or nil while there is no preference.
      def size
        return @size unless visible?

        total = vertical? ? @widget.allocated_height : @widget.allocated_width
        leading? ? @split.position : total - @split.position
      end

      attr_writer :size

      def show
        @size = size
        release
        @split = build_split
        @widget.pack_start(@split, true, true, 0)
        @split.show
        @terminal.widget.show_all
        place_divider_later
      end

      def hide
        @size = size
        release
        @widget.pack_start(@editor_area, true, true, 0)
        @terminal.widget.hide
      end

      private

      def vertical? = VERTICAL.include?(@position)
      def leading? = LEADING.include?(@position)

      def build_split
        Gtk::Paned.new(vertical? ? :vertical : :horizontal).tap do |split|
          first, second = leading? ? panes.reverse : panes
          split.pack1(first, first.equal?(@editor_area), false)
          split.pack2(second, second.equal?(@editor_area), false)
        end
      end

      def panes = [@editor_area, @terminal.widget]

      # Takes the editor area and the terminal out of whatever holds them.
      def release
        @split&.children&.each { |child| @split.remove(child) }
        @widget.children&.each { |child| @widget.remove(child) }
        @split = nil
      end

      def place_divider_later
        GLib.idle_add(GLib::PRIORITY_DEFAULT_IDLE) do
          place_divider if @split
          false
        end
      end

      # The remembered size, else about a third of the editor area.
      def place_divider
        total = vertical? ? @widget.allocated_height : @widget.allocated_width
        share = (@size || (total / 3.0)).round
        share = share.clamp(MIN_SIZE, [total - MIN_SIZE, MIN_SIZE].max)
        @split.position = leading? ? share : total - share
      end
    end
  end
end
