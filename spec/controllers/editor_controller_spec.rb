# frozen_string_literal: true

RSpec.describe Rubur::Controllers::EditorController, :gtk do
  subject(:editor) { described_class.new(document, view, tab) }

  let(:document) { Rubur::Models::Document.new(path: 'a.rb', text: text) }
  let(:view) { Rubur::Views::EditorView.new(document, Rubur::Views::Theme.dark) }
  let(:tab) { Rubur::Views::TabLabel.new('a.rb') { nil } }
  let(:text) { "def a\n  1\nend\n" }

  def key(name, state = {}) = editor.send(:key_pressed, Gdk.keyval_from_name(name), state)

  before { document.go_to_line(1) }

  it 'indents after Enter at the end of a def line' do
    document.buffer.place_cursor(document.buffer.get_iter_at_offset(5))
    expect(key('Return')).to be(true)
    expect(document.text.lines[1]).to eq("  \n")
  end

  it 'turns Tab into a tab character and Shift+Tab into an unindent' do
    key('Tab')
    expect(document.text).to start_with("\tdef a")
    key('ISO_Left_Tab', { shift_mask: true })
    expect(document.text).to start_with('def a')
  end

  it 'leaves shortcuts with Ctrl or Alt to GTK' do
    expect(key('Return', { control_mask: true })).to be(false)
    expect(key('a')).to be(false)
  end

  it 'reports status for the status bar' do
    document.select_range(0, 3)
    expect(editor.status).to include(line: 1, selected: 3, language: 'Ruby')
  end

  it 'delegates editing commands to the document' do
    editor.duplicate_line
    expect(document.text).to start_with("def a\ndef a\n")
    editor.undo
    expect(document.text).to eq(text)
  end

  it 'updates the status when the cursor moves' do
    seen = []
    editor.on(:status) { |info| seen << info[:line] }
    document.go_to_line(2)
    GLib::MainContext.default.iteration(false) while GLib::MainContext.default.pending
    expect(seen).to include(2)
  end
end
