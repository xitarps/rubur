# frozen_string_literal: true

RSpec.describe Rubur::Models::Search do
  def search(query, text = 'one Two two three TWO', **)
    described_class.new(text, query, **)
  end

  it 'finds matches ignoring case by default' do
    expect(search('two').matches).to eq([[4, 7], [8, 11], [18, 21]])
  end

  it 'can be case sensitive' do
    expect(search('two', case_sensitive: true).matches).to eq([[8, 11]])
  end

  it 'supports regular expressions' do
    expect(search('t\w+', regex: true).matches.size).to eq(4)
  end

  it 'reports invalid regular expressions instead of raising' do
    result = search('(', regex: true)
    expect(result.matches).to be_empty
    expect(result.error).not_to be_nil
  end

  it 'moves to the next and previous match with wrap-around' do
    result = search('two')
    expect(result.next_from(5)).to eq([8, 11])
    expect(result.next_from(19)).to eq([4, 7])
    expect(result.previous_before(8)).to eq([4, 7])
    expect(result.previous_before(0)).to eq([18, 21])
  end

  it 'replaces every match' do
    expect(search('two').replace_all('2')).to eq('one 2 2 three 2')
  end

  it 'returns nothing for an empty query' do
    expect(search('').matches).to be_empty
  end
end
