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

  it "answers cursor position reports using the screen cursor" do
    reports = [] of String
    screen = Term::VT::Screen.new(rows: 3, cols: 8)
    screen.on_report = ->(reply : Bytes) { reports << String.new(reply) }
    screen.feed("\e[2;5H\e[6n")

    reports.should eq(["\e[2;5R"])
  end
end
