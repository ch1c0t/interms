getter name : String
@rows : Int32
@columns : Int32
@shell_command : String
@pty : PTY::Session
@mutex = Sync::Mutex.new
@state : Symbol = :created
@exit_code : Int32? = nil
@error : String? = nil
@output = IO::Memory.new
@prompt_marker : String
@exit_marker : String
@output_filter : SentinelFilter
@stopping = false
@startup_paths = [] of String
include ZZSessionMethods
