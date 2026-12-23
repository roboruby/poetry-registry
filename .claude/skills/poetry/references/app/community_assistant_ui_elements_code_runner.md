# community_assistant_ui_elements_code_runner - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_code_runner (`assistant_ui_elements_code_runner`)

Class: Community::AssistantUiElementsCodeRunner::Component - BEM block `community-assistant_ui_elements_code_runner`.
- `code:` (string) - required - The snippet.
- `duration_ms:` (integer) - How long the run took, in milliseconds.
- `language:` (string) - required - The language label.
- `output:` (any) - default [] - Output lines.
- `run_url:` (string) - Where the play button posts.
- `state:` (string) - one of idle|running|ok|error, default "idle" - idle, running, ok or error.
- PART `assistant-ui-elements-code-runner` - The runner (data-state) | states: data-state=idle|running|ok|error (the run state)
- PART `assistant-ui-elements-code-runner-header` - Language, duration and run control
- PART `assistant-ui-elements-code-runner-language` - The language label
- PART `assistant-ui-elements-code-runner-duration` - The run time
- PART `assistant-ui-elements-code-runner-run` - The run button
- PART `assistant-ui-elements-code-runner-code` - The code block
- PART `assistant-ui-elements-code-runner-output` - The output block
- PART `assistant-ui-elements-code-runner-line` - One output line
- PART `assistant-ui-elements-code-runner-caret` - The pulsing caret while running
- RULE: state: is idle, running, ok or error; the server sets it. output: is an array of line strings, shown unless idle.
- RULE: run_url: draws the play button as a POST form; state running draws a disabled spinner instead and no form.
