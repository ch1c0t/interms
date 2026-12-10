# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "scen/rspec"

RSpec.describe "Interms interactive acceptance" do
  after do
    FileUtils.remove_entry(@zsh_home) if @zsh_home && Dir.exist?(@zsh_home)
  end

  scenario "starts, switches, resizes, and closes shell sessions" do
    step "start the actual Interms CLI in a pseudo-terminal" do
      @terminal = tui(name: "interms")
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

  scenario "forwards Alt+M to Zsh ZLE in every new shell" do
    step "prepare an isolated XDG-style Zsh configuration" do
      @zsh_home = Dir.mktmpdir("interms-zsh-home", "/tmp")
      zsh_config = File.join(@zsh_home, ".config", "zsh")
      FileUtils.mkdir_p(zsh_config)
      File.write(File.join(@zsh_home, ".zshenv"), "ZDOTDIR=\"${XDG_CONFIG_HOME:-$HOME/.config}/zsh\"\n")
      File.write(File.join(zsh_config, ".zshrc"), <<~'ZSH')
        # Ignore host-wide vi-mode defaults: this fixture tests the emacs map.
        bindkey -e
        autoload -Uz compinit
        compinit -i
        function _interms_test_completion {
          compadd INTERMS_COMPLETION_ALPHA INTERMS_COMPLETION_ALPINE
        }
        compdef _interms_test_completion echo
        function interms_test_widget {
          print -r -- INTERMS_ALT_M_WIDGET_RAN
          zle reset-prompt
        }
        zle -N interms_test_widget
        bindkey '\em' interms_test_widget
      ZSH
      @compaudit = Open3.capture3(
        {"HOME" => @zsh_home, "XDG_CONFIG_HOME" => File.join(@zsh_home, ".config")},
        "zsh", "-fc", "autoload -Uz compaudit; compaudit"
      ).first
      expect(@compaudit).to be_empty, "Zsh reports insecure completion directories:\n#{@compaudit}"
    end

    step "start Interms with Zsh and inspect its ZLE binding" do
      @stderr_log = File.join(@zsh_home, "interms.stderr")
      @terminal = tui(name: "interms-zsh")
      @terminal.start(
        ["/bin/sh", "-c", "exec ./bin/interms --shell zsh 2>#{@stderr_log}"],
        env: {
          "HOME" => @zsh_home,
          "XDG_CONFIG_HOME" => File.join(@zsh_home, ".config")
        }
      )
      begin
        @terminal.expect_visible("$ ", timeout: 10)
      rescue Scen::TUI::ExpectationError => error
        stderr = File.file?(@stderr_log) ? File.read(@stderr_log) : "(stderr file missing)"
        raise "#{error.message}\nInterms stderr:\n#{stderr}\ncompaudit:\n#{@compaudit}"
      end
      @terminal.type("echo ")
      @terminal.press("Tab", "Tab")
      @terminal.expect_visible("INTERMS_COMPLETION_ALPHA", "INTERMS_COMPLETION_ALPINE")
      @terminal.press("C-u")
      @terminal.submit(%q{printf 'INTERMS_ZSH_VERSION=%s\nINTERMS_USER_ZDOTDIR=%s\n' "$ZSH_VERSION" "$INTERMS_USER_ZDOTDIR"; bindkey -M emacs '\em'})
      @terminal.expect_visible("INTERMS_ZSH_VERSION=", "INTERMS_USER_ZDOTDIR=#{File.join(@zsh_home, ".config", "zsh")}", "interms_test_widget")
      @terminal.press("M-m")
      @terminal.expect_visible("INTERMS_ALT_M_WIDGET_RAN")
    end

    step "create a second Zsh shell and invoke the same binding" do
      @terminal.press("C-Space", "c")
      @terminal.press("M-m")
      @terminal.expect_visible("INTERMS_ALT_M_WIDGET_RAN")
    end

    step "quit the Zsh sessions" do
      @terminal.press("C-Space", "q")
      @terminal.wait_for_exit(timeout: 5)
    end
  end

end
