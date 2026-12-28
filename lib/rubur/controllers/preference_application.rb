# frozen_string_literal: true

module Rubur
  module Controllers
    # Pushes the saved preferences into the window and the editors (needs
    # @preferences, @style, @window and @editors).
    module PreferenceApplication
      private

      def theme = Views::Theme.named(@preferences.theme)

      def apply_terminal_preferences
        @window.terminal.theme = theme
        family = @preferences.font_family
        @window.terminal.font = "#{family} #{@preferences.terminal_font_size}"
        @window.terminal_position = @preferences.terminal_position
      end

      def apply_layout_preferences
        @window.sidebar_position = @preferences.sidebar_position
        @window.sidebar.zoom = @preferences.sidebar_zoom
        @window.search.zoom = @preferences.sidebar_zoom
        Models::ZoomSettings::AREAS.each do |area|
          @window.status_bar.show_zoom(area, @preferences.zoom_percent(area))
        end
      end

      def apply_preferences
        @style.apply(theme, @preferences.effective_font_size, @preferences.font_family)
        apply_terminal_preferences
        apply_layout_preferences
        @editors.each { |editor| apply_editor_preferences(editor.view) }
      end

      def apply_editor_preferences(view)
        view.theme = theme
        view.word_wrap = @preferences.word_wrap
        view.show_whitespace = @preferences.show_whitespace
        view.tab_width = @preferences.tab_width
        view.rulers = @preferences.rulers.columns
      end
    end
  end
end
