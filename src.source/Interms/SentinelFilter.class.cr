@prompt_marker : String
@exit_marker : String
@prompt_text : String
@pending = ""
@ready = false
@finished = false
include ZZSentinelFilterMethods
def initialize(@prompt_marker : String, @exit_marker : String, @prompt_text : String = "$ ")
end
