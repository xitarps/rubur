# frozen_string_literal: true

require 'fileutils'
require 'json'

module Rubur
  module Models
    class Preferences
      # Reading and writing configs.yaml. The file is the settings' home: it is
      # written when they change here, and #reload takes in what was changed there.
      module Storage
        def self.included(base) = base.extend(ClassMethods)

        # The settings read from disk: the YAML file, else the former editor's
        # JSON file, else defaults. A broken file is kept as .bak, not overwritten.
        module ClassMethods
          def load(path = AppPaths.configs)
            new(path, read_data(path))
          end

          private

          def read_data(path)
            return ConfigFormat.parse(File.read(path)) if File.exist?(path)

            legacy_data(path)
          rescue ConfigFormat::Invalid
            FileUtils.cp(path, "#{path}.bak")
            {}
          rescue JSON::ParserError, SystemCallError
            {}
          end

          # Only the real configs.yaml carries over the old editor's settings.
          def legacy_data(path)
            legacy = AppPaths.legacy_settings
            return {} unless path == AppPaths.configs && File.exist?(legacy)

            JSON.parse(File.read(legacy))
          end
        end

        attr_reader :path

        # Reads the file again after someone edited it; returns the names of the
        # settings that changed (none for our own writes). Raises
        # ConfigFormat::Invalid when the text is not valid, keeping what we have.
        def reload
          text = File.read(@path)
          return [] if text == @written

          before = to_h
          assign_data(ConfigFormat.parse(text))
          @written = text
          before.reject { |key, value| to_h[key] == value }.keys
        rescue Errno::ENOENT
          []
        end

        # Creates configs.yaml if there is none, so there is a file to open.
        def write_if_missing
          save unless File.exist?(@path)
        end

        private

        def save
          text = ConfigFormat.dump(to_h)
          return if text == @written

          FileUtils.mkdir_p(File.dirname(@path))
          File.write(@path, text)
          @written = text
        rescue SystemCallError
          nil
        end
      end
    end
  end
end
