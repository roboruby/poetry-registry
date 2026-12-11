# frozen_string_literal: true

# The Desktop View's Start Demo opens the tour (the dialog from 768 px, the
# drawer below) with focus on Next. Next moves to step 2, its tab current
# and step 1's check showing; Previous goes back; the arrow keys move; a
# tab ahead jumps to its step and marks the steps before it done. Done on
# the last step closes the tour and dispatches complete (a toast says so);
# Skip all closes it and dispatches skip; Escape closes it and focus goes
# back to Start Demo. Ticking "Don't show this again" (then Next, in the
# dialog) stores false under feature_intro-demo_<variant>, the readout
# says so and Start Demo no longer opens it, until the reset clears it.
# The Mobile View's drawer is named by its step's title, moves its
# progress bar, goes on with a swipe left and back with a swipe right, and
# ticking its box closes it at once.
keys = %w[feature_intro-demo_desktop feature_intro-demo_mobile]
forget = -> { js("#{keys.to_json}.forEach((key) => localStorage.removeItem(key)) || true") }
forget.()
js("(() => { window.introEvents = []; ['complete', 'skip'].forEach((name) => document.addEventListener(" \
   "'community--cult-ui-intro-disclosure:' + name, (event) => window.introEvents.push(name + ' ' + event.target.id))); " \
   "return true })()")

wide = js("matchMedia('(min-width: 768px)').matches")
# Polls a check until it holds or the time runs out.
within = lambda do |seconds = 2, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.1
  end
  true
