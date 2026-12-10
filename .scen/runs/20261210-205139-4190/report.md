# Scen execution report

**Status:** FAILED

- Run ID: 20261210-205139-4190
- Started: 2026-12-10T20:51:39Z UTC
- Finished: 2026-12-10T20:51:47Z
- Duration: 8.55s

## Summary

| Unit | Total | Passed | Failed | Errors | Pending | Skipped | Timed out | Interrupted |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Files | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| Scenarios | 3 | 2 | 1 | 0 | 0 | 0 | 0 | 0 |
| Steps | 18 | 15 | 1 | 0 | 0 | 2 | 0 | 0 |

## Scenario files

| File | Result | Duration | Scenarios | Exit status | Log |
|---|---|---:|---:|---:|---|
| scen/interms.scen.rb | **FAILED** | 8.53s | 3 | 1 | [log](logs/001-interms.log) |

## Scenarios

| Scenario | Result | Duration | Steps | File |
|---|---|---:|---:|---|
| Interms interactive acceptance starts, switches, resizes, and closes shell sessions | **PASSED** | 1.29s | 10 | scen/interms.scen.rb |
| Interms interactive acceptance runs a terminal program as the initial session | **PASSED** | 0.38s | 4 | scen/interms.scen.rb |
| Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell | **FAILED** | 6.48s | 4 | scen/interms.scen.rb |

## Step details

### Interms interactive acceptance starts, switches, resizes, and closes shell sessions

| Step | Result | Duration | Source |
|---|---|---:|---|
| start the actual Interms CLI in a pseudo-terminal | **PASSED** | 0.34s | scen/interms.scen.rb:14 |
| execute a command in the initial shell | **PASSED** | 0.11s | scen/interms.scen.rb:20 |
| create a second shell with Ctrl+Space then c | **PASSED** | 0.32s | scen/interms.scen.rb:25 |
| open the session list and verify aligned rows | **PASSED** | 0.02s | scen/interms.scen.rb:31 |
| open and close the help screen | **PASSED** | 0.02s | scen/interms.scen.rb:43 |
| switch to the previous shell and verify output is retained | **PASSED** | 0.01s | scen/interms.scen.rb:50 |
| switch to the next shell and verify output is retained | **PASSED** | 0.01s | scen/interms.scen.rb:56 |
| propagate a terminal resize to the active shell PTY | **PASSED** | 0.11s | scen/interms.scen.rb:61 |
| close the active shell and return to the first session | **PASSED** | 0.23s | scen/interms.scen.rb:67 |
| quit Interms and wait for its PTY process to exit | **PASSED** | 0.11s | scen/interms.scen.rb:77 |

### Interms interactive acceptance runs a terminal program as the initial session

| Step | Result | Duration | Source |
|---|---|---:|---|
| start an argv-based TUI process | **PASSED** | 0.13s | scen/interms.scen.rb:83 |
| forward keyboard input and observe the program exit | **PASSED** | 0.02s | scen/interms.scen.rb:93 |
| create a shell after the terminal program exits | **PASSED** | 0.12s | scen/interms.scen.rb:98 |
| quit Interms after the program session has exited | **PASSED** | 0.11s | scen/interms.scen.rb:104 |

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

| Step | Result | Duration | Source |
|---|---|---:|---|
| prepare an isolated XDG-style Zsh configuration | **PASSED** | 0.02s | scen/interms.scen.rb:111 |
| start Interms with Zsh and inspect its ZLE binding | **FAILED** | 6.45s | scen/interms.scen.rb:137 |
| create a second Zsh shell and invoke the same binding | **SKIPPED** | 0.00s | scen/interms.scen.rb:163 |
| quit the Zsh sessions | **SKIPPED** | 0.00s | scen/interms.scen.rb:169 |


## Failures

### Interms interactive acceptance forwards Alt+M to Zsh ZLE in every new shell

- Status: **FAILED**
- Duration: 6.48s
- Source: scen/interms.scen.rb:110
- Failed step: start Interms with Zsh and inspect its ZLE binding
- Failure kind: expectation_timeout
- Exception: Scen::TUI::ExpectationError
> Expected terminal interms-zsh to show "interms_test_widget".
> Terminal artifacts: sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.raw.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.ansi.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.json, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/tty-state.txt, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/pane.json, sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/metadata.json
- Caused by: Timeout::Error
> condition was not met

**Terminal expectation:** visible (5.00s)

**Expected:**
```text
INTERMS_ZSH_VERSION=
INTERMS_USER_ZDOTDIR=/tmp/interms-zsh-home20261210-4192-vj79x8/.config/zsh
interms_test_widget
```

**Actual screen:**
```text
$ printf 'INTERMS_ZSH_VERSION=%s\nINTERMS_USER_ZDOTDIR=%s\n' "$ZSH_VERSION" "$INTERMS_USER_ZDOTDIR";
 bindkey -M emacs '\em'                                                                             
INTERMS_ZSH_VERSION=5.9                                                                             
INTERMS_USER_ZDOTDIR=/tmp/interms-zsh-home20261210-4192-vj79x8/.config/zsh                          
"^[m" undefined-key                                                                                 
$                                                                                                   
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    
                                                                                                    

```
- Step source: scen/interms.scen.rb:137
- Artifact: [screen](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.txt)
- Artifact: [screen raw](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.raw.txt)
- Artifact: [screen ansi](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/screen.ansi.txt)
- Artifact: [alternate screen](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.txt)
- Artifact: [alternate screen ansi](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/alternate-screen.ansi.txt)
- Artifact: [scrollback](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.txt)
- Artifact: [scrollback ansi](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/scrollback.ansi.txt)
- Artifact: [processes](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.json)
- Artifact: [processes](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/processes.txt)
- Artifact: [tty state](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/tty-state.txt)
- Artifact: [pane](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/pane.json)
- Artifact: [metadata](artifacts/001-interms/sessions/rms.scen.rb-110-forwards-Alt-M-to-Zsh-ZLE-in-every-new-shell-interms-zsh/metadata.json)

**TUI activity:**
- +0.03s: started interms-zsh (/bin/sh, argv)
- +0.03s: waiting for visible: "$ "
- +1.18s: expectation passed in 1.149s
- +1.19s: typed 5 characters in interms-zsh
- +1.19s: pressed Tab + Tab in interms-zsh
- +1.19s: waiting for visible: "INTERMS_COMPLETION_ALPHA", "INTERMS_COMPLETION_ALPINE"
- +1.30s: expectation passed in 0.108s
- +1.30s: pressed C-u in interms-zsh
- +1.30s: typed 121 characters in interms-zsh
- +1.31s: pressed Enter in interms-zsh
- +1.31s: waiting for visible: "INTERMS_ZSH_VERSION=", "INTERMS_USER_ZDOTDIR=/tmp/interms-zsh-home20261210-4192-vj79x8/.config/zsh", "interms_test_widget"
- +6.47s: expectation timed out after 5.00s
- Full log: [logs/001-interms.log](logs/001-interms.log)


## Machine-readable results

- JSON: [report.json](report.json)
- JUnit: [junit.xml](junit.xml)
- Event stream: [events.jsonl](events.jsonl)
