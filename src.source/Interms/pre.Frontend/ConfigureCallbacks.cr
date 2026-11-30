private def configure_callbacks : Nil
  @manager.on_output do |session, chunk|
    @display_mutex.synchronize do
      if !@menu_open && @manager.active_session == session
        STDOUT.print(chunk)
        STDOUT.flush
      end
    end
  end
  @manager.on_switch do |_session|
    @display_mutex.synchronize { render_active unless @menu_open }
  end
end
