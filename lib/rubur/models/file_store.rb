# frozen_string_literal: true

module Rubur
  module Models
    # Reads and writes text files (UTF-8, always ending with a newline).
    module FileStore
      def self.read(path)
        return '' unless File.exist?(path)

        File.read(path, mode: 'r:UTF-8').scrub
      end

      def self.write(path, text)
        final = text.empty? || text.end_with?("\n") ? text : "#{text}\n"
        File.write(path, final)
      end
    end
  end
end
