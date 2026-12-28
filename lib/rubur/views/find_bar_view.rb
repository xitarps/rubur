# frozen_string_literal: true

module Rubur
  module Views
    # The find/replace bar under the editor: a find field with a result counter
    # and option buttons, and a replace field that can be folded away.
    # Events: :change, :next, :previous, :replace, :replace_all and :close.
    class FindBarView
      include Observable
      include FindBarBuilder

      attr_reader :widget

      def initialize
        @find = Gtk::Entry.new
        @replace = Gtk::Entry.new
        @status = counter
        @case = toggle('Aa', 'Match case')
        @regex = toggle('.*', 'Use regular expression')
        @widget = build
      end

      def query = @find.text
      def replacement = @replace.text
      def case_sensitive? = @case.active
      def regex? = @regex.active
      def visible? = @widget.visible
      def close = @widget.hide

      # Shows the counter ("2 of 5", "No results"); +error+ paints it as a problem.
      def show_result(text, error: false)
        @status.text = text
        [@status, @find].each { |item| flag_error(item, error) }
      end

      def open(text, replace:)
        @widget.show
        show_replace(replace)
        @find.text = text unless text.empty?
        (replace && !text.empty? ? @replace : @find).grab_focus
        @find.select_region(0, -1) unless replace && !text.empty?
      end

      private

      def flag_error(item, error)
        context = item.style_context
        error ? context.add_class('error') : context.remove_class('error')
      end

      def show_replace(shown)
        @replace_widgets.each { |item| shown ? item.show : item.hide }
        @fold.image = Gtk::Image.new_from_icon_name(FOLD_ICONS[shown], :menu)
      end

      def build
        Gtk::Grid.new.tap do |grid|
          grid.column_spacing = 4
          grid.row_spacing = 6
          grid.style_context.add_class('rubur-find')
          fill_find_row(grid)
          fill_replace_row(grid)
          connect_options
          grid.show_all
          grid.no_show_all = true
        end
      end

      def fill_find_row(grid)
        @fold = icon_button(FOLD_ICONS[false], 'Show / hide replace') do
          show_replace(!@replace_widgets.first.visible)
        end
        grid.attach(@fold, 0, 0, 1, 1)
        grid.attach(field(@find, 'Find'), 1, 0, 1, 1)
        find_row_items.each_with_index { |item, col| grid.attach(item, col + 2, 0, 1, 1) }
      end

      def find_row_items
        [@status, @case, @regex,
         nav('go-up-symbolic', 'Previous match (Shift+Enter)', :previous),
         nav('go-down-symbolic', 'Next match (Enter)', :next), spacer,
         nav('window-close-symbolic', 'Close (Esc)', :close)]
      end

      def fill_replace_row(grid)
        actions = Gtk::Box.new(:horizontal, 4)
        actions.pack_start(action('Replace', :replace), false, false, 0)
        actions.pack_start(action('Replace All', :replace_all), false, false, 0)
        entry = field(@replace, 'Replace')
        grid.attach(entry, 1, 1, 1, 1)
        grid.attach(actions, 2, 1, 4, 1)
        actions.show_all
        @replace_widgets = [entry, actions]
        @replace_widgets.each { |item| item.no_show_all = true }
      end

      def connect_options
        @find.signal_connect('changed') { emit(:change) }
        [@case, @regex].each do |button|
          button.signal_connect('toggled') { emit(:change) }
        end
      end
    end
  end
end
