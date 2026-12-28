# frozen_string_literal: true

RSpec.describe Rubur::Controllers::FindController, :gtk do
  subject(:finder) { described_class.new(bar) { editor } }

  let(:document) { Rubur::Models::Document.new(path: 'a.rb', text: "foo Foo\nbar foo\n") }
  let(:view) { Rubur::Views::EditorView.new(document, Rubur::Views::Theme.dark) }
  let(:tab) { Rubur::Views::TabLabel.new('a.rb') { nil } }
  let(:editor) { Rubur::Controllers::EditorController.new(document, view, tab) }
  let(:bar) { Rubur::Views::FindBarView.new }

  def status = bar.instance_variable_get(:@status).text

  before do
    finder
    bar.open('foo', replace: true)
  end

  it 'selects the first match and counts the matches' do
    expect(document.selected_text).to eq('foo')
    expect(status).to eq('1 of 3')
  end

  it 'steps forward and backward with wrap-around' do
    finder.step(:next)
    expect(document.selection).to eq([4, 7])
    2.times { finder.step(:next) }
    expect(document.selection).to eq([0, 3])
    finder.step(:previous)
    expect(document.selection).to eq([12, 15])
  end

  it 'replaces the current match and moves on' do
    bar.instance_variable_get(:@replace).text = 'baz'
    bar.send(:emit, :replace)
    expect(document.text).to start_with("baz Foo\n")
    expect(document.selection).to eq([4, 7])
  end

  it 'replaces every match as one undoable step' do
    bar.instance_variable_get(:@replace).text = 'x'
    bar.send(:emit, :replace_all)
    expect(document.text).to eq("x x\nbar x\n")
    expect(status).to eq('Replaced 3')
    document.undo_edit
    expect(document.text).to eq("foo Foo\nbar foo\n")
  end

  it 'reports when nothing matches' do
    bar.open('zzz', replace: false)
    expect(status).to eq('No results')
  end

  it 'flags the field and the counter when nothing matches' do
    field = bar.instance_variable_get(:@find)
    field.text = 'zzzz'
    expect([field.style_context.has_class('error'), status]).to eq([true, 'No results'])
    field.text = 'foo'
    expect(field.style_context.has_class('error')).to be(false)
  end
end
