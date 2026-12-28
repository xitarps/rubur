# frozen_string_literal: true

module Rubur
  module Views
    # The three zoom percentages of the Settings window: editor, file explorer
    # and terminal.
    class ZoomFields
      LABELS = { editor: 'Editor', sidebar: 'Explorer', terminal: 'Terminal' }.freeze

      attr_reader :widget

      def initialize(values, range)
        @spins = LABELS.to_h { |area, _| [area, spin(values[:"zoom_#{area}"], range)] }
        @widget = build_row
      end

      def values = @spins.to_h { |area, spin| [:"zoom_#{area}", spin.value_as_int] }

      private

      def build_row
        Gtk::Box.new(:horizontal, 10).tap do |row|
          @spins.each do |area, spin|
            row.pack_start(Gtk::Label.new(LABELS[area]), false, false, 0)
            row.pack_start(spin, false, false, 0)
          end
          row.pack_start(Gtk::Label.new('%'), false, false, 0)
        end
      end

      def spin(value, range)
        Gtk::SpinButton.new_with_range(range.min, range.max, 10).tap { |s| s.value = value }
      end
    end
  end
end
