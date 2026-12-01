private def initialize_screen : Nil
  @screen = Term::VT::Screen.new(rows: @rows, cols: @columns)
  @screen.on_report = ->(reply : Bytes) do
    begin
      @pty.write(String.new(reply)) if @pty.started?
    rescue IO::Error
    end
  end
end
