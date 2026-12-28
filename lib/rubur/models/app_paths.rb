# frozen_string_literal: true

module Rubur
  module Models
    # Where Rubur keeps its files: configs.yaml (the settings), themes.yaml (the
    # colour themes, yours to edit) and recent.json (the files opened lately).
    module AppPaths
      def self.config_home
        ENV.fetch('XDG_CONFIG_HOME') { File.join(Dir.home, '.config') }
      end

      def self.config_dir = File.join(config_home, 'rubur')
      def self.configs = File.join(config_dir, 'configs.yaml')
      def self.themes = File.join(config_dir, 'themes.yaml')
      def self.recent = File.join(config_dir, 'recent.json')

      # The settings of the editor's old name, read once to carry them over.
      def self.legacy_settings = File.join(config_home, 'rbedit', 'settings.json')
    end
  end
end
