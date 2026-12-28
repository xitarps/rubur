# frozen_string_literal: true

RSpec.describe Rubur::Models::History do
  subject(:history) { described_class.new }

  it 'drops the oldest steps when the states weigh more than the budget' do
    weighed = described_class.new(budget: 10, &:length)
    %w[aaaa bbbb cccc dddd].each { |state| weighed.record(state, :insert) }
    steps = [weighed.step_back('now'), weighed.step_back('cccc'), weighed.step_back('x')]
    expect(steps).to eq(['dddd', 'cccc', nil])
  end

  it 'always keeps the latest step, however big' do
    weighed = described_class.new(budget: 1, &:length)
    weighed.record('a-very-long-state', :insert)
    expect(weighed.step_back('now')).to eq('a-very-long-state')
  end

  it 'steps back and forward through recorded states' do
    history.record(:a, :insert)
    history.record(:b, :insert)
    expect(history.step_back(:c)).to eq(:b)
    expect(history.step_back(:b)).to eq(:a)
    expect(history.step_forward(:a)).to eq(:b)
  end

  it 'groups consecutive typing into one step' do
    3.times { |index| history.record(index, :typing) }
    expect(history.step_back(:now)).to eq(0)
    expect(history.step_back(0)).to be_nil
  end

  it 'starts a new group after break_group' do
    history.record(:a, :typing)
    history.break_group
    history.record(:b, :typing)
    expect(history.step_back(:now)).to eq(:b)
  end

  it 'drops redo states after a new edit' do
    history.record(:a, :insert)
    history.step_back(:b)
    history.record(:c, :insert)
    expect(history.step_forward(:d)).to be_nil
  end

  it 'keeps at most LIMIT states' do
    (described_class::LIMIT + 5).times { |index| history.record(index, :insert) }
    count = 0
    count += 1 while history.step_back(:x)
    expect(count).to eq(described_class::LIMIT)
  end
end
