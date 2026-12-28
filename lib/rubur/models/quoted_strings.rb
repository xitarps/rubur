# frozen_string_literal: true

module Rubur
  module Models
    # Tracks quoted strings that run past the end of a line. In some languages
    # a plain "..." may contain line breaks (Ruby, Elixir, Shell, Rust); in
    # others only a backslash before the break continues it (Python, JS, C).
    class QuotedStrings
      # +sticky+ strings (the backslash kind) stop at the first line without one.
      OpenString = Struct.new(:quote, :sticky)

      def initialize(language)
        @language = language
        @open = nil
      end

      def reset = @open = nil
      def open? = !@open.nil?

      # At the opening quote of +text+ at +index+. Returns [where code resumes,
      # the [from, to, :string] range to record, or nil when the string ends here].
      def skip(text, index)
        quote = text[index]
        close, escaped = ending(text, index + 1, quote)
        return [close, nil] if close

        @open = remember(quote, escaped)
        [text.length, (@open ? [index, text.length, :string] : nil)]
      end

      # +text+ is a line inside a string opened earlier: [resume index or nil,
      # range].
      def resume(text)
        close, escaped = ending(text, 0, @open.quote)
        @open = nil if close || !continues?(@open.sticky, escaped)
        [close, [0, close || text.length, :string]]
      end

      private

      # [index just after the closing quote or nil, whether a backslash escaped
      # the line break].
      def ending(text, from, quote)
        position = from
        while position < text.length
          return [position + 1, false] if text[position] == quote

          position += text[position] == '\\' ? 2 : 1
        end
        [nil, position > text.length]
      end

      def remember(quote, escaped)
        sticky = !@language.multiline_quotes.include?(quote)
        OpenString.new(quote, sticky) if continues?(sticky, escaped)
      end

      def continues?(sticky, escaped)
        !sticky || (escaped && @language.backslash_continues)
      end
    end
  end
end
