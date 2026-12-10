# frozen_string_literal: true

require "scen/rspec"

RSpec.describe "Interms interactive acceptance" do
  scenario "runs a terminal program as the initial session" do
    step "start an argv-based TUI process" do
      @terminal = tui(name: "interms-program")
      command = %q{printf '\033[?1049h\033[2J\033[HINTERMS_TUI_READY'; IFS= read -r key; printf '\033[?1049l\r\nINTERMS_TUI_KEY=%s\r\n' "$key"}
      @terminal.start([
        ENV.fetch("INTERMS_BIN", "./bin/interms"),
        "--name", "monitor", "--", "/bin/sh", "-c", command
      ])
      @terminal.expect_visible("INTERMS_TUI_READY")
    end

    step "forward keyboard input and observe the program exit" do
      @terminal.submit("q")
      @terminal.expect_visible("INTERMS_TUI_KEY=q")
    end

    step "create a shell after the terminal program exits" do
      @terminal.press("C-Space", "c")
      @terminal.submit("printf 'INTERMS_SHELL_AFTER_PROGRAM\\n'")
      @terminal.expect_visible("INTERMS_SHELL_AFTER_PROGRAM")
    end

    step "quit Interms after the program session has exited" do
      @terminal.press("C-Space", "q")
      @terminal.wait_for_exit(timeout: 5)
    end
  end
end
