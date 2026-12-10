# frozen_string_literal: true

# Add Feedback grows into its note: the note takes focus, the placeholder
# hides once the note has words, Escape closes it with focus back on the
# trigger, a press outside closes it, a submit hands the note to the page,
# holds the post back (the demo's form has nowhere to post) and closes it,
# the next opening finds the note empty, and the close button closes it.
# The trigger's words travel to the placeholder with motion on. Quick
# Actions opens on its three rows.
trigger = ->(id) { %(button[aria-controls="cult-ui-popover-#{id}-content"]) }
panel = ->(id) { "#cult-ui-popover-#{id}-content" }
shown = ->(id) { visible?(panel.(id)) }
note = "#{panel.("feedback")} textarea"
placeholder = %(#{panel.("feedback")} [data-slot="motion-primitives-morphing-popover-label"])
# Focus returns once the close has run; a loaded machine runs it late.
back_on = lambda do |id|
  on = -> { js("document.activeElement === document.querySelector('#{trigger.(id)}')") }
  10.times { on.call ? break : wait(0.2) }
  on.call
end

click trigger.("feedback")
expect("Add Feedback opens its panel, the trigger expanded") { shown.("feedback") && attr(trigger.("feedback"), "aria-expanded") == "true" }
expect("the note has focus") { js("document.activeElement === document.querySelector('#{note}')") }
expect("the placeholder shows over the empty note") { visible?(placeholder) }
type "Bring the lamp"
expect("the placeholder hides once the note has words") { value(note) == "Bring the lamp" && !visible?(placeholder) }
press "Escape"
expect("Escape closes it") { !shown.("feedback") && attr(trigger.("feedback"), "aria-expanded") == "false" }
expect("and focus is back on the trigger") { back_on.("feedback") }

click trigger.("feedback")
expect("it opens again with the note cleared") { shown.("feedback") && value(note) == "" && visible?(placeholder) }
click trigger.("color")
expect("a press outside closes it") { !shown.("feedback") }
expect("(the press opened Choose Color, its six swatches)") { shown.("color") && count(%(#{panel.("color")} button[aria-label])) == 7 }
press "Escape"

js(<<~JS)
  (() => {
    window.cultUiPopoverNote = null;
    document.addEventListener("community--cult-ui-popover:submit", (event) => { window.cultUiPopoverNote = event.detail.note; });
    document.addEventListener("submit", (event) => { window.cultUiPopoverHeld = event.defaultPrevented; event.preventDefault(); });
    return true;
  })()
JS
click trigger.("feedback")
type "Too dark in here"
click %(#{panel.("feedback")} button[type="submit"])
expect("Submit hands the note to the page") { js("window.cultUiPopoverNote") == "Too dark in here" }
expect("holds the post back, the form having nowhere to post") { js("window.cultUiPopoverHeld") == true }
expect("and closes the panel") { !shown.("feedback") && back_on.("feedback") }
click trigger.("feedback")
expect("the next opening finds the note cleared") { shown.("feedback") && value(note) == "" && visible?(placeholder) }
click %(#{panel.("feedback")} button[aria-label="Close popover"])
expect("the close button closes it") { !shown.("feedback") && back_on.("feedback") }

js(%(document.documentElement.dataset.motion = "full"))
js(<<~JS)
  (() => {
    window.cultUiPopoverFlight = 0;
    const until = performance.now() + 700;
    const frame = () => {
      const copy = Array.from(document.body.children).find((element) => element.style.position === "fixed" && element.textContent.trim() === "Add Feedback");
      if (copy) window.cultUiPopoverFlight += 1;
      if (performance.now() < until) requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
    return true;
  })()
JS
click trigger.("feedback")
wait 0.8
expect("with motion on, the trigger's words fly to the placeholder") { js("window.cultUiPopoverFlight").to_i.positive? && visible?(placeholder) }
press "Escape"
wait 0.8
js(%(delete document.documentElement.dataset.motion))

click trigger.("actions")
expect("Quick Actions opens on its three rows") { shown.("actions") && count(%(#{panel.("actions")} [data-slot="cult-ui-popover-button"])) == 3 }
expect("the first row has focus") { js(%(document.activeElement?.textContent?.trim())) == "New File" }
press "Escape"
expect("and Escape closes it") { !shown.("actions") && back_on.("actions") }
