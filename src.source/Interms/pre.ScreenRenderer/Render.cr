def render(screen : Term::VT::Screen, previous : Term::VT::Screen? = nil) : String
  String.build do |io|
    io << "\e[0m\e[2J\e[H" unless previous
    current_style = Term::VT::Style::DEFAULT
    cells_changed = false
    screen.rows.times do |row|
      current_style, changed = render_row(io, screen, previous, row, current_style)
      cells_changed ||= changed
    end
    io << "\e[0m" if cells_changed
    write_cursor(io, screen, previous, cells_changed)
  end
end
