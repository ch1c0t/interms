# Scen execution report

**Status:** FAILED

- Run ID: 20261209-193701-17265
- Started: 2026-12-09T19:37:01Z UTC
- Finished: 2026-12-09T19:37:26Z
- Duration: 25.53s

## Summary

| Unit | Total | Passed | Failed | Errors | Pending | Skipped | Timed out | Interrupted |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Files | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| Scenarios | 3 | 0 | 3 | 0 | 0 | 0 | 0 | 0 |
| Steps | 18 | 2 | 3 | 0 | 0 | 13 | 0 | 0 |

## Scenario files

| File | Result | Duration | Scenarios | Exit status | Log |
|---|---|---:|---:|---:|---|
| scen/interms.scen.rb | **FAILED** | 25.50s | 3 | 1 | [log](logs/001-interms.log) |

## Scenarios

| Scenario | Result | Duration | Steps | File |
|---|---|---:|---:|---|
| Interms interactive acceptance starts, switches, resizes, and closes shell sessions | **FAILED** | 7.50s | 10 | scen/interms.scen.rb |
| Interms interactive acceptance runs a terminal program as the initial session | **FAILED** | 5.98s | 4 | scen/interms.scen.rb |
| Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell | **FAILED** | 11.80s | 4 | scen/interms.scen.rb |

## Step details

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

| Step | Result | Duration | Source |
|---|---|---:|---|
| start the actual Interms CLI in a pseudo-terminal | **PASSED** | 0.66s | scen/interms.scen.rb:14 |
| execute a command in the initial shell | **FAILED** | 5.22s | scen/interms.scen.rb:20 |
| create a second shell with Ctrl+Space then c | **SKIPPED** | 0.00s | scen/interms.scen.rb:25 |
| open the session list and verify aligned rows | **SKIPPED** | 0.00s | scen/interms.scen.rb:31 |
| open and close the help screen | **SKIPPED** | 0.00s | scen/interms.scen.rb:43 |
| switch to the previous shell and verify output is retained | **SKIPPED** | 0.00s | scen/interms.scen.rb:50 |
| switch to the next shell and verify output is retained | **SKIPPED** | 0.00s | scen/interms.scen.rb:56 |
| propagate a terminal resize to the active shell PTY | **SKIPPED** | 0.00s | scen/interms.scen.rb:61 |
| close the active shell and return to the first session | **SKIPPED** | 0.00s | scen/interms.scen.rb:67 |
| quit Interms and wait for its PTY process to exit | **SKIPPED** | 0.00s | scen/interms.scen.rb:77 |

### Interms interactive acceptance runs a terminal program as the initial session

| Step | Result | Duration | Source |
|---|---|---:|---|
| start an argv-based TUI process | **FAILED** | 5.16s | scen/interms.scen.rb:83 |
| forward keyboard input and observe the program exit | **SKIPPED** | 0.00s | scen/interms.scen.rb:93 |
| create a shell after the terminal program exits | **SKIPPED** | 0.00s | scen/interms.scen.rb:98 |
| quit Interms after the program session has exited | **SKIPPED** | 0.00s | scen/interms.scen.rb:104 |

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

| Step | Result | Duration | Source |
|---|---|---:|---|
| prepare an isolated XDG-style Zsh configuration | **PASSED** | 0.02s | scen/interms.scen.rb:111 |
| start Interms with Zsh and inspect its ZLE binding | **FAILED** | 10.16s | scen/interms.scen.rb:137 |
| create a second Zsh shell and invoke the same binding | **SKIPPED** | 0.00s | scen/interms.scen.rb:163 |
| quit the Zsh sessions | **SKIPPED** | 0.00s | scen/interms.scen.rb:169 |


## Failures

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

- Status: **FAILED**
- Duration: 7.50s
- Source: scen/interms.scen.rb:13
- Failed step: execute a command in the initial shell
- Failure kind: expectation_timeout
- Exception: Scen::TUI::ExpectationError
> Expected terminal interms to show "INTERMS_FIRST_SESSION".
> Terminal artifacts: sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.raw.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.ansi.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/alternate-screen.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/alternate-screen.ansi.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/scrollback.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/scrollback.ansi.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/pane.json, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/processes.txt, sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/metadata.json
- Caused by: Timeout::Error
> condition was not met

