module ExitCodeAccessor
  def exit_code : Int32?
    @mutex.synchronize { @exit_code }
  end
end
