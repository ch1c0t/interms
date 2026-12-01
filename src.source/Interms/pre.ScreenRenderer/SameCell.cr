private def same_cell?(left : Term::VT::Cell, right : Term::VT::Cell) : Bool
  left.char == right.char && left.style == right.style &&
    left.width == right.width && left.continuation == right.continuation &&
    left.extras == right.extras
end
