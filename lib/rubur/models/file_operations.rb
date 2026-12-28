# frozen_string_literal: true

require 'fileutils'

module Rubur
  module Models
    # What the file explorer can do to the files on disk. Every method returns
    # the resulting path and raises Error, with a message fit for the user, when
    # the operation makes no sense or fails. Deleting moves to the trash.
    class FileOperations
      class Error < StandardError; end
      # The trash cannot take the file (e.g. it lives on an external disk).
      class TrashUnavailable < Error; end

      def initialize(trasher: SystemTrash.method(:trash),
                     restorer: SystemTrash.method(:restore))
        @trasher = trasher
        @restorer = restorer
      end

      def create_file(dir, name)
        target = free_path(dir, name)
        guard { File.write(target, '') }
        target
      end

      def create_folder(dir, name)
        target = free_path(dir, name)
        guard { FileUtils.mkdir(target) }
        target
      end

      def rename(path, name) = relocate(path, free_path(File.dirname(path), name))

      # Moves +path+ into the folder +dir+; the same folder is a no-op.
      def move(path, dir)
        return path if File.dirname(path) == dir

        check_not_inside(path, dir)
        relocate(path, free_path(dir, File.basename(path)))
      end

      def trash(path)
        raise Error, "#{quoted(path)} no longer exists" unless exist?(path)

        @trasher.call(path) || raise(TrashUnavailable, 'Could not move it to the trash')
        path
      end

      # Puts back what #trash took from +path+ (the newest such item).
      def restore(path)
        raise Error, "#{quoted(path)} is already there" if exist?(path)

        @restorer.call(path) || raise(Error, "#{quoted(path)} is not in the trash")
        path
      end

      # For when the trash is not available and the user insists.
      def delete_permanently(path)
        raise Error, "#{quoted(path)} no longer exists" unless exist?(path)

        guard { FileUtils.rm_rf(path) }
        path
      end

      private

      def exist?(path) = File.exist?(path) || File.symlink?(path)
      def quoted(path) = "\u201C#{File.basename(path)}\u201D"

      def free_path(dir, name)
        name = name.to_s.strip
        raise Error, 'The name cannot be empty' if name.empty?
        raise Error, "Invalid name: #{name}" if invalid?(name)

        File.join(dir, name).tap { |path| taken!(path) }
      end

      def invalid?(name) = name.include?('/') || %w[. ..].include?(name)

      def taken!(path)
        raise Error, "#{quoted(path)} already exists here" if exist?(path)
      end

      def check_not_inside(path, dir)
        return unless dir == path || dir.start_with?("#{path}/")

        raise Error, 'A folder cannot be moved into itself'
      end

      def relocate(from, to)
        return from if from == to

        guard { FileUtils.mv(from, to) }
        to
      end

      def guard
        yield
      rescue SystemCallError => e
        raise Error, e.message.sub(/ @ .*/, '')
      end
    end
  end
end
