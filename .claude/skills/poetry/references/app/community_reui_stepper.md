# community_reui_stepper - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_stepper (`reui_stepper`)

Class: Community::ReuiStepper::Component - BEM block `community-reui_stepper`.
Content block REQUIRED (the parts: stepper.nav with a stepper.item(step:) for each step, and stepper.panel with a stepper.step_content(value:) for each) - a blockless call raises.
- `indicators:` (any) - default {} - What an indicator shows in place of its children, by state: { completed:, active:, inactive:, loading: }, each a Lucide name or markup.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal (the default) lays the steps in a row, vertical in a column.
- `value:` (integer) - default 1 - The current step, by the step: number its item was given.
- PART `reui-stepper` - The stepper: the nav, the panel and anything else the block writes | states: data-orientation=horizontal|vertical (always)
- PART `reui-stepper-nav` - stepper.nav: the tablist holding the steps (group/stepper-nav) | states: data-orientation=horizontal|vertical (always); data-state (the current step's number)
- PART `reui-stepper-item` - stepper.item: one step (group/step) | states: data-state=completed|active|inactive (always); data-step (the step's number); data-loading (the step is loading and current); data-reui-stepper-completed (completed: true); data-reui-stepper-loading (loading: true)
- PART `reui-stepper-trigger` - stepper.trigger: the step's tab button | states: data-state=completed|active|inactive (always); data-loading=true|false (always)
- PART `reui-stepper-indicator` - stepper.indicator: the round badge holding the number or a view | states: data-state=completed|active|inactive (always); data-loading (the step is loading and current)
- PART `reui-stepper-indicator-children` - The indicator's children, read but not shown while a view stands in
- PART `reui-stepper-indicator-view` - One indicators: view, shown in its state | states: data-view=completed|active|inactive|loading (always)
- PART `reui-stepper-separator` - stepper.separator: the line to the next step | states: data-state=completed|active|inactive (always)
- PART `reui-stepper-title` - stepper.title: the step's heading | states: data-state=completed|active|inactive (always)
- PART `reui-stepper-description` - stepper.description: a line under the title | states: data-state=completed|active|inactive (always)
- PART `reui-stepper-panel` - stepper.panel: the panels' container | states: data-state (the current step's number)
- PART `reui-stepper-content` - stepper.step_content: one step's tabpanel, hidden unless current | states: data-state (the current step's number); data-step (the step it belongs to)
- WIRING root: `community--reui-stepper` registers; values value; actions command on command
- WIRING nav: `community--reui-stepper` targets nav
- WIRING item: `community--reui-stepper` targets item
- WIRING trigger: `community--reui-stepper` actions pick on click, navigate on keydown; targets trigger
- WIRING panel: `community--reui-stepper` targets panel
- WIRING content: `community--reui-stepper` targets content
- RULE: The block yields the stepper: write stepper.nav with a stepper.item(step:) for each step, and inside each item its stepper.trigger, stepper.indicator, stepper.separator, stepper.title and stepper.description.
- RULE: Write stepper.panel with a stepper.step_content(value:) for each step; only the current step's shows.
- RULE: value: is the current step; steps before it read completed, after it inactive. Style a part by its step's state with group-data-[state=completed]/step: or data-[state=active]: classes.
- RULE: Give the stepper an id: and move it from a button with command: "--next" or "--previous" and commandfor: that id; listen for community--reui-stepper:change (detail { value }) to act on a pick.
- RULE: indicators: { completed: :check, loading: :"loader-circle" } replaces an indicator's children by state; a Lucide name is drawn as a 14px icon, markup is used as given.
