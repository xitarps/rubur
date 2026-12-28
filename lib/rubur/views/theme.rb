# frozen_string_literal: true

module Rubur
  module Views
    # A colour scheme (editor, syntax and window chrome) plus its CSS.
    class Theme
      SYNTAX = %i[keyword keyword_def keyword_flow string comment number symbol constant
                  function variable].freeze
      include ChromeCss

      attr_reader :name

      def self.named(name)
        @themes ||= {}
        @themes[name] ||= build(known_name(name))
      end

      def self.known_name(name)
        names = ThemePalettes.all.keys
        names.include?(name) ? name : names.first
      end
      private_class_method :known_name

      # Forgets the themes built so far (themes.yaml changed).
      def self.reset! = @themes = {}

      def self.build(name)
        colors, dark = ThemePalettes.all.fetch(name)
        new(name, colors, dark: dark)
      end

      def self.dark = named('dark')
      def self.light = named('light')

      def initialize(name, colors, dark:)
        @name = name
        @colors = colors
        @dark = dark
      end

      def dark? = @dark
      def color(key) = @colors.fetch(key)

      def css(font_size, font_family = 'Monospace')
        [editor_css(font_size, font_family), gutter_css, chrome_css].join("\n")
      end

      private

      def editor_css(size, family)
        <<~CSS
          textview.rubur-editor { font-family: "#{family}"; font-size: #{size}pt;
            caret-color: #{color(:foreground)};
            -GtkWidget-cursor-aspect-ratio: 0.12; }
          textview.rubur-editor text { background-color: #{color(:background)};
            color: #{color(:foreground)}; }
          textview.rubur-whitespace { color: alpha(#{color(:whitespace)}, 0.35); }
          textview.rubur-ruler { color: alpha(#{color(:foreground)}, 0.28); }
          textview.rubur-editor text selection { background-color: #{color(:selection)};
            color: #{color(:foreground)}; }
        CSS
      end

      def gutter_css
        <<~CSS
          textview.rubur-gutter { background-color: #{color(:background)};
            color: #{color(:gutter_fg)}; }
          textview.rubur-gutter-active { color: #{color(:gutter_active)}; }
        CSS
      end
    end
  end
end
