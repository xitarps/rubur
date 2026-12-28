# frozen_string_literal: true

module Rubur
  module Views
    # Draws a faded dot over every space, and a faded dash over every tab, of the
    # visible lines of a text view.
    # The colour comes from the "rubur-whitespace" CSS class of the theme.
    class WhitespaceMarkers
      DOT = "\u00B7"
      DASH_INSET = 3
      Pen = Struct.new(:cairo, :context, :layout)

      attr_writer :enabled, :tab_width

      def initialize(text_view, enabled: true, tab_width: 4)
        @view = text_view
        @enabled = enabled
        @tab_width = tab_width
        @view.signal_connect_after('draw') { |view, cairo| draw(view, cairo) && false }
      end

      private

      def draw(view, cairo)
        return unless @enabled && text_layer?(view, cairo)

        context = view.style_context
        context.save
        context.add_class('rubur-whitespace')
        pen = Pen.new(cairo, context, view.create_pango_layout(DOT))
        draw_lines(view, pen)
        context.restore
      end

      def text_layer?(view, cairo)
        Gtk.cairo_should_draw_window(cairo, view.get_window(:text))
      end

      def draw_lines(view, pen)
        grid = WhitespaceGrid.new(view, @tab_width)
        exact = WhitespaceExact.new(view)
        each_visible_line(view) do |line, text|
          locator = grid.usable? && grid.usable_for?(text) ? grid : exact
          locator.each_mark(line, text) { |mark| draw_mark(pen, mark) }
        end
      end

      # The visible lines with their text, fetched from the buffer in one go.
      def each_visible_line(view)
        rect = view.visible_rect
        first = view.get_line_at_y(rect.y).first.line
        last = view.get_line_at_y(rect.y + rect.height).first.line
        text(view.buffer, first, last).each_with_index { |line, i| yield first + i, line }
      end

      def text(buffer, first, last)
        stop = buffer.get_iter_at_line(last)
        stop.forward_to_line_end unless stop.ends_line
        buffer.get_text(buffer.get_iter_at_line(first), stop, false).split("\n", -1)
      end

      def draw_mark(pen, mark)
        mark.char == ' ' ? draw_dot(pen, mark) : draw_dash(pen, mark)
      end

      def draw_dot(pen, mark)
        Gtk.render_layout(pen.context, pen.cairo, mark.x, mark.y, pen.layout)
      end

      # A thin horizontal line across the whole width of the tab.
      def draw_dash(pen, mark)
        middle = mark.y + (mark.height / 2)
        Gtk.render_line(pen.context, pen.cairo, mark.x + DASH_INSET, middle,
                        mark.x + mark.width - DASH_INSET, middle)
      end
    end
  end
end
