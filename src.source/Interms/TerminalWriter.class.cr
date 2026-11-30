def initialize(@io : IO = STDOUT)
end

def write_line(line : String = "") : Nil
  @io.print(line)
  @io.print("\r\n")
end
