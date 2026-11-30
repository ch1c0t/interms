private def show_session_list : Nil
  @display_mutex.synchronize do
    @menu_open = true
    clear_screen
    render_session_list
    STDOUT.flush
  end
  loop do
    byte = STDIN.read_byte
    break unless byte
    break if byte == 27 || byte == 'q'.ord
    if byte >= '1'.ord && byte <= '9'.ord
      if session = @manager.sessions[byte - '1'.ord]?
        @manager.select(session.name)
      end
      break
    end
  end
ensure
  @display_mutex.synchronize do
    @menu_open = false
    render_active
  end
end
