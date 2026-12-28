# frozen_string_literal: true

RSpec.describe Rubur::Models::ZoomSettings do
  subject(:zooms) { described_class.new }

  it 'starts every area at 100%' do
    expect(described_class::AREAS.map { |area| zooms[area] }).to eq([100, 100, 100])
  end

  it 'zooms each area on its own, 10% per step' do
    zooms.step(:terminal, 3)
    zooms.step(:sidebar, -2)
    expect([zooms[:editor], zooms[:sidebar], zooms[:terminal]]).to eq([100, 80, 130])
  end

  it 'keeps every area within 30% and 400%' do
    zooms.set(:editor, 9999)
    zooms.set(:sidebar, 1)
    expect([zooms[:editor], zooms[:sidebar]]).to eq([400, 30])
  end

  it 'rejects an unknown area' do
    expect { zooms.set(:menu, 150) }.to raise_error(KeyError)
  end

  it 'reads and writes the stored names' do
    stored = described_class.new('zoom' => 120, 'terminal_zoom' => 150)
    expect(stored.to_h).to eq(zoom: 120, sidebar_zoom: 100, terminal_zoom: 150)
  end
end
