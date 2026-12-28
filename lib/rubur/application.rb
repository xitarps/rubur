# frozen_string_literal: true

module Rubur
  # Composition root: loads GTK, wires models, views and controllers.
  class Application
    USAGE = 'Usage: rubur [file-or-folder ...]'

    def self.run(argv)
      return puts(USAGE) if %w[-h --help].include?(argv.first)

      GtkRuntime.load!
      new.start(argv)
    rescue GtkRuntime::MissingLibrary => e
      abort("rubur: #{e.message}")
    end

    def start(paths)
      window = Views::MainWindow.new(Controllers::MenuSpec::MENUS)
      window.window.signal_connect('destroy') { Gtk.main_quit }
      build_controller(window).start(paths)
      window.show
      Gtk.main
    end

    private

    def build_controller(window)
      Models::ThemeCatalog.ensure_user_file
      preferences = Models::Preferences.load
      preferences.write_if_missing
      Controllers::ApplicationController.new(
        workspace: Models::Workspace.new, window: window,
        preferences: preferences, style: Views::AppStyle.new
      )
    end
  end
end
