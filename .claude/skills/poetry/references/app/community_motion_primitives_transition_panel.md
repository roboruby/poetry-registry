# community_motion_primitives_transition_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_transition_panel (`motion_primitives_transition_panel`)

Class: Community::MotionPrimitivesTransitionPanel::Component - BEM block `community-motion_primitives_transition_panel`.
Slot REQUIRED: with_panel (at least one panel) - a call without it raises.
- `active_index:` (integer) - default 0 - The panel shown on first render (zero-based).
- `animate:` (boolean) - default true - Turns the motion off; the effect renders its finished state either way.
- `animate_height:` (boolean) - default false - Eases the panels' box from the old panel's height to the new one's.
- `blur:` (string) - default "4px" - The blur at both ends of the move (0px for none).
- `controls:` (symbol) - one of before|after, default "before" - Where the triggers' row sits: before or after the panels.
- `controls_class:` (string) - Classes for the triggers' row (flex gap-2 by default).
- `directional:` (boolean) - default false - Going back swaps enter_from and exit_to, so the panels slide the other way.
- `duration:` (any) - default "normal" - How long the motion runs: a duration token (fast, normal, slow) or milliseconds.
- `easing:` (symbol) - one of standard|emphasized|exit, default "standard" - The easing token: standard, emphasized, exit.
- `enter_from:` (string) - default "0 -50px" - Where an entering panel starts, a CSS translate value.
- `exit_to:` (string) - default "0 50px" - Where an exiting panel ends, a CSS translate value.
- `viewport_class:` (string) - Classes for the panels' box (the original's className), e.g. overflow-hidden border-t.
Slots: panels (One panel, the block its content; class: and other attributes go on it.; many; with_panel yields NOTHING to the block - no |param|, write content directly), triggers (A button in the controls row: to: an index, :next or :previous; the block is its label.; many; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `motion-primitives-transition-panel` - The root: the controls row and the panels' box | states: data-direction (forward or backward, the last change (controller-written))
- PART `motion-primitives-transition-panel-controls` - The row of triggers
- PART `motion-primitives-transition-panel-trigger` - One trigger button | states: data-active ("true" on the index trigger of the shown panel)
- PART `motion-primitives-transition-panel-viewport` - The relative box the panels stack in
- PART `motion-primitives-transition-panel-panel` - One panel, hidden unless shown | states: data-entering (the entry keyframe is running); data-exiting (the exit keyframe is running; the panel is out of flow)
- WIRING root: `community--motion-primitives-transition-panel` registers; values index, animate, animate_height; actions show on click
- WIRING trigger: `community--motion-primitives-transition-panel` targets trigger
- WIRING panel: `community--motion-primitives-transition-panel` targets panel
- RULE: Each with_panel block is one panel, in order; active_index: picks the one rendered (zero-based).
- RULE: with_trigger(to:) is a button: to: an index shows that panel (aria-pressed), :next and :previous step (disabled at the ends). Triggers sit together in the controls row, before or after the panels (controls:).
- RULE: enter_from: and exit_to: are CSS translate values ("0 -50px", "100% 0"), the original's variants. Each change dispatches community--motion-primitives-transition-panel:change with { index }.
