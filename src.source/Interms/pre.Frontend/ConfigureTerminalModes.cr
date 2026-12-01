private def configure_terminal_modes(screen : Term::VT::Screen) : Nil
  case screen.mouse_tracking
  when Term::VT::MouseTracking::X10 then STDOUT.print("\e[?9h")
  when Term::VT::MouseTracking::Normal then STDOUT.print("\e[?1000h")
  when Term::VT::MouseTracking::Button then STDOUT.print("\e[?1002h")
  when Term::VT::MouseTracking::Any then STDOUT.print("\e[?1003h")
  end
  case screen.mouse_encoding
  when Term::VT::MouseEncoding::Utf8 then STDOUT.print("\e[?1005h")
  when Term::VT::MouseEncoding::Sgr then STDOUT.print("\e[?1006h")
  when Term::VT::MouseEncoding::Urxvt then STDOUT.print("\e[?1015h")
  end
  STDOUT.print("\e[?1004h") if screen.focus_reporting?
  STDOUT.print("\e[?2004h") if screen.bracketed_paste?
end
