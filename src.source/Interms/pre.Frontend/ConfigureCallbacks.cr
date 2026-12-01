private def configure_callbacks : Nil
  @manager.on_output do |session, _chunk|
    @display_mutex.synchronize do
      render_active if !@menu_open && @manager.active_session == session
    end
  end
  @manager.on_switch do |_session|
    @display_mutex.synchronize { render_active(force: true) unless @menu_open }
  end
end
