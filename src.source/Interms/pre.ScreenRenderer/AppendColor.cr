private def append_color(codes : Array(String), color : Term::VT::Color,
                        extended : Int32, normal : Int32, bright : Int32) : Nil
  case color.kind
  when Term::VT::Color::Kind::Indexed
    index = color.index.to_i
    if index < 8
      codes << (normal + index).to_s
    elsif index < 16
      codes << (bright + index - 8).to_s
    else
      codes.concat([extended.to_s, "5", index.to_s])
    end
  when Term::VT::Color::Kind::RGB
    codes.concat([extended.to_s, "2", color.red.to_s, color.green.to_s, color.blue.to_s])
  end
end
