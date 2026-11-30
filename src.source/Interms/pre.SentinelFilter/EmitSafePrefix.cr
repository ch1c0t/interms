module EmitSafePrefix
  private def emit_safe_prefix(output : String::Builder) : Nil
    safe_bytes = @pending.bytesize - matching_marker_prefix
    output << take_pending(safe_bytes) if safe_bytes > 0
  end
end