end
panel = ->(id, variant) { %(##{id} [data-slot="cult-ui-intro-disclosure-panel"][data-variant="#{variant}"]) }
part = ->(id, variant, name) { "#{panel.(id, variant)} [data-community--cult-ui-intro-disclosure-target~=\"#{name}\"]" }
tab = ->(id, variant, index) { %(#{panel.(id, variant)} [data-slot="cult-ui-intro-disclosure-tab"][data-index="#{index}"]) }
opened = ->(id, variant) { js("document.querySelector(#{"#{panel.(id, variant)} dialog".to_json})?.open === true") }
current = lambda do |id, variant|
  js("Array.from(document.querySelectorAll(#{"#{panel.(id, variant)} [data-slot=\"cult-ui-intro-disclosure-tab\"]".to_json}))" \
     ".findIndex((tab) => tab.getAttribute('aria-current') === 'step')")
end
done = ->(id, variant, index) { js("document.querySelector(#{tab.(id, variant, index).to_json}).hasAttribute('data-completed')") }
said = ->(words) { within.(4) { js("document.body.innerText.includes(#{words.to_json})") } }
stored = ->(key) { js("localStorage.getItem(#{key.to_json})") }
start = ->(id) { %(button[command="--open"][commandfor="#{id}"]) }
on_next = "button button Next"

# The Desktop View: the dialog from 768 px, the drawer below it.
variant = wide ? "desktop" : "mobile"
click start.("intro-desktop")
expect("Start Demo opens the tour as the #{wide ? "dialog" : "drawer"}, focus on Next") do
  within.() { opened.("intro-desktop", variant) && active == on_next }
end
expect("it opens on step 1, already done, its tab named so") do
  current.("intro-desktop", variant).zero? &&
    attr(tab.("intro-desktop", variant, 0), "aria-label") == "Welcome to Cult UI (completed)"
end
if wide
  expect("the dialog is 1024 px wide at most, its header reading Feature Tour") do
    js("document.querySelector(#{"#{panel.("intro-desktop", "desktop")} [data-slot=\"dialog-content\"]".to_json}).getBoundingClientRect().width") <= 1024 &&
      text("#{panel.("intro-desktop", "desktop")} [data-slot=\"dialog-header\"]") == "Feature Tour"
  end
  expect("the step's picture shows with its title and full description over it") do
    visible?("#{panel.("intro-desktop", "desktop")} [data-slot=\"cult-ui-intro-disclosure-preview\"][data-index=\"0\"] img") &&
      text("#{panel.("intro-desktop", "desktop")} [data-slot=\"cult-ui-intro-disclosure-preview\"][data-index=\"0\"]").start_with?("Welcome to Cult UI Welcome to Cult UI!")
  end
end
expect("Previous does not show on the first step") { !visible?(part.("intro-desktop", variant, "previous")) }

click part.("intro-desktop", variant, "next")
expect("Next moves to step 2, its tab current") { within.() { current.("intro-desktop", variant) == 1 } }
expect("step 1's check shows on its tab, and step 2's does not") do
  visible?("#{tab.("intro-desktop", variant, 0)} [data-slot=\"cult-ui-intro-disclosure-check\"]") &&
    !visible?("#{tab.("intro-desktop", variant, 1)} [data-slot=\"cult-ui-intro-disclosure-check\"]")
end
expect("step 2's action links to the theming docs in a new tab") do
  within.() do
    visible?(text: "View Theme Builder") &&
      js("Array.from(document.querySelectorAll(#{"#{panel.("intro-desktop", variant)} a[href=\"https://www.cult-ui.com/docs/theming\"]".to_json}))" \
         ".some((link) => link.target === '_blank' && link.checkVisibility())")
  end
end
expect("focus stays on Next") { within.() { active == on_next } }
click part.("intro-desktop", variant, "previous")
expect("Previous goes back to step 1") { within.() { current.("intro-desktop", variant).zero? } }
press "ArrowRight"
expect("ArrowRight moves to step 2") { within.() { current.("intro-desktop", variant) == 1 } }
press "ArrowLeft"
expect("ArrowLeft moves back to step 1") { within.() { current.("intro-desktop", variant).zero? } }
click tab.("intro-desktop", variant, 3)
expect("the last tab jumps to step 4 and marks steps 2 and 3 done") do
  within.() { current.("intro-desktop", variant) == 3 } &&
    done.("intro-desktop", variant, 1) && done.("intro-desktop", variant, 2)
end
expect("step 4 has no picture: its title and description sit centred, and Next reads Done") do
  within.() do
    visible?("#{panel.("intro-desktop", variant)} [data-slot=\"cult-ui-intro-disclosure-preview\"][data-index=\"3\"] [data-slot=\"cult-ui-intro-disclosure-plain-title\"]") &&
      text(part.("intro-desktop", variant, "next")) == "Done"
  end
end
click part.("intro-desktop", variant, "next")
expect("Done closes the tour and dispatches complete") do
  within.() { !opened.("intro-desktop", variant) } && js("window.introEvents.includes('complete intro-desktop')")
end
expect("a toast says the tour was completed") { said.("Tour completed") }

click start.("intro-desktop")
within.() { opened.("intro-desktop", variant) && active == on_next }
expect("it opens again on the step it was left on") { current.("intro-desktop", variant) == 3 }
click text: "Skip all"
expect("Skip all closes it and dispatches skip") do
  within.() { !opened.("intro-desktop", variant) } && js("window.introEvents.includes('skip intro-desktop')")
end
expect("a toast says the tour was skipped") { said.("Tour skipped") }

click start.("intro-desktop")
within.() { opened.("intro-desktop", variant) && active == on_next }
press "Escape"
expect("Escape closes it") { within.() { !opened.("intro-desktop", variant) } }
expect("and focus goes back to Start Demo") { within.() { active == "button button Start Demo" } }

click start.("intro-desktop")
within.() { opened.("intro-desktop", variant) && active == on_next }
click "#intro-desktop-#{variant}-remember"
if wide
  expect("ticking the box waits for Next") { opened.("intro-desktop", variant) && stored.("feature_intro-demo_desktop").nil? }
  click part.("intro-desktop", variant, "next")
end
expect("#{wide ? "then Next" : "ticking the box"} closes it and stores false under feature_intro-demo_#{variant}") do
  within.() { !opened.("intro-desktop", variant) } && stored.("feature_intro-demo_#{variant}") == "false"
end
click start.("intro-desktop")
wait 0.4
expect("Start Demo no longer opens it") { !opened.("intro-desktop", variant) }
forget.()

# The Mobile View: the drawer at every width.
click start.("intro-mobile")
expect("the Mobile View's Start Demo opens the drawer, focus on Next") do
  within.() { opened.("intro-mobile", "mobile") && active == on_next }
end
# The name the drawer's heading gives it: the shown step's title.
named = lambda do
  js("(() => { const dialog = document.querySelector(#{"#{panel.("intro-mobile", "mobile")} dialog".to_json}); " \
     "return document.getElementById(dialog.getAttribute('aria-labelledby'))?.innerText.trim() })()")
end
progress = -> { attr("#{panel.("intro-mobile", "mobile")} [data-slot=\"progress\"]", "aria-valuenow") }
expect("the drawer is named by its step's title, the bar at 1 of 4") { named.() == "Welcome to Cult UI" && progress.() == "1" }
click part.("intro-mobile", "mobile", "next")
expect("Next moves to step 2: the title, the bar and the tabs follow") do
  within.() { named.() == "Customizable Components" } && progress.() == "2" &&
    current.("intro-mobile", "mobile") == 1 && done.("intro-mobile", "mobile", 0)
end
swipe = lambda do |distance|
  x, y = js("(() => { const box = document.querySelector(#{"#{panel.("intro-mobile", "mobile")} [data-slot=\"cult-ui-intro-disclosure-preview\"]:not([hidden])".to_json}).getBoundingClientRect(); " \
            "return [box.x + box.width / 2, box.y + box.height / 2] })()")
  @page.mouse.move(x: x, y: y)
  @page.mouse.down
  8.times { @page.mouse.move(x: x + (distance * (_1 + 1) / 8.0), y: y) && sleep(0.02) }
  @page.mouse.up
  sleep 0.3
end
swipe.(-160)
expect("a swipe left of 160 px goes on to step 3") { within.() { current.("intro-mobile", "mobile") == 2 && named.() == "Responsive & Accessible" } }
swipe.(160)
expect("a swipe right goes back to step 2") { within.() { current.("intro-mobile", "mobile") == 1 } }
swipe.(60)
expect("a swipe of 60 px stays on the step") { current.("intro-mobile", "mobile") == 1 && opened.("intro-mobile", "mobile") }
expect("the content springs home after a swipe") do
  within.() { js("document.querySelector(#{panel.("intro-mobile", "mobile").to_json}).style.getPropertyValue('--cult-ui-intro-disclosure-swipe')").to_s.then { [ "", "0px" ].include?(_1) } }
end
click "#intro-mobile-mobile-remember"
expect("ticking the drawer's box closes it at once and stores false") do
  within.() { !opened.("intro-mobile", "mobile") } && stored.("feature_intro-demo_mobile") == "false"
end
click text: "Browser Local Storage State"
mobile_row = "#intro-mobile[data-feature-hidden~=\"mobile\"]"
expect("the readout shows Mobile State false") { within.() { js("!!document.querySelector(#{mobile_row.to_json})") } && said.("Mobile State: false") }
click text: "Reset Local Storage", nth: 1
expect("its reset clears the stored value and the readout reads null") do
  within.() { stored.("feature_intro-demo_mobile").nil? && said.("Mobile State: null") }
end
expect("a toast says the mobile storage was cleared") { said.("Mobile storage cleared") }
click start.("intro-mobile")
expect("and Start Demo opens the drawer again") { within.() { opened.("intro-mobile", "mobile") } }
click text: "Skip all", nth: 0
expect("the drawer's Skip all closes it and dispatches skip") do
  within.() { !opened.("intro-mobile", "mobile") } && js("window.introEvents.includes('skip intro-mobile')")
end
forget.()
