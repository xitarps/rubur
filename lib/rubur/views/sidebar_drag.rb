# frozen_string_literal: true

module Rubur
  module Views
    # Dragging a file or folder of the explorer onto a folder (or onto empty
    # space, meaning the root). Calls the block with (path, destination folder).
    # The drop is handled whole in 'drag-drop', so GTK never edits the rows.
    class SidebarDrag
      ROW = 'GTK_TREE_MODEL_ROW'

      def initialize(tree, store, &on_move)
        @tree = tree
        @store = store
        @on_move = on_move
        target = Gtk::TargetEntry.new(ROW, Gtk::TargetFlags::SAME_WIDGET, 0)
        tree.enable_model_drag_source(Gdk::ModifierType::BUTTON1_MASK, [target],
                                      Gdk::DragAction::MOVE)
        tree.enable_model_drag_dest([target], Gdk::DragAction::MOVE)
        tree.signal_connect('drag-drop') { |_, ctx, x, y, time| dropped(ctx, x, y, time) }
      end

      # Moves the selected row to what is at (x, y) (the widget's own coordinates,
      # as in a drop); returns what was moved, nil when nothing was selected.
      def drop(x, y)
        source = selected_file
        return unless source

        @on_move.call(source, folder_at(x, y))
        source
      end

      private

      # GTK expects true when the drop was handled (it is not a predicate).
      def dropped(context, x, y, time) # rubocop:disable Naming/PredicateMethod
        Gtk.drag_finish(context, !drop(x, y).nil?, false, time)
        true
      end

      def selected_file
        found, _model, iter = @tree.selection.get_selected
        @store.file_at(iter) if found
      end

      def folder_at(x, y)
        bin_x, bin_y = @tree.convert_widget_to_bin_window_coords(x, y)
        found, path = @tree.get_path_at_pos(bin_x, bin_y)
        return @store.root unless found && path

        file = @store.file_at(@store.model.get_iter(path)[1])
        File.directory?(file) ? file : File.dirname(file)
      end
    end
  end
end
