private def clear_screen : Nil
  STDOUT.print("\e[0m\e[2J\e[H")
end
