def error : String?
  @mutex.synchronize { @error }
end
