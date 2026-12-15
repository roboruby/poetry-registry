# frozen_string_literal: true

# The block at rest: Profile marked as the page in the side list. Wider
# than 768px a navigation row other than Profile shows its demo toast and
# Profile stays marked, choosing Profile does nothing, each Save shows its
# own toast, the search shows its eight entries on focus and filters as
# it is typed, and a checkbox toggles. At a phone's width the tab list
# shows and the side list does not, Account's and Billing's tabs show
# their toasts and say what was asked for, while Profile stays selected
# without ever moving (the tab list is controlled), and nothing is wider
# than the block.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-settings']"
panel = "#{block} .astryx-template-settings-panel"
tabs = "#{block} .astryx-template-settings-tabs"
toast_for = ->(key) { "[data-astryx-template-settings-toast='#{key}']" }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
current = ->(scope) { js("Array.from(document.querySelectorAll(#{"#{scope} [aria-current]".to_json})).map((entry) => entry.getAttribute('data-value') || entry.innerText.trim())") }
inside = lambda do
  js("(() => { const root = document.querySelector(#{block.to_json}); const edge = root.getBoundingClientRect(); " \
     "return Array.from(root.querySelectorAll('*')).filter((element) => element.checkVisibility() && !element.closest('[data-slot=\"astryx-component-tab-list\"] [data-slot=\"astryx-component-tab-list-strip\"]')).every((element) => { const box = element.getBoundingClientRect(); " \
     "return box.width <= 1 || box.height <= 1 || (box.left >= edge.left - 0.5 && box.right <= edge.right + 0.5); }); })()")
end
narrow = js("document.querySelector(#{block.to_json}).getBoundingClientRect().width") <= 768
strip = "#{tabs} [data-slot='astryx-component-tab-list']"
selected_tabs = -> { js("Array.from(document.querySelectorAll(#{"#{tabs} [data-slot='astryx-component-tab-list-tab'][data-selected]".to_json})).map((tab) => tab.dataset.value)") }
js(%(void (() => { window.astryxSettingsAsked = [];
  document.addEventListener("community--astryx-component-tab-list:change", (event) => window.astryxSettingsAsked.push(event.detail.value)); })()))
asked = -> { js("window.astryxSettingsAsked") }

expect("the tab list is controlled, its value Profile") do
  attr(strip, "data-community--astryx-component-tab-list-controlled-value") == "true" &&
    attr(strip, "data-community--astryx-component-tab-list-value-value") == "Profile" && selected_tabs.call == [ "Profile" ]
end

expect("the heading, the search and three sections with their own Saves show") do
  visible?("#{block} h1") && visible?("#settings-search") && count("#{block} [data-astryx-template-settings-toast^='save-']") == 3
end
expect("each section's heading reads as level 2") do
  js("Array.from(document.querySelectorAll(#{"#{block} h3".to_json})).map((heading) => heading.getAttribute('aria-level'))") == %w[2 2 2]
end

# Each Save shows its own toast. A phone's toasts cover the Saves, so each is dismissed first.
clear = lambda do
  js("document.querySelectorAll('#poetry-toaster [data-slot=\"toast-close\"]').forEach((close) => close.click())")
  soon.call { toasts.call.empty? }
end
click("#{block} #{toast_for.('save-basic')}")
expect("the first Save shows its toast") { soon.call { toasts.call.include?("Demo: your basic information would be saved here") } }
clear.call
click("#{block} #{toast_for.('save-password')}")
expect("the second Save shows its toast") { soon.call { toasts.call.include?("Demo: your new password would be saved here") } }
clear.call
click("#{block} #{toast_for.('save-advanced')}")
expect("the third Save shows its toast") { soon.call { toasts.call.include?("Demo: your advanced settings would be saved here") } }
clear.call
click("#{block} #{toast_for.('save-basic')}")
click("#{block} #{toast_for.('save-basic')}")
expect("a second press of a Save replaces its toast") do
  soon.call { toasts.call.count("Demo: your basic information would be saved here") == 1 }
end

# A checkbox toggles.
box = "#settings-data-export"
expect("the checkboxes start unchecked") { attr(box, "aria-checked") == "false" }
click(box)
expect("a checkbox toggles on") { soon.call { attr(box, "aria-checked") == "true" } }
click(box)
expect("and off again") { soon.call { attr(box, "aria-checked") == "false" } }

if narrow
  # --- the phone's form -------------------------------------------------------

  expect("the tab list shows, Profile selected, and the side list does not") do
    soon.call { visible?(tabs) && !visible?(panel) && current.call(tabs) == [ "Profile" ] }
  end
  expect("nothing in the block is wider than the block") { inside.call }
  shot("phone")
  js(%(void (() => { window.astryxSettingsMoves = 0;
    new MutationObserver((records) => { window.astryxSettingsMoves += records.length; })
      .observe(document.querySelector(#{strip.to_json}), { subtree: true, attributes: true, attributeFilter: ["data-selected", "aria-current"] }); })()))
  click("#{tabs} #{toast_for.('nav-account')}")
  expect("Account's tab shows its demo toast") { soon.call { toasts.call.include?("Demo: Account settings would open here") } }
  expect("Profile stays selected") { current.call(tabs) == [ "Profile" ] }
  expect("the press said Account was asked for") { soon.call { asked.call == [ "Account" ] } }
  click("#{tabs} #{toast_for.('nav-billing')}")
  expect("Billing's tab shows its own toast") { soon.call { toasts.call.include?("Demo: Billing settings would open here") } }
  expect("and Profile is still the selected tab, its bar, its value and the Tab stop never having moved") do
    soon.call { asked.call == %w[Account Billing] } && selected_tabs.call == [ "Profile" ] && current.call(tabs) == [ "Profile" ] &&
      attr(strip, "data-community--astryx-component-tab-list-value-value") == "Profile" &&
      attr("#{tabs} [data-slot='astryx-component-tab-list-tab'][data-value='Profile']", "tabindex") == "0" &&
      js("window.astryxSettingsMoves") == 0
  end
  click("#{tabs} [data-slot='astryx-component-tab-list-tab'][data-value='Profile']")
  expect("Profile's own tab shows no toast and stays selected") do
    soon.call { asked.call == %w[Account Billing Profile] } && selected_tabs.call == [ "Profile" ] &&
      !toasts.call.include?("Demo: Profile settings would open here")
  end
  click("#settings-search")
  expect("the search lists its entries and stays in the block") do
    soon.call { count("[role='option']") == 8 } && inside.call
  end
  shot("phone-search")
else
  # --- the wide form ----------------------------------------------------------

  expect("the side list shows with Profile marked as the page, and the tabs do not") do
    soon.call { visible?(panel) && !visible?(tabs) && current.call(panel) == [ "Profile" ] && attr("#{panel} [aria-current]", "aria-current") == "page" }
  end
  click("#{panel} #{toast_for.('nav-account')}")
  expect("Account shows its demo toast") { soon.call { toasts.call.include?("Demo: Account settings would open here") } }
  expect("Profile stays marked") { current.call(panel) == [ "Profile" ] }
  click("#{panel} #{toast_for.('nav-api')}")
  expect("API shows its own toast") { soon.call { toasts.call.include?("Demo: API settings would open here") } }
  toast_count = toasts.call.length
  click(text: "Profile")
  wait(0.5)
  expect("choosing Profile shows no toast") { toasts.call.length == toast_count }
  expect("the hidden tab list still has Profile selected") { selected_tabs.call == [ "Profile" ] && current.call(tabs) == [ "Profile" ] }

  # The search.
  js("void document.getElementById('settings-search').scrollIntoView({ block: 'center' })")
  wait(0.3)
  focus("#settings-search")
  expect("focusing the search shows its eight entries") { soon.call { count("[role='option']") == 8 } }
  shot("search")
  type("pass")
  expect("typing filters by substring") do
    soon.call { js("Array.from(document.querySelectorAll('[role=\"option\"]')).filter((entry) => entry.checkVisibility()).map((entry) => entry.innerText.trim())") == [ "Change password" ] }
  end
  press("Escape")
end
