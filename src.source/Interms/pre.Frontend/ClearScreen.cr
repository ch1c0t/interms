private def clear_screen : Nil
  STDOUT.print("\e[0m\e[?25h\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[?2004l\e[?1049l\e[2J\e[H\e[?1049h")
end
