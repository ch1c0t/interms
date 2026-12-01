private def append_mouse_tracking(io : IO, mode : Term::VT::MouseTracking, enabled : Bool) : Nil
  code = case mode
         when Term::VT::MouseTracking::X10 then 9
         when Term::VT::MouseTracking::Normal then 1000
         when Term::VT::MouseTracking::Button then 1002
         when Term::VT::MouseTracking::Any then 1003
         else nil
         end
  io << "\e[?#{code}#{enabled ? 'h' : 'l'}" if code
end
