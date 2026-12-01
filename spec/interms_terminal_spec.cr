require "../src/interms_terminal"

describe IntermsTerminal::Terminal do
  it "interprets carriage returns and erase-line controls" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("Progress 10%\r\e[2KDone")

    terminal.text.should eq("Done")
  end

  it "keeps parser state across streamed chunks" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("ready \e[38;5;")
    terminal.feed("196mERROR\e[0m")

    line = terminal.snapshot.lines.first
    line.text.should eq("ready ERROR")
    line.cells[6].style.fg.kind.should eq(Term::VT::Color::Kind::Indexed)
    line.cells[6].style.fg.index.should eq(196_u8)
  end

  it "preserves meaningful trailing spaces at the live cursor" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("ready ")

    terminal.snapshot.lines.first.text.should eq("ready ")
  end

  it "interprets cursor positioning without exposing child control sequences" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("discarded\e[1;1H\e[2Kreport")

    terminal.text.should eq("report")
    terminal.text.should_not contain("\e[")
  end

  it "preserves truecolor, wide cells, and attached combining marks" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("\e[38;2;1;2;3m界e\u0301")

    line = terminal.snapshot.lines.first
    line.text.should eq("界e\u0301")
    line.width.should eq(3)
    line.cells.first.style.fg.kind.should eq(Term::VT::Color::Kind::RGB)
    line.render.should eq("\e[38;2;1;2;3m界e\u0301\e[0m")
  end

  it "wraps wide cells without splitting them across rows" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("abcdef界Z")

    line = terminal.snapshot.lines.first
    line.wrap(7).map(&.text).should eq(["abcdef", "界Z"])
  end

  it "retains output lines after they scroll into terminal history" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed((1..8).map { |number| "line #{number}" }.join("\r\n"))

    terminal.snapshot.lines.map(&.text).should eq((1..8).map { |number| "line #{number}" })
  end

  it "preserves intentional blank lines but omits the trailing cursor row" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("\r\n\r\n")

    terminal.snapshot.lines.map(&.text).should eq(["", ""])
  end

  it "omits the empty cursor row after a final newline" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("report\r\n")

    terminal.snapshot.lines.map(&.text).should eq(["report"])
  end

  it "supports resetting and reusing the same terminal model" do
    terminal = IntermsTerminal::Terminal.new(rows: 4, columns: 40)
    terminal.feed("old")
    terminal.reset.feed("new")

    terminal.text.should eq("new")
  end

  it "rejects invalid dimensions" do
    expect_raises(ArgumentError) { IntermsTerminal::Terminal.new(rows: 0, columns: 40) }
    expect_raises(ArgumentError) { IntermsTerminal::Terminal.new(rows: 4, columns: 0) }
  end
end
