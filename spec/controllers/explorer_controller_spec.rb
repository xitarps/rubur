# frozen_string_literal: true

require 'tmpdir'

RSpec.describe Rubur::Controllers::ExplorerController, :gtk do
  let(:root) { Dir.mktmpdir }
  let(:dialogs) { Rubur::Views::Dialogs }
  let(:workspace) { Rubur::Models::Workspace.new }
  let(:opened) { [] }
  let(:sidebar) do
    Class.new do
      include Rubur::Observable

      attr_reader :revealed, :reloads

      def initialize = (@revealed = []) && (@reloads = 0)
      def reveal(path) = @revealed << path
      def reload = @reloads += 1
      def focus = nil
    end.new
  end
  let(:trashed) { [] }
  let(:bin) { Dir.mktmpdir }
  let(:notes) { [] }
  let(:files) do
    trasher = lambda do |path|
      trashed << path
      FileUtils.mv(path, File.join(bin, path.tr('/', '_')))
    end
    restorer = lambda do |path|
      FileUtils.mv(File.join(bin, path.tr('/', '_')), path)
    end
    Rubur::Models::FileOperations.new(trasher: trasher, restorer: restorer)
  end

  before do
    window = double(window: nil, sidebar: sidebar)
    @controller_for_undo = described_class.new(window: window, workspace: workspace,
                                               open_file: lambda { |path|
                                                 opened << path
                                               },
                                               notify: lambda { |text|
                                                 notes << text
                                               }, files: files)
    allow(dialogs).to receive(:error)
  end

  after { FileUtils.rm_rf([root, bin]) }

  def path(*parts) = File.join(root, *parts)

  it 'creates a file, shows it and opens it' do
    allow(dialogs).to receive(:prompt).and_return('a.rb')
    sidebar.send(:emit, :new_file, root)
    expect([File.file?(path('a.rb')), sidebar.revealed, opened]).to eq(
      [true, [path('a.rb')], [path('a.rb')]]
    )
  end

  it 'creates a folder and shows it without opening anything' do
    allow(dialogs).to receive(:prompt).and_return('lib')
    sidebar.send(:emit, :new_folder, root)
    expect([File.directory?(path('lib')), opened]).to eq([true, []])
  end

  it 'does nothing when the name prompt is cancelled' do
    allow(dialogs).to receive(:prompt).and_return(nil)
    sidebar.send(:emit, :new_file, root)
    expect(Dir.children(root)).to eq([])
  end

  it 'tells the user why a name was refused' do
    File.write(path('a.rb'), '')
    allow(dialogs).to receive(:prompt).and_return('a.rb')
    sidebar.send(:emit, :new_file, root)
    expect(dialogs).to have_received(:error).with(nil, /already exists/)
  end

  it 'renames a file and the open document follows it' do
    File.write(path('a.rb'), '')
    document = workspace.open_file(path('a.rb'))
    allow(dialogs).to receive(:prompt).and_return('b.py')
    sidebar.send(:emit, :rename, path('a.rb'))
    expect([document.path, document.language.name]).to eq([path('b.py'), 'Python'])
  end

  it 'moves a folder and every open document inside it follows' do
    FileUtils.mkdir_p([path('src'), path('dest')])
    File.write(path('src', 'a.rb'), '')
    document = workspace.open_file(path('src', 'a.rb'))
    sidebar.send(:emit, :move, path('src'), path('dest'))
    expect([document.path, File.exist?(path('dest', 'src', 'a.rb'))])
      .to eq([path('dest', 'src', 'a.rb'), true])
  end

  it 'deletes to the trash only after confirmation' do
    File.write(path('a.rb'), '')
    allow(dialogs).to receive(:confirm_trash?).and_return(false, true)
    2.times { sidebar.send(:emit, :delete, path('a.rb')) }
    expect([trashed, File.exist?(path('a.rb'))]).to eq([[path('a.rb')], false])
  end

  it 'offers to delete for good when there is no trash, and respects a refusal' do
    File.write(path('a.rb'), '')
    failing = Rubur::Models::FileOperations.new(trasher: ->(_) { false })
    window = double(window: nil, sidebar: sidebar)
    controller = described_class.new(window: window, workspace: workspace,
                                     open_file: ->(_) {}, files: failing)
    allow(dialogs).to receive_messages(confirm_trash?: true,
                                       confirm_delete_forever?: false)
    controller.delete(path('a.rb'))
    expect(File.exist?(path('a.rb'))).to be(true)
  end

  describe 'undo' do
    it 'takes back a rename, and the open document follows again' do
      File.write(path('a.rb'), '')
      document = workspace.open_file(path('a.rb'))
      allow(dialogs).to receive(:prompt).and_return('b.rb')
      sidebar.send(:emit, :rename, path('a.rb'))
      undo
      expect([File.exist?(path('a.rb')), File.exist?(path('b.rb')), document.path])
        .to eq([true, false, path('a.rb')])
    end

    it 'takes back a move, into and out of folders' do
      FileUtils.mkdir(path('dest'))
      File.write(path('a.rb'), '')
      sidebar.send(:emit, :move, path('a.rb'), path('dest'))
      expect(File.exist?(path('dest', 'a.rb'))).to be(true)
      undo
      expect([File.exist?(path('a.rb')),
              File.exist?(path('dest', 'a.rb'))]).to eq([true, false])
    end

    it 'brings back what was deleted' do
      File.write(path('a.rb'), 'keep me')
      allow(dialogs).to receive(:confirm_trash?).and_return(true)
      sidebar.send(:emit, :delete, path('a.rb'))
      expect(File.exist?(path('a.rb'))).to be(false)
      undo
      expect(File.read(path('a.rb'))).to eq('keep me')
    end

    it 'goes back one step at a time, newest first, and says when it is out' do
      File.write(path('a.rb'), '')
      allow(dialogs).to receive(:prompt).and_return('b.rb', 'c.rb')
      sidebar.send(:emit, :rename, path('a.rb'))
      sidebar.send(:emit, :rename, path('b.rb'))
      undo
      expect(Dir.children(root)).to eq(['b.rb'])
      2.times { undo }
      expect([Dir.children(root),
              notes.last]).to eq([['a.rb'], 'Nothing to undo in the explorer'])
    end
  end

  def undo = @controller_for_undo.undo
end
