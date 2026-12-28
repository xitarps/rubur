# frozen_string_literal: true

module Rubur
  module Models
    # Words that get their own keyword colour.
    module KeywordGroups
      DEFINITIONS = %w[
        class module def function fn struct enum interface trait impl type func
        package namespace const let var lambda mod union test defmodule defp
        defmacro defmacrop defprotocol defimpl defguard defdelegate defstruct
      ].freeze
      FLOW = %w[
        if else elsif unless case when while until for do begin rescue ensure then
        switch try catch finally elif except match loop return break next continue
        yield raise throw import from export with assert pass await defer errdefer
        orelse cond receive after
      ].freeze
    end

    # A construct that can span lines (block comment, triple-quoted string...).
    Region = Struct.new(:open, :close, :style, :escapes, :line_start, keyword_init: true)

    # Static description of a language: how to colour and indent its code.
    Language = Struct.new(
      :name, :extensions, :filenames, :keywords, :comment, :block_comment,
      :quotes, :indent, :symbols, :indent_after, :blocks, :multiline, :heredocs,
      :line_strings, :multiline_quotes, :backslash_continues, :dedent_on,
      keyword_init: true
    ) do
      def self.for_path(path) = LanguageCatalog.find(path)

      # True when something in this language can span several lines.
      def multi_line?
        multiline.any? || heredocs || !line_strings.nil? || multiline_quotes.any? ||
          backslash_continues
      end

      def matches?(path)
        base = File.basename(path.to_s)
        filenames.include?(base) || extensions.include?(File.extname(base))
      end

      def keyword?(word) = keywords.include?(word)

      # Keywords come in three colour groups: definitions (class, def...),
      # control flow (if, return...) and the rest (self, nil...).
      def keyword_style(word)
        return :keyword_def if KeywordGroups::DEFINITIONS.include?(word)

        KeywordGroups::FLOW.include?(word) ? :keyword_flow : :keyword
      end
    end
  end
end
