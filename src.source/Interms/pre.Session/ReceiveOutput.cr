private def receive_output(chunk : String, callback : Proc(Session, String, Nil)) : Nil
  emitted = @mutex.synchronize do
    visible = @output_filter.feed(chunk)
    @state = :running if @output_filter.ready?
    unless visible.empty?
      @output.write(visible.to_slice)
      @screen.feed(visible)
    end
    visible
  end
  callback.call(self, emitted) unless emitted.empty?
end
