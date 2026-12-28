# frozen_string_literal: true

RSpec.describe Rubur::Models::ElectricIndent do
  def indent_for(path, prefix, *above)
    language = Rubur::Models::Language.for_path(path)
    described_class.new(language).indent_for(prefix, above)
  end

  it 'puts end under the class that opened the block' do
    expect(indent_for('a.rb', '  end', '  x = 1', 'class X')).to eq('')
  end

  it 'puts end under the nearest opener, not the outermost one' do
    above = ['    bar', '  if x', 'def foo', 'class X']
    expect(indent_for('a.rb', '    end', *above)).to eq('  ')
  end

  it 'goes back to the opener over empty lines' do
    expect(indent_for('a.rb', '  end', '', '  x = 1', '', 'class X')).to eq('')
  end

  it 'handles else, elsif, when, rescue and ensure the same way' do
    results = %w[else elsif when rescue ensure].map do |word|
      indent_for('a.rb', "    #{word}", '    x', '  if y')
    end
    expect(results).to eq(['  '] * 5)
  end

  it 'works for an empty block' do
    expect(indent_for('a.rb', '  end', 'class X')).to eq('')
  end

  it 'leaves the line alone when it is already placed by hand' do
    expect(indent_for('a.rb', '  end', '    x', '  if y', 'def z')).to be_nil
  end

  it 'leaves the line alone when it is not indented deeper than its opener' do
    expect(indent_for('a.rb', 'end', 'class X')).to be_nil
  end

  it 'ignores words that are not closers yet' do
    expect(indent_for('a.rb', '  en', 'class X')).to be_nil
  end

  it 'ignores a closing word in the middle of a line' do
    expect(indent_for('a.rb', '  x = end', 'class X')).to be_nil
  end

  it 'puts a closing brace under the line that opened it' do
    expect(indent_for('a.js', '    }', '    x();', 'function f() {')).to eq('')
  end

  it 'puts a closing bracket under its opener in C-like languages' do
    expect(indent_for('a.c', '        )', '        a,', '    foo(')).to eq('    ')
  end

  it 'pulls else back to the if in Python once the colon is typed' do
    expect(indent_for('a.py', '    else:', '    x = 1', 'if y:')).to eq('')
  end

  it 'does nothing for a language without a rule' do
    expect(indent_for('a.txt', '  end', 'class X')).to be_nil
  end
end
