# frozen_string_literal: true

module Rubur
  module Models
    # Shows a file in the system's file manager: opens the folder it is in.
    class FileManager
      LAUNCH = lambda do |argv|
        Process.detach(Process.spawn(*argv, %i[out err] => File::NULL))
      end

      def initialize(launcher: LAUNCH) = @launcher = launcher

      # Whether there is a folder to show for +path+.
      def self.showable?(path) = path && File.directory?(folder(path))

      def self.folder(path) = File.directory?(path) ? path : File.dirname(path)

      # Returns true when the file manager was started.
      def show(path)
        return false unless self.class.showable?(path)

        @launcher.call(['xdg-open', self.class.folder(path)])
        true
      rescue SystemCallError
        false
      end
    end
  end
end
