# frozen_string_literal: true

require 'open3'

module Rubur
  module Models
    # The desktop's trash, through the gio command (the same trash the file
    # manager uses, so a deleted file can also be recovered from there).
    module SystemTrash
      # True when +path+ was moved to the trash; raises TrashUnavailable (with
      # gio's reason) when the trash cannot take it, e.g. on an external disk.
      def self.trash(path)
        output, status = Open3.capture2e('gio', 'trash', '--', path)
        return true if status.success?

        reason = output.strip.split(': ').last
        raise FileOperations::TrashUnavailable,
              "Could not move it to the trash (#{reason})"
      end

      # Moves the newest trashed item that came from +path+ back to it.
      def self.restore(path)
        item = items.select { |_, origin, _| origin == path }.max_by(&:last)
        item && system('gio', 'move', "trash:///#{item.first}", path, err: File::NULL)
      end

      # [name in the trash, original path, deletion date] of every trashed item.
      def self.items
        listing, = Open3.capture2('gio', 'list', '-a',
                                  'trash::orig-path,trash::deletion-date', 'trash:///')
        listing.lines.filter_map { |line| parse(line.chomp) }
      end

      def self.parse(line)
        pattern = /\A([^\t]+)\t.*trash::orig-path=(.*) trash::deletion-date=(\S+)\z/
        line.match(pattern)&.captures
      end
      private_class_method :items, :parse
    end
  end
end
