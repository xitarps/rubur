# frozen_string_literal: true

module Rubur
  module Views
    # The widgets of the find bar. Needs +emit+ from the view that includes it.
    module FindBarBuilder
      ENTRY_WIDTH = 38
      FOLD_ICONS = { true => 'pan-down-symbolic', false => 'pan-end-symbolic' }.freeze

      private

      # A text field that reports Enter, Shift+Enter and Esc as bar events.
      def field(entry, placeholder)
        entry.placeholder_text = placeholder
        entry.width_chars = ENTRY_WIDTH
        entry.signal_connect('key-press-event') { |_, event| key_pressed(event) }
        entry
      end

      def toggle(label, tooltip)
        Gtk::ToggleButton.new_with_label(label).tap do |button|
          button.tooltip_text = tooltip
          button.style_context.add_class('rubur-find-toggle')
        end
      end

      def icon_button(icon, tooltip, &)
        Gtk::Button.new.tap do |button|
          button.always_show_image = true
          button.image = Gtk::Image.new_from_icon_name(icon, :menu)
          button.tooltip_text = tooltip
          button.signal_connect('clicked', &)
        end
      end

      def nav(icon, tooltip, event) = icon_button(icon, tooltip) { emit(event) }

      def action(label, event)
        Gtk::Button.new_with_label(label).tap do |button|
          button.style_context.add_class('rubur-find-action')
          button.signal_connect('clicked') { emit(event) }
        end
      end

      def counter
        Gtk::Label.new('').tap do |label|
          label.width_chars = 11
          label.xalign = 1.0
          label.style_context.add_class('rubur-find-count')
        end
      end

      def spacer = Gtk::Label.new('').tap { |label| label.hexpand = true }

      # GTK expects true when the key was consumed (it is not a predicate).
      def key_pressed(event) # rubocop:disable Naming/PredicateMethod
        name = key_event(event)
        emit(name) if name
        !name.nil?
      end

      def key_event(event)
        case Gdk.keyval_name(event.keyval)
        when 'Escape' then :close
        when 'Return' then event.state[:shift_mask] ? :previous : :next
        end
      end
    end
  end
end
