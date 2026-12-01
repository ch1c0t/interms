@manager : Manager
@display_mutex = Sync::Mutex.new
@writer : TerminalWriter
@screen_renderer : ScreenRenderer
@menu_open = false
@running = Atomic(Bool).new(false)

include ZZFrontendMethods

def initialize(@manager : Manager)
  @writer = TerminalWriter.new
  @screen_renderer = ScreenRenderer.new
end
