require "../spec_helper"

describe Interms::SentinelFilter do
  it "replaces prompts and consumes split exit markers" do
    filter = Interms::SentinelFilter.new("P", "LONG_EXIT_MARKER")
    filter.feed("Pstart").should eq("$ start")
    filter.feed("endLONG_EXIT").should eq("end")
    filter.feed("_MARKER").should eq("")
    filter.ready?.should be_true
    filter.finished?.should be_true
  end

  it "buffers a prompt prefix longer than the exit marker" do
    filter = Interms::SentinelFilter.new("LONG_PROMPT", "EX")
    filter.feed("LONG_PROMPTready").should eq("$ ready")
    filter.feed("beforeLON").should eq("before")
    filter.feed("G_PROMPTafter").should eq("$ after")
  end
end
