# frozen_string_literal: true

module Rubur
  module Models
    # A search through a folder tree for a term: in the names of files and
    # folders, and inside the text files. It works in steps (#next_batch) so the
    # window stays alive while it runs, and can be dropped half way.
    class ProjectSearch
      # kind is :folder, :file (name matches) or :line (text matches; +line+ counts
      # from 1 and +column+ from 0, both within the original line). +text+ is the
      # line without its indentation, which is +indent+ characters long, and +span+
      # is how many characters matched.
      Match = Struct.new(:kind, :path, :line, :column, :text, :indent, :span)

      MAX_FILE_BYTES = 2_000_000
      MAX_PER_FILE = 200
      MAX_TEXT = 200
      LIMIT = 1000

      attr_reader :root, :total, :files_seen, :timed_out

      def initialize(root, term, case_sensitive: false, regex: false)
        @root = root
        @pattern = TermPattern.new(term, case_sensitive: case_sensitive, regex: regex)
        @pending = [root]
        @total = 0
        @timed_out = false
        @files_seen = 0
      end

      def done? = @timed_out || @pending.empty? || @total >= LIMIT
      def truncated? = @total >= LIMIT && !@pending.empty?

      # Looks through folders until about +files+ files were read; returns the
      # matches found meanwhile.
      def next_batch(files = 25)
        found = []
        start = @files_seen
        found.concat(visit(@pending.shift)) while !done? && @files_seen - start < files
        found.first(LIMIT - @total).tap { |kept| @total += kept.size }
      end

      private

      def name_match?(name) = timed { @pattern.first(name) }

      def visit(dir)
        Models::FileTree.entries(dir).flat_map do |entry|
          next [] if File.symlink?(entry.path)

          entry.directory? ? folder_matches(entry) : file_matches(entry)
        end
      end

      def folder_matches(entry)
        @pending << entry.path
        name_match?(entry.name) ? [Match.new(:folder, entry.path)] : []
      end

      def file_matches(entry)
        @files_seen += 1
        names = name_match?(entry.name) ? [Match.new(:file, entry.path)] : []
        names + lines_in(entry.path)
      end

      def lines_in(path)
        return [] unless readable_text?(path)

        File.foreach(path, chomp: true, mode: 'rb').with_index(1)
            .filter_map { |raw, number| line_match(path, number, raw) }
            .first(MAX_PER_FILE)
      rescue SystemCallError
        []
      end

      def line_match(path, number, raw)
        line = raw.dup.force_encoding(Encoding::UTF_8).scrub
        found = timed { @pattern.first(line) }
        found && Match.new(:line, path, number, found.begin(0), line.strip[0, MAX_TEXT],
                           line.length - line.lstrip.length, found[0].length)
      end

      # A pattern that chokes on a text ends the search (it would on the next too).
      def timed
        yield
      rescue Regexp::TimeoutError
        @timed_out = true
        nil
      end

      def readable_text?(path)
        File.size(path) <= MAX_FILE_BYTES && !File.binread(path, 4096).to_s.include?("\0")
      rescue SystemCallError
        false
      end
    end
  end
end
