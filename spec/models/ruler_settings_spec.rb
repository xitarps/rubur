# frozen_string_literal: true

RSpec.describe Rubur::Models::RulerSettings do
  it 'starts with every ruler off and a custom column of 100' do
    rulers = described_class.new
    expect([rulers.columns, rulers[:ruler_column]]).to eq([[], 100])
  end

  it 'lists the active columns in order' do
    rulers = described_class.new('ruler_wide' => true, 'ruler_narrow' => true,
                                 'ruler_custom' => true, 'ruler_column' => 100)
    expect(rulers.columns).to eq([90, 100, 120])
  end

  it 'only draws the custom column while it is switched on' do
    rulers = described_class.new('ruler_column' => 72)
    expect(rulers.columns).to eq([])
    rulers.set(:ruler_custom, true)
    expect(rulers.columns).to eq([72])
  end

  it 'does not repeat a column and keeps the custom one within limits' do
    rulers = described_class.new('ruler_narrow' => true, 'ruler_custom' => true,
                                 'ruler_column' => 90)
    expect(rulers.columns).to eq([90])
    rulers.set(:ruler_column, 9999)
    expect(rulers[:ruler_column]).to eq(500)
    rulers.set(:ruler_column, 0)
    expect(rulers[:ruler_column]).to eq(1)
  end

  it 'is saved and restored by the preferences' do
    path = File.join(Dir.mktmpdir, 'settings.json')
    prefs = Rubur::Models::Preferences.load(path)
    prefs.change(ruler_narrow: true, ruler_custom: true, ruler_column: 80)
    expect(Rubur::Models::Preferences.load(path).rulers.columns).to eq([80, 90])
  end
end
