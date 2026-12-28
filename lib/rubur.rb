# frozen_string_literal: true

# A small graphical text editor (GTK 3) organised as Model-View-Controller.
module Rubur
  VERSION = '1.0.0'
end

require_relative 'rubur/gtk_runtime'
require_relative 'rubur/observable'
require_relative 'rubur/file_watcher'

%w[app_paths config_format theme_catalog file_store history language
   language_catalog highlighter search file_tree comment_toggle quoted_strings
   zoom_settings ruler_settings window_settings region_scanner block_scanner
   do_end_scanner brace_scanner text_commands electric_indent buffer_events
   document workspace preferences system_trash file_operations recent_files painted_lines
   term_pattern project_search project_replace path_names file_manager].each do |name|
  require_relative "rubur/models/#{name}"
end

require_relative 'rubur/background_job'

%w[theme_palettes chrome_css theme app_style tags text_regions
   right_click text_clipboard clipboard_commands line_marks visible_lines
   block_colors syntax_scan
   syntax_painter gutter whitespace_mark whitespace_grid whitespace_exact
   whitespace_markers rulers editor_view tab_label
   zoom_button status_bar_view dialogs font_families vte_bindings terminal_view
   terminal_tab_label terminal_panel wheel_zoom terminal_dock sidebar_dock ruler_fields
   zoom_fields size_fields config_link settings_dialog find_bar_builder find_bar_view
   context_menu
   sidebar_store sidebar_watcher sidebar_drag sidebar_menu_items sidebar_input
   sidebar_view about_dialog search_labels search_results search_view side_panel
   menu_bar_view
   window_size_keeper main_window].each do |name|
  require_relative "rubur/views/#{name}"
end

%w[menu_spec editor_controller find_controller explorer_controller file_commands
   view_commands zoom_commands preference_application config_sync config_commands
   search_controller replace_controller project_search_commands connections
   tab_management path_commands application_controller].each do |name|
  require_relative "rubur/controllers/#{name}"
end

require_relative 'rubur/application'
