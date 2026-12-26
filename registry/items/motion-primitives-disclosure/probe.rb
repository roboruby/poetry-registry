# frozen_string_literal: true

# The photo card: its trigger opens the panel over the photo, and the photo
# behind it is pulled in and softened while it is open, as the original's
# card does. Enter on the trigger closes it again.
trigger = 'button[data-slot="motion-primitives-disclosure-trigger"]'
photo = 'img[src*="images.beta.cosmos.so"]'
look = -> { js(%{(() => { const style = getComputedStyle(document.querySelector('#{photo}')); return [style.scale, style.filter]; })()}) }

expect("the card starts closed, its photo sharp") { attr(trigger, "aria-expanded", nth: 1) == "false" && look.call == [ "none", "none" ] }
click text: "lesothers.studio"
wait 0.8
expect("its trigger opens the panel") { attr(trigger, "aria-expanded", nth: 1) == "true" && visible?(text: "How beautiful the mountain is 🗻") }
expect("and the photo behind is pulled in and softened") { look.call == [ "1.1", "blur(3px)" ] }
shot "card-open"
focus trigger, nth: 1
press "Enter"
wait 0.8
expect("Enter on the trigger closes it, the photo sharp again") { attr(trigger, "aria-expanded", nth: 1) == "false" && look.call == [ "none", "none" ] }
