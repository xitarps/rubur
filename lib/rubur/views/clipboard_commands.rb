# frozen_string_literal: true

module Rubur
  module Views
    # Cut, copy and paste of a text view (needs @buffer).
    module ClipboardCommands
      def copy = @buffer.copy_clipboard(clipboard)
      def cut = @buffer.cut_clipboard(clipboard, true)
      def paste = @buffer.paste_clipboard(clipboard, nil, true)

      private

      def clipboard = Gtk::Clipboard.get_default(Gdk::Display.get_default)
    end
  end
end
