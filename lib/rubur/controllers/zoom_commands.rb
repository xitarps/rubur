# frozen_string_literal: true

module Rubur
  module Controllers
    # Zoom commands of ApplicationController (need @preferences and
    # #apply_preferences). +area+ is :editor, :sidebar or :terminal.
    module ZoomCommands
      def zoom_in = zoom(1)
      def zoom_out = zoom(-1)
      def zoom_reset = zoom_to(Models::ZoomSettings::DEFAULT)

      # Zooms by +step+ notches (a mouse wheel click is one).
      def zoom(step, area = :editor)
        @preferences.zoom(step, area)
        apply_preferences
      end

      # Sets the zoom to a percentage (the status bar menus).
      def zoom_to(percent, area = :editor)
        @preferences.zoom_to(percent, area)
        apply_preferences
      end
    end
  end
end
