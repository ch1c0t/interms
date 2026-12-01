private def render_active : Nil
  clear_screen
  if session = @manager.active_session
    STDOUT.print("\e[?1049l") if session.command
    STDOUT.print(session.output)
  else
    @writer.write_line("No active sessions. Press Ctrl+Space, c to create a shell or Ctrl+Space, q to quit.")
  end
  STDOUT.flush
end
