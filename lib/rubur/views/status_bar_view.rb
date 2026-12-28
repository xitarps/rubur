# frozen_string_literal: true

module Rubur
  module Views
    # The coloured bar at the bottom: messages on the left, info on the right.
    class StatusBarView
      include Observable

      ZOOM_AREAS = { editor: 'Editor', sidebar: 'Explorer', terminal: 'Terminal' }.freeze

      attr_reader :widget

      def initialize
        @message = label(0.0)
        @info = label(1.0)
        @widget = Gtk::Box.new(:horizontal, 16)
        @widget.style_context.add_class('rubur-status')
        @widget.pack_start(terminal_button, false, false, 0)
        @widget.pack_start(@message, true, true, 0)
        @widget.pack_end(@info, false, false, 0)
        pack_zoom_buttons
      end

      def show_info(line:, column:, selected:, language:)
        picked = selected.positive? ? "   (#{selected} selected)" : ''
        @info.text = "Ln #{line}, Col #{column}#{picked}     #{language}     UTF-8"
      end

      def show_message(text) = @message.text = text

      def show_zoom(area, percent) = @zoom_buttons.fetch(area).percent = percent

      private

      # One zoom indicator per area, left of the cursor info (editor first).
      def pack_zoom_buttons
        @zoom_buttons = ZOOM_AREAS.to_h do |area, name|
          [area, ZoomButton.new(name, "#{name} zoom: click to change")]
        end
        @zoom_buttons.reverse_each do |area, button|
          button.on(:selected) { |percent| emit(:zoom_selected, area, percent) }
          @widget.pack_end(button.widget, false, false, 0)
        end
      end

      # A clickable label: the whole strip works as a "Terminal" button.
      def terminal_button
        box = Gtk::EventBox.new
        box.add(Gtk::Label.new("\u2328  Terminal"))
        box.tooltip_text = 'Show or hide the terminal (Ctrl+J)'
        box.signal_connect('button-press-event') do
          emit(:terminal_clicked)
          true
        end
        box
      end

      def label(align)
        Gtk::Label.new('').tap { |label| label.xalign = align }
      end
    end
  end
end
