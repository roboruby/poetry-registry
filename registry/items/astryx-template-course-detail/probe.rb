# frozen_string_literal: true

# The course detail page at rest shows the course in the main column beside
# the enroll rail, the rail held 32px from the top of the scrolling content,
# Self-paced chosen and the weekly pace at 7 with its line under it. The
# slider's arrows move the pace and the line follows with the weeks and the
# finish date. Cohort shows the cohorts in place of the pace, and
# Self-paced brings the pace back where it was. A syllabus module opens and
# closes on its own, the first one staying open. Enroll now, Start lesson
# one free and each Helpful show their demo toast, one of each kind at a
# time.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-course-detail']"
rail = "#{block} .astryx-template-course-detail-rail"
pace = "#{block} .astryx-template-course-detail-pace"
cohort = "#{block} .astryx-template-course-detail-cohort"
thumb = "#{pace} [role='slider']"
line = "#{block} [data-community--astryx-template-course-detail-target='paceLine']"
segment = ->(value) { "#{block} .astryx-template-course-detail-start [data-value='#{value}']" }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
module_row = ->(value) { "#{block} [data-astryx-component-collapsible-group-item][data-value='#{value}']" }
trigger = ->(value) { "#{module_row.(value)} [data-slot='collapsible-trigger']" }

# --- at rest -------------------------------------------------------------------

expect("the course's title is the page's h1") { text("#{block} h1") == "Applied AI: Build with Language Models" }
expect("the rail stays 32px from the top of the scrolling content") do
  js("(() => { const style = getComputedStyle(document.querySelector(#{rail.to_json})); return [style.position, style.top]; })()") == %w[sticky 32px]
end
expect("Self-paced is chosen, the pace shows and the cohorts do not") do
  attr(segment.("self-paced"), "aria-checked") == "true" && visible?(thumb) && !visible?(cohort)
end
expect("the pace rests at 7, worded 7 h/week") { attr(thumb, "aria-valuenow") == "7" && attr(thumb, "aria-valuetext") == "7 h/week" }
expect("its line: 6 weeks, finishing around Apr 13") { text(line) == "At 7 h/week — 6 weeks · finish around Apr 13" }
expect("five filled stars for the 4.8 rating") do
  js("Array.from(document.querySelectorAll(#{"#{block} .astryx-template-course-detail-star-filled".to_json})).slice(0, 5).every((star) => getComputedStyle(star).fill === getComputedStyle(star).color)")
end

# --- the weekly pace -----------------------------------------------------------

into_view.(thumb)
wait(0.2)
focus(thumb)
press("ArrowRight")
expect("ArrowRight moves the pace to 8") { soon.call { attr(thumb, "aria-valuenow") == "8" } }
expect("and the line follows: still 6 weeks, Apr 13") { soon.call { text(line) == "At 8 h/week — 6 weeks · finish around Apr 13" } }
press("End")
expect("End moves it to 12: 4 weeks, Mar 30") { soon.call { text(line) == "At 12 h/week — 4 weeks · finish around Mar 30" } }
press("Home")
expect("Home moves it to 2: 21 weeks, Jul 27") { soon.call { text(line) == "At 2 h/week — 21 weeks · finish around Jul 27" } }
press("ArrowRight")

# --- the start mode ------------------------------------------------------------

click(segment.("cohort"))
expect("Cohort shows the cohorts in place of the pace") do
  soon.call { attr(segment.("cohort"), "aria-checked") == "true" && visible?(cohort) && !visible?(pace) }
end
expect("the March cohort is chosen") { js("document.querySelector(#{"#{cohort} input[type=radio]:checked".to_json})?.value") == "march" }
april = js("document.querySelectorAll(#{"#{cohort} input[type=radio]".to_json})[1].id")
click("#{cohort} label[for='#{april}']")
expect("a click on the April row chooses it") do
  soon.call { js("document.querySelector(#{"#{cohort} input[type=radio]:checked".to_json})?.value") == "april" }
end
click(segment.("self-paced"))
expect("Self-paced brings the pace back where it was") do
  soon.call { visible?(thumb) && !visible?(cohort) && attr(thumb, "aria-valuenow") == "3" }
end
expect("with its line") { text(line) == "At 3 h/week — 14 weeks · finish around Jun 8" }

# --- the syllabus --------------------------------------------------------------

expect("the first module rests open, the others shut") do
  attr(trigger.("foundations"), "aria-expanded") == "true" && attr(trigger.("retrieval"), "aria-expanded") == "false"
end
into_view.(trigger.("retrieval"))
click(trigger.("retrieval"))
expect("a module opens on a click, its lessons shown") do
  soon.call { attr(trigger.("retrieval"), "aria-expanded") == "true" && visible?(text: "Vector search from first principles") }
end
expect("and the first stays open") { attr(trigger.("foundations"), "aria-expanded") == "true" }
click(trigger.("retrieval"))
expect("a second click shuts it") do
  soon.call { attr(trigger.("retrieval"), "aria-expanded") == "false" && !visible?(text: "Vector search from first principles") }
end

# --- the demo toasts -----------------------------------------------------------

enroll = "Demo: enrollment would start here"
into_view.("#{block} button[data-astryx-template-course-detail-toast='enroll']")
click("#{block} button[data-astryx-template-course-detail-toast='enroll']")
expect("Enroll now shows its demo toast") { soon.call { toasts.call.include?(enroll) } }
click("#{block} button[data-astryx-template-course-detail-toast='enroll']")
expect("a second Enroll now replaces the first") { soon.call { toasts.call.count(enroll) == 1 } && stays.call { toasts.call.count(enroll) == 1 } }
click("#{block} button[data-astryx-template-course-detail-toast='lesson-one']")
expect("Start lesson one free shows its demo toast") { soon.call { toasts.call.include?("Demo: lesson one would play here") } }
into_view.("#{block} button[data-astryx-template-course-detail-toast='helpful-drew-young']")
click("#{block} button[data-astryx-template-course-detail-toast='helpful-drew-young']")
expect("a review's Helpful shows its demo toast") { soon.call { toasts.call.include?("Demo: your vote would be counted here") } }
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-course-detail") }
