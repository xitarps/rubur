# frozen_string_literal: true

module Rubur
  # Calls a block, a moment after the last change, when something happens in a
  # directory: a file appears, disappears, is renamed or is saved. With +name+,
  # only that file counts. Changes made by Rubur itself count too.
  class FileWatcher
    DELAY_MS = 200
    EVENTS = %i[created deleted changes_done_hint renamed moved moved_in moved_out].freeze

    def initialize(dir, name: nil, &callback)
      @name = name
      @callback = callback
      @timer = nil
      @monitor = Gio::File.new_for_path(dir).monitor_directory(:none, nil)
      @monitor.signal_connect('changed') { |_, file, _other, event| changed(file, event) }
    rescue StandardError
      @monitor = nil
    end

    def stop = @monitor&.cancel

    private

    def changed(file, event)
      return unless EVENTS.include?(event)
      return if @name && File.basename(file.path.to_s) != @name
      return if @timer

      @timer = GLib.timeout_add(GLib::PRIORITY_DEFAULT, DELAY_MS) do
        @timer = nil
        @callback.call
        false
      end
    end
  end
end
