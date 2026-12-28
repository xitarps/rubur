# frozen_string_literal: true

module Rubur
  module Models
    # Remembers the terminators of the heredocs opened on a line (`<<~EOS`) and
    # tells which following lines belong to their bodies.
    class Heredocs
      PATTERN = /\G<<([~-]?)(['"]?)([A-Z_][A-Z0-9_]*)\2/
      Pending = Struct.new(:id, :indented)

      def initialize
        @pending = []
      end

      def active? = @pending.any?

      # At a `<<`: queues the terminator and returns how far to move on.
      def open(text, index)
        match = PATTERN.match(text, index)
        return 1 unless match

        @pending << Pending.new(match[3], !match[1].empty?)
        match.end(0) - index
      end

      # Consumes one body line; the terminator line is part of the string too.
      def consume(text)
        heredoc = @pending.first
        done = heredoc.indented ? text.strip == heredoc.id : text == heredoc.id
        @pending.shift if done
      end
    end

    # Finds the parts of lines that belong to a construct spanning several
    # lines: block comments, triple-quoted and backtick strings, quoted strings
    # that run past the end of a line, heredocs and Zig `\\` strings.
    # #scan returns { line_index => Entry } for the lines that continue or
    # start such a construct; Entry#ranges are [from, to, style] and the
    # Highlighter tokenises whatever lies between them as usual.
    class RegionScanner
      Entry = Struct.new(:ranges)

      def self.for(language)
        new(language) if language.multi_line?
      end

      def initialize(language)
        @language = language
        @openers = language.multiline.sort_by { |region| -region.open.length }
        @strings = QuotedStrings.new(language)
      end

      # +pause+ (optional) is called once per line, for background jobs.
      def scan(lines, pause = nil)
        @region = nil
        @strings.reset
        @heredocs = Heredocs.new
        lines.each_with_index.with_object({}) do |(text, line), entries|
          pause&.call
          ranges = ranges_for(text)
          entries[line] = Entry.new(ranges) unless ranges.empty?
        end
      end

      private

      def ranges_for(text)
        return whole_line(text, 0) { @heredocs.consume(text) } if @heredocs.active?
        return whole_line(text, text.length - text.lstrip.length) if line_string?(text)

        ranges = []
        position = resume(text, ranges)
        scan_code(text, position, ranges) if position
        ranges
      end

      def resume(text, ranges)
        return continue_region(text, ranges) if @region
        return resume_string(text, ranges) if @strings.open?

        0
      end

      def whole_line(text, from)
        yield if block_given?
        [[from, text.length, :string]]
      end

      def line_string?(text)
        prefix = @language.line_strings
        prefix && !@region && text.lstrip.start_with?(prefix)
      end

      # Inside a delimited region: records its part of the line and returns
      # where code resumes, or nil when the region goes on.
      def continue_region(text, ranges)
        close = find_close(text, 0, @region)
        ranges << [0, close || text.length, @region.style]
        return unless close

        @region = nil
        close
      end

      def scan_code(text, from, ranges)
        index = from
        while index < text.length
          break if at?(text, index, @language.comment)

          index = step(text, index, ranges)
          break if @region
        end
      end

      def step(text, index, ranges)
        region = opener_at(text, index)
        return skip_region(text, index, region, ranges) if region
        return index + @heredocs.open(text, index) if heredoc_start?(text, index)
        return skip_string(text, index, ranges) if @language.quotes.include?(text[index])

        index + 1
      end

      def heredoc_start?(text, index)
        @language.heredocs && text[index, 2] == '<<'
      end

      def at?(text, index, token)
        !token.nil? && text[index, token.length] == token
      end

      def opener_at(text, index)
        @openers.find do |region|
          at?(text, index, region.open) && (!region.line_start || index.zero?)
        end
      end

      # A region closed on the same line is left to the highlighter; one that
      # stays open is recorded from its opener to the end of the line.
      def skip_region(text, index, region, ranges)
        close = find_close(text, index + region.open.length, region)
        return close if close

        @region = region
        ranges << [index, text.length, region.style]
        text.length
      end

      # Index just after the closing delimiter, or nil when the line has none.
      def find_close(text, from, region)
        return text.start_with?(region.close) ? text.length : nil if region.line_start

        index = from
        while index < text.length
          return index + region.close.length if at?(text, index, region.close)

          index += region.escapes && text[index] == '\\' ? 2 : 1
        end
        nil
      end

      def skip_string(text, index, ranges)
        position, range = @strings.skip(text, index)
        ranges << range if range
        position
      end

      def resume_string(text, ranges)
        position, range = @strings.resume(text)
        ranges << range
        position
      end
    end
  end
end
