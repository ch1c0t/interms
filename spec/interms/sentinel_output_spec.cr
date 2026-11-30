require "../spec_helper"

describe Interms::Session do
  it "hides internal markers from the transcript and output callback" do
    chunks = [] of String
    lock = Sync::Mutex.new
    callback = ->(_session : Interms::Session, chunk : String) { lock.synchronize { chunks << chunk } }
    session = Interms::Session.new("sentinel-spec", shell: :sh)
    begin
      session.start(callback)
      session.write("printf 'INTERMS_VISIBLE_OUTPUT\\n'\n")
      deadline = Time.instant + 5.seconds
      until session.output.includes?("INTERMS_VISIBLE_OUTPUT") || Time.instant >= deadline
        sleep 10.milliseconds
      end
      session.output.should contain("$ ")
      session.output.should contain("INTERMS_VISIBLE_OUTPUT")
      session.write("exit\n")
      deadline = Time.instant + 5.seconds
      while session.state == :running && Time.instant < deadline
        sleep 10.milliseconds
      end
      session.state.should eq(:exited)
      session.output.should_not contain("__INTERMS_")
      lock.synchronize { chunks.join.should_not contain("__INTERMS_") }
    ensure
      session.stop
    end
  end
end
