# frozen_string_literal: true

RSpec.describe Rubur::Models::RecentFiles do
  let(:dir) { Dir.mktmpdir }
  let(:store) { File.join(dir, 'recent.json') }
  let(:recent) { described_class.new(store) }

  def file(name) = File.join(dir, name).tap { |path| File.write(path, '') }

  after { FileUtils.rm_rf(dir) }

  it 'lists the newest first and moves a reopened file to the top' do
    a = file('a.rb')
    b = file('b.rb')
    [a, b, a].each { |path| recent.add(path) }
    expect(recent.paths).to eq([a, b])
  end

  it 'keeps only the most recent ones' do
    files = Array.new(described_class::LIMIT + 3) { |i| file("f#{i}.rb") }
    files.each { |path| recent.add(path) }
    expect(recent.paths).to eq(files.last(described_class::LIMIT).reverse)
  end

  it 'does not list files that are gone' do
    a = file('a.rb')
    recent.add(a)
    File.delete(a)
    expect(recent.paths).to eq([])
  end

  it 'remembers between runs and forgets on clear' do
    a = file('a.rb')
    recent.add(a)
    expect(described_class.new(store).paths).to eq([a])
    recent.clear
    expect(described_class.new(store).paths).to eq([])
  end

  it 'announces changes' do
    heard = 0
    recent.on(:changed) { heard += 1 }
    recent.add(file('a.rb'))
    recent.clear
    expect(heard).to eq(2)
  end

  it 'starts empty from a damaged file' do
    File.write(store, '{oops')
    expect(recent.paths).to eq([])
  end
end
