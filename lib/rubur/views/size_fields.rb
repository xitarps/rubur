# frozen_string_literal: true

module Rubur
  module Views
    # The window's width and height in the Settings window.
    class SizeFields
      attr_reader :widget

      def initialize(values, choices)
        width, height = values[:window_size]
        @width = spin(width, choices[:window_width])
        @height = spin(height, choices[:window_height])
        @widget = Gtk::Box.new(:horizontal, 8)
        [@width, Gtk::Label.new("\u00D7"), @height, Gtk::Label.new('px')].each do |item|
          @widget.pack_start(item, false, false, 0)
        end
      end

      def values = [@width.value_as_int, @height.value_as_int]

      private

      def spin(value, range)
        Gtk::SpinButton.new_with_range(range.min, range.max, 10).tap { |s| s.value = value }
      end
    end
  end
end
