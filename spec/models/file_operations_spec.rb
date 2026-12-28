# frozen_string_literal: true

require 'tmpdir'

RSpec.describe Rubur::Models::FileOperations do
  let(:dir) { Dir.mktmpdir }
  let(:trashed) { [] }
  let(:files) do
    trasher = lambda do |path|
      trashed << path
      FileUtils.rm_rf(path)
    end
    described_class.new(trasher: trasher)
  end

  after { FileUtils.rm_rf(dir) }

  it 'creates files and folders and returns their paths' do
    file = files.create_file(dir, 'a.rb')
    folder = files.create_folder(dir, 'lib')
    expect([File.file?(file), File.directory?(folder)]).to eq([true, true])
  end

  it 'refuses names that are empty, nested or already taken' do
    files.create_file(dir, 'a.rb')
    ['', '  ', 'x/y', '..', 'a.rb'].each do |name|
      expect { files.create_file(dir, name) }.to raise_error(described_class::Error)
    end
  end

  it 'renames in place and refuses to overwrite' do
    from = files.create_file(dir, 'a.rb')
    files.create_file(dir, 'b.rb')
    expect(files.rename(from, 'c.rb')).to eq(File.join(dir, 'c.rb'))
    expect { files.rename(File.join(dir, 'c.rb'), 'b.rb') }
      .to raise_error(described_class::Error, /already exists/)
  end

  it 'moves a file into a folder and back out of it' do
    file = files.create_file(dir, 'a.rb')
    folder = files.create_folder(dir, 'lib')
    inside = files.move(file, folder)
    expect(File.exist?(File.join(folder, 'a.rb'))).to be(true)
    expect(files.move(inside, dir)).to eq(file)
  end

  it 'treats a move to the same folder as nothing to do' do
    file = files.create_file(dir, 'a.rb')
    expect(files.move(file, dir)).to eq(file)
  end

  it 'does not move a folder into itself or into its own children' do
    folder = files.create_folder(dir, 'lib')
    child = files.create_folder(folder, 'sub')
    [folder, child].each do |target|
      expect { files.move(folder, target) }
        .to raise_error(described_class::Error, /itself/)
    end
  end

  it 'does not overwrite a file of the same name when moving' do
    folder = files.create_folder(dir, 'lib')
    files.create_file(folder, 'a.rb')
    expect { files.move(files.create_file(dir, 'a.rb'), folder) }
      .to raise_error(described_class::Error, /already exists/)
  end

  it 'hands deletions to the trasher and complains about missing files' do
    file = files.create_file(dir, 'a.rb')
    files.trash(file)
    expect(trashed).to eq([file])
    expect { files.trash(file) }
      .to raise_error(described_class::Error, /no longer exists/)
  end

  it 'reports a failing trasher' do
    file = File.join(dir, 'a.rb')
    File.write(file, '')
    failing = described_class.new(trasher: ->(_) { false })
    expect { failing.trash(file) }
      .to raise_error(described_class::TrashUnavailable, /trash/)
  end

  it 'deletes permanently when asked to' do
    file = files.create_file(dir, 'a.rb')
    folder = files.create_folder(dir, 'lib')
    files.create_file(folder, 'b.rb')
    [file, folder].each { |path| files.delete_permanently(path) }
    expect(Dir.children(dir)).to eq([])
  end

  describe 'with the workspace' do
    it 'finds the open documents of a file or of a folder' do
      workspace = Rubur::Models::Workspace.new
      inside = workspace.new_document.tap { |doc| doc.relocate('/p/lib/a.rb') }
      outside = workspace.new_document.tap { |doc| doc.relocate('/p/libx/b.rb') }
      expect(workspace.documents_under('/p/lib')).to eq([inside])
      expect(workspace.documents_under('/p/libx/b.rb')).to eq([outside])
    end
  end
end
