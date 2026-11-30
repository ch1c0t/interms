private def show_help : Nil
  @display_mutex.synchronize do
    @menu_open = true
    clear_screen
    @writer.write_line("INTERMS HOTKEYS")
    @writer.write_line
    @writer.write_line("  Ctrl+Space, l     List sessions")
    @writer.write_line("  Ctrl+Space, 1–9   Select session")
    @writer.write_line("  Ctrl+Space, n     Next session")
    @writer.write_line("  Ctrl+Space, p     Previous session")
    @writer.write_line("  Ctrl+Space, c     Create shell")
    @writer.write_line("  Ctrl+Space, x     Close active session")
    @writer.write_line("  Ctrl+Space, q     Quit")
    @writer.write_line
    @writer.write_line("Press any key to return.")
    STDOUT.flush
  end
  STDIN.read_byte
ensure
  @display_mutex.synchronize do
    @menu_open = false
    render_active
  end
end
