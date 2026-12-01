private def configure_terminal_modes(screen : Term::VT::Screen,
                                      previous : Term::VT::Screen?) : String
  String.build do |io|
    if previous.nil? || previous.mouse_tracking != screen.mouse_tracking
      append_mouse_tracking(io, previous.mouse_tracking, false) if previous
      append_mouse_tracking(io, screen.mouse_tracking, true)
    end
    if previous.nil? || previous.mouse_encoding != screen.mouse_encoding
      append_mouse_encoding(io, previous.mouse_encoding, false) if previous
      append_mouse_encoding(io, screen.mouse_encoding, true)
    end
    if previous.nil?
      io << "\e[?1004h" if screen.focus_reporting?
      io << "\e[?2004h" if screen.bracketed_paste?
    else
      io << (screen.focus_reporting? ? "\e[?1004h" : "\e[?1004l") if previous.focus_reporting? != screen.focus_reporting?
      io << (screen.bracketed_paste? ? "\e[?2004h" : "\e[?2004l") if previous.bracketed_paste? != screen.bracketed_paste?
    end
  end
end
