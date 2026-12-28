# frozen_string_literal: true

RSpec.describe Rubur::Models::CommentToggle do
  subject(:toggle) { described_class.new('#') }

  it 'comments at the shallowest indentation, skipping blank lines' do
    lines = ['  a', '', '    b']
    expect(toggle.apply(lines)).to eq(['  # a', '', '  #   b'])
  end

  it 'uncomments when every code line is commented' do
    expect(toggle.apply(['  # a', '#b'])).to eq(['  a', 'b'])
  end

  it 'comments when only some lines are commented' do
    expect(toggle.apply(['# a', 'b'])).to eq(['# # a', '# b'])
  end

  it 'leaves blank selections alone' do
    expect(toggle.apply(['', ' '])).to eq(['', ' '])
  end
end
