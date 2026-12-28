# frozen_string_literal: true

require 'yaml'

module Rubur
  module Models
    # The text of configs.yaml: a commented, grouped list of "name: value" lines.
    module ConfigFormat
      class Invalid < StandardError; end

      HEADER = <<~TEXT
        # Rubur settings. Edit and save: Rubur applies the changes at once, and what
        # you change in the Settings window is written back here. Delete a line to
        # get its default back. Colour themes live in themes.yaml, next to this file.
      TEXT
      SECTIONS = {
        'Look' => %i[theme font_family font_size tab_width word_wrap show_whitespace],
        'Zoom (percent)' => %i[zoom sidebar_zoom terminal_zoom],
        'Layout' => %i[terminal_position sidebar_position ruler_narrow ruler_wide
                       ruler_custom ruler_column],
        'Window' => %i[remember_window window_width window_height window_maximized
                       sidebar_width terminal_size]
      }.freeze

      def self.dump(values)
        [HEADER, *SECTIONS.map { |title, keys| section(title, keys, values) }].join("\n")
      end

      # The settings in +text+ as a Hash with string keys; raises Invalid.
      def self.parse(text)
        data = YAML.safe_load(text, aliases: false)
        return {} if data.nil?
        raise Invalid, 'expected lines like "theme: dark"' unless data.is_a?(Hash)

        data.transform_keys(&:to_s)
      rescue Psych::Exception => e
        raise Invalid, e.message.sub(/\A\(<unknown>\): /, '')
      end

      def self.section(title, keys, values)
        lines = keys.filter_map do |key|
          YAML.dump(key.to_s => values[key]).delete_prefix("---\n") if values.key?(key)
        end
        "# #{title}\n#{lines.join}"
      end
      private_class_method :section
    end
  end
end
