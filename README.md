# interms

A terminal session manager for Crystal. It runs multiple interactive shells
through independent `PTY::Session` instances and lets you switch between them
with keyboard shortcuts.

The same `Interms::Manager` API can be embedded in another Crystal
application, or used through the standalone `interms` executable. The
frontend works in a normal terminal, an SSH terminal, or a Tmux pane.

## Build

~~~sh
bundle install
shards install
bundle exec rake
~~~

## Run

~~~sh
./bin/interms
./bin/interms --shell bash --name builder --cwd /mnt/shared
./bin/interms --name monitor -- htop
~~~

By default, the CLI starts the shell named by `$SHELL`, falling back to
`/bin/sh` when it is unset or empty. `--shell` overrides that choice. Pass
`-- PROGRAM [ARG...]` to start a terminal program instead, for example
`interms --name monitor -- htop`. Arguments after `--` are passed individually,
not interpreted as shell syntax. Shells created with `Ctrl+Space, c` use the
active session's shell.

Press **Ctrl+Space** to open the session command menu:

| Key | Action |
| --- | --- |
| Ctrl+Space, l | List sessions and select one with 1–9 |
| Ctrl+Space, 1–9 | Switch directly to a session |
| Ctrl+Space, n | Select the next session |
| Ctrl+Space, p | Select the previous session |
| Ctrl+Space, c | Create a new shell session |
| Ctrl+Space, x | Close the active session |
| Ctrl+Space, q | Exit interms |

Ordinary keys are forwarded to the active PTY session. Sessions that are not
visible continue running. Each session maintains an independent virtual
terminal screen; selecting a session redraws its current cells, cursor, style,
and terminal modes rather than replaying its entire output transcript.

## Library

Add the shard to `shard.yml`:

~~~yaml
dependencies:
  interms:
    github: ch1c0t/interms
    branch: main
~~~

Then use the session manager:

~~~crystal
require "interms"

manager = Interms::Manager.new(rows: 40, columns: 120)

manager.add("shell", shell: :bash, cwd: Dir.current)
manager.add("builder", shell: :bash, cwd: "/mnt/shared/grml-live-build")
manager.add("monitor", command: ["htop"])
manager.add("editor", command: ["nvim", "/etc/hosts"])

manager.on_output do |session, chunk|
  # Receive sanitized display output from any session.
end

manager.start
manager.select("builder")
manager.write("pwd\n")
manager.next_session
manager.stop
~~~

The lower-level `Interms::Session` abstraction also supports applications
that need to manage a PTY session directly. The public `Session#screen`
accessor returns an independent copy of the current `Term::VT::Screen`.

### Headless terminal model

Applications that only need to interpret terminal output can use the
headless entry point without requiring the session manager or opening a PTY:

~~~crystal
require "interms/terminal"

terminal = IntermsTerminal::Terminal.new(
  rows: 24,
  columns: 80,
  scrollback: 10_000
)
terminal.feed(output_chunk)

snapshot = terminal.snapshot
snapshot.lines.each do |line|
  puts line.render(0, 80)
end
~~~

`feed` accepts strings or byte slices and retains parser state between chunks.
The terminal interprets cursor movement, carriage returns, line erasure, SGR
styles, and the VT controls supported by `term-vt`. `snapshot` provides copied
styled cells, display widths, cursor position, and unsupported-sequence
diagnostics. Each line can be clipped by display column and rendered as safe
SGR text for embedding in another TUI; child cursor, erase, and OSC sequences
are never copied to the host terminal. `resize` changes the emulated producer
geometry, while `reset` clears the model but retains its configuration.

Scrollback rows are exposed as plain text by the current `term-vt` API, so
their cell styles are not retained in snapshots; visible-screen rows preserve
their full cell styles. Grapheme clusters such as ZWJ emoji remain subject to
the documented `term-vt` limitation.


### Composing independent terminal views

A TUI can be composed from separate foreground executables. Each executable
owns its own data source, state, and rendering; Interms owns the PTY lifecycle,
terminal screen, input routing, resizing, and navigation between them.

```crystal
require "interms"

manager = Interms::Manager.new(rows: 40, columns: 120)
manager.add("transcript", command: ["my-app.output.transcript"])
manager.add("list", command: ["my-app.output.list"])
manager.add("help", command: ["my-app.output.help"], start: :on_select)

Interms::Frontend.new(manager).run
```

By default, registered views start together and continue running in the
background while another view is selected. This is useful when each view
maintains its own subscription to a live event source. Use
`start: :on_select` for views that should start only when first selected.
A view started on selection remains alive when it is no longer active, so its
screen and application state are retained.

The frontend switches views with **Ctrl+Space**, followed by **n** or **p** for
the next or previous view, or **1–9** to select a view directly. The session
list is available with **Ctrl+Space, l**. Applications keep their own
application-specific key bindings inside each view process.

## Acceptance tests

The end-to-end scenario uses [scen](https://github.com/ch1c0t/scen) from its
`main` branch to drive the real `interms` executable inside an isolated Tmux
pseudo-terminal. Ruby 3.4 or newer and Tmux are required; the Zsh binding
scenario also requires Zsh.

Run the scenario after building Interms:

~~~sh
bundle install
shards install
bundle exec rake
bundle exec rake acceptance
~~~

To watch the TUI while the scenario runs:

~~~sh
bundle exec scen --show --step-delay 0.8
~~~

The scenarios cover shell input/output, shell selection and inherited ZLE
bindings, creating and listing sessions, switching between sessions,
retaining inactive-session output, propagating a terminal resize to the
active PTY, closing a session, and clean shutdown. Their source is
`scen/interms.scen.rb`. CI runs these scenarios alongside the Crystal specs.

## Current rendering model and limitations

Each session owns an independent `Term::VT::Screen`, fed from its PTY stream
after Interms control markers are filtered. The frontend compares each new
screen with the last frame shown, updating only changed cells and cursor state.
Full redraws are reserved for session switches and resizes. Screen updates use
synchronized-update sequences where supported. It also mirrors the active
screen's mouse, focus-reporting and bracketed-paste modes to the outer terminal.
Cursor position queries (`CSI 6 n`) are answered back through the session PTY.
Alternate-screen buffers are maintained independently, so switching sessions
restores the selected application's current screen rather than replaying its
output history.

The screen model is provided by [term-vt](https://github.com/crystal-term/vt).
It implements a documented VT/ANSI subset, not every xterm extension or every
terminal protocol. Applications relying on unsupported sequences (for example,
left/right margins, rectangle operations or advanced locator modes) may still
need additional emulator support. The raw output transcript remains available
through `Session#output` for diagnostics.

The output transcript is currently retained in memory for the lifetime of
each session. Long-running sessions with large output can therefore consume
substantial memory.

## Design

- `Interms::Manager` owns a registry of named `Interms::Session` objects.
- Each `Interms::Session` owns one `PTY::Session` and runs either an interactive
  child shell or an argv-based foreground program. Input is written to that
  PTY, and output is captured through the PTY session's streaming callback and
  parsed into its own `Term::VT::Screen`.
- `Interms::Frontend` owns the outer terminal's raw mode, hotkeys, display,
  and resize detection. It does not own the sessions.
- The headless `IntermsTerminal::Terminal` model can be used without creating
  an `Interms::Session` or starting the frontend.
