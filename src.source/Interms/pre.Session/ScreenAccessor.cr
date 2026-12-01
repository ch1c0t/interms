def screen : Term::VT::Screen
  @mutex.synchronize { @screen.dup }
end
