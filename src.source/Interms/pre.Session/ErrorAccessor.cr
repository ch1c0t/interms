module ErrorAccessor
  def error : String?
    @mutex.synchronize { @error }
  end
end
