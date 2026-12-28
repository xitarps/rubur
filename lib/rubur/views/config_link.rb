# frozen_string_literal: true

module Rubur
  module Views
    # "These settings live in configs.yaml": a link that runs the block (which
    # opens the file) instead of opening a browser.
    class ConfigLink
      attr_reader :widget

      def initialize(path, &on_click)
        link = Gtk::LinkButton.new_with_label("file://#{path}", 'configs.yaml')
        link.tooltip_text = "#{path}\nThe same as these settings: edit it or back it up."
        link.signal_connect('activate-link') { on_click.call || true }
        @widget = Gtk::Box.new(:horizontal, 4)
        @widget.pack_start(Gtk::Label.new('These settings live in'), false, false, 0)
        @widget.pack_start(link, false, false, 0)
      end
    end
  end
end
