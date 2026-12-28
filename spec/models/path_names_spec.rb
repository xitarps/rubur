# frozen_string_literal: true

RSpec.describe Rubur::Models::PathNames do
  it 'writes a file inside the folder from the folder down' do
    expect(described_class.relative('/work/app/lib/a.rb', '/work/app')).to eq('lib/a.rb')
  end

  it 'writes the folder itself as a dot' do
    expect(described_class.relative('/work/app', '/work/app')).to eq('.')
  end

  it 'copes with a folder given with a trailing slash' do
    expect(described_class.relative('/work/app/a.rb', '/work/app/')).to eq('a.rb')
  end

  it 'keeps the full path of a file outside the folder' do
    expect(described_class.relative('/work/app2/a.rb',
                                    '/work/app')).to eq('/work/app2/a.rb')
  end

  it 'keeps the full path when no folder is open' do
    expect(described_class.relative('/work/app/a.rb', nil)).to eq('/work/app/a.rb')
  end
end
