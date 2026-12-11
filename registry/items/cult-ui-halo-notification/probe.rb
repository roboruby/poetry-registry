# frozen_string_literal: true

# Hide plays the exit and hides the notification, Show brings it back,
# Next message shows the second message and then the third, an alert;
# Slide from flips its label and the side; hovering the card lifts its
# rim; the dismiss button hides it and dispatches dismiss. Under the
# probe's reduced motion the words show at once and the light along the
# rim is not drawn.
root = "#halo-notification-demo"
shown_message = '#halo-notification-demo [data-slot="cult-ui-halo-notification-message"]:not([hidden])'

# Polls until the block holds or about five seconds pass: the exit and the
# entrance run on transitions, which a loaded machine stretches.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
hidden = -> { js(%{document.querySelector(#{root.to_json}).hidden}) }
opacity = -> { js(%{parseFloat(getComputedStyle(document.querySelector(#{root.to_json})).opacity)}) }
words = "#{shown_message} [data-slot=\"cult-ui-halo-notification-title\"] [data-slot=\"cult-ui-halo-notification-words\"]"
title = -> { js(%{document.querySelector(#{words.to_json})?.textContent.trim()}) }
glow = -> { js(%{parseFloat(getComputedStyle(document.querySelector(#{"#{shown_message} [data-slot=\"cult-ui-halo-notification-glow\"]".to_json})).opacity)}) }

expect("the first message shows, a polite status") do
  soon.call { opacity.call == 1 } && attr(shown_message, "role") == "status" && attr(shown_message, "aria-live") == "polite"
end
expect("its title is read whole, its glyphs hidden from screen readers") do
  text("#{shown_message} [data-slot='cult-ui-halo-notification-title'] [data-slot='cult-ui-halo-notification-words']") ==
    "Saved to workspace" &&
    attr("#{shown_message} [data-slot='cult-ui-halo-notification-title'] [data-slot='cult-ui-halo-notification-letters']",
         "aria-hidden") == "true"
end
expect("the card is a group named Notification") { attr("#{shown_message} [data-slot='cult-ui-halo-notification-card']", "aria-label") == "Notification" }

click text: "Hide"
expect("Hide plays the exit: the notification is marked closed at once") { js(%{document.querySelector(#{root.to_json}).hasAttribute("data-closed")}) || hidden.call }
expect("and is hidden once the exit ends") { soon.call { hidden.call } }

click text: "Show"
expect("Show brings it back") { soon.call { !hidden.call && opacity.call == 1 } }
expect("with the same message") { title.call == "Saved to workspace" }

click text: "Next message"
expect("Next message shows the second message") { soon.call { title.call == "Copied to clipboard" && opacity.call == 1 } }
expect("one message shows at a time") { count('[data-slot="cult-ui-halo-notification-message"]') == 1 }

click text: "Next message"
expect("then the third, an alert") { soon.call { title.call == "Connection lost" && opacity.call == 1 } }
expect("read assertively, its card named Alert") do
  attr(shown_message, "role") == "alert" && attr(shown_message, "aria-live") == "assertive" &&
    attr("#{shown_message} [data-slot='cult-ui-halo-notification-card']", "aria-label") == "Alert"
end

click text: "Next message"
expect("and round to the first") { soon.call { title.call == "Saved to workspace" && opacity.call == 1 } }

click text: "Slide from: bottom"
expect("Slide from flips its label at once") { visible?(text: "top") && !visible?(text: "bottom") }
expect("and the side once the exit has played") { soon.call { attr(root, "data-slide-from") == "top" && opacity.call == 1 && !hidden.call } }
click text: "Slide from: top"
expect("and back") { soon.call { attr(root, "data-slide-from") == "bottom" && opacity.call == 1 } }

resting = glow.call
note("the rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }
hover "#{shown_message} [data-slot='cult-ui-halo-notification-title']"
expect("hovering the card lifts its rim") { soon.call { glow.call > resting + 0.1 } }
hover "h2"
expect("and it settles when the pointer leaves") { soon.call { (glow.call - resting).abs < 0.01 } }

expect("under reduced motion the light along the rim is not drawn") do
  js(%{getComputedStyle(document.querySelector(#{"#{shown_message} [data-slot=\"cult-ui-halo-notification-trail\"]".to_json})).display}) == "none"
end
expect("and the words show at once") do
  js(%{getComputedStyle(document.querySelector('[data-slot="cult-ui-halo-notification-glyph"]')).animationName}) == "none"
end

js(%{(() => { window.__haloDismissed = 0; document.querySelector(#{root.to_json}).addEventListener("community--cult-ui-halo-notification:dismiss", () => { window.__haloDismissed += 1 }) })()})
click "#{shown_message} button[aria-label='Dismiss notification']"
expect("the dismiss button dispatches dismiss once") { js("window.__haloDismissed") == 1 }
expect("and hides the notification") { soon.call { hidden.call } }

click text: "Next message"
expect("Next message after a dismissal shows the next message") { soon.call { !hidden.call && title.call == "Copied to clipboard" && opacity.call == 1 } }
