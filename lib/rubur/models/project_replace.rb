# frozen_string_literal: true

module Rubur
  module Models
    # Replaces a term with another in a list of files, as the project search found
    # them. Files are rewritten byte for byte except for the replaced text (line
    # endings, a missing final newline and permissions are kept), and a file that
    # is not valid UTF-8 or cannot be written is left alone and reported.
    class ProjectReplace
      # +skipped+ maps a path to the reason it was left alone.
      Result = Struct.new(:files, :replacements, :skipped)

      def initialize(term, replacement, case_sensitive: false, regex: false)
        @pattern = TermPattern.new(term, case_sensitive: case_sensitive, regex: regex)
        @replacement = replacement
      end

      def run(paths)
        result = Result.new([], 0, {})
        paths.each { |path| replace_in(path, result) }
        result
      end

      private

      def replace_in(path, result)
        text = File.binread(path).force_encoding(Encoding::UTF_8)
        return result.skipped[path] = 'not valid UTF-8' unless text.valid_encoding?

        rewrite(path, text, result)
      rescue SystemCallError => e
        result.skipped[path] = e.message.sub(/ @ .*/, '')
      rescue Regexp::TimeoutError
        result.skipped[path] = 'the pattern took too long'
      end

      def rewrite(path, text, result)
        changed, count = replace_lines(text)
        return if count.zero?

        write(path, changed)
        result.files << path
        result.replacements += count
      end

      # The search looks at one line at a time, so the replacement does too.
      def replace_lines(text)
        count = 0
        lines = text.each_line.map do |line|
          body = line.chomp
          changed, found = @pattern.replace(body, @replacement)
          count += found
          changed + line[body.length..]
        end
        [lines.join, count]
      end

      # Writes next to the file and renames over it, so a failure half way never
      # leaves a half written file.
      def write(path, text)
        temp = "#{path}.rubur-#{Process.pid}.tmp"
        File.binwrite(temp, text)
        File.chmod(File.stat(path).mode & 0o7777, temp)
        File.rename(temp, path)
      ensure
        FileUtils.rm_f(temp) if temp && File.exist?(temp)
      end
    end
  end
end
