# frozen_string_literal: true

require 'ffi'

module Rubur
  module Views
    # The few libvte-2.91 calls the terminal panel needs. gir_ffi has no VTE
    # typelib on this system, so the C library is called directly.
    #
    # The library is loaded by #load!, not when this file is required: loading
    # it pulls in GLib, and GtkRuntime must set G_SLICE before that happens.
    module VteBindings
      SEARCH_PATH = 4

      class << self
        include FFI::Library

        def load!
          return if @loaded

          ffi_lib 'libvte-2.91.so.0'
          attach_calls
          @loaded = true
        end

        private

        def attach_calls
          attach_function :vte_terminal_new, [], :pointer
          attach_function :vte_terminal_spawn_sync, spawn_arguments, :int
          attach_function :vte_terminal_set_font, %i[pointer pointer], :void
          attach_function :vte_terminal_set_colors,
                          %i[pointer pointer pointer pointer long], :void
          attach_function :vte_terminal_set_scrollback_lines, %i[pointer long], :void
        end

        def spawn_arguments
          %i[pointer int string pointer pointer int pointer pointer pointer pointer
             pointer]
        end
      end
    end
  end
end
