private def clear_screen : Nil
  STDOUT.print("\e[0m\e[?25h\e[?9l\e[?1000l\e[?1002l\e[?1003l\e[?1005l\e[?1006l\e[?1015l\e[?1004l\e[?2004l\e[2J\e[H")
end
