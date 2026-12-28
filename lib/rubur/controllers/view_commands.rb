# frozen_string_literal: true

module Rubur
  module Controllers
    # View menu commands of ApplicationController (needs @preferences,
    # @style, @editors and @window).
    module ViewCommands
      def toggle_sidebar = @window.toggle_sidebar
      def about = Views::AboutDialog.run(@window.window)

      def toggle_terminal
        if @window.terminal_visible?
          @window.hide_terminal
          focus_editor
        else
          @window.show_terminal(terminal_directory)
        end
      end

      def new_terminal = @window.new_terminal(terminal_directory)

      def reopen_terminal
        return notice('No closed terminal to reopen') unless @window.terminal.reopenable?

        @window.new_terminal
      end

      def toggle_word_wrap
        @preferences.toggle_word_wrap
        apply_preferences
      end

      def toggle_whitespace
        @preferences.toggle_whitespace
        apply_preferences
      end

      def settings
        answer = Views::SettingsDialog.new(@window.window, settings_values,
                                           settings_choices).run
        return open_configs if answer == :configs
        return unless answer

        @preferences.change(**answer)
        apply_preferences
        apply_window_size
      end

      def toggle_theme
        @preferences.toggle_theme
        apply_preferences
      end

      private

      def settings_values
        { tab_width: @preferences.tab_width, font_size: @preferences.font_size,
          font_family: @preferences.font_family,
          terminal_position: @preferences.terminal_position,
          sidebar_position: @preferences.sidebar_position,
          word_wrap: @preferences.word_wrap, theme: @preferences.theme,
          remember_window: @preferences.window.remember?, window_size: @window.size,
          **zoom_values,
          **@preferences.rulers.to_h }
      end

      def zoom_values
        Models::ZoomSettings::AREAS.to_h do |area|
          [:"zoom_#{area}", @preferences.zoom_percent(area)]
        end
      end

      def settings_choices
        { tab_width: Models::Preferences::TAB_RANGE,
          font_size: Models::Preferences::FONT_RANGE,
          themes: Models::Preferences.themes,
          terminal_positions: Models::Preferences::TERMINAL_POSITIONS,
          sidebar_positions: Models::Preferences::SIDEBAR_POSITIONS,
          ruler_columns: Models::RulerSettings::COLUMN_RANGE,
          zoom_range: Models::ZoomSettings::RANGE, configs_path: @preferences.path,
          window_width: Models::WindowSettings.range(:window_width),
          window_height: Models::WindowSettings.range(:window_height) }
      end

      # The terminal opens in the current file's folder, else the open folder.
      def terminal_directory
        path = current_editor&.document&.path
        candidates = [path && File.dirname(path), @workspace.root, Dir.home]
        candidates.compact.find { |dir| File.directory?(dir) }
      end

      def focus_editor
        view = current_editor&.view
        view&.widget&.grab_focus
      end
    end
  end
end
