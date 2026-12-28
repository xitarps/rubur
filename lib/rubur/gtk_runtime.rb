# frozen_string_literal: true

module Rubur
  # Loads GTK 3 (through gir_ffi) and explains what to install when it fails.
  module GtkRuntime
    # Raised when GTK cannot be loaded; the message tells how to fix it.
    class MissingLibrary < StandardError; end

    HARFBUZZ = 'libharfbuzz-gobject.so.0'
    VENDOR_DIR = File.expand_path('../../vendor/lib', __dir__)
    HARFBUZZ_HINT = 'Install it with: sudo apt install libharfbuzz-gobject0'
    GEM_HINT = 'Install it with: gem install gir_ffi-gtk'

    def self.load!
      use_malloc_for_gslice
      require 'ffi'
      ensure_harfbuzz
      require 'gir_ffi-gtk3'
      init_gtk
    rescue LoadError => e
      raise MissingLibrary, explain(e)
    end

    # gir_ffi allocates boxed structs (e.g. Gtk::TextIter) with malloc but frees
    # them with g_boxed_free, which uses GSlice. Without this setting, the first
    # GC that finalizes such a struct aborts with "GSlice: assertion failed".
    def self.use_malloc_for_gslice
      ENV['G_SLICE'] ||= 'always-malloc'
    end

    def self.init_gtk
      ready, = Gtk.init_check
      raise MissingLibrary, 'No display found (is DISPLAY set?).' unless ready
    end

    # Pango needs libharfbuzz-gobject; fall back to the copy in vendor/lib.
    # The handle is kept in @harfbuzz so the library stays loaded.
    def self.ensure_harfbuzz
      @harfbuzz = open_library(HARFBUZZ) ||
                  open_library(File.join(VENDOR_DIR, HARFBUZZ))
    end

    def self.open_library(name)
      flags = FFI::DynamicLibrary::RTLD_LAZY | FFI::DynamicLibrary::RTLD_GLOBAL
      FFI::DynamicLibrary.open(name, flags)
    rescue LoadError
      nil
    end

    def self.explain(error)
      if error.message.include?('harfbuzz')
        "Missing library libharfbuzz-gobject. #{HARFBUZZ_HINT}"
      else
        "Could not load GTK 3 for Ruby (#{error.message}). #{GEM_HINT}"
      end
    end
  end
end
