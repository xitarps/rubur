# frozen_string_literal: true

module Rubur
  module Views
    # An embedded terminal (VTE) running the user's shell. Emits :exited when
    # the shell ends, so the window can close the panel.
    class TerminalView
      include Observable

      SCROLLBACK = 5000
      # ANSI colours (8 normal, 8 bright) light enough to read on dark themes.
      DARK_PALETTE = %w[
        #2e3436 #ff5f5f #8ae234 #fce94f #729fcf #ad7fa8 #34e2e2 #d3d7cf
        #555753 #ff8080 #b5f46c #fff27a #9fc5f0 #d0a0cc #6ff7f7 #ffffff
      ].freeze

      attr_reader :widget

      def initialize
        VteBindings.load!
        @pointer = VteBindings.vte_terminal_new
        @terminal = Gtk::Widget.wrap(@pointer)
        @pid = nil
        VteBindings.vte_terminal_set_scrollback_lines(@pointer, SCROLLBACK)
        @terminal.signal_connect('child-exited') { shell_ended }
        WheelZoom.new.connect(@terminal) { |step| emit(:zoom, step) }
        @widget = Gtk::Box.new(:vertical, 0)
        @widget.style_context.add_class('rubur-terminal')
        @widget.pack_start(@terminal, true, true, 0)
      end

      def running? = !@pid.nil?

      # Starts the shell in +directory+ unless one is already running.
      def start(directory)
        return if running?

        argv = argv_pointer(ENV.fetch('SHELL', '/bin/bash'))
        pid = FFI::MemoryPointer.new(:int)
        spawned = spawn(directory, argv, pid)
        @pid = pid.read_int if spawned.positive?
      end

      def focus = @terminal.grab_focus

      def stop
        Process.kill('HUP', @pid) if running?
      rescue Errno::ESRCH
        @pid = nil
      end

      def theme=(theme)
        colors = %i[foreground background].map { |key| rgba(theme.color(key)) }
        palette = theme.dark? ? palette_pointer : nil
        size = palette ? DARK_PALETTE.size : 0
        VteBindings.vte_terminal_set_colors(@pointer, colors[0], colors[1], palette, size)
      end

      def font=(description)
        font = Pango::FontDescription.from_string(description)
        VteBindings.vte_terminal_set_font(@pointer, font.to_ptr)
      end

      private

      def spawn(directory, argv, pid)
        VteBindings.vte_terminal_spawn_sync(
          @pointer, 0, directory, argv, nil, VteBindings::SEARCH_PATH,
          nil, nil, pid, nil, nil
        )
      end

      def argv_pointer(shell)
        FFI::MemoryPointer.new(:pointer, 2).tap do |argv|
          argv.put_pointer(0, FFI::MemoryPointer.from_string(shell))
          argv.put_pointer(FFI::Pointer.size, FFI::Pointer::NULL)
        end
      end

      # GdkRGBA is four doubles: red, green, blue, alpha.
      def palette_pointer
        values = DARK_PALETTE.flat_map { |hex| channels(hex) + [1.0] }
        FFI::MemoryPointer.new(:double, values.size).tap { |p| p.put_array_of_double(0, values) }
      end

      def channels(hex) = hex.delete('#').scan(/../).map { |pair| pair.to_i(16) / 255.0 }

      def rgba(hex)
        color = Gdk::RGBA.new
        color.parse(hex)
        color.to_ptr
      end

      def shell_ended
        @pid = nil
        emit(:exited)
      end
    end
  end
end
