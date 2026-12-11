# frozen_string_literal: true

# One choice is a role=radiogroup named by its label, one native radio per
# card under one name: the chosen card posts its value, Tab reaches the
# group once (on the chosen card, or with none chosen on the first) and
# leaves it on the next Tab, the arrows move and choose, a click anywhere on
# a card chooses it, and each choice dispatches
# community--astryx-component-selectable-card-group:change. Several are a
# role=group of checkboxes, two on together, posted as name[] after a blank
# name[]. A disabled group's cards stay focusable, take no click, key or
# arrow, and post nothing.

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

prefix = "astryx-selectable-card-group-demo"
plan = "#{prefix}-plan"
shipping = "#{prefix}-shipping"
addons = "#{prefix}-addons"
managed = "#{prefix}-managed"
input = ->(group, value) { "##{group}-#{value} .astryx-component-selectable-card-input" }
card = ->(group, value) { "##{group}-#{value} [data-slot='card']" }
text = ->(group, value) { "##{group}-#{value} [data-slot='astryx-component-text']:last-child" }
checked = ->(group, value) { js(%(document.querySelector(#{input.(group, value).to_json}).checked)) == true }
posted = ->(group, key) { js(%(new FormData(document.getElementById(#{"#{group}-form".to_json})).getAll(#{key.to_json}).join(","))) }
# The card whose input has focus, by the card's id.
active = -> { js(%((() => { const card = document.activeElement?.closest('[data-slot="astryx-component-selectable-card"]'); return card ? card.id : "" })())) }
events = -> { js("window.astryxCardGroupChanges.join(';')") }
submitted = ->(group) { js(%(window.astryxCardGroupSubmits[#{"#{group}-form".to_json}] ?? null)) }
box = ->(sel) { js(%((() => { const r = document.querySelector(#{sel.to_json}).getBoundingClientRect(); return [r.left, r.top, r.width, r.height].map(Math.round) })())) }

# Record what the groups tell the page, and hold every submit back, keeping
# what the form would post.
js(<<~JS)
  void (() => {
    window.astryxCardGroupChanges = []
    window.astryxCardGroupSubmits = {}
    document.addEventListener("community--astryx-component-selectable-card-group:change", (event) => {
      const value = Array.isArray(event.detail.value) ? event.detail.value.join(",") : event.detail.value
      window.astryxCardGroupChanges.push(event.target.id.replace("#{prefix}-", "") + ":" + value)
    })
    document.addEventListener("submit", (event) => {
      event.preventDefault()
      window.astryxCardGroupSubmits[event.target.id] = [...new FormData(event.target)].filter(([key]) => key !== "authenticity_token").map(([key, value]) => key + "=" + value).join("&")
    }, true)
  })()
JS

# The group, its radios and its layout.
expect("one choice is a role=radiogroup named by its label and described by its description") do
  js(%((() => { const group = document.getElementById(#{plan.to_json});
    const name = document.getElementById(group.getAttribute("aria-labelledby"));
    const description = document.getElementById(group.getAttribute("aria-describedby"));
    return [group.getAttribute("role"), name && name.textContent.trim(), description && description.textContent.trim()].join("|") })())) ==
    "radiogroup|Plan|Billed monthly. You can change it at any time."
end
expect("each card is a radio named by its label, all three sharing the group's name") do
  %w[basic pro team].all? { |value| attr(input.(plan, value), "type") == "radio" && attr(input.(plan, value), "name") == "plan" } &&
    attr(input.(plan, "pro"), "aria-label") == "Pro"
end
expect("Pro is chosen at load and the form holds plan=pro alone") do
  checked.(plan, "pro") && !checked.(plan, "basic") && !checked.(plan, "team") && posted.(plan, "plan") == "pro"
end
expect("the cards sit in a row 12px apart, each 180px wide") do
  a = box.(card.(plan, "basic"))
  b = box.(card.(plan, "pro"))
  a[2] == 180 && b[2] == 180 && a[1] == b[1] && b[0] - (a[0] + a[2]) == 12
end
expect("a vertical group stacks its cards 12px apart, none wider than 420px") do
  a = box.(card.(shipping, "standard"))
  b = box.(card.(shipping, "express"))
  a[0] == b[0] && b[1] - (a[1] + a[3]) == 12 && a[2] <= 420 && a[2] == b[2]
end
expect("the shipping card's price stays inside its card") do
  js(%((() => { const card = document.querySelector(#{card.(shipping, "express").to_json}).getBoundingClientRect();
    const price = document.querySelector(#{"##{shipping}-express [data-slot='card-content'] > [data-slot='astryx-component-stack'] > [data-slot='astryx-component-text']".to_json}).getBoundingClientRect();
    return price.right <= card.right && price.left > card.left + card.width / 2 })()))
end
expect("the page is no wider than the window") { js("document.documentElement.scrollWidth <= window.innerWidth") }

# Tab reaches the group once.
js("void (document.activeElement.blur(), window.scrollTo(0, 0))")
press "Tab"
expect("Tab enters the plan group on its chosen card, Pro") { soon.call { active.call == "#{plan}-pro" } }
expect("keyboard focus rings the card 3px out") do
  js(%((() => { const style = getComputedStyle(document.querySelector(#{card.(plan, "pro").to_json}));
    return [style.outlineStyle, style.outlineWidth, style.outlineOffset].join("|") })())) == "solid|2px|3px"
end
press "Tab"
expect("one more Tab leaves it, on to the shipping group's chosen card") { soon.call { active.call == "#{shipping}-standard" } }
@page.keyboard.hold(:Shift) { @page.keyboard.type(:Tab) }
expect("Shift+Tab comes back to Pro") { soon.call { active.call == "#{plan}-pro" } }

# The arrows move and choose.
press "ArrowRight"
expect("ArrowRight moves the choice to Team") { soon.call { active.call == "#{plan}-team" && checked.(plan, "team") && !checked.(plan, "pro") } }
expect("it dispatches change with team from the group") { soon.call { events.call == "plan:team" } }
expect("and the form holds plan=team alone") { posted.(plan, "plan") == "team" }
press "ArrowLeft"
expect("ArrowLeft moves it back to Pro") { soon.call { active.call == "#{plan}-pro" && checked.(plan, "pro") && events.call == "plan:team;plan:pro" } }

# A click anywhere on a card chooses it.
click text.(plan, "basic")
expect("a click on Basic's text chooses Basic") { soon.call { checked.(plan, "basic") && !checked.(plan, "pro") } }
expect("it dispatches change with basic") { soon.call { events.call == "plan:team;plan:pro;plan:basic" } }
click card.(plan, "basic")
expect("a second click on the chosen card keeps it and dispatches nothing") do
  stays.call { checked.(plan, "basic") && events.call == "plan:team;plan:pro;plan:basic" }
end
press "Enter"
expect("Enter on the chosen card changes nothing") { stays.call { checked.(plan, "basic") && events.call.count(";") == 2 } }
js(%(void document.getElementById(#{"#{plan}-form".to_json}).requestSubmit()))
expect("with the submit held back, the form posts plan=basic") { soon.call { submitted.(plan) == "plan=basic" } }

# None chosen: Tab lands on the first card and leaves on the next Tab.
js(%(void document.querySelectorAll(#{"##{plan} .astryx-component-selectable-card-input".to_json}).forEach((radio) => { radio.checked = false })))
# A click on the group's label starts the next Tab from just before the cards.
js("void (document.activeElement.blur(), window.scrollTo(0, 0))")
click "##{plan}-label"
press "Tab"
expect("with none chosen, Tab enters on the first card") { soon.call { active.call == "#{plan}-basic" } }
expect("and the form posts nothing under plan") { posted.(plan, "plan") == "" }
press "Tab"
expect("one more Tab leaves the group") { soon.call { active.call == "#{shipping}-standard" } }

# The vertical group by keyboard.
press "ArrowDown"
expect("ArrowDown in the column moves the choice to Express") do
  soon.call { active.call == "#{shipping}-express" && checked.(shipping, "express") && posted.(shipping, "speed") == "express" }
end

# Several on at once.
expect("several are a role=group of checkboxes posting addons[]") do
  attr("##{addons}", "role") == "group" && attr(input.(addons, "storage"), "type") == "checkbox" && attr(input.(addons, "storage"), "name") == "addons[]"
end
expect("Priority support is on at load, after the blank addons[]") { checked.(addons, "support") && posted.(addons, "addons[]") == ",support" }
js(%(void document.getElementById(#{addons.to_json}).scrollIntoView({ block: "center" })))
click text.(addons, "backups")
expect("a click on Daily backups turns it on beside Priority support") { soon.call { checked.(addons, "backups") && checked.(addons, "support") } }
expect("the change carries both, the newest last") { soon.call { events.call.end_with?("addons:support,backups") } }
click text.(addons, "storage")
expect("a third card joins them, newest last") { soon.call { checked.(addons, "storage") && events.call.end_with?("addons:support,backups,storage") } }
click text.(addons, "support")
expect("a click on Priority support turns it off alone") do
  soon.call { !checked.(addons, "support") && checked.(addons, "backups") && events.call.end_with?("addons:backups,storage") }
end
expect("the form holds the blank, then the cards that are on") { posted.(addons, "addons[]") == ",storage,backups" }

# A disabled group.
expect("a disabled group is aria-disabled, its radios focusable but aria-disabled and out of the form") do
  attr("##{managed}", "aria-disabled") == "true" &&
    %w[basic pro team].all? do |value|
      attr(input.(managed, value), "aria-disabled") == "true" && attr(input.(managed, value), "disabled").nil? &&
        js(%(document.querySelector(#{input.(managed, value).to_json}).form === null))
    end
end
expect("its chosen card shows chosen and the form posts nothing") { checked.(managed, "pro") && posted.(managed, "managed") == "" }
before = events.call
js(%(void document.getElementById(#{managed.to_json}).scrollIntoView({ block: "center" })))
click text.(managed, "basic")
expect("a click on a disabled group's card does not toggle it") { stays.call { checked.(managed, "pro") && !checked.(managed, "basic") && events.call == before } }
focus input.(managed, "pro")
press "ArrowRight"
expect("an arrow in a disabled group chooses nothing") { stays.call { checked.(managed, "pro") && !checked.(managed, "team") && events.call == before } }
focus input.(managed, "pro")
press "Space"
press "Enter"
expect("Space and Enter choose nothing either") { stays.call { checked.(managed, "pro") && events.call == before } }
js(%(void document.getElementById(#{"#{managed}-form".to_json}).requestSubmit()))
expect("with the submit held back, the disabled group's form posts nothing") { soon.call { submitted.(managed) == "" } }
