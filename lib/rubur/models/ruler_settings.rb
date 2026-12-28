# frozen_string_literal: true

module Rubur
  module Models
    # The vertical guide lines of the editor: two fixed ones (90 and 120
    # characters) and one with a column of the user's choice, each of which can
    # be switched on separately.
    class RulerSettings
      FIXED = { ruler_narrow: 90, ruler_wide: 120 }.freeze
      KEYS = %i[ruler_narrow ruler_wide ruler_custom ruler_column].freeze
      COLUMN_RANGE = (1..500)
      DEFAULT = { ruler_narrow: false, ruler_wide: false, ruler_custom: false,
                  ruler_column: 100 }.freeze

      def initialize(data = {})
        @values = KEYS.to_h { |key| [key, nil] }
        KEYS.each { |key| set(key, data.fetch(key.to_s, DEFAULT[key])) }
      end

      def [](key) = @values.fetch(key)

      def set(key, value)
        @values[key] = key == :ruler_column ? column(value) : value == true
      end

      # The columns to draw, from left to right.
      def columns
        fixed = FIXED.select { |key, _| @values[key] }.values
        fixed << @values[:ruler_column] if @values[:ruler_custom]
        fixed.uniq.sort
      end

      def to_h = @values.dup

      private

      def column(value) = value.to_i.clamp(COLUMN_RANGE)
    end
  end
end
