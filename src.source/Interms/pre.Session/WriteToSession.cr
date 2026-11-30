module WriteToSession
  def write(data : String) : Nil
    raise "Session '#{@name}' is not running (state: #{state})" unless running?
    @pty.write(data)
  end
end
