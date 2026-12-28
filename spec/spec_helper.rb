# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'tmpdir'
# The specs never read or write the real configuration.
ENV['XDG_CONFIG_HOME'] = Dir.mktmpdir('rubur-spec-config')
require 'rubur'

GTK_READY = begin
  Rubur::GtkRuntime.load!
  true
rescue Rubur::GtkRuntime::MissingLibrary
  false
end

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.filter_run_excluding(gtk: true) unless GTK_READY
end
