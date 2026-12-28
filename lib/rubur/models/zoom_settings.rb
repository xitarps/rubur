# frozen_string_literal: true

module Rubur
  module Models
    # The zoom of each area as a percentage (100 = normal): the editor, the file
    # explorer and the terminal each have their own.
    class ZoomSettings
      AREAS = %i[editor sidebar terminal].freeze
      RANGE = (30..400)
      STEP = 10
      DEFAULT = 100
      LEVELS = [50, 75, 100, 125, 150, 175, 200].freeze

      def initialize(data = {})
        @percents = AREAS.to_h { |area| [area, clamp(data.fetch(key(area), DEFAULT))] }
      end

      def [](area) = @percents.fetch(area)

      def set(area, percent)
        @percents.fetch(area)
        @percents[area] = clamp(percent)
      end

      def step(area, steps) = set(area, self[area] + (steps * STEP))

      # The editor's is stored as "zoom"; the others as "<area>_zoom".
      def to_h = AREAS.to_h { |area| [key(area).to_sym, @percents[area]] }

      private

      def key(area) = area == :editor ? 'zoom' : "#{area}_zoom"
      def clamp(percent) = percent.to_i.clamp(RANGE)
    end
  end
end
