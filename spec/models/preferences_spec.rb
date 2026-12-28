# frozen_string_literal: true

RSpec.describe Rubur::Models::Preferences do
  let(:dir) { Dir.mktmpdir }
  let(:path) { File.join(dir, 'config', 'settings.json') }

  after { FileUtils.remove_entry(dir) }

  it 'starts with sensible defaults when there is no file' do
    prefs = described_class.load(path)
    expect([prefs.theme, prefs.font_size, prefs.word_wrap]).to eq(['dark', 11, false])
  end

  it 'saves every change and reloads it' do
    prefs = described_class.load(path)
    prefs.toggle_theme
    prefs.toggle_word_wrap
    prefs.zoom(3)
    again = described_class.load(path)
    expect([again.theme, again.zoom_percent, again.word_wrap]).to eq(['light', 130, true])
  end

  it 'cycles through every theme and ignores unknown names in the file' do
    prefs = described_class.load(path)
    names = Array.new(described_class.themes.size) { prefs.toggle_theme && prefs.theme }
    expect(names).to eq(described_class.themes.rotate)
    File.write(path, '{"theme":"neon"}')
    expect(described_class.load(path).theme).to eq('dark')
  end

  it 'shows whitespace by default and remembers turning it off' do
    prefs = described_class.load(path)
    expect(prefs.show_whitespace).to be(true)
    prefs.toggle_whitespace
    expect(described_class.load(path).show_whitespace).to be(false)
  end

  it 'uses 4 columns per tab by default and keeps a valid configured width' do
    prefs = described_class.load(path)
    expect(prefs.tab_width).to eq(4)
    prefs.change(tab_width: 2, font_size: 14, word_wrap: true, theme: 'ruby')
    again = described_class.load(path)
    expect([again.tab_width, again.font_size, again.word_wrap]).to eq([2, 14, true])
    prefs.change(tab_width: 99, font_size: 1, word_wrap: false, theme: 'nope')
    expect([prefs.tab_width, prefs.font_size]).to eq([16, 6])
  end

  it 'stores the font family and terminal position, sanitising what goes into CSS' do
    prefs = described_class.load(path)
    expect([prefs.font_family, prefs.terminal_position]).to eq(%w[Monospace bottom])
    prefs.change(font_family: 'Fira Code', terminal_position: 'right')
    again = described_class.load(path)
    expect([again.font_family, again.terminal_position]).to eq(['Fira Code', 'right'])
    prefs.change(font_family: 'Evil"; } body { x', terminal_position: 'diagonal')
    expect([prefs.font_family, prefs.terminal_position]).to eq(['Evil body x', 'right'])
  end

  it 'keeps zoom as a percentage on top of the font size' do
    prefs = described_class.load(path)
    expect([prefs.zoom_percent, prefs.effective_font_size]).to eq([100, 11.0])
    described_class::ZOOM_LEVELS.each do |percent|
      prefs.zoom_to(percent)
      expect(prefs.zoom_percent).to eq(percent)
    end
    prefs.zoom_to(150)
    expect(prefs.effective_font_size).to eq(16.5)
    prefs.change(font_size: 20)
    expect([prefs.font_size, prefs.effective_font_size]).to eq([20, 30.0])
    prefs.reset_zoom
    expect(prefs.effective_font_size).to eq(20.0)
  end

  it 'zooms the file explorer on its own, within limits, and saves it' do
    prefs = described_class.load(path)
    3.times { prefs.zoom(1, :sidebar) }
    expect([prefs.sidebar_zoom, prefs.zoom_percent]).to eq([130, 100])
    expect(described_class.load(path).sidebar_zoom).to eq(130)
    100.times { prefs.zoom(-1, :sidebar) }
    expect(prefs.sidebar_zoom).to eq(30)
  end

  it 'zooms the terminal on its own and sizes its font from it' do
    prefs = described_class.load(path)
    prefs.zoom(5, :terminal)
    expect([prefs.terminal_zoom, prefs.zoom_percent]).to eq([150, 100])
    expect([prefs.terminal_font_size, prefs.effective_font_size]).to eq([16.5, 11.0])
    expect(described_class.load(path).terminal_zoom).to eq(150)
  end

  it 'stores the explorer side and ignores unknown sides' do
    prefs = described_class.load(path)
    expect(prefs.sidebar_position).to eq('left')
    prefs.change(sidebar_position: 'right')
    expect(described_class.load(path).sidebar_position).to eq('right')
    prefs.change(sidebar_position: 'middle')
    expect(prefs.sidebar_position).to eq('right')
  end

  it 'keeps zoom within limits' do
    prefs = described_class.load(path)
    100.times { prefs.zoom(1) }
    expect(prefs.zoom_percent).to eq(400)
    100.times { prefs.zoom(-1) }
    expect(prefs.zoom_percent).to eq(30)
    prefs.reset_zoom
    expect(prefs.zoom_percent).to eq(100)
  end

  it 'ignores a corrupt settings file' do
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, '{not json')
    expect(described_class.load(path).theme).to eq('dark')
  end

  describe 'configs.yaml' do
    let(:path) { File.join(Dir.mktmpdir, 'configs.yaml') }

    it 'is written as YAML when something changes' do
      described_class.load(path).change(theme: 'light', font_size: 14)
      expect(File.read(path)).to include("theme: light\n", "font_size: 14\n")
    end

    it 'applies what was edited in the file, naming the settings that changed' do
      prefs = described_class.load(path)
      prefs.change(font_size: 12)
      File.write(path, File.read(path).sub('font_size: 12', 'font_size: 18'))
      expect(prefs.reload).to eq([:font_size])
      expect(prefs.font_size).to eq(18)
    end

    it 'does not take its own writes for edits' do
      prefs = described_class.load(path)
      prefs.change(tab_width: 2)
      expect(prefs.reload).to eq([])
    end

    it 'keeps the current settings, and says why, when the file is broken' do
      prefs = described_class.load(path)
      prefs.change(font_size: 12)
      File.write(path, "font_size: [oops\n")
      expect { prefs.reload }.to raise_error(Rubur::Models::ConfigFormat::Invalid)
      expect(prefs.font_size).to eq(12)
    end

    it 'keeps a broken file as .bak instead of overwriting it at startup' do
      File.write(path, "font_size: [oops\n")
      described_class.load(path).change(font_size: 13)
      expect(File.read("#{path}.bak")).to eq("font_size: [oops\n")
    end

    it 'stores a window size typed in Settings' do
      prefs = described_class.load(path)
      prefs.change(window_size: [1300, 800])
      expect(described_class.load(path).window.to_h).to include(window_width: 1300,
                                                                window_height: 800)
    end
  end
end
