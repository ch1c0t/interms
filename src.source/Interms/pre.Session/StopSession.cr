module StopSession
  def stop : Nil
    should_terminate = @mutex.synchronize do
      case @state
      when :stopped
        false
      when :created
        @state = :stopped
        false
      else
        @stopping = true
        @state = :stopping
        true
      end
    end
    return unless should_terminate
    begin
      @pty.terminate if @pty.started?
    ensure
      @mutex.synchronize { @state = :stopped }
    end
  end
end
