# frozen_string_literal: true

RSpec.describe Rubur::Models::ProjectReplace do
  let(:dir) { Dir.mktmpdir }

  after { FileUtils.rm_rf(dir) }

  def file(name, content)
    File.join(dir, name).tap { |path| File.binwrite(path, content) }
  end

  it 'replaces every occurrence in each file and counts them' do
    a = file('a.rb', "foo bar foo\nfoo\n")
    b = file('b.rb', "nothing\n")
    result = described_class.new('foo', 'baz').run([a, b])
    expect([File.read(a), File.read(b), result.files, result.replacements])
      .to eq(["baz bar baz\nbaz\n", "nothing\n", [a], 3])
  end

  it 'ignores case unless asked not to' do
    a = file('a.txt', 'Foo FOO foo')
    described_class.new('foo', 'x').run([a])
    expect(File.read(a)).to eq('x x x')
    b = file('b.txt', 'Foo FOO foo')
    described_class.new('foo', 'x', case_sensitive: true).run([b])
    expect(File.read(b)).to eq('Foo FOO x')
  end

  it 'takes the term and the replacement literally' do
    a = file('a.txt', 'a.c and abc \1')
    described_class.new('a.c', '\1$&').run([a])
    expect(File.read(a)).to eq('\1$& and abc \1')
  end

  it 'keeps line endings, the missing final newline and the permissions' do
    a = file('a.txt', "x one\r\ny one")
    File.chmod(0o750, a)
    described_class.new('one', '1').run([a])
    expect([File.binread(a), File.stat(a).mode & 0o777]).to eq(["x 1\r\ny 1", 0o750])
  end

  it 'replaces with regex groups, line by line' do
    a = file('a.txt', "name: ann\nname: bob\n")
    result = described_class.new('name: (\\w+)', 'user=\\1', regex: true).run([a])
    expect([File.read(a), result.replacements]).to eq(["user=ann\nuser=bob\n", 2])
  end

  it 'never lets a regex run across lines' do
    a = file('a.txt', "one\ntwo\n")
    described_class.new('one\\stwo', 'x', regex: true).run([a])
    expect(File.read(a)).to eq("one\ntwo\n")
  end

  it 'skips a file where the pattern takes too long' do
    a = file('a.txt', "#{'a' * 40}!\n")
    result = described_class.new('(a*)*\\1$', 'x', regex: true).run([a])
    expect(result.skipped.keys).to eq([a])
  end

  it 'can delete the term' do
    a = file('a.txt', 'a-b-c')
    described_class.new('-', '').run([a])
    expect(File.read(a)).to eq('abc')
  end

  it 'leaves files that are not text alone and says so' do
    a = file('a.bin', "foo \xFF\xFE")
    result = described_class.new('foo', 'x').run([a])
    expect([File.binread(a), result.skipped.keys]).to eq(["foo \xFF\xFE".b, [a]])
  end

  it 'reports a file it cannot read and goes on' do
    a = File.join(dir, 'gone.txt')
    b = file('b.txt', 'foo')
    result = described_class.new('foo', 'x').run([a, b])
    expect([result.skipped.keys, result.files]).to eq([[a], [b]])
  end

  it 'leaves no temporary file behind' do
    described_class.new('a', 'b').run([file('a.txt', 'aaa')])
    expect(Dir.children(dir)).to eq(['a.txt'])
  end
end
