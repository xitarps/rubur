# frozen_string_literal: true

module Rubur
  module Controllers
    # configs.yaml and themes.yaml as part of the application: what happens when
    # they change on disk, and opening configs.yaml from Settings (needs
    # @preferences, @window, @workspace and the ApplicationController helpers).
    module ConfigCommands
      private

      def connect_config
        @config_sync = ConfigSync.new(on_configs: -> { configs_changed },
                                      on_themes: -> { themes_changed })
        @window.on(:resized) { |*size| @preferences.note_window_size(*size) }
      end

      def open_configs
        @preferences.write_if_missing
        open_path(@preferences.path)
      end

      def configs_changed
        @workspace.documents_under(@preferences.path).each(&:refresh_from_disk)
        changed = @preferences.reload
        return if changed.empty?

        apply_preferences
        apply_window_size if changed.intersect?(%i[window_width window_height])
      rescue Models::ConfigFormat::Invalid => e
        notice("configs.yaml: #{e.message}")
      end

      def themes_changed
        @workspace.documents_under(Models::AppPaths.themes).each(&:refresh_from_disk)
        Models::ThemeCatalog.reload
        Views::Theme.reset!
        @preferences.revalidate_theme
        apply_preferences
        error = Models::ThemeCatalog.current.error
        notice("themes.yaml: #{error}") if error
      end

      # Makes the window the size the settings say, if it is not that already.
      def apply_window_size
        width, height = @preferences.window.to_h.values_at(:window_width, :window_height)
        @window.resize_to(width, height) unless @window.size == [width, height]
      end
    end
  end
end
