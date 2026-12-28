# frozen_string_literal: true

require 'json'
require 'fileutils'

module Rubur
  module Models
    # The files opened lately, newest first, kept in recent.json. Event: :changed.
    class RecentFiles
      include Observable

      LIMIT = 12

      def initialize(path = AppPaths.recent)
        @path = path
        @paths = read
      end

      # The recent files that still exist.
      def paths = @paths.select { |file| File.file?(file) }

      # Puts +file+ first, whether or not it was already on the list.
      def add(file)
        full = File.expand_path(file)
        @paths = [full, *(@paths - [full])].first(LIMIT)
        changed
      end

      def clear
        @paths = []
        changed
      end

      private

      def changed
        write
        emit(:changed)
      end

      def read
        list = JSON.parse(File.read(@path))
        list.is_a?(Array) ? list.grep(String).first(LIMIT) : []
      rescue JSON::ParserError, SystemCallError
        []
      end

      def write
        FileUtils.mkdir_p(File.dirname(@path))
        File.write(@path, JSON.pretty_generate(@paths))
      rescue SystemCallError
        nil
      end
    end
  end
end
