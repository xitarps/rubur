# frozen_string_literal: true

module Rubur
  module Views
    # One editor tab: a scrolled text view with line numbers and highlighting.
    class EditorView
      include Observable
      include ClipboardCommands
      include LineMarks

      attr_reader :text_view

      def initialize(document, theme, word_wrap: false, whitespace: true, tab_width: 4)
        @document = document
        @buffer = document.buffer
        @text_view = build_text_view
        @tags = Tags.new(@buffer, theme)
        visible = VisibleLines.new(@text_view)
        @painter = SyntaxPainter.new(document, @tags, visible: visible)
        decorate(whitespace, tab_width)
        @scroll = build_scroll
        follow_scrolling
        apply(word_wrap, tab_width)
      end

      def widget = @scroll

      def rulers=(columns)
        (@rulers ||= Rulers.new(@text_view)).columns = columns
      end

      def focus = @text_view.grab_focus

      def theme=(theme)
        @tags.theme = theme
      end

      # Tab stops are measured in characters of the editor font, so they are
      # recomputed whenever the font changes (zoom).
      def tab_width=(width)
        @tab_width = width
        @whitespace.tab_width = width
        apply_tab_stops
      end

      def show_whitespace=(enabled)
        @whitespace.enabled = enabled
        @text_view.queue_draw
      end

      def word_wrap=(enabled)
        @text_view.wrap_mode = enabled ? :word : :none
      end

      # Colours the text. The very first time this waits for the first frame:
      # tagging a big text before GTK has laid it out stalls the window for a
      # time that grows with the file.
      def paint_all
        @drawn ? @painter.paint_all : @paint_wanted = true
      end

      def repaint(first, last) = @painter.repaint(first, last)

      def scroll_to_cursor
        @text_view.scroll_mark_onscreen(@buffer.get_insert)
      end

      def select_all
        @buffer.select_range(@buffer.start_iter, @buffer.end_iter)
      end

      def on_key_press(&handler)
        @text_view.signal_connect('key-press-event') do |_, event|
          handler.call(event.keyval, event.state)
        end
      end

      private

      def decorate(whitespace, tab_width)
        @gutter = Gutter.new(@text_view)
        @whitespace = WhitespaceMarkers.new(@text_view, enabled: whitespace,
                                                        tab_width: tab_width)
        WheelZoom.new.connect(@text_view) { |step| emit(:zoom, step) }
      end

      def apply(word_wrap, tab_width)
        self.word_wrap = word_wrap
        self.tab_width = tab_width
      end

      def apply_tab_stops
        pixels = @text_view.create_pango_layout('0' * @tab_width).get_pixel_size.first
        stops = Pango::TabArray.new(1, true)
        stops.set_tab(0, :left, pixels)
        @text_view.tabs = stops
      end

      def build_text_view
        Gtk::TextView.new_with_buffer(@buffer).tap do |view|
          view.style_context.add_class('rubur-editor')
          view.left_margin = 6
          view.right_margin = 6
          view.top_margin = 4
          view.bottom_margin = 4
          view.signal_connect('style-updated') { apply_tab_stops if @tab_width }
        end
      end

      # Lines are coloured as they scroll into view, and when the window is resized.
      def follow_scrolling
        @scroll.vadjustment.signal_connect('value-changed') { paint_visible }
        @text_view.signal_connect_after('draw') { first_draw }
        @text_view.signal_connect('size-allocate') do
          GLib.idle_add(GLib::PRIORITY_HIGH_IDLE) { paint_visible && false }
        end
      end

      def first_draw
        return if @drawn

        @drawn = true
        GLib.idle_add(GLib::PRIORITY_HIGH_IDLE) { paint_first && false }
      end

      def paint_first
        @paint_wanted ? @painter.paint_all : @painter.paint_visible
      end

      def paint_visible = (@painter.paint_visible if @drawn)

      def build_scroll
        Gtk::ScrolledWindow.new(nil, nil).tap { |scroll| scroll.add(@text_view) }
      end
    end
  end
end
