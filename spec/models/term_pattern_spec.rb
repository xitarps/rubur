# frozen_string_literal: true

RSpec.describe Rubur::Models::TermPattern do
  def pattern(term, **) = described_class.new(term, **)

  it 'takes a plain term literally' do
    expect(pattern('a.c').first('abc a.c')&.begin(0)).to eq(4)
  end

  it 'reads a regex when asked to' do
    match = pattern('a.c', regex: true).first('xx abc')
    expect([match.begin(0), match[0]]).to eq([3, 'abc'])
  end

  it 'ignores case unless asked not to' do
    expect(pattern('foo').first('FOO')).not_to be_nil
    expect(pattern('foo', case_sensitive: true).first('FOO')).to be_nil
  end

  it 'does not count empty matches' do
    expect(pattern('x*', regex: true).first('abc')).to be_nil
    expect(pattern('x*', regex: true).replace('abc', '-')).to eq(['abc', 0])
  end

  it 'replaces a plain term with the replacement as it is' do
    expect(pattern('a', regex: false).replace('banana',
                                              '\1$&')).to eq(['b\1$&n\1$&n\1$&', 3])
  end

  it 'expands groups, names, the whole match and escaped backslashes in a regex' do
    text, count = pattern('(?<k>\w+)=(?<v>\d+)', regex: true)
                  .replace('a=1 b=2', '\2:\k<k> [\&] \\\\ \9')
    expect([text, count]).to eq(['1:a [a=1] \\  2:b [b=2] \\ ', 2])
  end

  it 'raises RegexpError for an invalid regex' do
    expect { pattern('(unclosed', regex: true) }.to raise_error(RegexpError)
  end

  it 'gives up on a pattern that takes forever' do
    slow = pattern('(a*)*\1$', regex: true)
    expect { slow.first("#{'a' * 40}!") }.to raise_error(Regexp::TimeoutError)
  end
end
