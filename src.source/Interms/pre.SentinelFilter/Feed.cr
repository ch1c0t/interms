def feed(chunk : String) : String
  return "" if @finished
  @pending += chunk
  was_ready = @ready
  return "" unless @ready || activate
  (was_ready ? "" : @prompt_text) + drain_pending
end
