# frozen_string_literal: true

RSpec.describe Rubur::Models::WindowSettings do
  it 'remembers by default and starts at 1100 x 720, not maximized' do
    settings = described_class.new
    expect([settings.remember?, settings[:window_width], settings[:window_height],
            settings[:window_maximized]]).to eq([true, 1100, 720, false])
  end

  it 'stores how the window was closed' do
    settings = described_class.new
    settings.store(900, 600, true)
    expect([settings[:window_width], settings[:window_height],
            settings[:window_maximized]]).to eq([900, 600, true])
  end

  it 'keeps absurd sizes within limits' do
    settings = described_class.new('window_width' => 5, 'window_height' => 999_999)
    expect([settings[:window_width], settings[:window_height]]).to eq([400, 20_000])
  end

  it 'ignores what it is told while remembering is off' do
    settings = described_class.new('remember_window' => false, 'window_width' => 800)
    settings.store(900, 600, true)
    expect(settings[:window_width]).to eq(800)
  end

  it 'is saved by the preferences only while remembering is on' do
    path = File.join(Dir.mktmpdir, 'settings.json')
    prefs = Rubur::Models::Preferences.load(path)
    prefs.save_window(900, 600, false)
    expect(Rubur::Models::Preferences.load(path).window[:window_width]).to eq(900)
    prefs.change(remember_window: false)
    prefs.save_window(700, 500, true)
    reloaded = Rubur::Models::Preferences.load(path).window
    expect([reloaded.remember?, reloaded[:window_width]]).to eq([false, 900])
  end

  it 'stores the explorer width and the terminal size, keeping what is not given' do
    settings = described_class.new
    expect([settings[:sidebar_width], settings[:terminal_size]]).to eq([240, nil])
    settings.store(900, 600, false, sidebar_width: 310, terminal_size: 280)
    settings.store(900, 600, false, sidebar_width: nil, terminal_size: 5)
    expect([settings[:sidebar_width], settings[:terminal_size]]).to eq([240 + 70, 60])
  end
end
