# frozen_string_literal: true

require 'yaml'

module Rubur
  module Models
    # The languages the editor knows about (see languages.yaml), by file name.
    module LanguageCatalog
      FILE = File.join(__dir__, 'languages.yaml')
      BRACKET_OPEN = '[{\[(]\s*\z'
      DEFAULTS = {
        extensions: [], filenames: [], keywords: Set.new, comment: nil,
        block_comment: false, quotes: %w[" '], indent: '  ', symbols: false,
        indent_after: nil, blocks: false, multiline: [], heredocs: false,
        line_strings: nil, multiline_quotes: [], backslash_continues: false,
        dedent_on: nil
      }.freeze

      def self.build(name, options)
        settings = options.transform_keys(&:to_sym)
        settings[:keywords] = Set.new(settings.fetch(:keywords, '').split)
        settings[:multiline] = settings.fetch(:multiline, []).map { |data| region(data) }
        pattern = settings[:indent_after]
        settings[:indent_after] = Regexp.new(pattern) if pattern
        pattern = settings[:dedent_on]
        settings[:dedent_on] = Regexp.new(pattern) if pattern
        Language.new(name: name, **DEFAULTS, **settings)
      end

      def self.region(data)
        options = { escapes: true,
                    line_start: false }.merge(data.transform_keys(&:to_sym))
        Region.new(**options, style: options[:style].to_sym)
      end

      ALL = YAML.safe_load_file(FILE, aliases: true)
                .map { |name, options| build(name, options) }.freeze
      PLAIN = build('Plain Text', 'indent_after' => BRACKET_OPEN)

      def self.find(path)
        ALL.find { |language| language.matches?(path) } || PLAIN
      end
    end
  end
end
