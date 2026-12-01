require "../spec_helper"

describe "independent virtual terminal screens" do
  it "keeps each process screen, cursor, style, and alternate buffer separate" do
    manager = Interms::Manager.new(rows: 4, columns: 20)
    first_command = [
      "/bin/sh", "-c",
      "printf '\\033[?1049h\\033[2J\\033[HALPHA\\033[31mR\\033[0m\\033[3;4H'; sleep 2"
    ]
    second_command = [
      "/bin/sh", "-c",
      "printf '\\033[?1049h\\033[2J\\033[HBETA\\033[32mG\\033[0m\\033[2;2H'; sleep 2"
    ]
    first = manager.add("first", command: first_command)
    second = manager.add("second", command: second_command)

    begin
      manager.start
      deadline = Time.instant + 5.seconds
      until first.screen.text.includes?("ALPHAR") && second.screen.text.includes?("BETAG")
        break if Time.instant >= deadline
        sleep 10.milliseconds
      end

      first_screen = first.screen
      second_screen = second.screen
      first_screen.alt_screen?.should be_true
      second_screen.alt_screen?.should be_true
      first_screen.text.should contain("ALPHAR")
      first_screen.text.should_not contain("BETAG")
      second_screen.text.should contain("BETAG")
      second_screen.text.should_not contain("ALPHAR")
      first_screen.cell(0, 5).style.fg.should eq(Term::VT::Color.indexed(1))
      second_screen.cell(0, 4).style.fg.should eq(Term::VT::Color.indexed(2))
      first_screen.cursor.should eq({row: 2, col: 3})
      second_screen.cursor.should eq({row: 1, col: 1})

      manager.select("second")
      manager.select("first")
      first.screen.text.should contain("ALPHAR")
      second.screen.text.should contain("BETAG")
    ensure
      manager.stop
    end
  end

  it "resizes the screen model before and after PTY startup" do
    manager = Interms::Manager.new(rows: 8, columns: 40)
    session = manager.add("resizable", command: ["/bin/sh", "-c", "sleep 2"])
    manager.resize(10, 60)

    session.screen.rows.should eq(10)
    session.screen.cols.should eq(60)

    manager.start
    manager.resize(12, 72)
    session.screen.rows.should eq(12)
    session.screen.cols.should eq(72)
  ensure
    manager.try(&.stop)
  end
end
