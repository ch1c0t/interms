@manager : Manager
@display_mutex = Sync::Mutex.new
@writer : TerminalWriter
@menu_open = false
@running = Atomic(Bool).new(false)

include ZZFrontendMethods

def initialize(@manager : Manager)
  @writer = TerminalWriter.new
end
