# frozen_string_literal: true

RSpec.describe Rubur::Views::TerminalTabLabel, :gtk do
  subject(:tab) { described_class.new('Terminal 1') { closed << true } }

  let(:closed) { [] }

  it 'starts showing its name, not the entry' do
    expect([tab.title, tab.editing?]).to eq(['Terminal 1', false])
  end

  it 'renames on Enter and trims the name' do
    tab.begin_edit
    expect(tab.editing?).to be(true)
    tab.finish_edit("  servidor \n")
    expect([tab.title, tab.editing?]).to eq(['servidor', false])
  end

  it 'keeps the old name for a blank entry or when cancelled' do
    tab.begin_edit
    tab.finish_edit('   ')
    tab.begin_edit
    tab.cancel_edit
    expect([tab.title, tab.editing?]).to eq(['Terminal 1', false])
  end
end
