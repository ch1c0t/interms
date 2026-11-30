module StartSession
  def start(on_output : Proc(Session, String, Nil)? = nil) : self
    current = state
    return self if current == :running
    raise "Cannot start session '#{@name}' from state #{current}" unless current == :created
    @mutex.synchronize { @state = :starting }
    begin
      @pty.start
      @pty.write("stty -echo\n")
      callback = on_output || ->(_session : Session, _chunk : String) { }
      spawn { run_interactive_shell(callback) }
      wait_until_ready
      self
    rescue ex
      @mutex.synchronize do
        @state = :failed
        @error = ex.message || ex.class.name
      end
      @pty.terminate if @pty.started?
      raise ex
    end
  end
end
