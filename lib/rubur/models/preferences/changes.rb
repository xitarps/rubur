# frozen_string_literal: true

module Rubur
  module Models
    class Preferences
      # Changing several settings at once, as the Settings window does.
      module Changes
        ZOOM_KEYS = ZoomSettings::AREAS.to_h { |area| [:"zoom_#{area}", area] }.freeze
        CHANGEABLE = %i[theme font_family font_size tab_width word_wrap
                        terminal_position sidebar_position remember_window].freeze

        # Applies the given settings with one save. Unknown names and invalid
        # values leave the current setting alone.
        def change(**values)
          update { values.each { |name, value| assign(name, value) } }
        end

        private

        def assign(name, value)
          return @rulers.set(name, value) if RulerSettings::KEYS.include?(name)
          return @zooms.set(ZOOM_KEYS[name], value) if ZOOM_KEYS.key?(name)
          return @window.resize(*value) if name == :window_size

          send(:"apply_#{name}", value) if CHANGEABLE.include?(name)
        end

        def apply_theme(value) = (@theme = value if self.class.themes.include?(value))
        def apply_font_family(value) = @font_family = clean_family(value)
        def apply_font_size(value) = @font_size = value.to_i.clamp(FONT_RANGE)
        def apply_tab_width(value) = @tab_width = value.to_i.clamp(TAB_RANGE)
        def apply_word_wrap(value) = @word_wrap = value == true
        def apply_remember_window(value) = @window.remember = value

        def apply_sidebar_position(value)
          @sidebar_position = value if SIDEBAR_POSITIONS.include?(value)
        end

        def apply_terminal_position(value)
          @terminal_position = value if TERMINAL_POSITIONS.include?(value)
        end
      end
    end
  end
end
