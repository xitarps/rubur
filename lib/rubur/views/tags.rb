# frozen_string_literal: true

module Rubur
  module Views
    # The text tags of a buffer. Creation order is priority: later wins.
    class Tags
      BOLD = 700 # Pango weight
      ORDER = [:current_line, *Theme::SYNTAX, :match, :current_match].freeze

      def initialize(buffer, theme)
        @tags = ORDER.to_h { |name| [name, create(buffer, name)] }
        self.theme = theme
      end

      def [](name) = @tags.fetch(name)
      def syntax = @tags.values_at(*Theme::SYNTAX)

      def theme=(theme)
        @tags.each { |name, tag| style(tag, name, theme) }
      end

      private

      def create(buffer, name)
        Gtk::TextTag.new(name.to_s).tap { |tag| buffer.tag_table.add(tag) }
      end

      def style(tag, name, theme)
        case name
        when :current_line then tag.paragraph_background = theme.color(name)
        when :match, :current_match then tag.background = theme.color(name)
        else
          tag.foreground = theme.color(name)
          tag.style = :italic if name == :comment
          tag.weight = BOLD if name == :keyword_def
        end
      end
    end
  end
end
