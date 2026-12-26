# frozen_string_literal: true

# Each panel opens under its trigger as a titled modal dialog with focus
# inside; the note's label hides while it has text; a submit hands the
# note to the page, closes the panel and clears the note; Escape closes it
# with focus back on the trigger; a press outside closes it; Enter on a
# focused trigger opens it. Then, with motion on, the panel rises in while
# its title travels from the trigger's words, the page blurs and the footer
# comes in after the panel, and on Escape it all runs back before the
# dialog closes. Every check of a state that takes time polls with a
# deadline.
dialog = ->(name) { "#cult-ui-floating-panel-#{name}-dialog" }
trigger = ->(name) { "#cult-ui-floating-panel-#{name}-trigger" }
open = ->(name) { js(%{document.querySelector('#{dialog.(name)}').open}) }
# Holds when the block answers true within the deadline.
settled = lambda do |seconds = 2.0, &check|
  deadline = Time.now + seconds
  until check.call
    return false if Time.now > deadline

    wait 0.05
  end
  true
end
focused = -> { js("document.activeElement && document.activeElement.id") }
# The panel's box against its trigger's: [left gap, top gap].
placement = lambda do |name|
  js(<<~JS)
    (() => {
      const panel = document.querySelector('#{dialog.(name)} [data-slot="cult-ui-floating-panel-content"]').getBoundingClientRect();
      const button = document.querySelector('#{trigger.(name)}').getBoundingClientRect();
      return [Math.round(panel.left - button.left), Math.round(panel.top - button.bottom)];
    })()
  JS
end

js(%{(() => { window.notes = []; document.addEventListener("community--cult-ui-floating-panel:submit", (event) => window.notes.push(event.detail.note)); return true; })()})

# The note: a click opens it under its trigger, focus in the note.
click trigger.("note")
expect("a click on Add Note opens its panel as a modal dialog") do
  settled.call { open.("note") && js(%{document.querySelector('#{dialog.("note")}').matches(":modal")}) }
end
expect("the panel sits at the trigger's left edge, 8 px under it") { placement.("note") == [ 0, 8 ] }
expect("the dialog is named by its title, Add Note") do
  js(%{(() => { const d = document.querySelector('#{dialog.("note")}'); return document.getElementById(d.getAttribute("aria-labelledby")).textContent.trim(); })()}) == "Add Note"
end
expect("the trigger says it is expanded") { attr(trigger.("note"), "aria-expanded") == "true" }
expect("focus is in the note") { settled.call { focused.call == "cult-ui-floating-panel-note-note" } }
label = '#cult-ui-floating-panel-note-dialog [data-slot="cult-ui-floating-panel-label"]'
expect("the label shows while the note is empty") { js(%{getComputedStyle(document.querySelector('#{label}')).opacity}) == "1" }
type "Bring the lamp"
expect("the label hides once the note has text") { js(%{getComputedStyle(document.querySelector('#{label}')).opacity}) == "0" }

click text: "Submit Note"
expect("a submit hands the note to the page") { settled.call { js("window.notes") == [ "Bring the lamp" ] } }
expect("and closes the panel") { settled.call { !open.("note") } }
expect("and clears the note") { settled.call { value("#cult-ui-floating-panel-note-note") == "" } }
expect("the trigger says it is collapsed") { attr(trigger.("note"), "aria-expanded") == "false" }

# Escape closes it and focus goes back to the trigger.
click trigger.("note")
expect("Add Note opens again") { settled.call { open.("note") } }
type "Half a thought"
press "Escape"
expect("Escape closes it") { settled.call { !open.("note") } }
expect("focus is back on the trigger") { settled.call { focused.call == "cult-ui-floating-panel-note-trigger" } }
expect("the closed note is cleared") { settled.call { value("#cult-ui-floating-panel-note-note") == "" } }
expect("an Escape is not a submit") { js("window.notes.length") == 1 }

# A press outside closes it.
click trigger.("color")
expect("Choose Color opens with six named swatches") do
  settled.call { open.("color") } && js(%{Array.from(document.querySelectorAll('#{dialog.("color")} button[aria-label]')).filter((b) => !b.closest('[data-slot="cult-ui-floating-panel-footer"]')).length}) == 6
end
expect("focus is in the panel") { settled.call { js(%{document.querySelector('#{dialog.("color")}').contains(document.activeElement)}) } }
click "h2"
expect("a press outside closes it") { settled.call { !open.("color") } }

