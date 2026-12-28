# frozen_string_literal: true

module Rubur
  module Views
    # The search panel that takes the explorer's place: a field, "match case" and
    # "regex" boxes, a status line and the results. Events:
    # :search(term, case_sensitive, regex),
    # :cancel, :replace_all(replacement), :open(path, line, column, length),
    # :folder(path) and :zoom(step).
    class SearchView
      include Observable

      DEBOUNCE_MS = 350

      attr_reader :widget

      def initialize
        @results = SearchResults.new
        build_fields
        @widget = build_widget
        %i[open folder zoom].each do |event|
          @results.on(event) { |*args| emit(event, *args) }
        end
      end

      def focus_term
        @entry.grab_focus
        @entry.select_region(0, -1)
      end

      def case_sensitive? = @case.active
      def regex? = @regex.active

      # Empties the results: a new search is about to start.
      def clear
        @results.clear
        self.status = ''
      end

      def status=(text)
        @status.text = text
      end

      def add(matches, root) = @results.add(matches, root)

      # Replace All works on the results on screen, so it waits for them.
      def replace_enabled=(enabled)
        @replace_all.sensitive = enabled
      end

      def zoom=(percent)
        @results.zoom = percent
      end

      private

      def build_fields
        @entry = build_entry
        @case = build_option('Match case')
        @regex = build_option('Regex')
        @replacement = Gtk::Entry.new.tap { |e| e.placeholder_text = 'Replace with' }
        @replace_all = build_replace_button
        @status = Gtk::Label.new('').tap { |label| label.xalign = 0.0 }
      end

      def build_widget
        box = Gtk::Box.new(:vertical, 6)
        box.style_context.add_class('rubur-search')
        box.border_width = 6
        [@entry, options_row, replace_row, @status].each do |child|
          box.pack_start(child, false, false, 0)
        end
        box.pack_start(@results.widget, true, true, 0)
        box
      end

      def options_row
        Gtk::Box.new(:horizontal, 12).tap do |row|
          [@case, @regex].each { |box| row.pack_start(box, false, false, 0) }
        end
      end

      def replace_row
        Gtk::Box.new(:horizontal, 4).tap do |row|
          row.pack_start(@replacement, true, true, 0)
          row.pack_start(@replace_all, false, false, 0)
        end
      end

      def build_replace_button
        Gtk::Button.new_with_label('Replace All').tap do |button|
          button.sensitive = false
          button.tooltip_text = 'Replace the term in every file listed below'
          button.signal_connect('clicked') { emit(:replace_all, @replacement.text) }
        end
      end

      def build_entry
        Gtk::Entry.new.tap do |entry|
          entry.placeholder_text = 'Search files, folders and text'
          entry.signal_connect('changed') { schedule }
          entry.signal_connect('activate') { search_now }
        end
      end

      def build_option(label)
        Gtk::CheckButton.new_with_label(label).tap do |box|
          box.signal_connect('toggled') { search_now }
        end
      end

      # Searching while typing waits for a pause, so every key does not start one.
      def schedule
        GLib::Source.remove(@timer) if @timer
        @timer = GLib.timeout_add(GLib::PRIORITY_DEFAULT, DEBOUNCE_MS) do
          @timer = nil
          search_now
          false
        end
      end

      def search_now
        text = @entry.text
        return emit(:cancel) if text.strip.empty?

        emit(:search, text, case_sensitive?, regex?)
      end
    end
  end
end
