@prompt_marker : String
@exit_marker : String
@pending = ""
@ready = false
@finished = false
include ZZSentinelFilterMethods
def initialize(@prompt_marker : String, @exit_marker : String)
end
