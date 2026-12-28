# frozen_string_literal: true

RSpec.describe Rubur::Controllers::ReplaceController do
  let(:dir) { Dir.mktmpdir }
  let(:workspace) { Rubur::Models::Workspace.new }
  let(:search) { double(clear: nil, :status= => nil) }
  let(:window) { double(window: nil, search: search) }
  let(:notes) { [] }
  let(:controller) do
    described_class.new(window: window, workspace: workspace,
                        notify: ->(text) { notes << text })
  end
  let(:dialogs) { class_double(Rubur::Views::Dialogs).as_stubbed_const }

  def file(name, text) = File.join(dir, name).tap { |path| File.write(path, text) }

  def replace_all?(paths, **)
    controller.replace_all?(term: 'foo', replacement: 'bar',
                            paths: paths, **)
  end

  before { allow(dialogs).to receive(:confirm_replace?).and_return(true) }

  after { FileUtils.rm_rf(dir) }

  it 'rewrites the files and says how many things changed' do
    a = file('a.txt', 'foo foo')
    b = file('b.txt', 'foo')
    replace_all?([a, b])
    expect([File.read(a), File.read(b), notes.last])
      .to eq(['bar bar', 'bar', 'Replaced 3 occurrences in 2 files'])
  end

  it 'changes nothing when the user says no' do
    a = file('a.txt', 'foo')
    allow(dialogs).to receive(:confirm_replace?).and_return(false)
    answer = replace_all?([a])
    expect([File.read(a), notes, answer]).to eq(['foo', [], false])
  end

  it 'asks with the term, the replacement and the number of files' do
    a = file('a.txt', 'foo')
    replace_all?([a])
    expect(dialogs).to have_received(:confirm_replace?)
      .with(nil, a_string_including('“foo”', '“bar”', '1 file?'))
  end

  it 'never touches a file open with unsaved edits' do
    a = file('a.txt', 'foo')
    b = file('b.txt', 'foo')
    workspace.open_file(a).insert_text('!')
    replace_all?([a, b])
    expect([File.read(a), File.read(b), notes.last])
      .to eq(['foo', 'bar',
              'Replaced 1 occurrence in 1 file. Skipped 1 (unsaved edits or unreadable)'])
  end

  it 'brings an open, unedited document up to date' do
    a = file('a.txt', 'foo')
    document = workspace.open_file(a)
    replace_all?([a])
    expect(document.text).to eq('bar')
  end
end
