# frozen_string_literal: true

RSpec.describe Rubur::Models::FileStore do
  it 'reads missing files as empty text' do
    expect(described_class.read('/nonexistent/file')).to eq('')
  end

  it 'replaces invalid UTF-8 bytes when reading' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'bin.txt')
      File.binwrite(path, "ok\xFF")
      expect(described_class.read(path)).to be_valid_encoding
    end
  end

  it 'writes a trailing newline unless the text is empty' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'a.txt')
      described_class.write(path, 'abc')
      expect(File.read(path)).to eq("abc\n")
      described_class.write(path, '')
      expect(File.read(path)).to eq('')
    end
  end
end
