# Scen execution report

**Status:** FAILED

- Run ID: 20261210-134122-5021
- Started: 2026-12-10T13:41:22Z UTC
- Finished: 2026-12-10T13:41:43Z
- Duration: 21.01s

## Summary

| Unit | Total | Passed | Failed | Errors | Pending | Skipped | Timed out | Interrupted |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Files | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| Scenarios | 3 | 2 | 1 | 0 | 0 | 0 | 0 | 0 |
| Steps | 18 | 14 | 1 | 0 | 0 | 3 | 0 | 0 |

## Scenario files

| File | Result | Duration | Scenarios | Exit status | Log |
|---|---|---:|---:|---:|---|
| scen/interms.scen.rb | **FAILED** | 20.98s | 3 | 1 | [log](logs/001-interms.log) |

## Scenarios

| Scenario | Result | Duration | Steps | File |
|---|---|---:|---:|---|
| Interms interactive acceptance starts, switches, resizes, and closes shell sessions | **PASSED** | 9.66s | 10 | scen/interms.scen.rb |
| Interms interactive acceptance runs a terminal program as the initial session | **FAILED** | 6.03s | 4 | scen/interms.scen.rb |
| Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell | **PASSED** | 4.94s | 4 | scen/interms.scen.rb |

## Step details

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

| Step | Result | Duration | Source |
|---|---|---:|---|
| start the actual Interms CLI in a pseudo-terminal | **PASSED** | 0.34s | scen/interms.scen.rb:14 |
| execute a command in the initial shell | **PASSED** | 0.12s | scen/interms.scen.rb:20 |
| create a second shell with Ctrl+Space then c | **PASSED** | 0.33s | scen/interms.scen.rb:25 |
| open the session list and verify aligned rows | **PASSED** | 0.04s | scen/interms.scen.rb:31 |
| open and close the help screen | **PASSED** | 0.02s | scen/interms.scen.rb:43 |
| switch to the previous shell and verify output is retained | **PASSED** | 0.12s | scen/interms.scen.rb:50 |
| switch to the next shell and verify output is retained | **PASSED** | 0.12s | scen/interms.scen.rb:56 |
| propagate a terminal resize to the active shell PTY | **PASSED** | 0.13s | scen/interms.scen.rb:61 |
| close the active shell and return to the first session | **PASSED** | 0.25s | scen/interms.scen.rb:67 |
| quit Interms and wait for its PTY process to exit | **PASSED** | 0.12s | scen/interms.scen.rb:77 |

### Interms interactive acceptance runs a terminal program as the initial session

| Step | Result | Duration | Source |
|---|---|---:|---|
| start an argv-based TUI process | **FAILED** | 5.21s | scen/interms.scen.rb:83 |
| forward keyboard input and observe the program exit | **SKIPPED** | 0.00s | scen/interms.scen.rb:93 |
| create a shell after the terminal program exits | **SKIPPED** | 0.00s | scen/interms.scen.rb:98 |
| quit Interms after the program session has exited | **SKIPPED** | 0.00s | scen/interms.scen.rb:104 |

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

| Step | Result | Duration | Source |
|---|---|---:|---|
| prepare an isolated XDG-style Zsh configuration | **PASSED** | 0.04s | scen/interms.scen.rb:111 |
| start Interms with Zsh and inspect its ZLE binding | **PASSED** | 1.52s | scen/interms.scen.rb:137 |
| create a second Zsh shell and invoke the same binding | **PASSED** | 0.02s | scen/interms.scen.rb:163 |
| quit the Zsh sessions | **PASSED** | 0.12s | scen/interms.scen.rb:169 |


## Failures

### Interms interactive acceptance runs a terminal program as the initial session

- Status: **FAILED**
- Duration: 6.03s
- Source: scen/interms.scen.rb:82
- Failed step: start an argv-based TUI process
- Failure kind: expectation_timeout
- Exception: Scen::TUI::ExpectationError
> Expected terminal interms-program to show "INTERMS_TUI_READY".
> Terminal artifacts: sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.raw.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/alternate-screen.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.ansi.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.json, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/tty-state.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/pane.json, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json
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
- Artifact: [processes](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.json)
- Artifact: [processes](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/processes.txt)
- Artifact: [tty state](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/tty-state.txt)
- Artifact: [pane](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/pane.json)
- Artifact: [metadata](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json)

**TUI activity:**
- +0.02s: started interms-program (./bin/interms, argv)
- +0.02s: waiting for visible: "INTERMS_TUI_READY"
- +5.21s: expectation timed out after 5.00s
- Full log: [logs/001-interms.log](logs/001-interms.log)


## Machine-readable results

- JSON: [report.json](report.json)
- JUnit: [junit.xml](junit.xml)
- Event stream: [events.jsonl](events.jsonl)
