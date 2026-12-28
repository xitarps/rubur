# frozen_string_literal: true

module Rubur
  module Views
    # Watches the folders the explorer shows and runs the block when something
    # in one of them is created, deleted or renamed, by anyone.
    class SidebarWatcher
      def initialize(&on_change)
        @on_change = on_change
        @watchers = {}
      end

      # Watches exactly +dirs+: starts the new ones, stops the ones no longer shown.
      def update(dirs)
        (@watchers.keys - dirs).each { |dir| @watchers.delete(dir).stop }
        (dirs - @watchers.keys).each do |dir|
          @watchers[dir] = FileWatcher.new(dir, &@on_change)
        end
      end

      def stop = update([])
    end
  end
end
