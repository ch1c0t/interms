module TakePending
  private def take_pending(length : Int32) : String
    value = @pending.byte_slice(0, length) || ""
    @pending = @pending.byte_slice(length, @pending.bytesize - length) || ""
    value
  end
end
