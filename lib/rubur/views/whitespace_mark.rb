# frozen_string_literal: true

module Rubur
  module Views
    # A space or a tab to mark: its place and size in widget coordinates.
    WhitespaceMark = Struct.new(:char, :x, :y, :width, :height)
    # The characters that get a marker.
    WhitespaceMark::CHARS = [' ', "\t"].freeze
  end
end
