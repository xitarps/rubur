# frozen_string_literal: true

require 'cgi'

module Rubur
  module Views
    # The Pango markup of the rows of the search results.
    module SearchLabels
      module_function

      # A file or folder row: an icon and the path from the searched folder.
      def name(match, root)
        icon = match.kind == :folder ? '📁' : '📄'
        "#{icon} #{escape(match.path.delete_prefix("#{root}/"))}"
      end

      # A line row: its number, dimmed, and the text with what matched in bold.
      def line(match)
        from = match.column - match.indent
        number = "<span alpha='60%'>#{match.line}</span>  "
        return number + escape(match.text) unless from.between?(0, match.text.length)

        before, found, after = split(match.text, from, match.span)
        "#{number}#{escape(before)}<b>#{escape(found)}</b>#{escape(after)}"
      end

      def split(text, from, length)
        [text[0, from], text[from, length].to_s, text[(from + length)..].to_s]
      end

      def escape(text) = CGI.escapeHTML(text)
    end
  end
end
