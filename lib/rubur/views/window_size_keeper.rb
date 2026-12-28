# frozen_string_literal: true

module Rubur
  module Views
    # Knows the size to reopen a window with: its own size, or the last one seen
    # while it was not maximized.
    class WindowSizeKeeper
      DEFAULT_SIZE = [1100, 720].freeze
      SETTLE_MS = 300

      # The block is called with (width, height) once a resize settles.
      def initialize(window, &on_resized)
        @window = window
        @on_resized = on_resized
        @normal_size = DEFAULT_SIZE
        @timer = nil
        window.set_default_size(*DEFAULT_SIZE)
        window.signal_connect('size-allocate') { check_later }
      end

      # Opens at +width+ x +height+ (kept inside the screen), maximized or not.
      # Call before the window is shown.
      def restore(width, height, maximized)
        screen = Gdk::Screen.get_default
        @normal_size = [width.clamp(1, screen.width), height.clamp(1, screen.height)]
        @window.set_default_size(*@normal_size)
        @window.maximize if maximized
      end

      # Makes the window this size (leaving the maximized state if need be).
      def resize(width, height)
        @window.unmaximize if @window.is_maximized
        @normal_size = [width, height]
        @window.resize(width, height)
      end

      # [width, height, maximized] to save when the window closes.
      def state = [*current_size, @window.is_maximized]

      private

      def current_size
        return @normal_size if @window.is_maximized

        [@window.allocated_width, @window.allocated_height]
      end

      def note_size
        @normal_size = current_size
        @on_resized&.call(*@normal_size)
      end

      # Maximizing sends a size change before the window state, so the size is
      # noted only after things settle, and not if the window ended up maximized.
      def check_later
        return if @timer

        @timer = GLib.timeout_add(GLib::PRIORITY_DEFAULT, SETTLE_MS) do
          @timer = nil
          note_size unless @window.is_maximized
          false
        end
      end
    end
  end
end
