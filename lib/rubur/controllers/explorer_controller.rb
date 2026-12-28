# frozen_string_literal: true

module Rubur
  module Controllers
    # The file explorer's actions: create, rename, move and delete files and
    # folders on disk, keeping the open documents and the tree in step. Renames,
    # moves and deletions can be undone (#undo, Ctrl+Z while the explorer has the
    # focus). +open_file+ is called with the path of a file just created and
    # +notify+ with messages for the status bar.
    class ExplorerController
      Failure = Models::FileOperations::Error
      Step = Struct.new(:label, :action)
      HISTORY_LIMIT = 50

      def initialize(window:, workspace:, open_file:, notify: ->(_) {},
                     files: Models::FileOperations.new)
        @window = window
        @sidebar = window.sidebar
        @workspace = workspace
        @open_file = open_file
        @notify = notify
        @files = files
        @history = []
        connect
      end

      def create_file(dir)
        path = create(dir, 'New File', 'File name:', :create_file)
        @open_file.call(path) if path
      end

      def create_folder(dir) = create(dir, 'New Folder', 'Folder name:', :create_folder)

      def rename(path)
        name = ask('Rename', 'New name:', File.basename(path))
        return unless name && name != File.basename(path)

        moved('rename', path, attempt { @files.rename(path, name) })
      end

      def move(path, dir) = moved('move', path, attempt { @files.move(path, dir) })

      def delete(path)
        return unless Views::Dialogs.confirm_trash?(@window.window, File.basename(path))

        attempt { trash_or_delete(path) }
        @sidebar.reload
        @sidebar.focus
      end

      # Takes back the last rename, move or deletion.
      def undo
        step = @history.pop
        return @notify.call('Nothing to undo in the explorer') unless step

        attempt { step.action.call }
        @notify.call("Undid: #{step.label}")
        @sidebar.focus
      end

      private

      def connect
        %i[new_file new_folder rename delete move].zip(
          %i[create_file create_folder rename delete move]
        ).each { |event, action| @sidebar.on(event) { |*args| send(action, *args) } }
      end

      def remember(label, &action)
        @history.push(Step.new(label, action))
        @history.shift while @history.size > HISTORY_LIMIT
      end

      # Moves to the trash; when that is impossible, deletes for good if the
      # user agrees (which cannot be undone).
      def trash_or_delete(path)
        @files.trash(path)
        remember("delete #{File.basename(path)}") { restore(path) }
      rescue Models::FileOperations::TrashUnavailable => e
        name = File.basename(path)
        forever = Views::Dialogs.confirm_delete_forever?(@window.window, name, e.message)
        @files.delete_permanently(path) if forever
      end

      def restore(path)
        @files.restore(path)
        @sidebar.reveal(path)
      end

      # Asks for a name and creates it; returns the new path (nil if it was not).
      def create(dir, title, label, kind)
        name = ask(title, label)
        path = name && attempt { @files.public_send(kind, dir, name) }
        @sidebar.reveal(path) if path
        path
      end

      def ask(title, label, initial = '')
        Views::Dialogs.prompt(@window.window, title, label, initial)
      end

      # Runs the block; shows the problem, and returns nil, when it fails.
      def attempt
        yield
      rescue Failure => e
        Views::Dialogs.error(@window.window, e.message)
        nil
      end

      # Open documents follow their file to the new place; the tree shows it.
      def moved(kind, from, to)
        return @sidebar.reload unless to && to != from

        remember("#{kind} #{File.basename(from)}") { move_back(from, to) }
        follow(from, to)
        @sidebar.reveal(to)
        @sidebar.focus
      end

      def move_back(from, to)
        same_folder = File.dirname(from) == File.dirname(to)
        back = put_back(to, from, same_folder)
        follow(to, back)
        @sidebar.reveal(back)
      end

      def put_back(to, from, same_folder)
        return @files.rename(to, File.basename(from)) if same_folder

        @files.move(to, File.dirname(from))
      end

      def follow(from, to)
        @workspace.documents_under(from).each do |document|
          document.relocate(to + document.path.delete_prefix(from))
        end
      end
    end
  end
end
