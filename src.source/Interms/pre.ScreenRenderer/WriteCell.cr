private def write_cell(io : IO, cell : Term::VT::Cell,
                       current_style : Term::VT::Style) : Term::VT::Style
  write_style(io, cell.style) if cell.style != current_style
  io << cell.char
  io << cell.extras if cell.extras
  cell.style
end
