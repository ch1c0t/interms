getter name : String
getter shell : String
@mutex = Sync::Mutex.new
@state : Symbol = :created
@exit_code : Int32? = nil
@error : String? = nil
@output = IO::Memory.new
@stopping = false
@startup_paths = [] of String

include ZZSessionMethods

def initialize(@name : String, shell : String | Symbol = :sh,
                @rows : Int32 = 24, @columns : Int32 = 80,
                cwd : String? = nil,
                environment : Hash(String, String) = {} of String => String)
  validate_name
  raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
  @shell = shell.to_s
  pty_environment = environment.dup
  pty_environment["PS1"] = "$ "
  # Preserve the outer terminal type for shell line editors and terminfo.
  @pty = PTY::Session.new(:sh, rows: @rows, columns: @columns, env: pty_environment, cwd: cwd)
  @prompt_marker = "__INTERMS_PROMPT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
  @exit_marker = "__INTERMS_EXIT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
  @output_filter = SentinelFilter.new(@prompt_marker, @exit_marker)
end

def initialize(@name : String, @pty : PTY::Session, interactive_shell : String | Symbol = :sh)
  validate_name
  @rows, @columns = @pty.rows, @pty.columns
  raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
  @shell = interactive_shell.to_s
  @prompt_marker = "__INTERMS_PROMPT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
  @exit_marker = "__INTERMS_EXIT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
  @output_filter = SentinelFilter.new(@prompt_marker, @exit_marker)
end