**Terminal expectation:** visible (5.00s)

**Expected:**
```text
INTERMS_FIRST_SESSION
```

**Actual screen:**
```text
<empty>
```
- Step source: scen/interms.scen.rb:20
- Artifact: [screen](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.txt)
- Artifact: [screen raw](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.raw.txt)
- Artifact: [screen ansi](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/screen.ansi.txt)
- Artifact: [alternate screen](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/alternate-screen.txt)
- Artifact: [alternate screen ansi](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/alternate-screen.ansi.txt)
- Artifact: [scrollback](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/scrollback.txt)
- Artifact: [scrollback ansi](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/scrollback.ansi.txt)
- Artifact: [pane](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/pane.json)
- Artifact: [processes](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/processes.txt)
- Artifact: [metadata](artifacts/001-interms/sessions/n.rb-13-starts--switches--resizes--and-closes-shell-sessions-interms/metadata.json)

**TUI activity:**
- +0.03s: started interms (./bin/interms, argv)
- +1.47s: typed 32 characters in interms
- +1.47s: pressed Enter in interms
- +1.47s: waiting for visible: "INTERMS_FIRST_SESSION"
- +6.68s: expectation timed out after 5.00s
- Full log: [logs/001-interms.log](logs/001-interms.log)

### Interms interactive acceptance runs a terminal program as the initial session

- Status: **FAILED**
- Duration: 5.98s
- Source: scen/interms.scen.rb:82
- Failed step: start an argv-based TUI process
- Failure kind: expectation_timeout
- Exception: Scen::TUI::ExpectationError
> Expected terminal interms-program to show "INTERMS_TUI_READY".
> Terminal artifacts: sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.raw.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/pane.json, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json
- Caused by: Timeout::Error
> condition was not met

**Terminal expectation:** visible (5.00s)

**Expected:**
```text
INTERMS_TUI_READY
```

**Actual screen:**
```text
<empty>
```
- Step source: scen/interms.scen.rb:83
- Artifact: [screen](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.txt)
- Artifact: [screen raw](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.raw.txt)
- Artifact: [screen ansi](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.ansi.txt)
- Artifact: [alternate screen](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.txt)
- Artifact: [alternate screen ansi](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.ansi.txt)
- Artifact: [scrollback](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.txt)
- Artifact: [scrollback ansi](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.ansi.txt)
- Artifact: [pane](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/pane.json)
- Artifact: [processes](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.txt)
- Artifact: [metadata](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json)

**TUI activity:**
- +0.02s: started interms-program (./bin/interms, argv)
- +0.02s: waiting for visible: "INTERMS_TUI_READY"
- +5.16s: expectation timed out after 5.00s
- Full log: [logs/001-interms.log](logs/001-interms.log)

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

- Status: **FAILED**
- Duration: 11.80s
- Source: scen/interms.scen.rb:110
- Failed step: start Interms with Zsh and inspect its ZLE binding
- Exception: RuntimeError
> Expected terminal interms-zsh to show "$ ".
> Terminal artifacts: sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.raw.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/pane.json, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/metadata.json
> Interms stderr:
> 
> compaudit:
- Caused by: Scen::TUI::ExpectationError
> Expected terminal interms-zsh to show "$ ".
> Terminal artifacts: sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.raw.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/pane.json, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/metadata.json
- Caused by: Timeout::Error
> condition was not met
- Step source: scen/interms.scen.rb:137

**TUI activity:**
- +0.84s: started interms-zsh (/bin/sh, argv)
- +0.84s: waiting for visible: "$ "
- +10.98s: expectation timed out after 10.00s
- Full log: [logs/001-interms.log](logs/001-interms.log)


## Machine-readable results

- JSON: [report.json](report.json)
- JUnit: [junit.xml](junit.xml)
- Event stream: [events.jsonl](events.jsonl)
