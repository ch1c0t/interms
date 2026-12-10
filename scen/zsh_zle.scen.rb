# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "scen/rspec"

RSpec.describe "Interms interactive acceptance" do
  after do
    FileUtils.remove_entry(@zsh_home) if @zsh_home && Dir.exist?(@zsh_home)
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
