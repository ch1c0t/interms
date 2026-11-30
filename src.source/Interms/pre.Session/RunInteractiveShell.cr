module RunInteractiveShell
  private def run_interactive_shell(callback : Proc(Session, String, Nil)) : Nil
    begin
      result = @pty.run(interactive_command) { |chunk| receive_output(chunk, callback) }
      @mutex.synchronize do
        @exit_code = result.status
        unless @stopping
          finished = @output_filter.finished?
          @state = finished ? :exited : :failed
          @error ||= "Interactive shell ended before its exit marker was received" unless finished
        end
      end
    rescue ex
      @mutex.synchronize do
        unless @stopping
          @state = :failed
          @error = ex.message || ex.class.name
        end
      end
    ensure
      cleanup_startup_paths
    end
  end
end
