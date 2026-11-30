require "../spec_helper"

describe Interms::TerminalWriter do
  it "writes each UI line with an explicit carriage return and line feed" do
    output = IO::Memory.new
    writer = Interms::TerminalWriter.new(output)
    writer.write_line("AVAILABLE SESSIONS")
    writer.write_line
    writer.write_line("Press 1–9 to select, or Escape to return.")

    output.to_s.should eq(
      "AVAILABLE SESSIONS\r\n\r\nPress 1–9 to select, or Escape to return.\r\n"
    )
  end
end
