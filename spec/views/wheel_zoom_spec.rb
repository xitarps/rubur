# frozen_string_literal: true

RSpec.describe Rubur::Views::WheelZoom do
  subject(:wheel) { described_class.new }

  it 'zooms in on a wheel click up and out on a click down' do
    expect([wheel.step(:up, 0.0), wheel.step(:down, 0.0)]).to eq([1, -1])
  end

  it 'adds up small touchpad deltas until they make a whole step' do
    steps = Array.new(5) { wheel.step(:smooth, -0.3) }
    expect(steps).to eq([0, 0, 0, 1, 0])
  end

  it 'zooms out on positive smooth deltas and ignores other directions' do
    expect(wheel.step(:smooth, 1.0)).to eq(-1)
    expect(wheel.step(:left, 0.0)).to eq(0)
  end
end
