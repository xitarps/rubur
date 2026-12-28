# frozen_string_literal: true

module Rubur
  # Runs a long computation a few milliseconds at a time while the window is idle,
  # so typing, scrolling and drawing never wait for it. The block gets a +pause+
  # proc to call often (once per line, say); it hands control back to the window
  # whenever the time slice is used up. Everything runs on the main thread.
  class BackgroundJob
    SLICE = 0.008
    CHECK_EVERY = 32

    def initialize(&work)
      @work = work
      @calls = 0
      @state = :new
    end

    # Starts the job; +on_done+ gets the block's result.
    def start(&on_done)
      @on_done = on_done
      @fiber = Fiber.new { @work.call(method(:pause)) }
      @state = :running
      @source = GLib.idle_add(GLib::PRIORITY_LOW) { more? }
      self
    end

    def running? = @state == :running

    # Drops the job; whatever it computed so far is lost.
    def cancel
      GLib::Source.remove(@source) if running?
      @state = :cancelled
    end

    private

    def pause
      @calls += 1
      Fiber.yield if (@calls % CHECK_EVERY).zero? && now > @deadline
    end

    # One slice of work; true while there is more to do.
    def more?
      @deadline = now + SLICE
      result = @fiber.resume
      return true if @fiber.alive?

      @state = :done
      @on_done&.call(result)
      false
    end

    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end
end
