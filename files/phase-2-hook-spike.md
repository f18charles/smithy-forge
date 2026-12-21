# Phase 2: Hook spike

**Goal:** prove the plugin approach works before building on it. This is a throwaway experiment with one question: can a plugin see and block every tool call?

**Side:** opencode. **Duration:** 2 to 3 days. **Time-box:** stop at 3 days and decide with what you know.

The code from this phase is disposable. Keep the findings, not the code.

## Tasks

- [ ] **P2-T1** Get a minimal plugin loading
  - Output: a plugin file that opencode picks up and that prints a message on startup.
  - Verify: works on Windows and Linux. Note where the plugin folder lives on each.
- [ ] **P2-T2** Log every tool call
  - Output: a log line per call with time, session, which agent called it (main or subagent, if available), tool name, and arguments.
  - Verify: a simple edit and a simple read both appear in the log.
- [ ] **P2-T3** Block one hard-coded path
  - Output: the plugin refuses edits to one test path.
  - Verify: the agent receives the refusal reason and reports it, rather than retrying blindly.
- [ ] **P2-T4** Run the test matrix and record every result

  | Case | Seen? | Blockable? | Notes |
  |---|---|---|---|
  | Main agent edit | | | |
  | Main agent read | | | |
  | Subagent edit (known risk) | | | |
  | Subagent read | | | |
  | Bash that writes a file | | | Can you read the full command? |
  | MCP tool call | | | |
  | Edit after compaction | | | |
  | Windows path handling | | | |
  | Windows shell commands | | | |

- [ ] **P2-T5** Test system prompt injection
  - Output: the plugin adds a visible marker line to the system prompt.
  - Verify: the agent can quote the marker back.
- [ ] **P2-T6** Test compaction
  - Output: a long session that triggers compaction, with the marker injected again afterwards.
  - Verify: the marker is present after compaction.
- [ ] **P2-T7** Find out how the engine exposes itself
  - Output: notes on whether opencode runs as a local server, what its API and event stream offer, and how a client would send a command.
  - Verify: you can send one command from a script and receive events. This feeds Phase 8.
- [ ] **P2-T8** Find out how to pause and ask
  - Output: notes on whether a plugin can use opencode's built-in ask flow, or must implement its own pause.
  - Verify: a demo where a tool call waits for a yes or no before it runs.
- [ ] **P2-T9** Write `spike-results.md`
  - Output: the filled matrix, plus a decision for every failing row: disable the tool, wrap it with your own tool, patch upstream, or treat it as a reason to fork.

## Exit criteria

- Every row of the matrix is answered.
- Every failure has a chosen workaround.
- You can say, in one sentence, whether the plugin approach holds.
