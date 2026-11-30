private def render_session_list : Nil
  @writer.write_line("AVAILABLE SESSIONS")
  @writer.write_line
  sessions = @manager.sessions
  if sessions.empty?
    @writer.write_line("  (no sessions)")
  else
    sessions.each_with_index do |session, index|
      marker = session.name == @manager.active_name ? "*" : " "
      line = " #{marker} #{index + 1}  #{session.name.ljust(20)} #{session.state.to_s.upcase}"
      @writer.write_line(line)
    end
  end
  @writer.write_line
  @writer.write_line("Press 1–9 to select, or Escape to return.")
end
