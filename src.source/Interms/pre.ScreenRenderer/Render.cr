def render(screen : Term::VT::Screen) : String
  String.build do |io|
    io << "\e[0m\e[2J"
    current_style = Term::VT::Style::DEFAULT
    screen.rows.times do |row|
      io << "\e[#{row + 1};1H"
      screen.cols.times do |col|
        cell = screen.cell(row, col)
        next if cell.continuation
        if cell.style != current_style
          write_style(io, cell.style)
          current_style = cell.style
        end
        io << cell.char
        io << cell.extras if cell.extras
      end
    end
    io << "\e[0m"
    cursor = screen.cursor
    io << (screen.cursor_visible? ? "\e[?25h" : "\e[?25l")
    io << "\e[#{cursor[:row] + 1};#{cursor[:col] + 1}H"
  end
end
