# frozen_string_literal: true

module Rubur
  module Views
    # The colour palettes of the themes, from the ThemeCatalog (themes.yaml and
    # the user's themes.yaml).
    module ThemePalettes
      # name => [palette, dark?] for every theme.
      def self.all
        catalog = Models::ThemeCatalog.current
        catalog.names.to_h do |name|
          entry = catalog.fetch(name)
          [name, [entry.colors, entry.dark]]
        end
      end

      # name => label shown in the settings window.
      def self.labels = Models::ThemeCatalog.current.labels
    end
  end
end
