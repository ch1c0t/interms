private def add_shell : Nil
  index = 2
  names = @manager.session_names
  loop do
    break unless names.includes?("shell-#{index}")
    index += 1
  end
  session = @manager.add("shell-#{index}", shell: :sh, cwd: Dir.current)
  @manager.select(session.name)
end
