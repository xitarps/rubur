# frozen_string_literal: true

module Rubur
  module Views
    # Turns mouse-wheel events into whole zoom steps. A wheel click is one
    # step; a touchpad sends many small "smooth" deltas, which add up until
    # they make a whole step.
    class WheelZoom
      def initialize
        @pending = 0.0
      end

      # Makes Ctrl + wheel over +widget+ zoom instead of scroll: the block gets
      # +1 or -1 for each step.
      def connect(widget)
        widget.signal_connect('scroll-event') do |_, event|
          next false unless event.state[:control_mask]

          zoom = step(event.direction, event.delta_y)
          yield zoom unless zoom.zero?
          true
        end
      end

      # direction: :up, :down or :smooth; returns +1 (zoom in), -1 or 0.
      def step(direction, delta_y)
        @pending += amount(direction, delta_y)
        whole = @pending.truncate
        @pending -= whole
        -whole
      end

      private

      # Scrolling up is a negative amount, as in GDK's smooth deltas.
      def amount(direction, delta_y)
        case direction
        when :up then -1.0
        when :down then 1.0
        when :smooth then delta_y
        else 0.0
        end
      end
    end
  end
end
