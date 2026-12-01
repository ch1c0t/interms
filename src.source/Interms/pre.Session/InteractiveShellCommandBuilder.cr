private def interactive_shell_command : String
  case File.basename(@shell)
  when "bash"
    rc_path = File.join(Dir.tempdir, "interms-bash-#{Process.pid}-#{Random.rand(1_i64..Int64::MAX)}.rc")
    File.write(rc_path, "if [ -r \"$HOME/.bashrc\" ]; then . \"$HOME/.bashrc\"; fi\nPS1=\"$INTERMS_PROMPT_MARKER\"\nexport PS1\n")
    @startup_paths << rc_path
    "#{shell_quote(@shell)} --rcfile #{shell_quote(rc_path)} -i"
  when "zsh"
    zsh_shell_command
  when "fish"
    init_command = "function fish_prompt; printf '%s' \"$INTERMS_PROMPT_MARKER\"; end"
    "#{shell_quote(@shell)} --no-config -i -C #{shell_quote(init_command)}"
  else
    "#{shell_quote(@shell)} -i"
  end
end
