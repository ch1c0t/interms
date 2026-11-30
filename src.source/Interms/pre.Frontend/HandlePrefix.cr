private def handle_prefix : Nil
  key = STDIN.read_byte
  return unless key
  case key
  when 'l'.ord
    show_session_list
  when 'n'.ord
    @manager.next_session
  when 'p'.ord
    @manager.previous_session
  when 'c'.ord
    add_shell
  when 'x'.ord
    close_active
  when 'q'.ord
    @running.set(false)
  when '?'.ord
    show_help
  when '1'.ord..'9'.ord
    index = key - '1'.ord
    if session = @manager.sessions[index]?
      @manager.select(session.name)
    end
  end
end
