HELP_MESSAGE = <<-S
interms - switch between multiple interactive PTY sessions

Usage:
  interms [--name NAME] [--shell EXECUTABLE] [--cwd DIRECTORY] [-- PROGRAM [ARG...]]

Options:
  --name NAME          Name of the initial session (default: shell)
  --shell EXECUTABLE   Interactive shell (default: $SHELL, or /bin/sh)
  --cwd DIRECTORY      Initial working directory
  -- PROGRAM [ARG...]  Run a terminal program instead of a shell

Hotkeys (Ctrl+Space prefix):
  l     List sessions and select with 1–9
  1–9   Select session directly
  n     Select the next session
  p     Select the previous session
  c     Add a new shell session
  x     Close the active session
  q     Quit interms
  ?     Show hotkeys
S

def print_help
  puts HELP_MESSAGE
end
