# community_tool_ui_terminal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_terminal (`tool_ui_terminal`)

Class: Community::ToolUiTerminal::Component - BEM block `community-tool_ui_terminal`.
- `command:` (string) - required - The command that ran.
- `cwd:` (string) - The working directory, shown before the command.
- `duration_ms:` (integer) - How long it ran, in milliseconds.
- `exit_code:` (integer) - required - Its exit status; anything but 0 shows red.
- `expanded:` (boolean) - default false - Opens collapsible output already expanded.
- `max_collapsed_lines:` (integer) - Past this many lines the output opens collapsed with a Show all toggle.
- `stderr:` (string) - Standard error, shown in red below stdout; ANSI colour codes render.
- `stdout:` (string) - Standard output; ANSI colour codes render.
- `truncated:` (boolean) - default false - Notes under the output that it was cut short.
- PART `tool-ui-terminal` - The root; data-collapsed is true or false when the output can collapse, data-copied true for two seconds after a copy
- PART `tool-ui-terminal-header` - The directory, command, length, exit code and copy button
- PART `tool-ui-terminal-exit-code` - The exit code; data-failed when it is not 0
- PART `tool-ui-terminal-copy` - The copy button
- PART `tool-ui-terminal-output` - stdout, stderr and the truncation note
- PART `tool-ui-terminal-toggle` - Show all N lines / Collapse, below the output
- PART `tool-ui-terminal-empty` - No output
- WIRING root: `community--tool-ui-terminal` registers; values copy_label, copied_label
- WIRING copy: `community--tool-ui-terminal` actions copy on click; targets copy
- WIRING stdout: `community--tool-ui-terminal` targets stdout
- WIRING stderr: `community--tool-ui-terminal` targets stderr
- WIRING toggle: `community--tool-ui-terminal` actions toggle on click; targets toggle
- RULE: command: is what ran and exit_code: its status (0 succeeded); stdout: and stderr: may carry ANSI colour codes.
- RULE: max_collapsed_lines: opens longer output collapsed with a Show all toggle; truncated: true says the output was cut.
