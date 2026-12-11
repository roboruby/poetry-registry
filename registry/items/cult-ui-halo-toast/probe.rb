# frozen_string_literal: true

# Each button stamps its own toast into the toaster: its rim, its words
# and how it is announced. The timer takes a toast away after 4 seconds,
# the X takes one away at once, and Tab reaches the X from the toast. The
# words sit whole in the toast's own title and description, out of sight,
# and the card draws them glyph by glyph. Hovering a card lifts its rim.
# Under the probe's reduced motion the words show at once and the light
# along the rim is not drawn.
toaster = "#cult-ui-halo-toast-toaster"
toasts = %(#{toaster} [data-slot="toast"])
at_rest = '[role="presentation"] [data-slot="cult-ui-halo-toast"]'

# Polls until the block holds or the deadline passes: the toaster stamps,
# times out and removes toasts on its own clock, which a loaded machine
# stretches.
soon = lambda do |seconds = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
stamped = -> { js(%{document.querySelectorAll(#{toasts.to_json}).length}) }
# What the newest toast in the toaster says and how: its rim, its words
# (the toast's own title and description, and the glyphs the card draws),
# its role, the politeness it is announced with, the card's name and
# whether it has an X.
newest = lambda do
  js(<<~JS)
    (() => {
      const all = document.querySelectorAll(#{toasts.to_json});
      const toast = all[all.length - 1];
      if (!toast) return null;
      const card = toast.querySelector('[data-slot="cult-ui-halo-toast"]');
      const words = (slot) => toast.querySelector(`[data-slot="${slot}"]`)?.textContent ?? "";
      return {
        id: toast.id,
        rim: card?.dataset.rimVariant,
        title: words("toast-title"),
        description: words("toast-description"),
        glyphs: words("cult-ui-halo-toast-title"),
        role: toast.getAttribute("role"),
        live: toast.getAttribute("aria-live"),
        politeness: toast.getAttribute("data-poetry--core--toast-politeness-value"),
        duration: toast.getAttribute("data-poetry--core--toast-duration-value"),
        label: card?.getAttribute("aria-label"),
        close: toast.querySelector('button[aria-label="Dismiss notification"]') ? true : false
      };
    })()
  JS
end
present = ->(id) { js(%{!!document.getElementById(#{id.to_json})}) }

expect("the toaster starts empty") { stamped.call.zero? }

click text: "Push toast (default rim)"
expect("Push toast (default rim) stamps one toast into the toaster") { soon.call { stamped.call == 1 } }
first = newest.call
note("the default-rim toast", first)
expect("in the default rim, saying Saved to workspace, with no X") do
  first["rim"] == "default" && first["title"] == "Saved to workspace" && first["glyphs"] == "Saved to workspace" &&
    first["description"].start_with?("Your changes are synced.") && !first["close"]
end
expect("a status announced politely, the card named Notification, lasting 4 seconds") do
  first["role"] == "status" && first["politeness"] == "polite" && first["label"] == "Notification" && first["duration"] == "4000"
end
expect("its words are in the toast's title and description, out of sight") do
  js(%{(() => { const t = document.getElementById(#{first["id"].to_json}).querySelector('[data-slot="toast-title"]').getBoundingClientRect(); return t.width <= 1 && t.height <= 1 })()})
end
expect("the glyphs the card draws are hidden from screen readers") do
  js(%{document.getElementById(#{first["id"].to_json}).querySelector('[data-slot="cult-ui-halo-toast-text"]').getAttribute("aria-hidden")}) == "true"
end
expect("the timer takes it away after 4 seconds") { soon.call(9) { !present.call(first["id"]) } }

# Each step below acts on its toast within a moment of stamping it, well
# inside its 4 seconds.
click text: "Error rim"
error = nil
expect("Error rim stamps an alert in the destructive rim, announced assertively, the card named Alert") do
  soon.call do
    (toast = newest.call) && toast["rim"] == "destructive" && toast["title"] == "Something went wrong" &&
      toast["role"] == "status" && toast["politeness"] == "assertive" && toast["label"] == "Alert" && toast["close"] &&
      (error = toast["id"])
  end
end
click %(##{error} button[aria-label="Dismiss notification"])
expect("its X takes it away") { soon.call { !present.call(error) } }

click text: "Success rim"
success = nil
expect("Success rim stamps a status in the success rim") do
  soon.call do
    (toast = newest.call) && toast["rim"] == "success" && toast["title"] == "Saved to workspace" &&
      toast["politeness"] == "polite" && toast["label"] == "Notification" && toast["close"] && (success = toast["id"])
  end
end
js(%{document.getElementById(#{success.to_json}).focus()})
press "Tab"
expect("Tab reaches the X from the toast") do
  js(%{document.activeElement?.closest('[data-slot="toast"]')?.id}) == success &&
    js(%{document.activeElement?.getAttribute("aria-label")}) == "Dismiss notification"
end
press "Escape"
expect("and Escape closes the toast") { soon.call { !present.call(success) } }

hover "h2"
click text: "Push toast (with close)"
expect("Push toast (with close) stamps a toast in the default rim with an X") do
  soon.call { (toast = newest.call) && toast["title"] == "Toast with close button" && toast["close"] && toast["rim"] == "default" }
end
click text: "Success rim"
click text: "Error rim"
expect("three toasts stack in the toaster, the newest last") do
  soon.call { stamped.call == 3 && newest.call["rim"] == "destructive" }
end
shot("stamped")

glow = -> { js(%{parseFloat(getComputedStyle(document.querySelector(#{"#{at_rest} [data-slot=\"cult-ui-halo-toast-glow\"]".to_json})).opacity)}) }
resting = glow.call
note("the rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }
hover "#{at_rest} [data-slot='cult-ui-halo-toast-title']"
expect("hovering the card lifts its rim") { soon.call { glow.call > resting + 0.1 } }
hover "h2"
expect("and it settles when the pointer leaves") { soon.call { (glow.call - resting).abs < 0.01 } }

expect("under reduced motion the light along the rim is not drawn") do
  js(%{getComputedStyle(document.querySelector(#{"#{at_rest} [data-slot=\"cult-ui-halo-toast-trail\"]".to_json})).display}) == "none"
end
expect("and the words show at once") do
  js(%{getComputedStyle(document.querySelector('[data-slot="cult-ui-halo-toast-glyph"]')).animationName}) == "none"
end
