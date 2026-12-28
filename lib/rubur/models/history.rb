# frozen_string_literal: true

module Rubur
  module Models
    # Undo/redo stacks of opaque states. Runs of typing (or of single
    # deletions) are grouped into one undo step. With a +budget+ and a block that
    # weighs a state, the oldest undo steps are dropped once the states together
    # weigh more than the budget (so a huge file does not eat all the memory).
    class History
      LIMIT = 200
      COALESCED = %i[typing deleting].freeze

      def initialize(budget: nil, &weigh)
        @undo = []
        @redo = []
        @last_kind = nil
        @budget = budget
        @weigh = weigh
      end

      def record(state, kind)
        return if COALESCED.include?(kind) && @last_kind == kind

        @last_kind = kind
        @undo.push(state)
        @undo.shift while too_many?
        @redo.clear
      end

      def break_group
        @last_kind = nil
      end

      def step_back(current) = travel(@undo, @redo, current)
      def step_forward(current) = travel(@redo, @undo, current)

      private

      def too_many?
        return true if @undo.size > LIMIT

        @budget && @undo.size > 1 && @undo.sum(&@weigh) > @budget
      end

      def travel(from, to, current)
        return if from.empty?

        to.push(current)
        break_group
        from.pop
      end
    end
  end
end
