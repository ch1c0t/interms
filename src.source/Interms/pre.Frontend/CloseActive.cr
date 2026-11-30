private def close_active : Nil
  if name = @manager.active_name
    @manager.remove(name)
  end
  @display_mutex.synchronize { render_active }
end
