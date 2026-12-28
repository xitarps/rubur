# frozen_string_literal: true

module Rubur
  module Models
    # Whether to reopen the window as it was closed, and how it was: its size
    # (when not maximized), whether it was maximized and the size of the file
    # explorer and of the terminal panel.
    class WindowSettings
      DEFAULTS = { remember_window: true, window_width: 1100, window_height: 720,
                   window_maximized: false, sidebar_width: 240,
                   terminal_size: nil }.freeze
      MINIMUMS = { window_width: 400, window_height: 300, sidebar_width: 60,
                   terminal_size: 60 }.freeze
      MAX_SIZE = 20_000

      def self.range(key) = (MINIMUMS.fetch(key)..MAX_SIZE)

      def initialize(data = {})
        @values = DEFAULTS.to_h do |key, default|
          [key, normalise(key, data.fetch(key.to_s, default))]
        end
      end

      def [](key) = @values.fetch(key)
      def remember? = @values[:remember_window]

      def remember=(value)
        @values[:remember_window] = value == true
      end

      # Notes how the window was closed; ignored unless remembering is on.
      # +panels+ holds :sidebar_width and :terminal_size (nil entries keep what
      # was stored).
      def store(width, height, maximized, panels = {})
        return unless remember?

        sizes = { window_width: width, window_height: height,
                  window_maximized: maximized, **panels.compact }
        sizes.each { |key, value| @values[key] = normalise(key, value) }
      end

      # A size chosen by hand (Settings, or the window being resized): kept even
      # while remembering the window at close is off.
      def resize(width, height)
        @values[:window_width] = normalise(:window_width, width)
        @values[:window_height] = normalise(:window_height, height)
      end

      def to_h = @values.dup

      private

      def normalise(key, value)
        case key
        when :remember_window then value != false
        when :window_maximized then value == true
        else value&.to_i&.clamp(MINIMUMS.fetch(key), MAX_SIZE)
        end
      end
    end
  end
end
