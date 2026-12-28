# frozen_string_literal: true

require 'tmpdir'

RSpec.describe Rubur::Views::SidebarStore, :gtk do
  subject(:store) { described_class.new }

  let(:root) { Dir.mktmpdir }
  let(:tree) { Gtk::TreeView.new_with_model(store.model) }

  before do
    FileUtils.mkdir_p(File.join(root, 'lib', 'deep'))
    File.write(File.join(root, 'lib', 'deep', 'x.rb'), '')
    File.write(File.join(root, 'lib', 'a.rb'), '')
    File.write(File.join(root, 'z.txt'), '')
    store.attach(tree)
    tree.signal_connect('row-expanded') { |_, iter, _| store.expanded(iter) }
    store.load(root)
  end

  after { FileUtils.rm_rf(root) }

  def names(parent = nil)
    found, iter = store.model.iter_children(parent)
    list = []
    while found
      list << File.basename(store.file_at(iter).to_s)
      found = store.model.iter_next(iter)
    end
    list
  end

  def row_for(file)
    store.reveal(file)&.then { |path| store.model.get_iter(path)[1] }
  end

  it 'lists folders first and keeps a placeholder under each folder' do
    expect(names).to eq(%w[lib z.txt])
    expect(names(store.model.iter_first[1])).to eq([''])
  end

  it 'lists a folder when it is opened, never leaving it without rows' do
    iter = store.model.iter_first[1]
    store.expanded(iter)
    expect(names(iter)).to eq(%w[deep a.rb])
  end

  it 'reveals a nested file by opening the folders above it' do
    path = store.reveal(File.join(root, 'lib', 'deep', 'x.rb'))
    expect(path.to_string).to eq('0:0:0')
  end

  it 'answers nil for a file that is not there' do
    expect(store.reveal(File.join(root, 'nope.rb'))).to be_nil
  end

  it 'keeps the opened folders when it lists again' do
    store.reveal(File.join(root, 'lib', 'a.rb'))
    File.write(File.join(root, 'lib', 'b.rb'), '')
    store.reload
    expect(names(row_for(File.join(root, 'lib')))).to include('a.rb', 'b.rb')
  end
end
