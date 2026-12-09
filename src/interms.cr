require "pty"
require "term-vt/vt/screen"
require "sync/mutex"
require "random"

module Interms
  extend self
  
  VERSION = "0.1.0"

  class Frontend
    module AddShell
      private def add_shell : Nil
        index = 2
        names = @manager.session_names
        loop do
          break unless names.includes?("shell-#{index}")
          index += 1
        end
        shell = @manager.active_session.try(&.shell) || ENV["SHELL"]? || "/bin/sh"
        session = @manager.add("shell-#{index}", shell: shell, cwd: Dir.current)
        @manager.select(session.name)
      end
    end
  
    module AppendMouseEncoding
      private def append_mouse_encoding(io : IO, mode : Term::VT::MouseEncoding, enabled : Bool) : Nil
        code = case mode
               when Term::VT::MouseEncoding::Utf8 then 1005
               when Term::VT::MouseEncoding::Sgr then 1006
               when Term::VT::MouseEncoding::Urxvt then 1015
               else nil
               end
        io << "\e[?#{code}#{enabled ? 'h' : 'l'}" if code
      end
    end
  
    module AppendMouseTracking
      private def append_mouse_tracking(io : IO, mode : Term::VT::MouseTracking, enabled : Bool) : Nil
        code = case mode
               when Term::VT::MouseTracking::X10 then 9
               when Term::VT::MouseTracking::Normal then 1000
               when Term::VT::MouseTracking::Button then 1002
               when Term::VT::MouseTracking::Any then 1003
               else nil
               end
        io << "\e[?#{code}#{enabled ? 'h' : 'l'}" if code
      end
    end
  
    module ClearScreen
      private def clear_screen : Nil
        @rendered_screen = nil
        @rendered_session_name = nil
        STDOUT.print(terminal_reset + "\e[2J\e[H")
        STDOUT.flush
      end
    end
  
    module CloseActive
      private def close_active : Nil
        if name = @manager.active_name
          @manager.remove(name)
        end
        @display_mutex.synchronize { render_active }
      end
    end
  
    module ConfigureCallbacks
      private def configure_callbacks : Nil
        @manager.on_output do |session, _chunk|
          @display_mutex.synchronize do
            render_active if !@menu_open && @manager.active_session == session
          end
        end
        @manager.on_switch do |_session|
          @display_mutex.synchronize { render_active(force: true) unless @menu_open }
        end
      end
    end
  
    module ConfigureTerminalModes
      private def configure_terminal_modes(screen : Term::VT::Screen,
                                            previous : Term::VT::Screen?) : String
        String.build do |io|
          if previous.nil? || previous.mouse_tracking != screen.mouse_tracking
            append_mouse_tracking(io, previous.mouse_tracking, false) if previous
            append_mouse_tracking(io, screen.mouse_tracking, true)
          end
          if previous.nil? || previous.mouse_encoding != screen.mouse_encoding
            append_mouse_encoding(io, previous.mouse_encoding, false) if previous
            append_mouse_encoding(io, screen.mouse_encoding, true)
          end
          if previous.nil?
            io << "\e[?1004h" if screen.focus_reporting?
            io << "\e[?2004h" if screen.bracketed_paste?
          else
            io << (screen.focus_reporting? ? "\e[?1004h" : "\e[?1004l") if previous.focus_reporting? != screen.focus_reporting?
            io << (screen.bracketed_paste? ? "\e[?2004h" : "\e[?2004l") if previous.bracketed_paste? != screen.bracketed_paste?
          end
        end
      end
    end
  
    module HandlePrefix
      private def handle_prefix : Nil
        key = STDIN.read_byte
        return unless key
        case key
        when 'l'.ord
          show_session_list
        when 'n'.ord
          @manager.next_session
        when 'p'.ord
          @manager.previous_session
        when 'c'.ord
          add_shell
        when 'x'.ord
          close_active
        when 'q'.ord
          @running.set(false)
        when '?'.ord
          show_help
        when '1'.ord..'9'.ord
          index = key - '1'.ord
          if session = @manager.sessions[index]?
            @manager.select(session.name)
          end
        end
      end
    end
  
    module RenderActive
      private def render_active(force : Bool = false) : Nil
        session = @manager.active_session
        unless session
          clear_screen
          @writer.write_line("No active sessions. Press Ctrl+Space, c to create a shell or Ctrl+Space, q to quit.")
          return
        end
        screen = session.screen
        previous = @rendered_screen
        full = force || previous.nil? || @rendered_session_name != session.name ||
               previous.rows != screen.rows || previous.cols != screen.cols
        previous = nil if full
        output = String.build do |io|
          io << terminal_reset if full
          io << configure_terminal_modes(screen, previous)
          io << @screen_renderer.render(screen, previous)
        end
        unless output.empty?
          STDOUT.print("\e[?2026h#{output}\e[?2026l")
          STDOUT.flush
        end
        @rendered_screen = screen
        @rendered_session_name = session.name
      end
    end
  
    module RenderSessionList
      private def render_session_list : Nil
        @writer.write_line("AVAILABLE SESSIONS")
        @writer.write_line
        sessions = @manager.sessions
        if sessions.empty?
          @writer.write_line("  (no sessions)")
        else
          sessions.each_with_index do |session, index|
            marker = session.name == @manager.active_name ? "*" : " "
            line = " #{marker} #{index + 1}  #{session.name.ljust(20)} #{session.state.to_s.upcase}"
            @writer.write_line(line)
          end
        end
        @writer.write_line
        @writer.write_line("Press 1–9 to select, or Escape to return.")
      end
    end
  
    module Run
      def run : Nil
        mode = TerminalMode.new
        configure_callbacks
        begin
          mode.enter
          STDOUT.print("\e[?1049h")
          STDOUT.flush
          @running.set(true)
          rows, columns = TerminalMode.dimensions
          @manager.resize(rows, columns)
          @manager.start unless @manager.started?
          @display_mutex.synchronize { render_active }
          spawn_resize_monitor
          while @running.get
            byte = STDIN.read_byte
            break unless byte
            if byte == 0
              handle_prefix
            else
              begin
                @manager.write(String.new(Bytes[byte]))
              rescue error
                show_message("Input not sent: #{error.message}")
              end
            end
          end
        ensure
          @running.set(false)
          @manager.stop
          mode.restore
          STDOUT.print(terminal_reset + "\e[?1049l")
          STDOUT.flush
        end
      end
    end
  
    module ShowHelp
      private def show_help : Nil
        @display_mutex.synchronize do
          @menu_open = true
          clear_screen
          @writer.write_line("INTERMS HOTKEYS")
          @writer.write_line
          @writer.write_line("  Ctrl+Space, l     List sessions")
          @writer.write_line("  Ctrl+Space, 1–9   Select session")
          @writer.write_line("  Ctrl+Space, n     Next session")
          @writer.write_line("  Ctrl+Space, p     Previous session")
          @writer.write_line("  Ctrl+Space, c     Create shell")
          @writer.write_line("  Ctrl+Space, x     Close active session")
          @writer.write_line("  Ctrl+Space, q     Quit")
          @writer.write_line
          @writer.write_line("Press any key to return.")
          STDOUT.flush
        end
        STDIN.read_byte
      ensure
        @display_mutex.synchronize do
          @menu_open = false
          render_active
        end
      end
    end
  
    module ShowMessage
      private def show_message(message : String) : Nil
        @display_mutex.synchronize do
          STDOUT.print("\r\n#{message}\r\n")
          STDOUT.flush
        end
      end
    end
  
    module ShowSessionList
      private def show_session_list : Nil
        @display_mutex.synchronize do
          @menu_open = true
          clear_screen
          render_session_list
          STDOUT.flush
        end
        loop do
          byte = STDIN.read_byte
          break unless byte
          break if byte == 27 || byte == 'q'.ord
          if byte >= '1'.ord && byte <= '9'.ord
            if session = @manager.sessions[byte - '1'.ord]?
              @manager.select(session.name)
            end
            break
          end
        end
      ensure
        @display_mutex.synchronize do
          @menu_open = false
          render_active
        end
      end
    end
  
    module SpawnResizeMonitor
      private def spawn_resize_monitor : Nil
        spawn do
          previous = TerminalMode.dimensions
          while @running.get
            sleep 250.milliseconds
            current = TerminalMode.dimensions
            if current != previous
              previous = current
              @manager.resize(current[0], current[1])
              @display_mutex.synchronize { render_active(force: true) unless @menu_open }
            end
          end
        end
      end
    end
  
    module TerminalReset
      private def terminal_reset : String
        "\e[0m\e[?25h\e[?9l\e[?1000l\e[?1002l\e[?1003l\e[?1005l\e[?1006l\e[?1015l\e[?1004l\e[?2004l"
      end
    end
  
    module ZZFrontendMethods
      include Run
      include ConfigureCallbacks
      include ConfigureTerminalModes
      include AppendMouseTracking
      include AppendMouseEncoding
      include TerminalReset
      include SpawnResizeMonitor
      include HandlePrefix
      include ShowSessionList
      include RenderSessionList
      include ShowHelp
      include AddShell
      include CloseActive
      include RenderActive
      include ShowMessage
      include ClearScreen
    end
  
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
  end

  class Manager
    @mutex = Sync::Mutex.new
    @sessions = {} of String => Session
    @order = [] of String
    @active_name : String? = nil
    @rows : Int32
    @columns : Int32
    @started = false
    @stopped = false
    @output_callback : Proc(Session, String, Nil)? = nil
    @switch_callback : Proc(Session, Nil)? = nil
    
    def initialize(@rows : Int32 = 24, @columns : Int32 = 80)
      raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
    end
    
    def on_output(&callback : Session, String -> Nil) : self
      @mutex.synchronize { @output_callback = callback }
      self
    end
    
    def on_switch(&callback : Session -> Nil) : self
      @mutex.synchronize { @switch_callback = callback }
      self
    end
    
    def started? : Bool
      @mutex.synchronize { @started }
    end
    
    def sessions : Array(Session)
      @mutex.synchronize do
        @order.compact_map { |name| @sessions[name]? }
      end
    end
    
    def session_names : Array(String)
      @mutex.synchronize { @order.dup }
    end
    
    def session(name : String) : Session?
      @mutex.synchronize { @sessions[name]? }
    end
    
    def active_session : Session?
      @mutex.synchronize do
        @active_name.try { |name| @sessions[name]? }
      end
    end
    
    def active_name : String?
      @mutex.synchronize { @active_name }
    end
    
    def add(
      name : String,
      shell : String | Symbol = :sh,
      cwd : String? = nil,
      environment : Hash(String, String) = {} of String => String,
      command : Array(String)? = nil
    ) : Session
      add(Session.new(name, shell: shell, rows: @rows, columns: @columns, cwd: cwd, environment: environment, command: command))
    end
    
    # Register an Interms::Session that the application constructed itself.
    def add(created : Session) : Session
      name = created.name
      start_now = false
      became_active = false
    
      @mutex.synchronize do
        raise "Manager has been stopped" if @stopped
        raise ArgumentError.new("Session already exists: #{name}") if @sessions.has_key?(name)
    
        @sessions[name] = created
        @order << name
        if @active_name.nil?
          @active_name = name
          became_active = true
        end
        start_now = @started
      end
    
      begin
        created.start(output_handler) if start_now
        notify_switch(created) if became_active && start_now
        created
      rescue ex
        @mutex.synchronize do
          @sessions.delete(name)
          @order.delete(name)
          @active_name = @order.first? if @active_name == name
        end
        created.stop
        raise ex
      end
    end
    
    # Convenience overload for adopting an existing PTY::Session.
    def add(
      name : String,
      pty : PTY::Session,
      interactive_shell : String | Symbol = :sh
    ) : Session
      add(Session.new(name, pty, interactive_shell))
    end
    
    
    def start : self
      configured = @mutex.synchronize do
        raise "Manager has been stopped" if @stopped
        return self if @started
        @started = true
        @order.compact_map { |name| @sessions[name]? }
      end
    
      begin
        configured.each { |session| session.start(output_handler) }
        notify_switch(active_session)
        self
      rescue ex
        stop
        raise ex
      end
    end
    
    def select(name : String) : Session
      selected = @mutex.synchronize do
        @sessions[name]? || raise ArgumentError.new("Unknown session: #{name}")
      end
    
      changed = @mutex.synchronize do
        previous = @active_name
        @active_name = name
        previous != name
      end
      notify_switch(selected) if changed
      selected
    end
    
    def next_session : Session?
      select_relative(1)
    end
    
    def previous_session : Session?
      select_relative(-1)
    end
    
    def write(data : String) : Nil
      selected = active_session || raise "No active session"
      selected.write(data)
    end
    
    def resize(rows : Int32, columns : Int32) : Nil
      raise ArgumentError.new("Rows and columns must be positive") if rows <= 0 || columns <= 0
      current = @mutex.synchronize do
        @rows = rows
        @columns = columns
        @order.compact_map { |name| @sessions[name]? }
      end
      current.each { |session| session.resize(rows, columns) }
    end
    
    def remove(name : String) : Session?
      removed = nil.as(Session?)
      next_active = nil.as(Session?)
      active_changed = false
    
      @mutex.synchronize do
        removed = @sessions.delete(name)
        return nil unless removed
    
        index = @order.index(name) || 0
        @order.delete_at(index)
        if @active_name == name
          @active_name = @order.empty? ? nil : @order[index % @order.size]?
          next_active = @active_name.try { |active| @sessions[active]? }
          active_changed = true
        end
      end
    
      removed.not_nil!.stop
      notify_switch(next_active) if active_changed && next_active
      removed
    end
    
    def stop : Nil
      configured = @mutex.synchronize do
        return if @stopped
        @stopped = true
        @started = false
        @order.compact_map { |name| @sessions[name]? }
      end
    
      configured.reverse_each { |session| session.stop }
    end
    
    private def select_relative(direction : Int32) : Session?
      selected = @mutex.synchronize do
        return nil if @order.empty?
        current_index = @active_name ? (@order.index(@active_name.not_nil!) || 0) : 0
        next_index = (current_index + direction) % @order.size
        @active_name = @order[next_index]
        @sessions[@active_name.not_nil!]
      end
    
      notify_switch(selected) if selected
      selected
    end
    
    private def output_handler : Proc(Session, String, Nil)
      ->(session : Session, chunk : String) do
        callback = @mutex.synchronize { @output_callback }
        callback.try &.call(session, chunk)
      end
    end
    
    private def notify_switch(session : Session?) : Nil
      return unless session
      callback = @mutex.synchronize { @switch_callback }
      callback.try &.call(session)
    end
  end

  class ScreenRenderer
    module AppendColor
      private def append_color(codes : Array(String), color : Term::VT::Color,
                              extended : Int32, normal : Int32, bright : Int32) : Nil
        case color.kind
        when Term::VT::Color::Kind::Indexed
          index = color.index.to_i
          if index < 8
            codes << (normal + index).to_s
          elsif index < 16
            codes << (bright + index - 8).to_s
          else
            codes.concat([extended.to_s, "5", index.to_s])
          end
        when Term::VT::Color::Kind::RGB
          codes.concat([extended.to_s, "2", color.red.to_s, color.green.to_s, color.blue.to_s])
        end
      end
    end
  
    module Render
      def render(screen : Term::VT::Screen, previous : Term::VT::Screen? = nil) : String
        String.build do |io|
          io << "\e[0m\e[2J\e[H" unless previous
          current_style = Term::VT::Style::DEFAULT
          cells_changed = false
          screen.rows.times do |row|
            current_style, changed = render_row(io, screen, previous, row, current_style)
            cells_changed ||= changed
          end
          io << "\e[0m" if cells_changed
          write_cursor(io, screen, previous, cells_changed)
        end
      end
    end
  
    module RenderRow
      private def render_row(io : IO, screen : Term::VT::Screen, previous : Term::VT::Screen?,
                            row : Int32, current_style : Term::VT::Style) : Tuple(Term::VT::Style, Bool)
        changed = false
        writing = false
        col = 0
        while col < screen.cols
          cell = screen.cell(row, col)
          if previous.nil? || !same_cell?(cell, previous.cell(row, col))
            unless cell.continuation
              io << "\e[#{row + 1};#{col + 1}H" unless writing
              writing = true
              current_style = write_cell(io, cell, current_style)
              changed = true
            end
          else
            writing = false
          end
          col += 1
        end
        {current_style, changed}
      end
    end
  
    module SameCell
      private def same_cell?(left : Term::VT::Cell, right : Term::VT::Cell) : Bool
        left.char == right.char && left.style == right.style &&
          left.width == right.width && left.continuation == right.continuation &&
          left.extras == right.extras
      end
    end
  
    module WriteCell
      private def write_cell(io : IO, cell : Term::VT::Cell,
                             current_style : Term::VT::Style) : Term::VT::Style
        write_style(io, cell.style) if cell.style != current_style
        io << cell.char
        io << cell.extras if cell.extras
        cell.style
      end
    end
  
    module WriteCursor
      private def write_cursor(io : IO, screen : Term::VT::Screen, previous : Term::VT::Screen?,
                               cells_changed : Bool) : Nil
        if previous.nil? || previous.cursor_visible? != screen.cursor_visible?
          io << (screen.cursor_visible? ? "\e[?25h" : "\e[?25l")
        end
        if previous.nil? || cells_changed || previous.cursor != screen.cursor
          cursor = screen.cursor
          io << "\e[#{cursor[:row] + 1};#{cursor[:col] + 1}H"
        end
      end
    end
  
    module WriteStyle
      private def write_style(io : IO, style : Term::VT::Style) : Nil
        io << "\e[0m"
        codes = [] of String
        codes << "1" if style.bold
        codes << "2" if style.dim
        codes << "3" if style.italic
        codes << "4" if style.underline
        codes << "5" if style.blink
        codes << "7" if style.inverse
        codes << "8" if style.hidden
        codes << "9" if style.strikethrough
        append_color(codes, style.fg, 38, 30, 90)
        append_color(codes, style.bg, 48, 40, 100)
        io << "\e[#{codes.join(';')}m" unless codes.empty?
      end
    end
  
    module ZZScreenRendererMethods
      include Render
      include RenderRow
      include SameCell
      include WriteCell
      include WriteCursor
      include WriteStyle
      include AppendColor
    end
  
    include ZZScreenRendererMethods
  end

  class SentinelFilter
    module Activate
      def activate : Bool
        if index = @pending.index(@prompt_marker)
          take_pending(index + @prompt_marker.bytesize)
          @ready = true
        elsif @pending.includes?(@exit_marker)
          @pending = ""
          @finished = true
        else
          retain_possible_marker
        end
        @ready
      end
    end
  
    module DrainPending
      def drain_pending : String
        String.build do |output|
          loop do
            prompt_index = @pending.index(@prompt_marker)
            exit_index = @pending.index(@exit_marker)
            if exit_index && (!prompt_index || exit_index <= prompt_index)
              output << take_pending(exit_index)
              @pending = ""
              @finished = true
              break
            elsif prompt_index
              output << take_pending(prompt_index)
              output << @prompt_text
              take_pending(@prompt_marker.bytesize)
            else
              emit_safe_prefix(output)
              break
            end
          end
        end
      end
    end
  
    module EmitSafePrefix
      private def emit_safe_prefix(output : IO) : Nil
        safe_bytes = @pending.bytesize - matching_marker_prefix
        output << take_pending(safe_bytes) if safe_bytes > 0
      end
    end
  
    module Feed
      def feed(chunk : String) : String
        return "" if @finished
        @pending += chunk
        was_ready = @ready
        return "" unless @ready || activate
        (was_ready ? "" : @prompt_text) + drain_pending
      end
    end
  
    module Finished
      def finished? : Bool
        @finished
      end
    end
  
    module MatchingMarkerPrefix
      private def matching_marker_prefix : Int32
        marker_limit = {@prompt_marker.bytesize - 1, @exit_marker.bytesize - 1}.max
        maximum = {@pending.bytesize, marker_limit}.min
        maximum.downto(1) do |length|
          suffix = @pending.byte_slice(@pending.bytesize - length, length)
          return length if suffix == @prompt_marker.byte_slice(0, length)
          return length if suffix == @exit_marker.byte_slice(0, length)
        end
        0
      end
    end
  
    module Ready
      def ready? : Bool
        @ready
      end
    end
  
    module RetainPossibleMarker
      private def retain_possible_marker : Nil
        take_pending(@pending.bytesize - matching_marker_prefix)
      end
    end
  
    module TakePending
      private def take_pending(length : Int32) : String
        value = @pending.byte_slice(0, length) || ""
        @pending = @pending.byte_slice(length, @pending.bytesize - length) || ""
        value
      end
    end
  
    module ZZSentinelFilterMethods
      include Ready
      include Finished
      include Feed
      include Activate
      include DrainPending
      include TakePending
      include MatchingMarkerPrefix
      include RetainPossibleMarker
      include EmitSafePrefix
    end
  
    @prompt_marker : String
    @exit_marker : String
    @prompt_text : String
    @pending = ""
    @ready = false
    @finished = false
    include ZZSentinelFilterMethods
    def initialize(@prompt_marker : String, @exit_marker : String, @prompt_text : String = "$ ")
    end
  end

  class Session
    module CleanupStartupPaths
      private def cleanup_startup_paths : Nil
        @startup_paths.each do |path|
          if Dir.exists?(path)
            [".zshenv", ".zshrc"].each do |name|
              child = File.join(path, name)
              File.delete(child) if File.file?(child)
            end
            Dir.delete(path)
          elsif File.exists?(path)
            File.delete(path)
          end
        rescue
          # Session teardown must not be blocked by temporary startup-file cleanup.
        end
        @startup_paths.clear
      end
    end
  
    module ErrorAccessor
      def error : String?
        @mutex.synchronize { @error }
      end
    end
  
    module ExitCodeAccessor
      def exit_code : Int32?
        @mutex.synchronize { @exit_code }
      end
    end
  
    module InitializeScreen
      private def initialize_screen : Nil
        @screen = Term::VT::Screen.new(rows: @rows, cols: @columns)
        @screen.on_report = ->(reply : Bytes) do
          begin
            @pty.write(String.new(reply)) if @pty.started?
          rescue IO::Error
          end
        end
      end
    end
  
    module InteractiveCommandBuilder
      private def interactive_command : String
        return interactive_program_command if @command
        prompt_literal = shell_literal(@prompt_marker)
        exit_literal = shell_literal(@exit_marker)
        "stty echo; INTERMS_PROMPT_MARKER=#{prompt_literal}; INTERMS_EXIT_MARKER=#{exit_literal}; export INTERMS_PROMPT_MARKER INTERMS_EXIT_MARKER; PS1=\"$INTERMS_PROMPT_MARKER\"; export PS1; #{interactive_shell_command}; shell_status=$?; printf '%s' \"$INTERMS_EXIT_MARKER\"; exit \"$shell_status\""
      end
      
      private def interactive_program_command : String
        argv = @command.not_nil!.map { |argument| shell_quote(argument) }.join(" ")
        "printf '%s' #{shell_literal(@prompt_marker)}; #{argv}; program_status=$?; printf '%s' #{shell_literal(@exit_marker)}; exit \"$program_status\""
      end
    end
  
    module InteractiveShellCommandBuilder
      private def interactive_shell_command : String
        case File.basename(@shell)
        when "bash"
          rc_path = File.join(Dir.tempdir, "interms-bash-#{Process.pid}-#{Random.rand(1_i64..Int64::MAX)}.rc")
          File.write(rc_path, "if [ -r \"$HOME/.bashrc\" ]; then . \"$HOME/.bashrc\"; fi\nPS1=\"$INTERMS_PROMPT_MARKER\"\nexport PS1\n")
          @startup_paths << rc_path
          "#{shell_quote(@shell)} --rcfile #{shell_quote(rc_path)} -i"
        when "zsh"
          zsh_shell_command
        when "fish"
          init_command = "function fish_prompt; printf '%s' \"$INTERMS_PROMPT_MARKER\"; end"
          "#{shell_quote(@shell)} --no-config -i -C #{shell_quote(init_command)}"
        else
          "#{shell_quote(@shell)} -i"
        end
      end
    end
  
    module OutputAccessor
      # Display output with internal sentinels removed and prompts rendered as "$ ".
      def output : String
        @mutex.synchronize { @output.to_s }
      end
    end
  
    module PtyAccessor
      def pty : PTY::Session
        @pty
      end
    end
  
    module ReceiveOutput
      private def receive_output(chunk : String, callback : Proc(Session, String, Nil)) : Nil
        emitted = @mutex.synchronize do
          visible = @output_filter.feed(chunk)
          @state = :running if @output_filter.ready?
          unless visible.empty?
            @output.write(visible.to_slice)
            @screen.feed(visible)
          end
          visible
        end
        callback.call(self, emitted) unless emitted.empty?
      end
    end
  
    module ResizeSession
      def resize(rows : Int32, columns : Int32) : Nil
        raise ArgumentError.new("Rows and columns must be positive") if rows <= 0 || columns <= 0
        @mutex.synchronize do
          @rows = rows
          @columns = columns
          @screen.resize(rows, columns)
        end
        @pty.rows = rows
        @pty.columns = columns
        @pty.resize(rows, columns) if @pty.started?
      end
    end
  
    module RunInteractiveShell
      private def run_interactive_shell(callback : Proc(Session, String, Nil)) : Nil
        begin
          result = @pty.run(interactive_command) { |chunk| receive_output(chunk, callback) }
          @mutex.synchronize do
            @exit_code = result.status
            unless @stopping
              finished = @output_filter.finished?
              @state = finished ? :exited : :failed
              @error ||= "Interactive shell ended before its exit marker was received" unless finished
            end
          end
        rescue ex
          @mutex.synchronize do
            unless @stopping
              @state = :failed
              @error = ex.message || ex.class.name
            end
          end
        ensure
          cleanup_startup_paths
        end
      end
    end
  
    module Running
      def running? : Bool
        state == :running
      end
    end
  
    module ScreenAccessor
      def screen : Term::VT::Screen
        @mutex.synchronize { @screen.dup }
      end
    end
  
    module ShellQuoter
      private def shell_quote(value : String) : String
        "'" + value.gsub("'", "'\\''") + "'"
      end
      
      private def shell_literal(value : String) : String
        split = value.bytesize // 2
        first = value.byte_slice(0, split) || ""
        second = value.byte_slice(split, value.bytesize - split) || ""
        "#{shell_quote(first)}#{shell_quote(second)}"
      end
    end
  
    module StartSession
      def start(on_output : Proc(Session, String, Nil)? = nil) : self
        current = state
        return self if current == :running
        raise "Cannot start session '#{@name}' from state #{current}" unless current == :created
        @mutex.synchronize { @state = :starting }
        begin
          @pty.start
          @pty.write("stty -echo\n")
          callback = on_output || ->(_session : Session, _chunk : String) { }
          spawn { run_interactive_shell(callback) }
          wait_until_ready
          self
        rescue ex
          @mutex.synchronize do
            @state = :failed
            @error = ex.message || ex.class.name
          end
          @pty.terminate if @pty.started?
          raise ex
        end
      end
    end
  
    module StateAccessor
      def state : Symbol
        @mutex.synchronize { @state }
      end
    end
  
    module StopSession
      def stop : Nil
        should_terminate = @mutex.synchronize do
          case @state
          when :stopped
            false
          when :created
            @state = :stopped
            false
          else
            @stopping = true
            @state = :stopping
            true
          end
        end
        return unless should_terminate
        begin
          @pty.terminate if @pty.started?
        ensure
          @mutex.synchronize { @state = :stopped }
        end
      end
    end
  
    module ValidateName
      private def validate_name : Nil
        unless @name.matches?(/\A[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}\z/)
          raise ArgumentError.new("Invalid session name: #{@name.inspect}")
        end
      end
    end
  
    module WaitUntilReady
      private def wait_until_ready : Nil
        deadline = Time.instant + 10.seconds
        loop do
          current = state
          return if current == :running || (current == :exited && @output_filter.ready?)
          if current == :failed || current == :exited || current == :stopped
            raise "Session '#{@name}' failed to start: #{error || current}"
          end
          raise "Timed out waiting for the interactive shell prompt in '#{@name}'" if Time.instant >= deadline
          sleep 10.milliseconds
        end
      end
    end
  
    module WriteToSession
      def write(data : String) : Nil
        raise "Session '#{@name}' is not running (state: #{state})" unless running?
        @pty.write(data)
      end
    end
  
    module ZShellCommand
      private def zsh_shell_command : String
        home = ENV["HOME"]? || Dir.tempdir
        rc_directory = File.join(home, ".interms-zsh-#{Process.pid}-#{Random.rand(1_i64..Int64::MAX)}")
        Dir.mkdir(rc_directory, 0o700)
        File.write(File.join(rc_directory, ".zshenv"), zsh_startup_env(rc_directory))
        File.write(File.join(rc_directory, ".zshrc"), zsh_startup_rc)
        @startup_paths << rc_directory
        "INTERMS_INITIAL_ZDOTDIR=\"${INTERMS_INITIAL_ZDOTDIR:-${ZDOTDIR:-$HOME}}\"; export INTERMS_INITIAL_ZDOTDIR; ZDOTDIR=#{shell_quote(rc_directory)} #{shell_quote(@shell)} -i"
      end
    end
  
    module ZStartupEnv
      private def zsh_startup_env(rc_directory : String) : String
        "INTERMS_INITIAL_ZDOTDIR=\"${INTERMS_INITIAL_ZDOTDIR:-$HOME}\"; " +
          "ZDOTDIR=\"$INTERMS_INITIAL_ZDOTDIR\"; export ZDOTDIR\n" +
          "if [ -r \"$ZDOTDIR/.zshenv\" ]; then source \"$ZDOTDIR/.zshenv\"; fi\n" +
          "INTERMS_USER_ZDOTDIR=\"${ZDOTDIR:-$INTERMS_INITIAL_ZDOTDIR}\"\n" +
          "export INTERMS_USER_ZDOTDIR\n" +
          "ZDOTDIR=#{shell_quote(rc_directory)}; export ZDOTDIR\n"
      end
    end
  
    module ZStartupRc
      private def zsh_startup_rc : String
        "ZDOTDIR=\"$INTERMS_USER_ZDOTDIR\"; export ZDOTDIR\n" +
          "if [ -r \"$ZDOTDIR/.zshrc\" ]; then source \"$ZDOTDIR/.zshrc\"; fi\n" +
          "PS1=\"%{$INTERMS_PROMPT_MARKER%2G%}\"; export PS1\n"
      end
    end
  
    module ZZSessionMethods
      include ValidateName
      include PtyAccessor
      include StateAccessor
      include Running
      include ExitCodeAccessor
      include ErrorAccessor
      include OutputAccessor
      include ScreenAccessor
      include InitializeScreen
      include StartSession
      include WriteToSession
      include ResizeSession
      include StopSession
      include InteractiveCommandBuilder
      include InteractiveShellCommandBuilder
      include ZShellCommand
      include ZStartupEnv
      include ZStartupRc
      include CleanupStartupPaths
      include ShellQuoter
      include RunInteractiveShell
      include ReceiveOutput
      include WaitUntilReady
    end
  
    getter name : String
    getter shell : String
    getter command : Array(String)?
    @mutex = Sync::Mutex.new
    @state : Symbol = :created
    @exit_code : Int32? = nil
    @error : String? = nil
    @output = IO::Memory.new
    @stopping = false
    @startup_paths = [] of String
    @command : Array(String)? = nil
    @screen : Term::VT::Screen
    
    include ZZSessionMethods
    
    def initialize(@name : String, shell : String | Symbol = :sh,
                    @rows : Int32 = 24, @columns : Int32 = 80,
                    cwd : String? = nil,
                    environment : Hash(String, String) = {} of String => String,
                    command : Array(String)? = nil)
      validate_name
      raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
      if argv = command
        raise ArgumentError.new("Command argv must include an executable") if argv.empty? || argv.first.empty?
        unless shell.to_s == "sh" || shell.to_s == "/bin/sh"
          raise ArgumentError.new("Use either shell or command, not both")
        end
        @command = argv.dup
        @shell = "/bin/sh"
      else
        @shell = shell.to_s
      end
      pty_environment = environment.dup
      pty_environment["PS1"] = "$ "
      @pty = PTY::Session.new(:sh, rows: @rows, columns: @columns, env: pty_environment, cwd: cwd)
      @prompt_marker = "__INTERMS_PROMPT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
      @exit_marker = "__INTERMS_EXIT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
      @output_filter = SentinelFilter.new(@prompt_marker, @exit_marker, command.nil? ? "$ " : "")
      @screen = Term::VT::Screen.new(rows: @rows, cols: @columns)
      initialize_screen
    end
    
    def initialize(@name : String, @pty : PTY::Session, interactive_shell : String | Symbol = :sh)
      validate_name
      @rows, @columns = @pty.rows, @pty.columns
      raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
      @shell = interactive_shell.to_s
      @prompt_marker = "__INTERMS_PROMPT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
      @exit_marker = "__INTERMS_EXIT_#{Process.pid}_#{Random.rand(1_i64..Int64::MAX)}__"
      @output_filter = SentinelFilter.new(@prompt_marker, @exit_marker)
      @screen = Term::VT::Screen.new(rows: @rows, cols: @columns)
      initialize_screen
    end
  end

  class Terminal
    @mutex = Sync::Mutex.new
    @screen : Term::VT::Screen
    @rows : Int32
    @columns : Int32
    @scrollback : Int32
    @reflow : Bool
    
    def initialize(
      @rows : Int32 = 24,
      @columns : Int32 = 80,
      @scrollback : Int32 = 10_000,
      @reflow : Bool = false
    )
      raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
      raise ArgumentError.new("Scrollback cannot be negative") if @scrollback < 0
      @screen = Term::VT::Screen.new(@rows, @columns, @scrollback, reflow: @reflow)
    end
    
    def feed(chunk : String | Bytes) : self
      @mutex.synchronize { @screen.feed(chunk) }
      self
    end
    
    def resize(rows : Int32, columns : Int32) : self
      raise ArgumentError.new("Rows and columns must be positive") if rows <= 0 || columns <= 0
      @mutex.synchronize do
        @screen.resize(rows, columns)
        @rows, @columns = rows, columns
      end
      self
    end
    
    def reset : self
      @mutex.synchronize do
        @screen = Term::VT::Screen.new(@rows, @columns, @scrollback, reflow: @reflow)
      end
      self
    end
    
    def rows : Int32
      @mutex.synchronize { @rows }
    end
    
    def columns : Int32
      @mutex.synchronize { @columns }
    end
    
    def unhandled : Array(String)
      @mutex.synchronize { @screen.unhandled.dup }
    end
    
    def snapshot : Snapshot
      screen = @mutex.synchronize { @screen.dup }
      build_snapshot(screen)
    end
    
    def text : String
      snapshot.text
    end
    
    private def build_snapshot(screen : Term::VT::Screen) : Snapshot
      lines = history_lines(screen)
      cursor = screen.cursor
      pending = [] of Term::VT::Cell
      last_row = last_used_row(screen, cursor[:row])
      last_row.times do |row|
        pending.concat(screen_row(screen, row, cursor))
        next if !screen.alt_screen? && screen.row_wrapped?(row)
        lines << Line.new(pending)
        pending = [] of Term::VT::Cell
      end
      if last_row >= 0 && (row_has_content?(screen, last_row) || cursor[:col] > 0)
        pending.concat(screen_row(screen, last_row, cursor))
      end
      lines << Line.new(pending) unless pending.empty?
      Snapshot.new(lines, screen.rows, screen.cols, cursor, screen.unhandled.dup)
    end
    
    private def history_lines(screen : Term::VT::Screen) : Array(Line)
      return [] of Line if screen.alt_screen?
      screen.scrollback_text.map { |line| Line.from_text(line) }
    end
    
    private def last_used_row(screen : Term::VT::Screen, cursor_row : Int32) : Int32
      last = cursor_row
      screen.rows.times do |row|
        last = row if row_has_content?(screen, row)
      end
      last
    end
    
    private def row_has_content?(screen : Term::VT::Screen, row : Int32) : Bool
      screen.cols.times.any? do |column|
        cell = screen.cell(row, column)
        !cell.blank? || !cell.style.default?
      end
    end
    
    private def screen_row(
      screen : Term::VT::Screen,
      row : Int32,
      cursor : NamedTuple(row: Int32, col: Int32)
    ) : Array(Term::VT::Cell)
      last = screen.cols - 1
      while last >= 0
        cell = screen.cell(row, last)
        break unless cell.blank? && cell.style.default?
        last -= 1
      end
      last = {last, cursor[:col] - 1}.max if row == cursor[:row]
      last = screen.cols - 1 if !screen.alt_screen? && screen.row_wrapped?(row)
      return [] of Term::VT::Cell if last < 0
      Array(Term::VT::Cell).new(last + 1) { |column| screen.cell(row, column) }
    end
    
    struct Line
      @cells : Array(Term::VT::Cell)
    
      def initialize(cells : Array(Term::VT::Cell))
        @cells = cells.dup
      end
    
      def self.from_text(text : String) : self
        cells = [] of Term::VT::Cell
        text.each_char { |char| append_text_cell(cells, char) }
        new(cells)
      end
    
      def cells : Array(Term::VT::Cell)
        @cells.dup
      end
    
      def empty? : Bool
        @cells.empty?
      end
    
      def width : Int32
        @cells.sum { |cell| cell.continuation ? 0 : cell_width(cell) }
      end
    
      def text : String
        String.build do |io|
          @cells.each do |cell|
            next if cell.continuation
            io << cell.char
            io << cell.extras if cell.extras
          end
        end
      end
    
      def render(start_column : Int32 = 0, width : Int32 = Int32::MAX) : String
        return "" if width <= 0
        render_cells(start_column.clamp(0, Int32::MAX), width)
      end
    
      def wrap(max_width : Int32) : Array(Line)
        raise ArgumentError.new("Width must be positive") if max_width <= 0
        rows = [] of Line
        current = [] of Term::VT::Cell
        used = 0
        index = 0
    
        while index < @cells.size
          cell = @cells[index]
          if cell.continuation
            index += 1
            next
          end
    
          width = cell_width(cell)
          if used > 0 && used + width > max_width
            rows << Line.new(current)
            current = [] of Term::VT::Cell
            used = 0
          end
          current << cell
          current << @cells[index + 1] if width == 2 && @cells[index + 1]?.try(&.continuation)
          used += width
          index += width
        end
    
        rows << Line.new(current)
        rows
      end
    
      private def render_cells(start_column : Int32, width : Int32) : String
        column = 0
        written = 0
        current_style = Term::VT::Style::DEFAULT
        String.build do |io|
          @cells.each do |cell|
            next if cell.continuation
            column_width = cell_width(cell)
            if column + column_width <= start_column
              column += column_width
              next
            end
            if column < start_column
              partial = {column + column_width - start_column, width - written}.min
              io << " " * partial
              written += partial
            elsif written + column_width <= width
              if cell.style != current_style
                append_style(io, cell.style, current_style)
                current_style = cell.style
              end
              io << cell.char
              io << cell.extras if cell.extras
              written += column_width
            else
              break
            end
            column += column_width
            break if written >= width
          end
          io << "\e[0m" unless current_style.default?
        end
      end
    
    
      private def append_style(
        io : IO,
        style : Term::VT::Style,
        previous : Term::VT::Style
      ) : Nil
        if style.default?
          io << "\e[0m"
          return
        end
    
        io << "\e[0m" unless previous.default?
        codes = [] of String
        codes << "1" if style.bold
        codes << "2" if style.dim
        codes << "3" if style.italic
        codes << "4" if style.underline
        codes << "5" if style.blink
        codes << "7" if style.inverse
        codes << "8" if style.hidden
        codes << "9" if style.strikethrough
        append_color(codes, style.fg, 38)
        append_color(codes, style.bg, 48)
        io << "\e[" << codes.join(';') << "m" unless codes.empty?
      end
    
      private def append_color(codes : Array(String), color : Term::VT::Color, prefix : Int32) : Nil
        case color.kind
        when Term::VT::Color::Kind::Indexed
          index = color.index.to_i
          if index < 8
            codes << (prefix == 38 ? 30 + index : 40 + index).to_s
          elsif index < 16
            codes << (prefix == 38 ? 90 + index - 8 : 100 + index - 8).to_s
          else
            codes.concat([prefix.to_s, "5", index.to_s])
          end
        when Term::VT::Color::Kind::RGB
          codes.concat([prefix.to_s, "2", color.red.to_s, color.green.to_s, color.blue.to_s])
        end
      end
    
      private def self.append_text_cell(cells : Array(Term::VT::Cell), char : Char) : Nil
        width = Term::VT::Width.of(char)
        if width == 0 && !cells.empty?
          index = cells.size - 1
          index -= 1 if cells[index].continuation
          previous = cells[index]
          cells[index] = Term::VT::Cell.new(
            char: previous.char, style: previous.style, width: previous.width,
            continuation: previous.continuation,
            extras: (previous.extras || "") + char.to_s
          )
        elsif width == 2
          cells << Term::VT::Cell.new(char: char, width: 2_i8)
          cells << Term::VT::Cell.new(continuation: true)
        else
          cells << Term::VT::Cell.new(char: char, width: width.to_i8)
        end
      end
    
      private def cell_width(cell : Term::VT::Cell) : Int32
        width = cell.width.to_i
        width > 0 ? width : 1
      end
    end
    
    struct Snapshot
      @lines : Array(Line)
      getter rows : Int32
      getter columns : Int32
      getter cursor : NamedTuple(row: Int32, col: Int32)
      getter unhandled : Array(String)
    
      def initialize(lines : Array(Line), @rows : Int32, @columns : Int32,
                     @cursor : NamedTuple(row: Int32, col: Int32), unhandled : Array(String))
        @lines = lines.dup
        @unhandled = unhandled.dup
      end
    
      def lines : Array(Line)
        @lines.dup
      end
    
      def text : String
        @lines.map(&.text).join("\n")
      end
    end
  end

  class TerminalMode
    @saved_state : String? = nil
    
    def enter : Nil
      raise "interms needs a TTY on both stdin and stdout" unless STDIN.tty? && STDOUT.tty?
    
      # Process.run closes child stdin by default. stty reads terminal settings
      # from stdin, so explicitly inherit the caller's terminal descriptor.
      state = IO::Memory.new
      status = Process.run(
        "stty",
        ["-g"],
        input: Process::Redirect::Inherit,
        output: state,
        error: STDERR
      )
      raise "Could not read terminal settings with stty -g" unless status.success?
      @saved_state = state.to_s.strip
    
      status = Process.run(
        "stty",
        ["raw", "-echo", "min", "1", "time", "0"],
        input: Process::Redirect::Inherit,
        error: STDERR
      )
      raise "Could not enable raw terminal mode" unless status.success?
    end
    
    def restore : Nil
      if state = @saved_state
        Process.run("stty", [state], input: Process::Redirect::Inherit, error: STDERR)
        @saved_state = nil
      end
    rescue
      nil
    end
    
    def self.dimensions : Tuple(Int32, Int32)
      output = IO::Memory.new
      status = Process.run(
        "stty",
        ["size"],
        input: Process::Redirect::Inherit,
        output: output,
        error: IO::Memory.new
      )
      if status.success?
        values = output.to_s.split
        if values.size == 2
          rows = values[0].to_i?
          columns = values[1].to_i?
          return {rows, columns} if rows && columns && rows > 0 && columns > 0
        end
      end
      {24, 80}
    rescue
      {24, 80}
    end
  end

  class TerminalWriter
    def initialize(@io : IO = STDOUT)
    end
    
    def write_line(line : String = "") : Nil
      @io.print(line)
      @io.print("\r\n")
    end
  end
end