# community_astryx_component_stepper - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_stepper (`astryx_component_stepper`)

Class: Community::AstryxComponentStepper::Component - BEM block `community-astryx_component_stepper`.
Content block REQUIRED (the steps: stepper.step(label:) for each) - a blockless call raises.
- `active_step:` (integer) - required - The zero-based index of the current step.
- `clickable:` (boolean) - default false - Every step a button that dispatches step-click and moves there in the browser.
- `collapsed_variant:` (symbol) - one of with_label_and_controls|with_label|hidden_label, default "with_label_and_controls" - The narrow form's row: with_label_and_controls, with_label or hidden_label.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - compact, balanced or spacious: a step's padding, 4, 8 or 12px (and 12px inline).
- `indicator_position:` (symbol) - one of separated|on_track, default "separated" - separated puts the indicator beside the label; on_track puts it on the line.
- `label:` (string) - The list's accessible name ("Progress").
- `minimum_step_width:` (float) - default 112 - The pixels a horizontal step needs before the stepper takes its narrow form.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal (the default) or vertical.
- PART `astryx-component-stepper` - The stepper's frame: the list, and below a horizontal one the summary row of its narrow form | states: data-orientation=horizontal|vertical (always); data-indicator-position=separated|on-track (always); data-astryx-component-stepper-collapse (a horizontal stepper's narrow width in pixels, which its <style> block names)
- PART `astryx-component-stepper-list` - The <ol>, named by label:
- PART `astryx-component-stepper-step` - One step's <li>; aria-current="step" on the current one | states: data-progress=completed|in-progress|not-started (always); data-layout=separated-x|separated-y|track-x|track-y (always); data-status (set with status:); data-disabled (set when the step is disabled); data-fill (leaving or arriving while a one-step advance grows the fill); data-astryx-component-stepper-status (the status a script asks for (accent, success, warning, error); absent for none); data-astryx-component-stepper-indicator (the indicator a script asks for (number, none, custom or a declared glyph); absent for auto); data-astryx-component-stepper-disabled (present while a script (or disabled:) asks for the step disabled)
- PART `astryx-component-stepper-bar` - A separated step's 4px bar segment
- PART `astryx-component-stepper-connector` - An on-track step's line segment before, after or beside its content
- PART `astryx-component-stepper-body` - A vertical separated step's column beside its bar
- PART `astryx-component-stepper-target` - A step's indicator and label: a button, a link or a plain box
- PART `astryx-component-stepper-row` - The indicator and the label row
- PART `astryx-component-stepper-line` - An on-track step's label row
- PART `astryx-component-stepper-labels` - An on-track step's label and description
- PART `astryx-component-stepper-track` - A horizontal on-track step's line with its indicator
- PART `astryx-component-stepper-rail` - A vertical on-track step's line with its indicator
- PART `astryx-component-stepper-indicator` - The number, check, ring, status glyph or the host's glyph
- PART `astryx-component-stepper-label` - The step's label, cut with an ellipsis when narrow
- PART `astryx-component-stepper-status-text` - The status word a screen reader hears beside the label
- PART `astryx-component-stepper-optional` - "• Optional" after the label
- PART `astryx-component-stepper-description-row` - A separated step's description, lined up with its label
- PART `astryx-component-stepper-description` - The description under the label
- PART `astryx-component-stepper-content` - The step's content slot
- PART `astryx-component-stepper-content-wrap` - A vertical on-track step's content beside its line
- PART `astryx-component-stepper-compact-track` - A horizontal on-track step's line in the narrow form
- PART `astryx-component-stepper-name` - The words a narrow step keeps for a screen reader
- PART `astryx-component-stepper-summary` - The narrow form's row under the track
- PART `astryx-component-stepper-summary-body` - The summary's centred column, hidden from assistive technology
- PART `astryx-component-stepper-summary-entry` - One step's summary; only the current one shows
- PART `astryx-component-stepper-parts` - The <template> of glyphs and words the controller re-paints a step from: the check, number, ring and status glyphs, the status words, the button names' formats and the glyphs declared with stepper.glyph
- WIRING root: `community--astryx-component-stepper` registers; values active_step; actions press on click, command on command
- RULE: Declare the steps in the block with stepper.step(label:, ...); nothing else goes in it.
- RULE: active_step: is the zero-based index of the current step; the steps before it read as done.
- RULE: clickable: true makes each step a button that dispatches community--astryx-component-stepper:step-click with { index } and moves there unless a listener cancels it; href: on a step makes it a link.
- RULE: status: colours a step's indicator (accent, success, warning, error); it never colours the track.
- RULE: Keep labels short; a horizontal stepper narrower than minimum_step_width: a step shows a summary row instead.
- RULE: To change a step after load, write data-astryx-component-stepper-status, -indicator or -disabled on its <li>; never copy or rewrite the stepper's inner markup. Declare a glyph a script will switch to with stepper.glyph(name).
