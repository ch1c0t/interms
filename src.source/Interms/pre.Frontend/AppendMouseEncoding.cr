private def append_mouse_encoding(io : IO, mode : Term::VT::MouseEncoding, enabled : Bool) : Nil
  code = case mode
         when Term::VT::MouseEncoding::Utf8 then 1005
         when Term::VT::MouseEncoding::Sgr then 1006
         when Term::VT::MouseEncoding::Urxvt then 1015
         else nil
         end
  io << "\e[?#{code}#{enabled ? 'h' : 'l'}" if code
end
