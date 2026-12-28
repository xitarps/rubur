# frozen_string_literal: true

require_relative 'preferences/changes'
require_relative 'preferences/storage'

module Rubur
  module Models
    # User settings (theme, font size, word wrap, tab width...), kept in the
    # YAML file configs.yaml (see Storage).
    class Preferences
      include Changes
      include Storage

      FONT_RANGE = (6..40)
      ZOOM_RANGE = ZoomSettings::RANGE
      TAB_RANGE = (1..16)
      TERMINAL_POSITIONS = %w[bottom top left right].freeze
      SIDEBAR_POSITIONS = %w[left right].freeze
      ZOOM_LEVELS = ZoomSettings::LEVELS
      DEFAULT_TAB_WIDTH = 4
      DEFAULT_FONT_SIZE = 11
      DEFAULT_FONT_FAMILY = 'Monospace'

      attr_reader :theme, :font_size, :font_family, :word_wrap, :show_whitespace,
                  :tab_width, :terminal_position, :sidebar_position,
                  :rulers, :window

      # The names of the colour themes, in the order the Next Theme command cycles.
      def self.themes = ThemeCatalog.current.names

      def initialize(path, data = {})
        @path = path
        @written = nil
        assign_data(data)
      end

      # Falls back to the first theme when the current one is gone (themes.yaml
      # was edited).
      def revalidate_theme
        @theme = self.class.themes.first unless self.class.themes.include?(@theme)
      end

      # The window size as it is now, noted so that configs.yaml shows it.
      def note_window_size(width, height)
        update { @window.resize(width, height) }
      end

      # Zoom is a percentage applied on top of the font size (100% = as set); the
      # editor, the file explorer and the terminal each have their own.
      def zoom_percent(area = :editor) = @zooms[area]
      def zoom_to(percent, area = :editor) = update { @zooms.set(area, percent) }
      def zoom(step, area = :editor) = update { @zooms.step(area, step) }
      def reset_zoom(area = :editor) = zoom_to(ZoomSettings::DEFAULT, area)

      def sidebar_zoom = @zooms[:sidebar]
      def terminal_zoom = @zooms[:terminal]

      # The font sizes actually shown, in points.
      def effective_font_size = @font_size * @zooms[:editor] / 100.0
      def terminal_font_size = @font_size * @zooms[:terminal] / 100.0

      # Called when the window closes with how it looked.
      def save_window(width, height, maximized, panels = {})
        update { @window.store(width, height, maximized, panels) } if @window.remember?
      end

      def toggle_word_wrap = update { @word_wrap = !@word_wrap }

      def toggle_whitespace = update { @show_whitespace = !@show_whitespace }

      def toggle_theme
        names = self.class.themes
        update { @theme = names[((names.index(@theme) || -1) + 1) % names.size] }
      end

      private

      def assign_data(data)
        read_look(data)
        read_layout(data)
        @rulers = RulerSettings.new(data)
        @window = WindowSettings.new(data)
        @word_wrap = data['word_wrap'] == true
        @show_whitespace = data['show_whitespace'] != false
        @tab_width = data.fetch('tab_width', DEFAULT_TAB_WIDTH).to_i.clamp(TAB_RANGE)
      end

      def read_look(data)
        @theme = data['theme']
        revalidate_theme
        @font_size = data.fetch('font_size', DEFAULT_FONT_SIZE).to_i.clamp(FONT_RANGE)
        @font_family = clean_family(data['font_family'])
        @zooms = ZoomSettings.new(data)
      end

      def read_layout(data)
        @terminal_position = terminal_position_from(data['terminal_position'])
        sidebar = data['sidebar_position']
        @sidebar_position = SIDEBAR_POSITIONS.include?(sidebar) ? sidebar : 'left'
      end

      # A family name is put into CSS, so only plain name characters are kept.
      def clean_family(name)
        cleaned = name.to_s.gsub(/[^\p{L}\p{N} ._+-]/, '').squeeze(' ').strip
        cleaned.empty? ? DEFAULT_FONT_FAMILY : cleaned
      end

      def terminal_position_from(value)
        TERMINAL_POSITIONS.include?(value) ? value : TERMINAL_POSITIONS.first
      end

      def update
        yield
        save
      end

      public

      def to_h
        { theme: @theme, font_size: @font_size, font_family: @font_family,
          word_wrap: @word_wrap,
          show_whitespace: @show_whitespace, tab_width: @tab_width,
          terminal_position: @terminal_position, sidebar_position: @sidebar_position,
          **@zooms.to_h, **@rulers.to_h, **@window.to_h }
      end
    end
  end
end
