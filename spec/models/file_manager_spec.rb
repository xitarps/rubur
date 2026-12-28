# frozen_string_literal: true

require 'tmpdir'

RSpec.describe Rubur::Models::FileManager do
  let(:launched) { [] }
  let(:manager) { described_class.new(launcher: ->(argv) { launched << argv }) }

  it 'opens the folder of a file' do
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'a.rb')
      File.write(file, '')
      expect([manager.show(file), launched]).to eq([true, [['xdg-open', dir]]])
    end
  end

  it 'opens a folder itself' do
    Dir.mktmpdir do |dir|
      manager.show(dir)
      expect(launched).to eq([['xdg-open', dir]])
    end
  end

  it 'does nothing when the folder is gone' do
    expect([manager.show('/no/such/dir/a.rb'), launched]).to eq([false, []])
  end

  it 'says false when the launcher cannot start the program' do
    failing = described_class.new(launcher: ->(_) { raise Errno::ENOENT })
    Dir.mktmpdir { |dir| expect(failing.show(dir)).to be(false) }
  end

  it 'knows whether there is something to show' do
    expect([described_class.showable?(nil), described_class.showable?(Dir.tmpdir)])
      .to eq([nil, true])
  end
end
