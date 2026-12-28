# frozen_string_literal: true

module Rubur
  module Controllers
    # Runs a ProjectSearch for the search panel, a few files at a time so the
    # window stays responsive, and replaces it when the user changes the search.
    class SearchController
      BATCH_MS = 8

      # +replace+ gets what Replace All needs to rewrite the files listed.
      def initialize(view:, root:, replace: ->(**) {})
        @view = view
        @root = root
        @replace = replace
        @timer = nil
        @run = nil
        @paths = Set.new
        view.on(:search) { |term, match_case, regex| start(term, match_case, regex) }
        view.on(:cancel) { stop(clear: true) }
        view.on(:replace_all) { |text| replace_all(text) }
      end

      private

      def start(term, match_case, regex)
        stop
        folder = @root.call
        return @view.status = 'Open a folder or a file first' unless folder

        @view.clear
        @paths.clear
        @term = term
        @options = { case_sensitive: match_case, regex: regex }
        @run = build_run(folder, term)
        return unless @run

        @timer = GLib.timeout_add(GLib::PRIORITY_DEFAULT, BATCH_MS) { advance?(@run) }
      end

      def build_run(folder, term)
        Models::ProjectSearch.new(folder, term, **@options)
      rescue RegexpError => e
        @view.status = "Invalid regular expression: #{e.message}"
        nil
      end

      def stop(clear: false)
        GLib::Source.remove(@timer) if @timer
        @timer = @run = nil
        @view.replace_enabled = false
        @view.clear if clear
      end

      # One slice of the search; true while there is more to look at.
      def advance?(run)
        batch = run.next_batch
        @view.add(batch, run.root)
        @paths.merge(batch.select { |match| match.kind == :line }.map(&:path))
        @view.status = status(run)
        finish if run.done?
        !run.done?
      end

      def finish
        @timer = nil
        @view.replace_enabled = !@paths.empty?
      end

      def replace_all(replacement)
        return if @run.nil? || @paths.empty?

        done = @replace.call(term: @term, replacement: replacement, paths: @paths.to_a,
                             partial: @run.truncated?, **@options)
        forget_results if done
      end

      # The results were replaced and the list cleared: nothing left to replace.
      def forget_results
        @paths.clear
        @view.replace_enabled = false
      end

      def status(run)
        return 'Searching...' if run.total.zero? && !run.done?

        text = count_text(run.total)
        return "#{text}. Stopped: the pattern is too slow" if run.timed_out
        return "#{text} (stopped at the limit)" if run.truncated?

        run.done? ? text : "#{text}, searching..."
      end

      def count_text(count)
        return 'No results' if count.zero?

        "#{count} #{count == 1 ? 'result' : 'results'}"
      end
    end
  end
end