# Enter on a focused trigger opens it.
js(%{(() => { document.querySelector('#{trigger.("actions")}').scrollIntoView({ block: "center" }); return true; })()})
wait 0.2
focus trigger.("actions")
press "Enter"
expect("Enter on Quick Actions opens it") { settled.call { open.("actions") } }
expect("its title reads Quick Actions, its rows three") do
  text("#{dialog.("actions")} [data-slot=\"cult-ui-floating-panel-title\"]") == "Quick Actions" &&
    count("#{dialog.("actions")} [data-slot=\"cult-ui-floating-panel-button\"]") == 3
end
press "Escape"
expect("and Escape returns focus to it") { settled.call { focused.call == "cult-ui-floating-panel-actions-trigger" } }

# The image's panel: its picture loads, its close button closes it.
click trigger.("image")
expect("Preview Image opens with its picture loaded") do
  settled.call { open.("image") && js(%{(() => { const i = document.querySelector('#{dialog.("image")} img'); return i.complete && i.naturalWidth > 0; })()}) }
end
click "#{dialog.("image")} button[aria-label=\"Close floating panel\"]"
expect("its close button closes it, focus back on the trigger") do
  settled.call { !open.("image") && focused.call == "cult-ui-floating-panel-image-trigger" }
end

# With motion on: the panel rises in, the title travels from the trigger's
# words and the page blurs; the footer comes in after the panel; Escape
# runs it all back before the dialog closes.
js(%(document.documentElement.dataset.motion = "full"))
record = lambda do
  js(<<~JS)
    (() => {
      window.floatingFrames = [];
      const dialog = document.querySelector('#{dialog.("note")}');
      const look = (selector, property) => getComputedStyle(dialog.querySelector(selector))[property];
      const words = document.querySelector('#{trigger.("note")} [data-slot="cult-ui-floating-panel-trigger-label"]');
      const until = performance.now() + 1500;
      const frame = () => {
        window.floatingFrames.push({
          open: dialog.open,
          panel: +look('[data-slot="cult-ui-floating-panel-content"]', "opacity"),
          scale: look('[data-slot="cult-ui-floating-panel-content"]', "scale"),
          title: look('[data-slot="cult-ui-floating-panel-title"]', "translate"),
          blur: look('[data-slot="cult-ui-floating-panel-layer"]', "backdropFilter"),
          footer: +look('[data-slot="cult-ui-floating-panel-footer"]', "opacity"),
          words: +getComputedStyle(words).opacity
        });
        if (performance.now() < until) requestAnimationFrame(frame);
      };
      requestAnimationFrame(frame);
      return true;
    })()
  JS
end
frames = -> { js("window.floatingFrames") }
record.call
click trigger.("note")
wait 1.4
opening = frames.call
note("frames opening (panel, title, blur, footer, words)", opening.first(6).map { |f| [ f["panel"].round(2), f["title"], f["blur"], f["footer"].round(2), f["words"].round(2) ] })
expect("the panel fades in through the frames") { opening.any? { |f| f["panel"] > 0.05 && f["panel"] < 0.95 } && opening.last["panel"] > 0.99 }
expect("the title comes down from the trigger's words to its place") do
  y = ->(f) { f["title"].split.last.to_f }
  opening.any? { |f| y.(f) < -5 } && %w[none 0px].include?(opening.last["title"].split.uniq.join)
end
expect("the page behind blurs to 4 px") { opening.any? { |f| f["blur"].start_with?("blur(") && f["blur"] != "blur(4px)" } && opening.last["blur"] == "blur(4px)" }
expect("the footer is still hidden when the panel is half in, and in by the end") do
  opening.any? { |f| f["panel"] > 0.5 && f["footer"] < 0.05 } && opening.last["footer"] > 0.99
end
expect("the trigger's words have gone to the title") { opening.last["words"].zero? }

record.call
press "Escape"
wait 1.4
closing = frames.call
expect("on Escape the panel fades out while the dialog stays open") { closing.any? { |f| f["open"] && f["panel"] > 0.05 && f["panel"] < 0.95 } }
expect("and the dialog closes once it has settled, the words back in the trigger") do
  settled.call { !open.("note") } && js(%{getComputedStyle(document.querySelector('#{trigger.("note")} [data-slot="cult-ui-floating-panel-trigger-label"]')).opacity}) == "1"
end
expect("focus is back on the trigger after the motion") { settled.call { focused.call == "cult-ui-floating-panel-note-trigger" } }
js(%(delete document.documentElement.dataset.motion))
