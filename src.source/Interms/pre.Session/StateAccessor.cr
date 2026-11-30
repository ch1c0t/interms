module StateAccessor
  def state : Symbol
    @mutex.synchronize { @state }
  end
end
