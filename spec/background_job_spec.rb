# frozen_string_literal: true

RSpec.describe Rubur::BackgroundJob, :gtk do
  def run_loop(&until_done)
    context = GLib::MainContext.default
    deadline = Time.now + 5
    context.iteration(false) while !until_done.call && Time.now < deadline
  end

  it 'runs the work in slices and hands over the result' do
    slices = 0
    result = nil
    job = described_class.new do |pause|
      200_000.times { pause.call }
      :finished
    end
    job.start { |value| result = value }
    run_loop do
      slices += 1
      !result.nil?
    end
    expect([result, slices]).to match([:finished, be > 1])
  end

  it 'can be dropped before it finishes' do
    finished = false
    job = described_class.new { |pause| 1_000_000.times { pause.call } }
    job.start { finished = true }
    job.cancel

    sleep 0.05
    GLib::MainContext.default.iteration(false)
    expect([finished, job.running?]).to eq([false, false])
  end
end
