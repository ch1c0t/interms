require "../spec_helper"

describe Interms::SentinelFilter do
  it "replaces fragmented prompts and consumes a fragmented exit marker" do
    filter = Interms::SentinelFilter.new("__PROMPT__", "__EXIT__")
    filter.feed("startup__PRO").should eq("")
    filter.feed("MPT__\ncommand__PROMPT__done__EX").should eq("$ \ncommand$ done")
    filter.ready?.should be_true
    filter.finished?.should be_false
    filter.feed("IT__").should eq("")
    filter.finished?.should be_true
  end
end
