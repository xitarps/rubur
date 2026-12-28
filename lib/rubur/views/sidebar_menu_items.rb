# frozen_string_literal: true

module Rubur
  module Views
    # What the explorer's right-click menu offers. Needs +emit+ and a @store from
    # the view that includes it.
    module SidebarMenuItems
      private

      # New File and New Folder (in the folder clicked, or the root), then the
      # file manager and, for a file or folder, the paths, Rename and Delete.
      # (The tree refreshes itself.)
      def menu_items(target)
        dir = folder_for(target)
        items = [['New File', -> { emit(:new_file, dir) }],
                 ['New Folder', -> { emit(:new_folder, dir) }], :separator,
                 ['Open in File Manager',
                  -> { emit(:open_in_file_manager, target || dir) }]]
        items += file_items(target) if target
        items
      end

      def file_items(target)
        [['Copy Path', -> { emit(:copy_path, target, false) }],
         ['Copy Relative Path', -> { emit(:copy_path, target, true) }],
         :separator, ['Rename', -> { emit(:rename, target) }],
         ['Delete', -> { emit(:delete, target) }]]
      end

      def folder_for(target)
        return @store.root unless target

        File.directory?(target) ? target : File.dirname(target)
      end
    end
  end
end
