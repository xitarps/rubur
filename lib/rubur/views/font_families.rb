# frozen_string_literal: true

module Rubur
  module Views
    # The fixed-width font families installed on the system.
    module FontFamilies
      # widget: any realised-or-not GTK widget, used to reach Pango.
      def self.monospace(widget, current = nil)
        names = widget.pango_context.list_families.select(&:is_monospace).map(&:name)
        names = (names + [current]).compact.uniq.sort_by(&:downcase)
        names.delete('Monospace')
        ['Monospace'] + names
      end
    end
  end
end
