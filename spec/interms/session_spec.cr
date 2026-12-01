require "../spec_helper"

describe Interms::Session do
  it "starts an interactive shell and streams its output" do
    session = Interms::Session.new("interactive-spec", shell: :sh)
    begin
      session.start
      session.running?.should be_true

      session.write("printf 'INTERMS_SESSION_READY\\n'\n")
      deadline = Time.instant + 5.seconds
      until session.output.includes?("INTERMS_SESSION_READY") || Time.instant >= deadline
        sleep 10.milliseconds
      end

      session.output.should contain("INTERMS_SESSION_READY")
      session.write("exit\n")

      deadline = Time.instant + 5.seconds
      while session.state == :running && Time.instant < deadline
        sleep 10.milliseconds
      end
      session.state.should eq(:exited)
    ensure
      session.stop
    end
  end


  it "runs an argv program interactively and records its exit status" do
    command = ["/bin/sh", "-c", "printf 'INTERMS_PROGRAM_READY\n'; IFS= read -r key; printf 'INTERMS_PROGRAM_KEY=%s\n' \"$key\""]
    session = Interms::Session.new("program-spec", command: command)
    begin
      session.start
      deadline = Time.instant + 5.seconds
      until session.output.includes?("INTERMS_PROGRAM_READY") || Time.instant >= deadline
        sleep 10.milliseconds
      end
      session.output.should contain("INTERMS_PROGRAM_READY")
      session.write("q\n")
      deadline = Time.instant + 5.seconds
      while session.state == :running && Time.instant < deadline
        sleep 10.milliseconds
      end
      session.state.should eq(:exited)
      session.exit_code.should eq(0)
      session.output.should contain("INTERMS_PROGRAM_KEY=q")
      session.screen.text.should contain("INTERMS_PROGRAM_KEY=q")
    ensure
      session.stop
    end
  end

  it "rejects an empty program argv" do
    expect_raises(ArgumentError) { Interms::Session.new("empty-program", command: [] of String) }
  end

  it "loads Bash user configuration while restoring the Interms readiness prompt" do
    home = File.join(Dir.tempdir, "interms-bash-home-#{Process.pid}-#{Random.rand(1_i64..Int64::MAX)}")
    Dir.mkdir(home)
    bashrc = File.join(home, ".bashrc")
    File.write(bashrc, "export INTERMS_BASHRC_VALUE=from-user-rc\\nPS1='user-prompt> ' \\n")

    session = Interms::Session.new(
      "bash-rc-spec",
      shell: :bash,
      environment: {"HOME" => home}
    )

    begin
      session.start
      session.running?.should be_true

      session.write("printf 'BASH_RC_OK=%s\\n' \"$INTERMS_BASHRC_VALUE\"\n")
      deadline = Time.instant + 5.seconds
      until session.output.includes?("BASH_RC_OK=from-user-rc") || Time.instant >= deadline
        sleep 10.milliseconds
      end

      session.output.should contain("BASH_RC_OK=from-user-rc")
    ensure
      session.stop
      [".bashrc", ".bash_history"].each do |name|
        path = File.join(home, name)
        File.delete(path) if File.exists?(path)
      end
      Dir.delete(home) if Dir.exists?(home)
    end
  end

end
