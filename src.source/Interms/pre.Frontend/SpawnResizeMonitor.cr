private def spawn_resize_monitor : Nil
  spawn do
    previous = TerminalMode.dimensions
    while @running.get
      sleep 250.milliseconds
      current = TerminalMode.dimensions
      if current != previous
        previous = current
        @manager.resize(current[0], current[1])
        @display_mutex.synchronize { render_active(force: true) unless @menu_open }
      end
    end
  end
end
