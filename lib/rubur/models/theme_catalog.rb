# frozen_string_literal: true

require 'yaml'
require 'fileutils'

module Rubur
  module Models
    # The colour themes: the ones shipped in themes.yaml plus those in the user's
    # themes.yaml, which can change a built-in theme (same name) or add a new one.
    # A theme may say "extends: other" and give only the colours that differ.
    class ThemeCatalog
      Entry = Struct.new(:name, :label, :dark, :colors)

      BUILT_IN = File.join(__dir__, 'themes.yaml')
      KEYS = %i[background foreground selection whitespace current_line gutter_fg
                gutter_active chrome_bg chrome_fg sidebar_bg tab_bg accent accent_fg
                match current_match keyword keyword_def keyword_flow string comment
                number symbol constant function variable].freeze
      COLOR = /\A#\h{6}(\h{2})?\z/
      NAME = /\A[\w-]+\z/
      HEADER = <<~TEXT
        # Rubur colour themes: change one, or add your own at the end. Rubur picks
        # up the changes when you save. A theme looks like this:
        #
        #   my-theme:
        #     label: My theme        # shown in Settings
        #     dark: true             # dark or light interface
        #     extends: dark          # optional: start from another theme
        #     colors:
        #       background: "#101010"   # always in quotes (a bare # starts a comment)
        #
        # Colours are "#rrggbb". Names: background, foreground, selection, whitespace,
        # current_line, gutter_fg, gutter_active, chrome_bg, chrome_fg, sidebar_bg,
        # tab_bg, accent, accent_fg, match, current_match, keyword, keyword_def,
        # keyword_flow, string, comment, number, symbol, constant, function, variable.
      TEXT

      attr_reader :error

      class << self
        def current = @current ||= load
        def reload = @current = load

        def load(path = AppPaths.themes)
          user, error = read_user(path)
          new(YAML.safe_load_file(BUILT_IN), user, error)
        end

        # Writes the built-in themes to +path+ for the user to edit, unless it exists.
        def ensure_user_file(path = AppPaths.themes)
          return if File.exist?(path)

          FileUtils.mkdir_p(File.dirname(path))
          File.write(path, "#{HEADER}\n#{File.read(BUILT_IN).delete_prefix("---\n")}")
        rescue SystemCallError
          nil
        end

        private

        def read_user(path)
          return [{}, nil] unless File.exist?(path)

          data = YAML.safe_load_file(path, aliases: false)
          data.is_a?(Hash) ? [data, nil] : [{}, nil]
        rescue Psych::Exception, SystemCallError => e
          [{}, e.message.lines.first.to_s.strip]
        end
      end

      def initialize(built_in, user = {}, error = nil)
        @entries = {}
        @error = error
        [built_in, user].each do |source|
          source.each { |name, spec| add(name.to_s, spec) }
        end
      end

      def names = @entries.keys
      def include?(name) = @entries.key?(name)
      def fetch(name) = @entries.fetch(name)
      def labels = @entries.transform_values(&:label)

      private

      def add(name, spec)
        return unless name.match?(NAME) && spec.is_a?(Hash)

        base = @entries[spec['extends'].to_s] || @entries['dark']
        colors = (base&.colors || {}).merge(valid_colors(spec['colors']))
        @entries[name] = build(name, spec, base, colors) if complete?(colors)
      end

      def complete?(colors) = KEYS.all? { |key| colors.key?(key) }

      def build(name, spec, base, colors)
        Entry.new(name, label_for(spec, name), dark_for(spec, base), colors.freeze)
      end

      def valid_colors(colors)
        return {} unless colors.is_a?(Hash)

        colors.to_h { |key, value| [key.to_s.to_sym, value.to_s] }
              .select { |key, value| KEYS.include?(key) && value.match?(COLOR) }
      end

      def label_for(spec, name)
        label = spec['label'].to_s.strip
        label.empty? ? name.capitalize : label
      end

      def dark_for(spec, base)
        return spec['dark'] == true if spec.key?('dark')

        base ? base.dark : true
      end
    end
  end
end
