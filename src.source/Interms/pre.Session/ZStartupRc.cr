private def zsh_startup_rc : String
  "ZDOTDIR=\"$INTERMS_USER_ZDOTDIR\"; export ZDOTDIR\n" +
    "if [ -r \"$ZDOTDIR/.zshrc\" ]; then source \"$ZDOTDIR/.zshrc\"; fi\n" +
    "PS1=\"%{$INTERMS_PROMPT_MARKER%2G%}\"; export PS1\n"
end
