private def write_cursor(io : IO, screen : Term::VT::Screen, previous : Term::VT::Screen?,
                         cells_changed : Bool) : Nil
  if previous.nil? || previous.cursor_visible? != screen.cursor_visible?
    io << (screen.cursor_visible? ? "\e[?25h" : "\e[?25l")
  end
  if previous.nil? || cells_changed || previous.cursor != screen.cursor
    cursor = screen.cursor
    io << "\e[#{cursor[:row] + 1};#{cursor[:col] + 1}H"
  end
end
