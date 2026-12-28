# frozen_string_literal: true

module Rubur
  module Views
    # The CSS of everything around the text: window, find bar, menus and tabs.
    # Needs +color(key)+ from the theme that includes it.
    module ChromeCss
      private

      def chrome_css
        [window_css, side_css, find_css, menu_css, notebook_css].join("\n")
      end

      def window_css
        <<~CSS
          .rubur-chrome { background-color: #{color(:chrome_bg)}; color: #{color(:chrome_fg)}; }
          .rubur-chrome entry { background-color: #{color(:background)};
            color: #{color(:foreground)}; }
          treeview.rubur-tree { background-color: #{color(:sidebar_bg)};
            color: #{color(:chrome_fg)}; }
          treeview.rubur-tree:selected { background-color: #{color(:selection)};
            color: #{color(:foreground)}; }
          .rubur-status { background-color: #{color(:accent)}; padding: 2px 10px; }
          .rubur-status label { color: #{color(:accent_fg)}; }
          popover.rubur-popup, popover.rubur-popup button {
            background-color: #{color(:chrome_bg)}; color: #{color(:chrome_fg)}; }
          popover.rubur-popup button:hover {
            background-color: #{color(:selection)}; }
        CSS
      end

      # The Files/Search switch and the search panel beside the editor.
      def side_css
        <<~CSS
          button.rubur-side-tab { background-image: none; border: none; border-radius: 0;
            background-color: #{color(:sidebar_bg)}; box-shadow: none; text-shadow: none;
            border-bottom: 2px solid transparent; padding: 5px 8px; opacity: 1; }
          button.rubur-side-tab label { color: #{color(:chrome_fg)}; }
          button.rubur-side-tab:hover, button.rubur-side-tab:active,
          button.rubur-side-tab:checked, button.rubur-side-tab:checked:hover {
            background-image: none; box-shadow: none; text-shadow: none; }
          button.rubur-side-tab:hover, button.rubur-side-tab:active {
            background-color: #{color(:selection)}; }
          button.rubur-side-tab:hover label, button.rubur-side-tab:active label {
            color: #{color(:foreground)}; }
          button.rubur-side-tab:checked { border-bottom-color: #{color(:accent)}; }
          button.rubur-side-tab:checked label { color: #{color(:foreground)};
            font-weight: bold; }
          box.rubur-search { background-color: #{color(:sidebar_bg)};
            color: #{color(:chrome_fg)}; }
          box.rubur-search entry { background-color: #{color(:background)};
            color: #{color(:foreground)}; caret-color: #{color(:foreground)};
            border: 1px solid alpha(#{color(:chrome_fg)}, 0.25); border-radius: 4px;
            box-shadow: none; padding: 3px 8px; min-height: 20px; }
          box.rubur-search entry:focus { border-color: #{color(:accent)}; }
          box.rubur-search checkbutton, box.rubur-search label {
            color: #{color(:chrome_fg)}; }
        CSS
      end

      # The find/replace bar: rounded fields that light up on focus, flat buttons,
      # toggles that stay highlighted while on, and a red cue when nothing matches.
      def find_css
        <<~CSS
          grid.rubur-find { background-color: #{color(:chrome_bg)};
            border-top: 1px solid alpha(#{color(:chrome_fg)}, 0.15); padding: 6px 10px; }
          grid.rubur-find entry { background-color: #{color(:background)};
            color: #{color(:foreground)}; caret-color: #{color(:foreground)};
            border: 1px solid alpha(#{color(:chrome_fg)}, 0.25); border-radius: 4px;
            box-shadow: none; padding: 3px 8px; min-height: 20px; }
          grid.rubur-find entry:focus { border-color: #{color(:accent)}; }
          grid.rubur-find entry.error { border-color: #e5534b; }
          grid.rubur-find label.rubur-find-count { color: alpha(#{color(:chrome_fg)}, 0.8);
            margin: 0 6px; }
          grid.rubur-find label.rubur-find-count.error { color: #e5534b; }
          grid.rubur-find button { background-image: none; background-color: transparent;
            color: #{color(:chrome_fg)}; border: 1px solid transparent; border-radius: 4px;
            box-shadow: none; padding: 2px 6px; min-height: 20px; min-width: 20px; }
          grid.rubur-find button:hover { background-color: alpha(#{color(:chrome_fg)}, 0.14); }
          grid.rubur-find button.rubur-find-toggle { font-weight: bold; }
          grid.rubur-find button.rubur-find-toggle:checked {
            background-color: alpha(#{color(:accent)}, 0.35);
            border-color: #{color(:accent)}; color: #{color(:foreground)}; }
          grid.rubur-find button.rubur-find-action {
            border-color: alpha(#{color(:chrome_fg)}, 0.3); padding: 2px 12px; }
          grid.rubur-find button.rubur-find-action:hover {
            background-color: #{color(:accent)}; color: #{color(:accent_fg)}; }
        CSS
      end

      def menu_css
        <<~CSS
          menubar, menubar > menuitem { background-color: #{color(:chrome_bg)};
            color: #{color(:chrome_fg)}; }
          menu, .popup menu { background-color: #{color(:chrome_bg)};
            color: #{color(:chrome_fg)}; }
          menu menuitem:hover, menubar > menuitem:hover { background-color: #{color(:selection)}; }
          menu menuitem label, menubar > menuitem label { color: #{color(:chrome_fg)}; }
        CSS
      end

      def notebook_css
        <<~CSS
          notebook > header { background-color: #{color(:tab_bg)}; }
          notebook > header tab { background-color: #{color(:tab_bg)}; }
          notebook > header tab:checked { background-color: #{color(:background)}; }
          notebook > header tab label { color: #{color(:chrome_fg)}; }
          notebook > header tab button { color: #{color(:chrome_fg)}; }
          button.rubur-new-terminal { background-image: none; border-image: none;
            background-color: #{color(:accent)}; color: #{color(:accent_fg)};
            font-weight: bold; border-radius: 4px; border: none; box-shadow: none;
            margin: 3px 6px; padding: 0 12px; min-height: 0; }
          button.rubur-new-terminal:hover { background-color: #{color(:selection)};
            color: #{color(:foreground)}; }
        CSS
      end
    end
  end
end
