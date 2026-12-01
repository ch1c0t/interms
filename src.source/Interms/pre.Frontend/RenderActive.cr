private def render_active : Nil
  clear_screen
  if session = @manager.active_session
    screen = session.screen
    configure_terminal_modes(screen)
    STDOUT.print(@screen_renderer.render(screen))
  else
    @writer.write_line("No active sessions. Press Ctrl+Space, c to create a shell or Ctrl+Space, q to quit.")
  end
  STDOUT.flush
end
