# frozen_string_literal: true

module Rubur
  module Views
    # Knows which parts of the buffer belong to constructs spanning several
    # lines (block comments, multi-line strings, heredocs).
    class TextRegions
      attr_reader :entries

      def initialize(document)
        @document = document
        @entries = {}
      end

      # Rescans the document; returns the lines whose entry changed. +pause+ is
      # for background jobs (see BackgroundJob).
      def rescan(pause = nil)
        before = @entries
        @entries = scan(pause)
        Models::LineDiff.between(before, @entries)
      end

      private

      def scan(pause)
        scanner = scanner_for(@document.language)
        scanner ? scanner.scan(@document.text.lines(chomp: true), pause) : {}
      end

      def scanner_for(language)
        return @scanner if @language.equal?(language)

        @language = language
        @scanner = Models::RegionScanner.for(language)
      end
    end
  end
end
