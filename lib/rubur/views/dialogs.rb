# frozen_string_literal: true

module Rubur
  module Views
    # Modal dialogs. Every method blocks and returns the user's answer.
    module Dialogs
      ACCEPT = -3
      SAVE = 1
      DISCARD = 2

      def self.choose_file(parent, action, name = nil)
        dialog = Gtk::FileChooserDialog.new(titles.fetch(action), parent, action,
                                            buttons_for(action))
        dialog.set_current_name(name) if name
        dialog.set_do_overwrite_confirmation(true) if action == :save
        path = dialog.filename if dialog.run == ACCEPT
        dialog.destroy
        path
      end

      def self.buttons_for(action)
        accept = { open: 'Open', save: 'Save', select_folder: 'Open' }.fetch(action)
        { 'Cancel' => :cancel, accept => :accept }
      end

      def self.titles
        { open: 'Open File', save: 'Save File As', select_folder: 'Open Folder' }
      end

      # Returns :save, :discard or :cancel.
      def self.confirm_unsaved(parent, name)
        dialog = build(parent, 'Unsaved changes', "Save changes to #{name}?")
        dialog.add_button("Don't Save", DISCARD)
        dialog.add_button('Cancel', Gtk::ResponseType::CANCEL.to_i)
        dialog.add_button('Save', SAVE)
        answer = run_and_destroy(dialog)
        { SAVE => :save, DISCARD => :discard }.fetch(answer, :cancel)
      end

      # Asks for one line of text; nil when cancelled or empty.
      def self.prompt(parent, title, label, initial = '')
        dialog = build(parent, title, label)
        entry = Gtk::Entry.new
        entry.text = initial
        entry.activates_default = true
        dialog.content_area.pack_start(entry, false, false, 8)
        add_ok_cancel(dialog)
        answer = dialog.tap(&:show_all).run
        text = entry.text
        dialog.destroy
        text if answer == SAVE && !text.empty?
      end

      # True when the user agrees to rewrite +files+ files on disk.
      def self.confirm_replace?(parent, message)
        dialog = build(parent, 'Replace in Files', message)
        dialog.add_button('Cancel', Gtk::ResponseType::CANCEL.to_i)
        dialog.add_button('Replace', SAVE)
        dialog.set_default_response(Gtk::ResponseType::CANCEL.to_i)
        run_and_destroy(dialog) == SAVE
      end

      # True when the user agrees to move +name+ to the trash.
      def self.confirm_trash?(parent, name)
        dialog = build(parent, 'Delete', "Move \u201C#{name}\u201D to the trash?")
        dialog.add_button('Cancel', Gtk::ResponseType::CANCEL.to_i)
        dialog.add_button('Move to Trash', SAVE)
        dialog.set_default_response(Gtk::ResponseType::CANCEL.to_i)
        run_and_destroy(dialog) == SAVE
      end

      # True when the user chooses to delete +name+ for good, the trash having
      # failed for +reason+.
      def self.confirm_delete_forever?(parent, name, reason)
        message = "#{reason}.\n\nDelete \u201C#{name}\u201D permanently? " \
                  'This cannot be undone.'
        dialog = build(parent, 'Delete', message)
        dialog.add_button('Cancel', Gtk::ResponseType::CANCEL.to_i)
        dialog.add_button('Delete Permanently', SAVE)
        dialog.set_default_response(Gtk::ResponseType::CANCEL.to_i)
        run_and_destroy(dialog) == SAVE
      end

      def self.error(parent, message)
        dialog = build(parent, 'Error', message)
        dialog.add_button('OK', SAVE)
        run_and_destroy(dialog)
      end

      def self.add_ok_cancel(dialog)
        dialog.add_button('Cancel', Gtk::ResponseType::CANCEL.to_i)
        dialog.add_button('OK', SAVE)
        dialog.set_default_response(SAVE)
      end

      def self.build(parent, title, message)
        Gtk::Dialog.new.tap do |dialog|
          dialog.title = title
          dialog.transient_for = parent
          dialog.modal = true
          dialog.content_area.border_width = 12
          dialog.content_area.pack_start(Gtk::Label.new(message), false, false, 8)
        end
      end

      def self.run_and_destroy(dialog)
        dialog.show_all
        dialog.run.tap { dialog.destroy }
      end
    end
  end
end
