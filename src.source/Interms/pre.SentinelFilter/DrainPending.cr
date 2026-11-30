module DrainPending
  def drain_pending : String
    String.build do |output|
      loop do
        prompt_index = @pending.index(@prompt_marker)
        exit_index = @pending.index(@exit_marker)
        if exit_index && (!prompt_index || exit_index <= prompt_index)
          output << take_pending(exit_index)
          @pending = ""
          @finished = true
          break
        elsif prompt_index
          output << take_pending(prompt_index)
          output << "$ "
          take_pending(@prompt_marker.bytesize)
        else
          emit_safe_prefix(output)
          break
        end
      end
    end
  end
end
