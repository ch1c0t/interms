module InteractiveCommandBuilder
  private def interactive_command : String
    prompt = @prompt_marker
    exit_marker = @exit_marker
    "stty echo; PS1='#{prompt}'; export PS1; #{interactive_shell_command}; shell_status=$?; printf '%s' '#{exit_marker}'; exit \"$shell_status\""
  end
end
