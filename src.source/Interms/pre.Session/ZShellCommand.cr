private def zsh_shell_command : String
  home = ENV["HOME"]? || Dir.tempdir
  rc_directory = File.join(home, ".interms-zsh-#{Process.pid}-#{Random.rand(1_i64..Int64::MAX)}")
  Dir.mkdir(rc_directory, 0o700)
  File.write(File.join(rc_directory, ".zshenv"), zsh_startup_env(rc_directory))
  File.write(File.join(rc_directory, ".zshrc"), zsh_startup_rc)
  @startup_paths << rc_directory
  "INTERMS_INITIAL_ZDOTDIR=\"${INTERMS_INITIAL_ZDOTDIR:-${ZDOTDIR:-$HOME}}\"; export INTERMS_INITIAL_ZDOTDIR; ZDOTDIR=#{shell_quote(rc_directory)} #{shell_quote(@shell)} -i"
end
