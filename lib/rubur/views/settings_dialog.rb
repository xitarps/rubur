# frozen_string_literal: true

module Rubur
  module Views
    # Modal "Settings" window. #run returns the chosen values as a Hash (:theme,
    # :font_family, :font_size, :tab_width, :word_wrap, :terminal_position,
    # :sidebar_position, :remember_window, :window_size, :zoom_editor, :zoom_sidebar,
    # :zoom_terminal, ...), :configs when the configs.yaml link was clicked, or nil
    # when cancelled.
    class SettingsDialog
      OK = 1
      OPEN_CONFIGS = 2
      POSITION_LABELS = { 'bottom' => 'Bottom', 'top' => 'Top', 'left' => 'Left',
                          'right' => 'Right' }.freeze

      def initialize(parent, values, choices)
        @dialog = Dialogs.build(parent, 'Settings', 'Editor settings')
        @choices = choices
        build_fields(values)
        build_form
      end

      def run
        answer = @dialog.run
        result = { OK => -> { values }, OPEN_CONFIGS => -> { :configs } }[answer]
        result = result&.call
        @dialog.destroy
        result
      end

      private

      def build_fields(values)
        @theme = combo(@choices[:themes], ThemePalettes.labels, values[:theme])
        @font_family = font_combo(values[:font_family])
        @font_size = spin(values[:font_size], @choices[:font_size])
        @tab_width = spin(values[:tab_width], @choices[:tab_width])
        build_option_fields(values)
        build_position_fields(values)
        build_group_fields(values)
      end

      def build_group_fields(values)
        @zooms = ZoomFields.new(values, @choices[:zoom_range])
        @size = SizeFields.new(values, @choices)
        @rulers = RulerFields.new(values, @choices[:ruler_columns])
      end

      def build_option_fields(values)
        @word_wrap = check('Word wrap', values[:word_wrap])
        @remember = check('Reopen with the window size it had', values[:remember_window])
      end

      def check(text, active)
        Gtk::CheckButton.new_with_label(text).tap { |button| button.active = active }
      end

      def build_position_fields(values)
        @terminal = combo(@choices[:terminal_positions], POSITION_LABELS,
                          values[:terminal_position])
        @sidebar = combo(@choices[:sidebar_positions], POSITION_LABELS,
                         values[:sidebar_position])
      end

      def build_form
        grid = Gtk::Grid.new
        grid.row_spacing = 10
        grid.column_spacing = 14
        rows.each_with_index { |(text, widget), row| add_row(grid, row, text, widget) }
        @dialog.content_area.pack_start(ConfigLink.new(@choices[:configs_path]) do
          @dialog.response(OPEN_CONFIGS)
        end.widget, false, false, 0)
        @dialog.content_area.pack_start(grid, false, false, 6)
        Dialogs.add_ok_cancel(@dialog)
        @dialog.show_all
      end

      def rows
        [['Theme:', @theme], ['Font family:', @font_family],
         ['Font size (pt):', @font_size], ['Tab width (characters):', @tab_width],
         ['Terminal position:', @terminal], ['File explorer position:', @sidebar],
         ['Zoom:', @zooms.widget], ['Window size:', @size.widget],
         ['Vertical ruler:', @rulers.widget],
         [nil, @word_wrap], [nil, @remember]]
      end

      def add_row(grid, row, text, widget)
        if text
          label = Gtk::Label.new(text)
          label.xalign = 0.0
          grid.attach(label, 0, row, 1, 1)
        end
        grid.attach(widget, text ? 1 : 0, row, text ? 1 : 2, 1)
      end

      def values
        { theme: @choices[:themes][@theme.active], font_family: @font_family.active_text,
          font_size: @font_size.value_as_int, tab_width: @tab_width.value_as_int,
          word_wrap: @word_wrap.active,
          terminal_position: @choices[:terminal_positions][@terminal.active],
          sidebar_position: @choices[:sidebar_positions][@sidebar.active],
          remember_window: @remember.active, window_size: @size.values,
          **@zooms.values, **@rulers.values }
      end

      def combo(names, labels, current)
        Gtk::ComboBoxText.new.tap do |box|
          names.each { |name| box.append_text(labels.fetch(name)) }
          box.active = names.index(current) || 0
        end
      end

      # Editable: any installed family can be picked, or a name can be typed.
      def font_combo(current)
        Gtk::ComboBoxText.new_with_entry.tap do |box|
          FontFamilies.monospace(@dialog, current).each { |name| box.append_text(name) }
          box.child.text = current
        end
      end

      def spin(value, range)
        Gtk::SpinButton.new_with_range(range.min, range.max, 1).tap { |s| s.value = value }
      end
    end
  end
end
