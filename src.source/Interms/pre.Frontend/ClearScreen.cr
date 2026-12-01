private def clear_screen : Nil
  @rendered_screen = nil
  @rendered_session_name = nil
  STDOUT.print(terminal_reset + "\e[2J\e[H")
  STDOUT.flush
end
