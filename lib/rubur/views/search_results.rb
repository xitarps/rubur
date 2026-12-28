# frozen_string_literal: true

module Rubur
  module Views
    # The list of search results, grouped by file. Events: :open(path, line,
    # column, length), :folder(path) and :zoom(step).
    class SearchResults
      include Observable

      LABEL = 0
      PATH = 1
      LINE = 2
      COLUMN = 3
      KIND = 4
      SPAN = 5

      attr_reader :widget

      def initialize
        @model = Gtk::TreeStore.new([GObject::TYPE_STRING] * 6)
        @files = {}
        @tree = build_tree
        @widget = Gtk::ScrolledWindow.new(nil, nil).tap { |scrolled| scrolled.add(@tree) }
      end

      def clear
        @files.clear
        @model.clear
      end

      # Adds ProjectSearch matches; +root+ shortens the paths shown.
      def add(matches, root)
        matches.each { |match| add_match(match, root) }
      end

      def zoom=(percent)
        @text.scale = percent / 100.0
        @tree.columns_autosize
      end

      private

      def add_match(match, root)
        parent = file_row(match, root)
        return unless match.kind == :line

        row = [SearchLabels.line(match), match.path, match.line.to_s,
               match.column.to_s, 'line', match.span.to_s]
        add_row(parent, row)
        @tree.expand_row(@model.get_path(parent), false)
      end

      # The row of the file (or folder) of a match; created when first needed.
      def file_row(match, root)
        @files[match.path] ||= add_row(nil, file_values(match, root))
      end

      # Appends a row (under +parent+, or at the top) holding +values+.
      def add_row(parent, values)
        @model.append(parent).tap do |iter|
          values.each_with_index { |value, column| @model.set_value(iter, column, value) }
        end
      end

      def file_values(match, root)
        kind = match.kind == :line ? 'file' : match.kind.to_s
        [SearchLabels.name(match, root), match.path, '0', '0', kind, '0']
      end

      def build_tree
        Gtk::TreeView.new_with_model(@model).tap do |tree|
          tree.style_context.add_class('rubur-tree')
          tree.headers_visible = false
          tree.append_column(build_column)
          tree.signal_connect('row-activated') { |_, path, _| activate(path) }
          WheelZoom.new.connect(tree) { |step| emit(:zoom, step) }
        end
      end

      def build_column
        @text = Gtk::CellRendererText.new
        Gtk::TreeViewColumn.new.tap do |column|
          column.pack_start(@text, true)
          column.add_attribute(@text, 'markup', LABEL)
        end
      end

      def activate(path)
        _found, iter = @model.get_iter(path)
        file, line, column, kind, span = (PATH..SPAN).map do |at|
          @model.get_value(iter, at)
        end
        return emit(:folder, file) if kind == 'folder'

        emit(:open, file, line.to_i, column.to_i, span.to_i)
      end
    end
  end
end
