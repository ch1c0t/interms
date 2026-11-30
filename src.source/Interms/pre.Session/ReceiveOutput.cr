module ReceiveOutput
  private def receive_output(chunk : String, callback : Proc(Session, String, Nil)) : Nil
    emitted = @mutex.synchronize do
      visible = @output_filter.feed(chunk)
      @state = :running if @output_filter.ready?
      @output.write(visible.to_slice) unless visible.empty?
      visible
    end
    callback.call(self, emitted) unless emitted.empty?
  end
end
