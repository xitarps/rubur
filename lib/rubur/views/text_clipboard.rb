# frozen_string_literal: true

module Rubur
  module Views
    # Puts plain text on the system clipboard.
    module TextClipboard
      module_function

      def copy(text)
        clipboard = Gtk::Clipboard.get_default(Gdk::Display.get_default)
        clipboard.set_text(text, -1)
        clipboard.store
      end
    end
  end
end
