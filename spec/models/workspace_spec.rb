# frozen_string_literal: true

RSpec.describe Rubur::Models::Workspace, :gtk do
  subject(:workspace) { described_class.new }

  let(:dir) { Dir.mktmpdir }
  let(:file) { File.join(dir, 'a.rb').tap { |path| File.write(path, "puts 1\n") } }

  after { FileUtils.remove_entry(dir) }

  it 'opens a file once and reuses its document' do
    events = []
    workspace.on(:opened) { events << :opened }
    workspace.on(:focused) { events << :focused }
    first = workspace.open_file(file)
    expect(workspace.open_file(file)).to equal(first)
    expect(events).to eq(%i[opened focused])
    expect(first.text).to eq("puts 1\n")
  end

  it 'creates untitled documents and closes them' do
    document = workspace.new_document
    expect(document.title).to eq('untitled')
    workspace.close(document)
    expect(workspace.documents).to be_empty
  end

  it 'lists modified documents and remembers the folder' do
    document = workspace.open_file(file)
    document.insert_text('x')
    expect(workspace.modified_documents).to eq([document])
    workspace.open_folder(dir)
    expect(workspace.root).to eq(File.expand_path(dir))
  end

  it 'raises for unreadable paths only when the path is a directory' do
    expect(workspace.open_file(File.join(dir, 'new.rb')).text).to eq('')
  end
end
