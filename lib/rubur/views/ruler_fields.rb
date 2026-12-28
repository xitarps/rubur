# frozen_string_literal: true

module Rubur
  module Views
    # The three "vertical ruler" options of the Settings window: 90, 120 and a
    # custom column.
    class RulerFields
      attr_reader :widget

      def initialize(values, column_range)
        @ninety = check('90 characters', values[:ruler_narrow])
        @hundred_twenty = check('120 characters', values[:ruler_wide])
        @custom = check('Custom:', values[:ruler_custom])
        @column = spin(values[:ruler_column], column_range)
        @column.sensitive = @custom.active
        @custom.signal_connect('toggled') { @column.sensitive = @custom.active }
        @widget = build_box
      end

      def values
        { ruler_narrow: @ninety.active, ruler_wide: @hundred_twenty.active,
          ruler_custom: @custom.active, ruler_column: @column.value_as_int }
      end

      private

      def build_box
        Gtk::Box.new(:vertical, 4).tap do |box|
          box.pack_start(@ninety, false, false, 0)
          box.pack_start(@hundred_twenty, false, false, 0)
          box.pack_start(custom_row, false, false, 0)
        end
      end

      def custom_row
        Gtk::Box.new(:horizontal, 8).tap do |row|
          row.pack_start(@custom, false, false, 0)
          row.pack_start(@column, false, false, 0)
          row.pack_start(Gtk::Label.new('characters'), false, false, 0)
        end
      end

      def check(text, active)
        Gtk::CheckButton.new_with_label(text).tap { |button| button.active = active }
      end

      def spin(value, range)
        Gtk::SpinButton.new_with_range(range.min, range.max, 1).tap { |s| s.value = value }
      end
    end
  end
end
