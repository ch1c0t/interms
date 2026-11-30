module InitializeMarkers
  private def initialize_markers : Nil
    @prompt_marker = "__INTERMS_PROMPT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
    @exit_marker = "__INTERMS_EXIT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
    @output_filter = SentinelFilter.new(@prompt_marker, @exit_marker)
  end
end
