# frozen_string_literal: true

module Rubur
  module Controllers
    # The menu bar as data: menu title => items. Each item is a Command or
    # SEPARATOR. A command's id names the ApplicationController method it runs.
    module MenuSpec
      Command = Struct.new(:id, :label, :accelerator)
      SEPARATOR = :separator
      # Where the "Open Recent" submenu goes (its items come from RecentFiles).
      RECENT = :recent

      def self.command(id, label, accelerator = nil) = Command.new(id, label, accelerator)

      FILE = [
        command(:new_file, '_New File', '<Control>n'),
        command(:open_file, '_Open File...', '<Control>o'),
        command(:open_folder, 'Open _Folder...', '<Control><Shift>o'),
        RECENT,
        SEPARATOR,
        command(:save, '_Save', '<Control>s'),
        command(:save_as, 'Save _As...', '<Control><Shift>s'),
        SEPARATOR,
        command(:settings, 'Se_ttings...', '<Control>comma'),
        SEPARATOR,
        command(:close_tab, '_Close Tab', '<Control>w'),
        command(:quit, '_Quit', '<Control>q')
      ].freeze

      EDIT = [
        command(:undo, '_Undo', '<Control>z'),
        command(:redo, '_Redo', '<Control>y'),
        SEPARATOR,
        command(:cut, 'Cu_t'), command(:copy, '_Copy'), command(:paste, '_Paste'),
        command(:select_all, 'Select _All'),
        SEPARATOR,
        command(:duplicate_line, '_Duplicate Line', '<Control><Shift>d'),
        command(:delete_line, 'De_lete Line', '<Control><Shift>k'),
        command(:toggle_comment, 'Toggle Co_mment', '<Control>slash'),
        command(:indent_lines, '_Indent', '<Control>bracketright'),
        command(:unindent_lines, 'U_nindent', '<Control>bracketleft')
      ].freeze

      SEARCH = [
        command(:find, '_Find...', '<Control>f'),
        command(:replace, '_Replace...', '<Control>h'),
        command(:find_in_files, 'Find in F_iles...', '<Control><Shift>f'),
        command(:find_next, 'Find _Next', 'F3'),
        command(:find_previous, 'Find _Previous', '<Shift>F3'),
        SEPARATOR,
        command(:go_to_line, '_Go to Line...', '<Control>g')
      ].freeze

      VIEW = [
        command(:toggle_sidebar, 'Toggle _Sidebar', '<Control>b'),
        command(:toggle_terminal, 'Toggle _Terminal', '<Control>j'),
        command(:new_terminal, 'Ne_w Terminal', '<Control><Shift>j'),
        command(:reopen_terminal, '_Reopen Closed Terminal'),
        command(:toggle_word_wrap, 'Toggle _Word Wrap', '<Alt>z'),
        command(:toggle_whitespace, 'Show Whit_espace', '<Control><Shift>w'),
        command(:toggle_theme, 'Next _Theme', '<Control><Shift>t'),
        SEPARATOR,
        command(:zoom_in, 'Zoom _In', '<Control>equal'),
        command(:zoom_out, 'Zoom _Out', '<Control>minus'),
        command(:zoom_reset, '_Reset Zoom', '<Control>0')
      ].freeze

      HELP = [
        command(:about, '_About Rubur')
      ].freeze

      MENUS = { '_File' => FILE, '_Edit' => EDIT, '_Search' => SEARCH,
                '_View' => VIEW, '_Help' => HELP }.freeze
    end
  end
end
