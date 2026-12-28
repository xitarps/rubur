# frozen_string_literal: true

RSpec.describe Rubur::Models::Document, :gtk do
  subject(:document) { described_class.new(path: path, text: text) }

  let(:path) { 'sample.rb' }
  let(:text) { "def a\n  1\nend\n" }

  def cursor_at(offset)
    document.buffer.place_cursor(document.buffer.get_iter_at_offset(offset))
  end

  it 'exposes text, line count and cursor position' do
    cursor_at(8)
    expect(document.text).to eq(text)
    expect(document.line_count).to eq(4)
    expect([document.cursor_line, document.cursor_column]).to eq([1, 2])
  end

  it 'starts unmodified and becomes modified after an edit' do
    expect(document).not_to be_modified
    document.insert_text('x')
    expect(document).to be_modified
  end

  describe 'undo and redo' do
    it 'undoes and redoes a command' do
      document.duplicate_line
      document.undo_edit
      expect(document.text).to eq(text)
      document.redo_edit
      expect(document.text).to start_with("def a\ndef a\n")
    end

    it 'groups typed characters into one undo step' do
      %w[a b c].each { |char| document.buffer.insert_at_cursor(char, -1) }
      document.undo_edit
      expect(document.text).to eq(text)
    end
  end

  describe 'events' do
    it 'reports the edited line range and cursor moves' do
      edits = []
      moves = 0
      document.on(:edited) { |first, last| edits << [first, last] }
      document.on(:cursor_moved) { moves += 1 }
      document.insert_text("x\ny")
      cursor_at(0)
      expect(edits).not_to be_empty
      expect(edits.first).to eq([0, 1])
      expect(moves).to be >= 1
    end
  end

  describe 'commands' do
    it 'duplicates the current line and moves down' do
      cursor_at(2)
      document.duplicate_line
      expect(document.text).to start_with("def a\ndef a\n")
      expect(document.cursor_line).to eq(1)
    end

    it 'deletes the current line' do
      cursor_at(8)
      document.delete_line
      expect(document.text).to eq("def a\nend\n")
    end

    it 'deletes the last line without leaving a dangling newline' do
      document.go_to_line(3)
      document.delete_line
      expect(document.text).to eq("def a\n  1\n")
    end

    context 'with an empty line between two lines' do
      let(:text) { "one\n\ntwo\n" }

      it 'deletes only the empty line' do
        document.go_to_line(2)
        document.delete_line
        expect(document.text).to eq("one\ntwo\n")
      end

      it 'duplicates only the empty line' do
        document.go_to_line(2)
        document.duplicate_line
        expect(document.text).to eq("one\n\n\ntwo\n")
      end
    end

    it 'toggles comments on the selected lines' do
      document.select_range(0, 9)
      document.toggle_comment
      expect(document.text).to eq("# def a\n#   1\nend\n")
      document.toggle_comment
      expect(document.text).to eq(text)
    end

    it 'indents and unindents selected lines' do
      document.select_range(0, 5)
      document.indent_lines
      expect(document.text).to start_with("  def a\n")
      document.unindent_lines
      expect(document.text).to start_with("def a\n")
    end

    it 'inserts a real tab character' do
      cursor_at(1)
      document.insert_tab
      expect(document.text.lines.first).to eq("d\tef a\n")
    end

    it 'puts a tab at the start of every selected line' do
      document.select_range(0, document.text.length)
      document.insert_tab
      expect(document.text.lines.first).to eq("\tdef a\n")
    end

    it 'keeps indentation and opens a block on Enter' do
      cursor_at(5)
      document.insert_newline
      expect(document.text.lines[1]).to eq("  \n")
      expect(document.cursor_column).to eq(2)
    end

    it 'replaces the selection when typing' do
      document.select_range(0, 3)
      document.insert_text('X')
      expect(document.text).to start_with("X a\n")
    end

    it 'replaces the whole text as one undoable step' do
      document.replace_all_text('new')
      expect(document.text).to eq('new')
      document.undo_edit
      expect(document.text).to eq(text)
    end
  end

  describe '#save' do
    it 'writes the file, clears the modified flag and detects the language' do
      Dir.mktmpdir do |dir|
        target = File.join(dir, 'out.py')
        document.insert_text('#')
        document.save(target)
        expect(File.read(target)).to start_with('#def a')
        expect(document).not_to be_modified
        expect(document.language.name).to eq('Python')
      end
    end
  end
end

RSpec.describe Rubur::Models::Document, 'typing a closing word', :gtk do
  def type(document, text)
    text.each_char { |char| document.buffer.insert_at_cursor(char, -1) }
  end

  it 'puts end under the class when typed after an auto-indented body' do
    document = described_class.new(path: 'a.rb')
    type(document, 'class X')
    document.insert_newline
    type(document, 'x = 1')
    document.insert_newline
    type(document, 'end')
    expect(document.text).to eq("class X\n  x = 1\nend")
  end

  it 'keeps the cursor after the word' do
    document = described_class.new(path: 'a.rb')
    type(document, 'class X')
    document.insert_newline
    type(document, 'end')
    expect(document.cursor_offset).to eq(document.text.length)
  end

  it 'undoes the typing and the re-indentation together' do
    document = described_class.new(path: 'a.rb')
    type(document, 'class X')
    document.insert_newline
    type(document, 'end')
    document.undo_edit
    expect(document.text).to eq("class X\n  ")
  end

  it 'does not touch pasted text' do
    document = described_class.new(path: 'a.rb')
    type(document, 'class X')
    document.insert_newline
    document.insert_text('end')
    expect(document.text).to eq("class X\n  end")
  end
end
