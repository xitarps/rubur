# frozen_string_literal: true

RSpec.describe Rubur::Models::PaintedLines do
  subject(:painted) { described_class.new }

  def paint(*lines) = lines.each { |line| painted.add(line) }

  it 'tells the runs of lines still to paint' do
    paint(2, 3, 7)
    expect(painted.unpainted_runs(0, 9)).to eq([[0, 1], [4, 6], [8, 9]])
  end

  it 'has no runs when everything is painted' do
    paint(1, 2, 3)
    expect(painted.unpainted_runs(1, 3)).to eq([])
  end

  it 'moves the lines below added lines down with them' do
    paint(1, 5, 9)
    painted.shift(5, 2)
    expect(painted.lines.sort).to eq([1, 5, 11])
  end

  it 'moves the lines below removed lines up and forgets the removed ones' do
    paint(1, 5, 6, 7, 9)
    painted.shift(5, -2)
    expect(painted.lines.sort).to eq([1, 5, 7])
  end

  it 'forgets a range of lines that got new text' do
    paint(1, 2, 3, 4, 8)
    painted.forget(2, 4)
    expect(painted.lines.sort).to eq([1, 8])
  end

  it 'forgets everything on clear' do
    paint(1, 2)
    painted.clear
    expect(painted.include?(1)).to be(false)
  end
end

RSpec.describe Rubur::Models::LineDiff do
  it 'lists the lines whose entries differ, added or removed' do
    before = { 1 => :a, 2 => :b, 3 => :c }
    after = { 1 => :a, 2 => :x, 4 => :d }
    expect(described_class.between(before, after).sort).to eq([2, 3, 4])
  end

  it 'is empty for equal hashes' do
    expect(described_class.between({ 1 => [1] }, { 1 => [1] })).to eq([])
  end
end
