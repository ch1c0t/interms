# Scen execution report

**Status:** PASSED

- Run ID: 20261210-222633-13616
- Started: 2026-12-10T22:26:33Z UTC
- Finished: 2026-12-10T22:26:51Z
- Duration: 18.11s

## Summary

| Unit | Total | Passed | Failed | Errors | Pending | Skipped | Timed out | Interrupted |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Files | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| Scenarios | 3 | 3 | 0 | 0 | 0 | 0 | 0 | 0 |
| Steps | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |

## Scenario files

| File | Result | Duration | Scenarios | Exit status | Log |
|---|---|---:|---:|---:|---|
| scen/interms.scen.rb | **PASSED** | 18.10s | 3 | 0 | [log](logs/001-interms.log) |

## Scenarios

| Scenario | Result | Duration | Steps | File |
|---|---|---:|---:|---|
| Interms interactive acceptance starts, switches, resizes, and closes shell sessions | **PASSED** | 9.87s | 10 | scen/interms.scen.rb |
| Interms interactive acceptance runs a terminal program as the initial session | **PASSED** | 3.74s | 4 | scen/interms.scen.rb |
| Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell | **PASSED** | 4.29s | 4 | scen/interms.scen.rb |

## Step details

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

| Step | Result | Duration | Source |
|---|---|---:|---|
| start the actual Interms CLI in a pseudo-terminal | **PASSED** | 0.34s | scen/interms.scen.rb:14 |
| execute a command in the initial shell | **PASSED** | 0.12s | scen/interms.scen.rb:20 |
| create a second shell with Ctrl+Space then c | **PASSED** | 0.33s | scen/interms.scen.rb:25 |
| open the session list and verify aligned rows | **PASSED** | 0.14s | scen/interms.scen.rb:31 |
| open and close the help screen | **PASSED** | 0.13s | scen/interms.scen.rb:43 |
| switch to the previous shell and verify output is retained | **PASSED** | 0.12s | scen/interms.scen.rb:50 |
| switch to the next shell and verify output is retained | **PASSED** | 0.12s | scen/interms.scen.rb:56 |
| propagate a terminal resize to the active shell PTY | **PASSED** | 0.13s | scen/interms.scen.rb:61 |
| close the active shell and return to the first session | **PASSED** | 0.25s | scen/interms.scen.rb:67 |
| quit Interms and wait for its PTY process to exit | **PASSED** | 0.12s | scen/interms.scen.rb:77 |

### Interms interactive acceptance runs a terminal program as the initial session

| Step | Result | Duration | Source |
|---|---|---:|---|
| start an argv-based TUI process | **PASSED** | 0.13s | scen/interms.scen.rb:83 |
| forward keyboard input and observe the program exit | **PASSED** | 0.12s | scen/interms.scen.rb:93 |
| create a shell after the terminal program exits | **PASSED** | 0.12s | scen/interms.scen.rb:98 |
| quit Interms after the program session has exited | **PASSED** | 0.12s | scen/interms.scen.rb:104 |

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

| Step | Result | Duration | Source |
|---|---|---:|---|
| prepare an isolated XDG-style Zsh configuration | **PASSED** | 0.02s | scen/interms.scen.rb:111 |
| start Interms with Zsh and inspect its ZLE binding | **PASSED** | 0.90s | scen/interms.scen.rb:139 |
| create a second Zsh shell and invoke the same binding | **PASSED** | 0.02s | scen/interms.scen.rb:165 |
| quit the Zsh sessions | **PASSED** | 0.12s | scen/interms.scen.rb:171 |


## Machine-readable results

- JSON: [report.json](report.json)
- JUnit: [junit.xml](junit.xml)
- Event stream: [events.jsonl](events.jsonl)
