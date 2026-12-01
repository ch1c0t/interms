private def render_active(force : Bool = false) : Nil
  session = @manager.active_session
  unless session
    clear_screen
    @writer.write_line("No active sessions. Press Ctrl+Space, c to create a shell or Ctrl+Space, q to quit.")
    return
  end
  screen = session.screen
  previous = @rendered_screen
  full = force || previous.nil? || @rendered_session_name != session.name ||
         previous.rows != screen.rows || previous.cols != screen.cols
  previous = nil if full
  output = String.build do |io|
    io << terminal_reset if full
    io << configure_terminal_modes(screen, previous)
    io << @screen_renderer.render(screen, previous)
  end
  unless output.empty?
    STDOUT.print("\e[?2026h#{output}\e[?2026l")
    STDOUT.flush
  end
  @rendered_screen = screen
  @rendered_session_name = session.name
end
