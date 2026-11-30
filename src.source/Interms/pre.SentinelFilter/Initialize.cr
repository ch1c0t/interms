module Initialize
  def initialize(@prompt_marker : String, @exit_marker : String)
    @pending = ""
  end
end
