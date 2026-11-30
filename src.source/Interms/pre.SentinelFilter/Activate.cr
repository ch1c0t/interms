module Activate
  def activate : Bool
    if index = @pending.index(@prompt_marker)
      take_pending(index + @prompt_marker.bytesize)
      @ready = true
    elsif @pending.includes?(@exit_marker)
      @pending = ""
      @finished = true
    else
      retain_possible_marker
    end
    @ready
  end
end
