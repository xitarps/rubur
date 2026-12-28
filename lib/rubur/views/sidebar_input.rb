# frozen_string_literal: true

module Rubur
  module Views
    # What the explorer does with the mouse and the keyboard: right-click opens
    # the menu, F2 renames and Delete deletes. Needs @tree, @store and @menu (and
    # #menu_items, #emit) from the view that includes it.
    module SidebarInput
      RIGHT_BUTTON = 3

      private

      # GTK expects true when the event was consumed (it is not a predicate).
      def pressed(event) # rubocop:disable Naming/PredicateMethod
        return false unless event.button == RIGHT_BUTTON

        target = select_at(event.x, event.y)
        x, y = @tree.convert_bin_window_to_widget_coords(event.x, event.y)
        @menu.popup(x, y, menu_items(target))
        true
      end

      # Selects the row under the pointer (none for empty space); returns its file.
      def select_at(x, y)
        found, path = @tree.get_path_at_pos(x.to_i, y.to_i)
        return @tree.selection.unselect_all && nil unless found && path

        @tree.selection.select_path(path)
        @store.file_at(@store.model.get_iter(path)[1])
      end

      # GTK expects true when the key was consumed (it is not a predicate).
      def key_pressed(event) # rubocop:disable Naming/PredicateMethod
        name = { 'F2' => :rename, 'Delete' => :delete }[Gdk.keyval_name(event.keyval)]
        target = selected_file
        return false unless name && target

        emit(name, target)
        true
      end

      def selected_file
        found, _model, iter = @tree.selection.get_selected
        @store.file_at(iter) if found
      end
    end
  end
end
