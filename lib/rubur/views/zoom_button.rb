# frozen_string_literal: true

module Rubur
  module Views
    # A zoom indicator for the status bar ("Editor 125%"). Clicking it opens a
    # menu with "reset to default" and the usual levels; the choice is emitted
    # as :selected(percent).
    class ZoomButton
      include Observable

      LEVELS = Models::Preferences::ZOOM_LEVELS
      DEFAULT = 100

      attr_reader :widget

      def initialize(name, tooltip)
        @name = name
        @label = Gtk::Label.new('')
        @widget = Gtk::EventBox.new
        @widget.add(@label)
        @widget.tooltip_text = tooltip
        @widget.signal_connect('button-press-event') { show_menu || true }
        self.percent = DEFAULT
      end

      def percent=(value)
        @percent = value
        @label.text = "#{@name} #{value}%"
      end

      private

      # A popover attached to the label, opening above it (the bar is at the
      # bottom of the window), so it can never end up away from the editor.
      def show_menu
        @popover ||= build_popover
        @popover.children&.each { |child| @popover.remove(child) }
        @popover.add(menu_box)
        @popover.popup
      end

      def build_popover
        Gtk::Popover.new(@widget).tap do |popover|
          popover.position = :top
          popover.style_context.add_class('rubur-popup')
        end
      end

      def menu_box
        Gtk::Box.new(:vertical, 2).tap do |box|
          box.border_width = 6
          box.pack_start(item("Reset to default (#{DEFAULT}%)", DEFAULT), false, false, 0)
          box.pack_start(Gtk::Separator.new(:horizontal), false, false, 4)
          LEVELS.each do |level|
            box.pack_start(item(level_label(level), level), false, false, 0)
          end
          box.show_all
        end
      end

      def level_label(level) = level == @percent ? "\u2713 #{level}%" : "#{level}%"

      def item(text, level)
        Gtk::Button.new_with_label(text).tap do |button|
          button.relief = :none
          button.child.xalign = 0.0
          button.signal_connect('clicked') do
            @popover.popdown
            emit(:selected, level)
          end
        end
      end
    end
  end
end
