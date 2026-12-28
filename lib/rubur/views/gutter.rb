# frozen_string_literal: true

module Rubur
  module Views
    # Line numbers drawn in the left border window of a text view.
    class Gutter
      PADDING = 12
      MIN_DIGITS = 3
      # +origin+ is [line, y, height] of the first visible line when lines stack at
      # a fixed height, nil when they wrap.
      Pen = Struct.new(:view, :cairo, :context, :layout, :current, :origin)

      def initialize(text_view)
        @view = text_view
        @digits = 0
        @view.signal_connect_after('draw') { |view, cairo| draw(view, cairo) && false }
        @view.buffer.signal_connect_after('changed') { update_width }
        @view.buffer.signal_connect_after('notify::cursor-position') { @view.queue_draw }
        update_width
      end

      def update_width
        digits = [@view.buffer.line_count.to_s.length, MIN_DIGITS].max
        return if digits == @digits

        @digits = digits
        @view.set_border_window_size(:left, number_width + (PADDING * 2))
      end

      private

      def number_width
        @view.create_pango_layout('9' * @digits).get_pixel_size.first
      end

      def draw(view, cairo)
        return unless Gtk.cairo_should_draw_window(cairo, view.get_window(:left))

        context = view.style_context
        context.save
        context.add_class('rubur-gutter')
        Gtk.render_background(context, cairo, 0, 0, view.border_window_size(:left),
                              view.allocated_height)
        paint_numbers(view, cairo, context)
        context.restore
      end

      # Numbers every visible line, including the empty last line after a final
      # newline (where the cursor can be).
      def paint_numbers(view, cairo, context)
        rect = view.visible_rect
        first = view.get_line_at_y(rect.y).first.line
        last = view.get_line_at_y(rect.y + rect.height).first.line
        pen = pen_for(view, cairo, context, first)
        (first..last).each { |line| draw_number(pen, line) }
      end

      def pen_for(view, cairo, context, first)
        current = view.buffer.get_iter_at_mark(view.buffer.get_insert).line
        origin = [first, *metrics(view, first)] if view.wrap_mode == :none
        Pen.new(view, cairo, context, number_layout(view), current, origin)
      end

      def draw_number(pen, line)
        pen.layout.set_text((line + 1).to_s, -1)
        active = line == pen.current
        pen.context.add_class('rubur-gutter-active') if active
        Gtk.render_layout(pen.context, pen.cairo, PADDING, window_y(pen, line),
                          pen.layout)
        pen.context.remove_class('rubur-gutter-active') if active
      end

      # Window y and height of a line.
      def metrics(view, line)
        y, height = view.get_line_yrange(view.buffer.get_iter_at_line(line))
        [view.buffer_to_window_coords(:left, 0, y).last, height]
      end

      # Lines are as tall as each other, so unless they wrap only the first
      # visible one is asked about.
      def window_y(pen, line)
        return metrics(pen.view, line).first unless pen.origin

        first, y, height = pen.origin
        y + ((line - first) * height)
      end

      # One layout for all the numbers of a frame, right aligned in the column.
      def number_layout(view)
        view.create_pango_layout('').tap do |layout|
          layout.alignment = :right
          layout.width = number_width * Pango::SCALE
        end
      end
    end
  end
end
