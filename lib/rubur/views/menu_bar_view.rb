# frozen_string_literal: true

module Rubur
  module Views
    # Builds the menu bar (and keyboard shortcuts) from a menu spec.
    # Emits :command(id) whenever an item is activated, :open_recent(path) for the
    # Open Recent submenu and :clear_recent.
    class MenuBarView
      include Observable

      attr_reader :widget

      def initialize(menus, window)
        @accelerators = Gtk::AccelGroup.new
        window.add_accel_group(@accelerators)
        @widget = Gtk::MenuBar.new
        menus.each { |title, items| @widget.append(build_menu(title, items)) }
      end

      def build_menu(title, items)
        menu = Gtk::Menu.new
        items.each { |item| menu.append(build_item(item)) }
        Gtk::MenuItem.new_with_mnemonic(title).tap { |entry| entry.submenu = menu }
      end

      # The files for the Open Recent submenu, newest first (may be empty).
      def recent=(paths)
        @recent_menu.children&.each { |entry| @recent_menu.remove(entry) }
        recent_items(paths).each { |entry| @recent_menu.append(entry) }
        @recent_menu.show_all
        @recent_item.sensitive = !paths.empty?
      end

      private

      def build_item(item)
        return Gtk::SeparatorMenuItem.new if item == Controllers::MenuSpec::SEPARATOR
        return build_recent if item == Controllers::MenuSpec::RECENT

        Gtk::MenuItem.new_with_mnemonic(item.label).tap do |entry|
          bind_accelerator(entry, item.accelerator)
          entry.signal_connect('activate') { emit(:command, item.id) }
        end
      end

      def build_recent
        @recent_menu = Gtk::Menu.new
        @recent_item = Gtk::MenuItem.new_with_mnemonic('Open _Recent')
        @recent_item.submenu = @recent_menu
        @recent_item
      end

      def recent_items(paths)
        files = paths.map { |path| recent_item(path) }
        files << Gtk::SeparatorMenuItem.new
        files << Gtk::MenuItem.new_with_label('Clear Recent History').tap do |entry|
          entry.signal_connect('activate') { emit(:clear_recent) }
        end
      end

      def recent_item(path)
        label = "#{File.basename(path)}    #{File.dirname(path).sub(Dir.home, '~')}"
        Gtk::MenuItem.new_with_label(label).tap do |entry|
          entry.tooltip_text = path
          entry.signal_connect('activate') { emit(:open_recent, path) }
        end
      end

      def bind_accelerator(entry, accelerator)
        return unless accelerator

        key, modifiers = Gtk.accelerator_parse(accelerator)
        entry.add_accelerator('activate', @accelerators, key, modifiers, :visible)
      end
    end
  end
end
