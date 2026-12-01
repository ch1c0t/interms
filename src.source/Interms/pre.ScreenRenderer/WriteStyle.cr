private def write_style(io : IO, style : Term::VT::Style) : Nil
  io << "\e[0m"
  codes = [] of String
  codes << "1" if style.bold
  codes << "2" if style.dim
  codes << "3" if style.italic
  codes << "4" if style.underline
  codes << "5" if style.blink
  codes << "7" if style.inverse
  codes << "8" if style.hidden
  codes << "9" if style.strikethrough
  append_color(codes, style.fg, 38, 30, 90)
  append_color(codes, style.bg, 48, 40, 100)
  io << "\e[#{codes.join(';')}m" unless codes.empty?
end
