private def interactive_command : String
  return interactive_program_command if @command
  prompt_literal = shell_literal(@prompt_marker)
  exit_literal = shell_literal(@exit_marker)
  "stty echo; INTERMS_PROMPT_MARKER=#{prompt_literal}; INTERMS_EXIT_MARKER=#{exit_literal}; export INTERMS_PROMPT_MARKER INTERMS_EXIT_MARKER; PS1=\"$INTERMS_PROMPT_MARKER\"; export PS1; #{interactive_shell_command}; shell_status=$?; printf '%s' \"$INTERMS_EXIT_MARKER\"; exit \"$shell_status\""
end

private def interactive_program_command : String
  argv = @command.not_nil!.map { |argument| shell_quote(argument) }.join(" ")
  "printf '%s' #{shell_literal(@prompt_marker)}; #{argv}; program_status=$?; printf '%s' #{shell_literal(@exit_marker)}; exit \"$program_status\""
end
