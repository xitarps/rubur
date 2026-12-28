# frozen_string_literal: true

module Rubur
  module Controllers
    # Watches configs.yaml and themes.yaml, so that editing them (here or in any
    # other program) changes the editor. The blocks run a moment after the save.
    class ConfigSync
      def initialize(on_configs:, on_themes:)
        dir = Models::AppPaths.config_dir
        FileUtils.mkdir_p(dir)
        @watchers = [FileWatcher.new(dir, name: 'configs.yaml', &on_configs),
                     FileWatcher.new(dir, name: 'themes.yaml', &on_themes)]
      end

      def stop = @watchers.each(&:stop)
    end
  end
end
