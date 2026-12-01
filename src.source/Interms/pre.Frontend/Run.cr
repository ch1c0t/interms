def run : Nil
  mode = TerminalMode.new
  configure_callbacks
  begin
    mode.enter
    STDOUT.print("\e[?1049h")
    STDOUT.flush
    @running.set(true)
    rows, columns = TerminalMode.dimensions
    @manager.resize(rows, columns)
    @manager.start unless @manager.started?
    @display_mutex.synchronize { render_active }
    spawn_resize_monitor
    while @running.get
      byte = STDIN.read_byte
      break unless byte
      if byte == 0
        handle_prefix
      else
        begin
          @manager.write(String.new(Bytes[byte]))
        rescue error
          show_message("Input not sent: #{error.message}")
        end
      end
    end
  ensure
    @running.set(false)
    @manager.stop
    mode.restore
    STDOUT.print("\e[0m\e[?25h\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[?1049l\e[?2004l")
    STDOUT.flush
  end
end
