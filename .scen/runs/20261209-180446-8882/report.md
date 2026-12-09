# Scen execution report

**Status:** FAILED

- Run ID: 20261209-180446-8882
- Started: 2026-12-09T18:04:46Z UTC
- Finished: 2026-12-09T18:05:14Z
- Duration: 27.59s

## Summary

| Unit | Total | Passed | Failed | Errors | Pending | Skipped | Timed out | Interrupted |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Files | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| Scenarios | 3 | 1 | 2 | 0 | 0 | 0 | 0 | 0 |
| Steps | 18 | 11 | 2 | 0 | 0 | 5 | 0 | 0 |

## Scenario files

| File | Result | Duration | Scenarios | Exit status | Log |
|---|---|---:|---:|---:|---|
| scen/interms.scen.rb | **FAILED** | 27.58s | 3 | 1 | [log](logs/001-interms.log) |

## Scenarios

| Scenario | Result | Duration | Steps | File |
|---|---|---:|---:|---|
| Interms interactive acceptance starts, switches, resizes, and closes shell sessions | **PASSED** | 9.58s | 10 | scen/interms.scen.rb |
| Interms interactive acceptance runs a terminal program as the initial session | **FAILED** | 5.95s | 4 | scen/interms.scen.rb |
| Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell | **FAILED** | 11.69s | 4 | scen/interms.scen.rb |

## Step details

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

| Step | Result | Duration | Source |
|---|---|---:|---|
| start the actual Interms CLI in a pseudo-terminal | **PASSED** | 0.34s | /home/om/sources/crystal/interms/scen/interms.scen.rb:14 |
| execute a command in the initial shell | **PASSED** | 0.12s | /home/om/sources/crystal/interms/scen/interms.scen.rb:20 |
| create a second shell with Ctrl+Space then c | **PASSED** | 0.33s | /home/om/sources/crystal/interms/scen/interms.scen.rb:25 |
| open the session list and verify aligned rows | **PASSED** | 0.15s | /home/om/sources/crystal/interms/scen/interms.scen.rb:31 |
| open and close the help screen | **PASSED** | 0.03s | /home/om/sources/crystal/interms/scen/interms.scen.rb:43 |
| switch to the previous shell and verify output is retained | **PASSED** | 0.02s | /home/om/sources/crystal/interms/scen/interms.scen.rb:50 |
| switch to the next shell and verify output is retained | **PASSED** | 0.02s | /home/om/sources/crystal/interms/scen/interms.scen.rb:56 |
| propagate a terminal resize to the active shell PTY | **PASSED** | 0.13s | /home/om/sources/crystal/interms/scen/interms.scen.rb:61 |
| close the active shell and return to the first session | **PASSED** | 0.25s | /home/om/sources/crystal/interms/scen/interms.scen.rb:67 |
| quit Interms and wait for its PTY process to exit | **PASSED** | 0.12s | /home/om/sources/crystal/interms/scen/interms.scen.rb:77 |

### Interms interactive acceptance runs a terminal program as the initial session

| Step | Result | Duration | Source |
|---|---|---:|---|
| start an argv-based TUI process | **FAILED** | 5.13s | /home/om/sources/crystal/interms/scen/interms.scen.rb:83 |
| forward keyboard input and observe the program exit | **SKIPPED** | 0.00s | /home/om/sources/crystal/interms/scen/interms.scen.rb:93 |
| create a shell after the terminal program exits | **SKIPPED** | 0.00s | /home/om/sources/crystal/interms/scen/interms.scen.rb:98 |
| quit Interms after the program session has exited | **SKIPPED** | 0.00s | /home/om/sources/crystal/interms/scen/interms.scen.rb:104 |

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

| Step | Result | Duration | Source |
|---|---|---:|---|
| prepare an isolated XDG-style Zsh configuration | **PASSED** | 0.02s | /home/om/sources/crystal/interms/scen/interms.scen.rb:111 |
| start Interms with Zsh and inspect its ZLE binding | **FAILED** | 10.05s | /home/om/sources/crystal/interms/scen/interms.scen.rb:137 |
| create a second Zsh shell and invoke the same binding | **SKIPPED** | 0.00s | /home/om/sources/crystal/interms/scen/interms.scen.rb:163 |
| quit the Zsh sessions | **SKIPPED** | 0.00s | /home/om/sources/crystal/interms/scen/interms.scen.rb:169 |


## Failures

### Interms interactive acceptance runs a terminal program as the initial session

- Status: **FAILED**
- Duration: 5.95s
- Source: scen/interms.scen.rb:82
- Failed step: start an argv-based TUI process
- Exception: Scen::TUI::ExpectationError

> Expected terminal interms-program to show "INTERMS_TUI_READY".
> Terminal artifacts: sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.raw.txt, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json, sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.txt
- Step source: /home/om/sources/crystal/interms/scen/interms.scen.rb:83
- Artifact: [screen](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.txt)
- Artifact: [screen raw](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/screen.raw.txt)
- Artifact: [metadata json](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/metadata.json)
- Artifact: [scrollback](artifacts/001-interms/sessions/ms.scen.rb-82-runs-a-terminal-program-as-the-initial-session-interms-program/scrollback.txt)
- Full log: [logs/001-interms.log](logs/001-interms.log)

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

- Status: **FAILED**
- Duration: 11.69s
- Source: scen/interms.scen.rb:110
- Failed step: start Interms with Zsh and inspect its ZLE binding
- Exception: RuntimeError

> Expected terminal interms-zsh to show "$ ".
> Terminal artifacts: sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.raw.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/metadata.json, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.txt
> Interms stderr:
> 
> compaudit:
- Step source: /home/om/sources/crystal/interms/scen/interms.scen.rb:137
- Full log: [logs/001-interms.log](logs/001-interms.log)


## Machine-readable results

- JSON: [report.json](report.json)
- JUnit: [junit.xml](junit.xml)
- Event stream: [events.jsonl](events.jsonl)
