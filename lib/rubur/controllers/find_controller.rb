# frozen_string_literal: true

module Rubur
  module Controllers
    # Drives the find/replace bar against the editor of the current tab.
    class FindController
      def initialize(bar, &current_editor)
        @bar = bar
        @current_editor = current_editor
        bar.on(:change) { jump_to_first_match }
        bar.on(:next) { step(:next) }
        bar.on(:previous) { step(:previous) }
        bar.on(:replace) { replace_one }
        bar.on(:replace_all) { replace_all }
        bar.on(:close) { close }
      end

      def open(replace: false)
        editor = @current_editor.call
        return unless editor

        @bar.open(initial_query(editor.document), replace: replace)
      end

      def close
        @bar.close
        editor = @current_editor.call
        return unless editor

        editor.view.clear_matches
        editor.view.focus
      end

      # Moves to the next/previous match; opens the bar if it is hidden.
      def step(direction)
        return open unless @bar.visible?

        with_search do |editor, search|
          show(editor, search, target_for(direction, search, editor.document))
        end
      end

      # Re-highlights the matches (e.g. after switching tabs).
      def refresh
        return unless @bar.visible?

        with_search { |editor, search| show(editor, search, nil, select: false) }
      end

      private

      def with_search
        editor = @current_editor.call
        return unless editor

        yield editor, Models::Search.new(
          editor.document.text, @bar.query,
          case_sensitive: @bar.case_sensitive?, regex: @bar.regex?
        )
      end

      def initial_query(document)
        text = document.selected_text.to_s
        text.include?("\n") ? '' : text
      end

      def jump_to_first_match
        with_search do |editor, search|
          document = editor.document
          start = document.selection&.first || document.cursor_offset
          show(editor, search, search.next_from(start))
        end
      end

      def target_for(direction, search, document)
        range = document.selection
        if direction == :next
          search.next_from(range&.last || document.cursor_offset)
        else
          search.previous_before(range&.first || document.cursor_offset)
        end
      end

      def show(editor, search, target, select: true)
        matches = search.matches
        editor.view.highlight_matches(matches, matches.index(target))
        @bar.show_result(summary(search, target), error: problem?(search))
        return unless select && target

        editor.document.select_range(*target)
        editor.view.scroll_to_cursor
      end

      def problem?(search)
        !search.error.nil? || (!@bar.query.empty? && search.matches.empty?)
      end

      def summary(search, target)
        matches = search.matches
        return search.error.to_s if search.error
        return @bar.query.empty? ? '' : 'No results' if matches.empty?

        "#{matches.index(target)&.succ || '?'} of #{matches.size}"
      end

      def replace_one
        with_search do |editor, search|
          document = editor.document
          current = search.matches.include?(document.selection)
          document.insert_text(@bar.replacement) if current
        end
        step(:next)
      end

      def replace_all
        with_search do |editor, search|
          count = search.matches.size
          editor.document.replace_all_text(search.replace_all(@bar.replacement))
          @bar.show_result("Replaced #{count}")
        end
      end
    end
  end
end
