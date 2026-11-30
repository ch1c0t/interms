def state : Symbol
  @mutex.synchronize { @state }
end
