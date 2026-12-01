private def render_row(io : IO, screen : Term::VT::Screen, previous : Term::VT::Screen?,
                      row : Int32, current_style : Term::VT::Style) : Tuple(Term::VT::Style, Bool)
  changed = false
  writing = false
  col = 0
  while col < screen.cols
    cell = screen.cell(row, col)
    if previous.nil? || !same_cell?(cell, previous.cell(row, col))
      unless cell.continuation
        io << "\e[#{row + 1};#{col + 1}H" unless writing
        writing = true
        current_style = write_cell(io, cell, current_style)
        changed = true
      end
    else
      writing = false
    end
    col += 1
  end
  {current_style, changed}
end
