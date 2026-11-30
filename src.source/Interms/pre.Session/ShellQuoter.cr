private def shell_quote(value : String) : String
  "'" + value.gsub("'", "'\\''") + "'"
end

private def shell_literal(value : String) : String
  split = value.bytesize // 2
  first = value.byte_slice(0, split) || ""
  second = value.byte_slice(split, value.bytesize - split) || ""
  "#{shell_quote(first)}#{shell_quote(second)}"
end
