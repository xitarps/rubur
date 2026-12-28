# frozen_string_literal: true

module Rubur
  module Views
    # Installs the theme's CSS for the whole application.
    class AppStyle
      def initialize
        @provider = Gtk::CssProvider.new
        Gtk::StyleContext.add_provider_for_screen(
          Gdk::Screen.get_default, @provider, Gtk::STYLE_PROVIDER_PRIORITY_USER
        )
      end

      def apply(theme, font_size, font_family = 'Monospace')
        @provider.load_from_data(theme.css(font_size, font_family))
        Gtk::Settings.get_default.gtk_application_prefer_dark_theme = theme.dark?
      end
    end
  end
end
