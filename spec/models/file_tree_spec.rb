# frozen_string_literal: true

RSpec.describe Rubur::Models::FileTree do
  it 'lists directories first and hides ignored folders' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(%w[zeta .git src].map { |name| File.join(dir, name) })
      File.write(File.join(dir, 'b.rb'), '')
      File.write(File.join(dir, 'A.rb'), '')
      expect(described_class.entries(dir).map(&:name)).to eq(%w[src zeta A.rb b.rb])
    end
  end

  it 'returns an empty list for a missing folder' do
    expect(described_class.entries('/nonexistent/dir')).to eq([])
  end
end
