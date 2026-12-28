# frozen_string_literal: true

RSpec.describe Rubur::GtkRuntime, :gtk do
  it 'makes GSlice use malloc so boxed structs can be finalized by the GC' do
    expect(ENV.fetch('G_SLICE', nil)).to eq('always-malloc')
  end

  it 'survives the GC finalizing many text iterators' do
    buffer = Gtk::TextBuffer.new(nil)
    buffer.set_text("a\nb\n" * 20, -1)
    expect do
      1500.times { |i| buffer.get_iter_at_line(i % 20) && GC.start }
    end.not_to raise_error
  end
end
