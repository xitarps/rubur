# frozen_string_literal: true

module Rubur
  module Views
    # The folder tree beside the editor. Events: :open_file(path), :zoom(step),
    # and, for the right-click menu, the keys and dragging: :new_file(dir),
    # :new_folder(dir), :rename(path), :delete(path), :move(path, dir).
    class SidebarView
      include Observable
      include SidebarMenuItems
      include SidebarInput

      ICON_SIZES = { 0 => :menu, 120 => :large_toolbar, 180 => :dnd }.freeze

      attr_reader :widget

      def initialize
        @store = SidebarStore.new
        @tree = build_tree
        @store.attach(@tree)
        @menu = ContextMenu.new(@tree)
        @drag = SidebarDrag.new(@tree, @store) { |path, dir| emit(:move, path, dir) }
        @watcher = SidebarWatcher.new { reload }
        WheelZoom.new.connect(@tree) { |step| emit(:zoom, step) }
        @widget = build_widget
      end

      def load(root)
        @store.load(root)
        watch
      end

      # Lists the folders again (keeping the open ones and the selection).
      def reload
        keep = selected_file
        @store.reload
        select_row(@store.row_for(keep)) if keep
        watch
      end

      def focus = @tree.grab_focus
      def focused? = @tree.is_focus

      # Lists the folder again and selects +path+ (opening the folders above it).
      def reveal(path)
        row = @store.reveal(path)
        watch
        select_row(row) if row
      end

      # Percentage (100 = normal) applied to the names and the icons.
      def zoom=(percent)
        @text.scale = percent / 100.0
        @icon.stock_size = Gtk::IconSize.const_get(icon_size(percent).to_s.upcase)
        @column.queue_resize
        @tree.columns_autosize
      end

      private

      def select_row(row)
        @tree.selection.select_path(row)
        @tree.scroll_to_cell(row, nil, false, 0.0, 0.0)
      end

      # Keeps an eye on the open folders, so changes made by other programs show.
      def watch = @watcher.update(@store.watched_dirs)

      def build_widget
        Gtk::ScrolledWindow.new(nil, nil).tap do |scrolled|
          scrolled.add(@tree)
          scrolled.style_context.add_class('rubur-sidebar')
          @tree.show
          scrolled.no_show_all = true
        end
      end

      def icon_size(percent) = ICON_SIZES.select { |from, _| percent >= from }.values.last

      def build_tree
        Gtk::TreeView.new_with_model(@store.model).tap do |tree|
          tree.style_context.add_class('rubur-tree')
          tree.headers_visible = false
          tree.append_column(build_column)
          connect_tree(tree)
        end
      end

      def connect_tree(tree)
        tree.signal_connect('row-expanded') { |_, iter, _| open_folder(iter) }
        tree.signal_connect('row-collapsed') { |_, iter, _| close_folder(iter) }
        tree.signal_connect('row-activated') { |_, path, _| activate(path) }
        tree.signal_connect('button-press-event') { |_, event| pressed(event) }
        tree.signal_connect('key-press-event') { |_, event| key_pressed(event) }
      end

      def build_column
        @icon = Gtk::CellRendererPixbuf.new
        @text = Gtk::CellRendererText.new
        @column = Gtk::TreeViewColumn.new.tap do |column|
          column.pack_start(@icon, false)
          column.pack_start(@text, true)
          column.add_attribute(@icon, 'icon-name', SidebarStore::ICON)
          column.add_attribute(@text, 'text', SidebarStore::NAME)
        end
      end

      def open_folder(iter)
        @store.expanded(iter)
        watch
      end

      def close_folder(iter)
        @store.collapsed(iter)
        watch
      end

      def activate(path)
        target = @store.file_at(@store.model.get_iter(path)[1])
        return @tree.expand_row(path, false) if File.directory?(target)

        emit(:open_file, target)
      end
    end
  end
end
