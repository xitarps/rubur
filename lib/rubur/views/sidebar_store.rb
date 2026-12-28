# frozen_string_literal: true

module Rubur
  module Views
    # The rows of the file explorer. Folders are listed lazily, when first
    # expanded, and the store remembers which are open so the tree can be
    # rebuilt after a change on disk without folding everything.
    class SidebarStore
      NAME = 0
      PATH = 1
      ICON = 2

      attr_reader :model, :root

      def initialize
        @model = Gtk::TreeStore.new([GObject::TYPE_STRING] * 3)
        @expanded = Set.new
      end

      def attach(tree) = @tree = tree
      def file_at(iter) = @model.get_value(iter, PATH)

      def load(root)
        @root = root
        @expanded.clear
        populate
      end

      # Lists again what is on disk, reopening the folders that were open.
      def reload
        keep = @expanded.dup
        populate
        reopen(nil, keep)
      end

      # Shows +path+, opening its folders; returns its row path, or nil.
      def reveal(path)
        dir = File.dirname(path)
        while dir.start_with?("#{@root}/")
          @expanded << dir
          dir = File.dirname(dir)
        end
        reload
        row_for(path)
      end

      # The row path of +file+, or nil when it is not shown.
      def row_for(file)
        found = find(nil, file)
        found && @model.get_path(found)
      end

      # The folders whose contents are listed: the root and the open ones.
      def watched_dirs = [@root, *@expanded].select { |dir| File.directory?(dir) }

      # Replaces the placeholder child of a folder by its real contents. The
      # placeholder goes last: a folder left with no rows is folded by GTK.
      def expanded(iter)
        @expanded << file_at(iter)
        found, placeholder = @model.iter_children(iter)
        return unless found && file_at(placeholder).to_s.empty?

        add_entries(iter, file_at(iter))
        @model.remove(placeholder)
      end

      def collapsed(iter) = @expanded.delete(file_at(iter))

      private

      def populate
        @model.clear
        add_entries(nil, @root)
      end

      def add_entries(parent, dir)
        Models::FileTree.entries(dir).each do |entry|
          iter = @model.append(parent)
          fill(iter, entry)
          @model.append(iter) if entry.directory?
        end
      end

      def fill(iter, entry)
        @model.set_value(iter, NAME, entry.name)
        @model.set_value(iter, PATH, entry.path)
        @model.set_value(iter, ICON, entry.directory? ? 'folder' : 'text-x-generic')
      end

      def each_child(parent)
        found, iter = @model.iter_children(parent)
        while found
          yield iter
          found = @model.iter_next(iter)
        end
      end

      def reopen(parent, keep)
        each_child(parent) do |iter|
          next unless keep.include?(file_at(iter))

          @tree.expand_row(@model.get_path(iter), false)
          reopen(iter, keep)
        end
      end

      def find(parent, path)
        each_child(parent) do |iter|
          file = file_at(iter)
          return iter if file == path

          found = path.start_with?("#{file}/") && find(iter, path)
          return found if found
        end
        nil
      end
    end
  end
end
