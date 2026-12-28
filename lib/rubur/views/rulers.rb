# frozen_string_literal: true

module Rubur
  module Views
    # Draws thin vertical guide lines at given columns (in characters) of a
    # text view. They are only painted over the text, never part of it.
    # The colour comes from the "rubur-ruler" CSS class of the theme.
    class Rulers
      SCALE = 1024.0

      def initialize(text_view)
        @view = text_view
        @columns = []
        @view.signal_connect_after('draw') do |view, cairo|
          draw(view, cairo)
          false
        end
      end

      def columns=(columns)
        @columns = columns
        @view.queue_draw
      end

      private

      def draw(view, cairo)
        return unless drawable?(view, cairo)

        context = view.style_context
        context.save
        context.add_class('rubur-ruler')
        width = char_width(view)
        @columns.each { |column| line(view, cairo, context, column * width) }
        context.restore
      end

      def drawable?(view, cairo)
        @columns.any? && Gtk.cairo_should_draw_window(cairo, view.get_window(:text))
      end

      def line(view, cairo, context, offset)
        x = text_x(view, offset).round + 0.5
        Gtk.render_line(context, cairo, x, 0, x, view.allocated_height)
      end

      # Widget x of a point +offset+ pixels into the text, whatever the scroll.
      def text_x(view, offset)
        x, = view.buffer_to_window_coords(:text, view.left_margin + offset, 0)
        x + view.border_window_size(:left)
      end

      def char_width(view)
        view.create_pango_layout('0').get_size.first / SCALE
      end
    end
  end
end
