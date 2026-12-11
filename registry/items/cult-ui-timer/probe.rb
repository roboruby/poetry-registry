# frozen_string_literal: true

# The custom timer: Start counts, Stop holds, Start again counts from zero,
# Reset shows zero. Every proof runs with motion reduced, so the timers that
# start on load hold their saved value.
custom = "#timer-custom"
shown = -> { text("#{custom} [data-slot='cult-ui-timer-display']") }
toggle = '[commandfor="timer-custom"][command="--toggle"]'
expect("the custom timer starts at 00:00") { shown.call == "00:00" }
expect("it is a named timer that announces nothing") do
  attr(custom, "role") == "timer" && attr(custom, "aria-live") == "off" && !attr(custom, "aria-label").to_s.empty?
end
expect("the toggle is named Start") { attr(toggle, "aria-label") == "Start" }

click toggle
expect("Start counts the display up") do
  deadline = Time.now + 6
  sleep 0.1 until shown.call != "00:00" || Time.now > deadline
  shown.call != "00:00"
end
expect("the toggle is now Pause and the timer is running") do
  attr(toggle, "aria-label") == "Pause" && !attr(custom, "data-running").nil?
end

click toggle
held = shown.call
wait 1.2
expect("Stop holds the display") { shown.call == held }
expect("and the timer is no longer running") { attr(custom, "data-running").nil? && attr(toggle, "aria-label") == "Start" }

click toggle
expect("Start again counts from zero") do
  deadline = Time.now + 0.5
  sleep 0.05 until shown.call == "00:00" || Time.now > deadline
  shown.call == "00:00"
end
expect("and then advances past 00:00") do
  deadline = Time.now + 3
  sleep 0.1 until shown.call != "00:00" || Time.now > deadline
  shown.call != "00:00"
end
click toggle

click '[commandfor="timer-custom"][command="--reset"]'
expect("Reset shows 00:00") { shown.call == "00:00" }

expect("the compound timer shows its fixed text") do
  js(%(document.body.textContent.includes("01:23")))
end
before = js(%(Array.from(document.querySelectorAll("[data-slot='cult-ui-timer-display']")).map((el) => el.textContent).join("|")))
wait 1.5
expect("the timers that start on load do not advance with motion reduced") do
  js(%(Array.from(document.querySelectorAll("[data-slot='cult-ui-timer-display']")).map((el) => el.textContent).join("|"))) == before
end
