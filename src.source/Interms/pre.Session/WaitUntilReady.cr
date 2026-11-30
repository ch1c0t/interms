module WaitUntilReady
  private def wait_until_ready : Nil
    deadline = Time.instant + 10.seconds
    loop do
      current = state
      return if current == :running
      if current == :failed || current == :exited || current == :stopped
        raise "Session '#{@name}' failed to start: #{error || current}"
      end
      raise "Timed out waiting for the interactive shell prompt in '#{@name}'" if Time.instant >= deadline
      sleep 10.milliseconds
    end
  end
end
