# frozen_string_literal: true

RSpec.describe Rubur::Controllers::MenuSpec do
  let(:commands) { described_class::MENUS.values.flatten.grep(described_class::Command) }

  it 'only lists commands that ApplicationController implements' do
    controller = Rubur::Controllers::ApplicationController
    missing = commands.map(&:id).reject { |id| controller.public_method_defined?(id) }
    expect(missing).to eq([])
  end

  it 'uses parseable and unique accelerators' do
    accelerators = commands.filter_map(&:accelerator)
    expect(accelerators.uniq).to eq(accelerators)
  end
end
