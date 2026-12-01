@manager : Manager
@display_mutex = Sync::Mutex.new
@writer : TerminalWriter
@screen_renderer : ScreenRenderer
@rendered_screen : Term::VT::Screen? = nil
@rendered_session_name : String? = nil
@menu_open = false
@running = Atomic(Bool).new(false)

include ZZFrontendMethods

def initialize(@manager : Manager)
  @writer = TerminalWriter.new
  @screen_renderer = ScreenRenderer.new
end
