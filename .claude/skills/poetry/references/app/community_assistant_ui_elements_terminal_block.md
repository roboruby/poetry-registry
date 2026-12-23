# community_assistant_ui_elements_terminal_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_terminal_block (`assistant_ui_elements_terminal_block`)

Class: Community::AssistantUiElementsTerminalBlock::Component - BEM block `community-assistant_ui_elements_terminal_block`.
- `variant:` (symbol) - one of paper|ink, default "paper" - paper (light surface) or ink (dark surface).
- `command:` (string) - required - The command line.
- `cwd:` (string) - The working directory, shown as "cwd $ " before the command.
- `done:` (boolean) - default false - The command has finished.
- `duration_ms:` (any) - The run time in milliseconds, shown once done.
- `exit_code:` (integer) - The exit status once done (nil reads as 0); non-zero marks the run failed.
- `id:` (string) - The root's DOM id; the output takes <id>_output and each line <id>_line_<n>.
- `lines:` (any) - default [] - Stdout lines (strings, ANSI escapes allowed).
- `max_collapsed_lines:` (any) - Once done, lines past this many hide behind Show all.
- `stderr:` (any) - default [] - Stderr lines, shown after stdout in the destructive colour.
- `truncated:` (boolean) - default false - Adds an "output truncated" note under the lines.
- `visible_count:` (any) - How many output lines (stdout then stderr) are revealed so far.
- PART `assistant-ui-elements-terminal-block` - The block | states: data-state=running|failed|done (the run); data-variant=paper|ink (the surface); data-copied (set to true while the copied check shows)
- PART `assistant-ui-elements-terminal-block-command` - The command line
- PART `assistant-ui-elements-terminal-block-cwd` - The working directory and prompt
- PART `assistant-ui-elements-terminal-block-status` - Exit icon, code, duration and copy, once done
- PART `assistant-ui-elements-terminal-block-exit` - The exit code
- PART `assistant-ui-elements-terminal-block-duration` - The run time
- PART `assistant-ui-elements-terminal-block-copy` - The copy button
- PART `assistant-ui-elements-terminal-block-spinner` - The spinner while running
- PART `assistant-ui-elements-terminal-block-output` - The revealed lines
- PART `assistant-ui-elements-terminal-block-line` - One output line (data-stream stdout or stderr)
- PART `assistant-ui-elements-terminal-block-toggle` - Show all / Show less (aria-expanded)
- PART `assistant-ui-elements-terminal-block-truncated` - The output truncated note
- PART `assistant-ui-elements-terminal-block-cursor` - The pulsing cursor while running
- WIRING root: `community--assistant-ui-elements-terminal-block` registers; values lines, more_label; actions morphed on turbo:morph-element
- RULE: lines: and stderr: are arrays of strings that may carry ANSI escapes; visible_count: reveals that many of lines then stderr.
- RULE: done: false shows the spinner and cursor; done: true shows exit_code: (default 0; non-zero is failed), duration_ms: and copy.
- RULE: max_collapsed_lines: (with done: true) hides the lines past it behind Show all; the toggle is browser state.
- RULE: Re-render the block with the same id: (Turbo Stream replace or morph) to stream more lines.
