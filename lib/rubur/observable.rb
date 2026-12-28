# frozen_string_literal: true

module Rubur
  # Minimal publish/subscribe: models and views notify their controllers.
  module Observable
    def on(event, &handler)
      listeners[event] << handler
      self
    end

    private

    def emit(event, *)
      listeners[event].each { |handler| handler.call(*) }
    end

    def listeners
      @listeners ||= Hash.new { |hash, key| hash[key] = [] }
    end
  end
end
