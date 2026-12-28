# frozen_string_literal: true

module Rubur
  module Models
    # Lists the contents of a directory for the sidebar.
    module FileTree
      Entry = Struct.new(:name, :path, :directory) do
        alias_method :directory?, :directory
      end
      IGNORED = %w[.git node_modules .bundle __pycache__ .idea .vscode].freeze

      # Directories first, then files, both sorted case-insensitively.
      def self.entries(dir)
        Dir.children(dir).reject { |name| IGNORED.include?(name) }
           .map { |name| entry_for(dir, name) }
           .sort_by { |entry| [entry.directory? ? 0 : 1, entry.name.downcase] }
      rescue SystemCallError
        []
      end

      def self.entry_for(dir, name)
        path = File.join(dir, name)
        Entry.new(name, path, File.directory?(path))
      end
    end
  end
end
