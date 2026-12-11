# frozen_string_literal: true

# The card opens on step 1. A press of the button over it, by a click or
# Enter or Space, shows the next step's words and pictures, marks the
# steps before it done with a check and reads the new words out; after
# step 4 it comes back to step 1. With motion on the card moves on by
# itself about every three seconds, and its words read quietly; under
# reduced motion it stays where it is. A pointer over the card brings up
# the glow behind it, which follows the pointer. The machine may be
# loaded: every change is waited for with a deadline.
card = "#feature-carousel"
button = %(#{card} [data-slot="cult-ui-feature-carousel-next"])
pill = ->(number) { %(#{card} [data-slot="cult-ui-feature-carousel-step"]:nth-child(#{number})) }
pills = -> { (1..4).map { attr(pill.(_1), "data-state") } }
shown = lambda do |slot|
  js(%(Array.from(document.querySelectorAll('#{card} [data-slot="cult-ui-feature-carousel-#{slot}"]')).findIndex((part) => !part.hidden) + 1))
end
step = -> { [ shown.("text"), shown.("media") ] }
now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
hold = lambda do |what, seconds = 3, &check|
  deadline = now.call + seconds
  sleep 0.05 until check.call || now.call > deadline
  expect(what) { check.call }
end

expect("the card opens on step 1, its words and its pictures") do
  step.call == [ 1, 1 ] && visible?(text: "Feature 1") && !visible?(text: "Feature 2")
end
expect("Step 1's pill is current and the others to come") do
  pills.call == %w[current upcoming upcoming upcoming] && attr(pill.(1), "aria-current") == "step"
end
expect("its two pictures are shown, named by the alternative text") do
  count(%(#{card} img[alt="Feature demonstration"])) == 2
end

wait 3.6
expect("under reduced motion the timer leaves it on step 1") { step.call == [ 1, 1 ] }

click button
hold.("a click on the card shows step 2") { step.call == [ 2, 2 ] && visible?(text: "Feature 2") }
expect("and marks step 1 done, step 2 current") do
  pills.call == %w[completed current upcoming upcoming] && attr(pill.(2), "aria-current") == "step" &&
    attr(pill.(1), "aria-current").nil?
end
expect("step 1's dot shows its check in place of its number") do
  visible?(%(#{pill.(1)} [data-slot="cult-ui-feature-carousel-check"])) &&
    !visible?(%(#{pill.(1)} [data-slot="cult-ui-feature-carousel-number"]))
end
expect("the words a press brings in are read out") { attr("#feature-carousel-texts", "aria-live") == "polite" }

focus button
expect("the button over the card is named Next feature") { active == "button cult-ui-feature-carousel-next Next feature" }
press "Enter"
hold.("Enter on the button shows step 3 and its one picture") do
  step.call == [ 3, 3 ] && pills.call == %w[completed completed current upcoming]
end
press " "
hold.("Space shows step 4") { step.call == [ 4, 4 ] && visible?(text: "Feature 4") }
press "Enter"
hold.("and after step 4 the card comes back to step 1, its checks gone") do
  step.call == [ 1, 1 ] && pills.call == %w[current upcoming upcoming upcoming] &&
    count(%(#{card} [data-slot="cult-ui-feature-carousel-check"])) == 0
end

js(%(document.documentElement.dataset.motion = "full"))
hold.("with motion on the timer moves the card to step 2 within about 3.5 s", 4) do
  step.call == [ 2, 2 ] && pills.call == %w[completed current upcoming upcoming]
end
expect("and the words the timer brings in are not read out") { attr("#feature-carousel-texts", "aria-live") == "off" }
click button
hold.("a click under motion plays the change through to step 3") do
  step.call == [ 3, 3 ] && js(%(document.querySelectorAll('#{card} [data-state="leaving"]').length)) == 0 &&
    js(%(getComputedStyle(document.querySelector('#{card} [data-slot="cult-ui-feature-carousel-media"][data-step="3"]')).opacity)) == "1"
end

hover button
hold.("a pointer over the card brings up the glow behind it") do
  js(%(getComputedStyle(document.querySelector('#{card}'), '::before').opacity)) == "1"
end
centred = <<~JS
  (() => {
    const card = document.querySelector("#{card}");
    const x = parseFloat(card.style.getPropertyValue("--cult-ui-feature-carousel-x"));
    return Math.abs(x - card.getBoundingClientRect().width / 2) < 2;
  })()
JS
expect("centred on the pointer") { js(centred) }
js(%(delete document.documentElement.dataset.motion))
