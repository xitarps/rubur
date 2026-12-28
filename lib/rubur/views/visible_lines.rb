# frozen_string_literal: true

module Rubur
  module Views
    # The first and last line showing in a text view. Before the view has a size
    # (or while GTK still thinks it is as tall as the whole text) it answers with a
    # screenful or two, never the whole file.
    class VisibleLines
      FIRST_SCREEN = 1200
      TALLEST = 3000

      def initialize(text_view)
        @view = text_view
      end

      def call
        rect = @view.visible_rect
        height = rect.height < 100 ? FIRST_SCREEN : [rect.height, TALLEST].min
        [@view.get_line_at_y(rect.y).first.line,
         @view.get_line_at_y(rect.y + height).first.line]
      end
    end
  end
end
