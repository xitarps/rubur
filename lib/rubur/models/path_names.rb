# frozen_string_literal: true

module Rubur
  module Models
    # The two ways of writing a file's path that the editor can copy.
    module PathNames
      module_function

      # The path from +root+ (the folder open in the explorer) down to +path+; the
      # full path when there is no folder or the file is outside it. The folder
      # itself is ".".
      def relative(path, root)
        return path unless root

        base = root.chomp('/')
        return '.' if path == root || path == base
        return path unless path.start_with?("#{base}/")

        path.delete_prefix("#{base}/")
      end
    end
  end
end
