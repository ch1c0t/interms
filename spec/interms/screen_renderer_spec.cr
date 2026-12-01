require "../spec_helper"

describe Interms::ScreenRenderer do
  it "renders cell colors, wide characters, cursor position, and visibility" do
    screen = Term::VT::Screen.new(rows: 2, cols: 12)
    screen.feed("\e[31;1mRED\e[0m界\e[?25l\e[2;4H")

    output = Interms::ScreenRenderer.new.render(screen)

    output.should contain("\e[1;31m")
    output.should contain("RED")
    output.should contain("界")
    output.should contain("\e[?25l\e[2;4H")
  end


  it "renders no output when the screen is unchanged" do
    screen = Term::VT::Screen.new(rows: 2, cols: 8)
    screen.feed("hello")
    previous = screen.dup

    Interms::ScreenRenderer.new.render(screen, previous).should be_empty
  end

  it "updates only a changed cell instead of clearing the screen" do
    screen = Term::VT::Screen.new(rows: 2, cols: 8)
    screen.feed("hello")
    previous = screen.dup
    screen.feed("\e[1;1HX")

    output = Interms::ScreenRenderer.new.render(screen, previous)

    output.should contain("\e[1;1HX")
    output.should_not contain("\e[2J")
    output.should_not contain("ello")
  end

  it "moves only the cursor when no cells have changed" do
    screen = Term::VT::Screen.new(rows: 2, cols: 8)
    screen.feed("hello")
    previous = screen.dup
    screen.feed("\e[2;3H")

    Interms::ScreenRenderer.new.render(screen, previous).should eq("\e[2;3H")
  end

  it "updates a cell when only its style changes" do
    screen = Term::VT::Screen.new(rows: 2, cols: 8)
    screen.feed("hello")
    previous = screen.dup
    screen.feed("\e[31m\e[1;1Hh")

    output = Interms::ScreenRenderer.new.render(screen, previous)

    output.should contain("\e[1;1H")
    output.should contain("\e[31m")
    output.should contain("h")
    output.should_not contain("\e[2J")
  end

  it "answers cursor position reports using the screen cursor" do
    reports = [] of String
    screen = Term::VT::Screen.new(rows: 3, cols: 8)
    screen.on_report = ->(reply : Bytes) { reports << String.new(reply) }
    screen.feed("\e[2;5H\e[6n")

    reports.should eq(["\e[2;5R"])
  end
end
