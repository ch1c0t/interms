# frozen_string_literal: true

require "scen/rspec"

RSpec.describe "Interms interactive acceptance" do
  scenario "starts, switches, resizes, and closes shell sessions" do
    step "start the actual Interms CLI in a pseudo-terminal" do
      @terminal = tui(name: "interms", columns: 100, rows: 32)
      @terminal.start([ENV.fetch("INTERMS_BIN", "./bin/interms")])
      @terminal.wait_until(timeout: 5) { !@terminal.screen.strip.empty? }
    end

    step "execute a command in the initial shell" do
      @terminal.submit("printf 'INTERMS_FIRST_SESSION\\n'")
      @terminal.expect_visible("INTERMS_FIRST_SESSION")
    end

    step "create a second shell with Ctrl+Space then c" do
      @terminal.press("C-Space", "c")
      @terminal.submit("printf 'INTERMS_SECOND_SESSION\\n'")
      @terminal.expect_visible("INTERMS_SECOND_SESSION")
    end

    step "open the session list and verify aligned rows" do
      @terminal.press("C-Space", "l")
      @terminal.expect_visible("AVAILABLE SESSIONS", "shell", "shell-2")
      screen = @terminal.screen
      expect(screen).to match(/^AVAILABLE SESSIONS\s*$/)
      expect(screen).to match(/^\s+\*?\s*1  shell\s+RUNNING\s*$/)
      expect(screen).to match(/^\s+\*?\s*2  shell-2\s+RUNNING\s*$/)
      expect(screen).to match(/^Press 1–9 to select, or Escape to return\.\s*$/)
      @terminal.press("Escape")
      @terminal.expect_visible("INTERMS_SECOND_SESSION")
    end

    step "open and close the help screen" do
      @terminal.press("C-Space", "?")
      @terminal.expect_visible("INTERMS HOTKEYS", "Ctrl+Space, l", "Ctrl+Space, c")
      @terminal.press("Escape")
      @terminal.expect_visible("INTERMS_SECOND_SESSION")
    end

    step "switch to the previous shell and verify output is retained" do
      @terminal.press("C-Space", "p")
      @terminal.expect_visible("INTERMS_FIRST_SESSION")
      @terminal.expect_not_visible("INTERMS_SECOND_SESSION")
    end

    step "switch to the next shell and verify output is retained" do
      @terminal.press("C-Space", "n")
      @terminal.expect_visible("INTERMS_SECOND_SESSION")
    end

    step "propagate a terminal resize to the active shell PTY" do
      @terminal.resize(columns: 120, rows: 40)
      @terminal.submit("until [ \"$(stty size)\" = '40 120' ]; do sleep 0.1; done; printf 'INTERMS_RESIZED\\n'")
      @terminal.expect_visible("INTERMS_RESIZED", timeout: 5)
    end

    step "close the active shell and return to the first session" do
      @terminal.press("C-Space", "x")
      @terminal.expect_visible("INTERMS_FIRST_SESSION")
      @terminal.press("C-Space", "l")
      @terminal.expect_visible("AVAILABLE SESSIONS", "shell")
      @terminal.expect_not_visible("shell-2")
      @terminal.press("Escape")
      @terminal.expect_visible("INTERMS_FIRST_SESSION")
    end

    step "quit Interms and wait for its PTY process to exit" do
      @terminal.press("C-Space", "q")
      @terminal.wait_for_exit(timeout: 5)
    end
  end
end
