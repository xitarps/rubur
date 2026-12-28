# frozen_string_literal: true

module Rubur
  module Controllers
    # Replace All of the project search: asks first, rewrites the files on disk,
    # brings the open documents up to date and reports what happened. A file that
    # is open with unsaved edits is never touched.
    class ReplaceController
      REGEX_NOTE = 'The term is a regular expression: \\1, \\k<name> and \\& ' \
                   'in the replacement stand for what matched.'
      LIMIT_NOTE = 'Only the files listed are included (the search hit its limit).'

      def initialize(window:, workspace:, notify: ->(_) {})
        @window = window
        @workspace = workspace
        @notify = notify
      end

      # True when the files were rewritten (false when the user said no).
      # +options+ are ProjectReplace's: case_sensitive and regex.
      def replace_all?(term:, replacement:, paths:, partial: false, **options)
        unsaved, free = paths.partition { |path| unsaved?(path) }
        notes = notes(unsaved.size, partial, options[:regex])
        ask = question(term, replacement, free.size, notes)
        return false unless Views::Dialogs.confirm_replace?(@window.window, ask)

        result = Models::ProjectReplace.new(term, replacement, **options).run(free)
        refresh(result.files)
        report(result, unsaved.size)
        true
      end

      private

      def unsaved?(path)
        @workspace.documents.any? { |doc| doc.path == path && doc.modified? }
      end

      def question(term, replacement, files, notes)
        to = replacement.empty? ? 'nothing' : quote(replacement)
        ["Replace #{quote(term)} with #{to} in #{plural(files, 'file')}?",
         'The files are changed on disk and this cannot be undone.', *notes].join("\n\n")
      end

      def quote(text) = "\u201C#{text}\u201D"

      def notes(unsaved, partial, regex)
        [unsaved.positive? && skip_note(unsaved), partial && LIMIT_NOTE,
         regex && REGEX_NOTE].select(&:itself)
      end

      def skip_note(count) = "#{plural(count, 'file')} with unsaved edits: skipped."

      def plural(count, word) = "#{count} #{word}#{'s' unless count == 1}"

      def refresh(paths)
        @workspace.documents.each do |doc|
          doc.refresh_from_disk if paths.include?(doc.path)
        end
      end

      def report(result, unsaved)
        @window.search.clear
        text = summary(result, unsaved + result.skipped.size)
        @window.search.status = text
        @notify.call(text)
      end

      def summary(result, skipped)
        text = "Replaced #{plural(result.replacements, 'occurrence')} " \
               "in #{plural(result.files.size, 'file')}"
        return text if skipped.zero?

        "#{text}. Skipped #{skipped} (unsaved edits or unreadable)"
      end
    end
  end
end
