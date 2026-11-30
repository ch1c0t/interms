private def zsh_startup_env(rc_directory : String) : String
  "INTERMS_INITIAL_ZDOTDIR=\"${INTERMS_INITIAL_ZDOTDIR:-$HOME}\"; " +
    "ZDOTDIR=\"$INTERMS_INITIAL_ZDOTDIR\"; export ZDOTDIR\n" +
    "if [ -r \"$ZDOTDIR/.zshenv\" ]; then source \"$ZDOTDIR/.zshenv\"; fi\n" +
    "INTERMS_USER_ZDOTDIR=\"${ZDOTDIR:-$INTERMS_INITIAL_ZDOTDIR}\"\n" +
    "export INTERMS_USER_ZDOTDIR\n" +
    "ZDOTDIR=#{shell_quote(rc_directory)}; export ZDOTDIR\n"
end
