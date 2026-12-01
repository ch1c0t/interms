def resize(rows : Int32, columns : Int32) : Nil
  raise ArgumentError.new("Rows and columns must be positive") if rows <= 0 || columns <= 0
  @mutex.synchronize do
    @rows = rows
    @columns = columns
    @screen.resize(rows, columns)
  end
  @pty.rows = rows
  @pty.columns = columns
  @pty.resize(rows, columns) if @pty.started?
end
