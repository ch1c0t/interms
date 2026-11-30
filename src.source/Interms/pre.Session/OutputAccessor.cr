module OutputAccessor
  # Display output with internal sentinels removed and prompts rendered as "$ ".
  def output : String
    @mutex.synchronize { @output.to_s }
  end
end
