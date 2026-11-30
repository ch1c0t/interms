private def show_message(message : String) : Nil
  @display_mutex.synchronize do
    STDOUT.print("\r\n#{message}\r\n")
    STDOUT.flush
  end
end
