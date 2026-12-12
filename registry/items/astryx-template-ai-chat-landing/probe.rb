# frozen_string_literal: true

# The landing page at rest: the greeting, the composer with five files in
# its drawer, and four category toggles, none pressed, their suggestions
# hidden. A pressed category shows its four cards and a second press hides
# them. A card writes its prompt into the composer and switches the mode
# to its category. The mode menu's Deep Mode adds /deep-mode to the draft
# and hands focus back to the field; Escape shuts a menu with focus on its
# trigger. The Reference menu adds a mention. A removed file leaves the
# drawer and its count follows; the drawer goes with the last one. The
# Settings rows and a send with no address show their demo toasts.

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

block = "[data-slot='astryx-template-ai-chat-landing']"
field = "#ai-chat-landing-composer-input"
toggle = ->(key) { "#ai-chat-landing-categories [data-slot='toggle'][data-value='#{key}']" }
grid = ->(key) { "#ai-chat-landing-#{key}-suggestions" }
cards = ->(key) { js("document.querySelectorAll(#{"#{grid.(key)} [data-slot='astryx-component-clickable-card-cover']".to_json}).length") }
shown = -> { js("Array.from(document.querySelectorAll('[data-astryx-template-ai-chat-landing-suggestions]')).filter((grid) => !grid.hidden).map((grid) => grid.dataset.astryxTemplateAiChatLandingSuggestions)") }
footer = "#{block} [data-slot='astryx-component-chat-composer-footer-start']"
mode_trigger = "#{footer} [data-slot='dropdown-menu-trigger']"
mode_label = "#{block} [data-community--astryx-template-ai-chat-landing-target='modeLabel']"
mode_icon = -> { js("Array.from(document.querySelectorAll('[data-astryx-template-ai-chat-landing-mode-icon]')).filter((icon) => !icon.hasAttribute('hidden')).map((icon) => icon.dataset.astryxTemplateAiChatLandingModeIcon)") }
reference = "#{block} [data-slot='astryx-component-chat-composer-header-start'] [data-slot='dropdown-menu-trigger']"
drawer = "#ai-chat-landing-files"
tokens = -> { js("document.querySelectorAll(#{"#{drawer} [data-slot='astryx-component-token']".to_json}).length") }
count = "#{drawer} [data-slot='astryx-component-chat-composer-drawer-summary'] [data-slot='badge']"
draft = -> { value(field) }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
# Brings a control into the middle of the frame before a key reaches it.
centre = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  wait(0.2)
end

# --- at rest ---------------------------------------------------------------

expect("at rest no category is pressed and no suggestion shows") do
  js("Array.from(document.querySelectorAll('#ai-chat-landing-categories [data-slot=\"toggle\"]')).every((toggle) => toggle.getAttribute('aria-pressed') === 'false')") &&
    shown.call.empty?
end
expect("the category group is named Category") { attr("#ai-chat-landing-categories", "aria-label") == "Category" }
expect("the mode menu reads Auto with its sparkles") { text(mode_label) == "Auto" && mode_icon.call == [ "auto" ] }
expect("the drawer holds the five files, counted") { tokens.call == 5 && js("document.querySelector(#{count.to_json}).textContent.trim()") == "5" }
expect("the field says Ask anything") { attr(field, "placeholder") == "Ask anything" }

# --- the categories --------------------------------------------------------

click(toggle.("coding"))
expect("Coding shows its four cards") { soon.call { shown.call == [ "coding" ] && visible?(grid.("coding")) && cards.("coding") == 4 } }
expect("and is pressed") { attr(toggle.("coding"), "aria-pressed") == "true" }
click(toggle.("coding"))
expect("a second press on Coding hides them") { soon.call { shown.call.empty? && attr(toggle.("coding"), "aria-pressed") == "false" } }

click(toggle.("writing"))
click(toggle.("research"))
expect("Research in its place swaps the cards") { soon.call { shown.call == [ "research" ] && attr(toggle.("writing"), "aria-pressed") == "false" } }
click("#{grid.('research')} [data-slot='astryx-component-clickable-card-cover'][aria-label='Find best practices']")
expect("a card writes its prompt into the composer") { soon.call { draft.call == "What are the best practices for" } }
expect("and puts the caret in the field") { soon.call { active.include?("Message input") } }
expect("and switches the mode to Research") { soon.call { text(mode_label) == "Research" && mode_icon.call == [ "research" ] && attr(block, "data-mode") == "research" } }
expect("the suggestions stay shown") { shown.call == [ "research" ] }

# --- the mode menu ---------------------------------------------------------

click(mode_trigger)
expect("the mode menu opens on its rows") { soon.call { visible?("[data-astryx-template-ai-chat-landing-command='/deep-mode']") } }
click("[data-astryx-template-ai-chat-landing-command='/deep-mode']")
expect("Deep Mode adds /deep-mode to the draft") { soon.call { draft.call == "What are the best practices for /deep-mode " } }
expect("and hands focus back to the field") { soon.call { active.include?("Message input") } }
expect("and keeps it there once the menu has shut") { stays.call { active.include?("Message input") } }
expect("the mode stays Research") { stays.call { text(mode_label) == "Research" } }

centre.(mode_trigger)
focus(mode_trigger)
press("Enter")
expect("Enter opens the mode menu") { soon.call { visible?("[data-astryx-template-ai-chat-landing-mode='auto']") } }
press("Escape")
expect("Escape shuts it") { soon.call { !visible?("[data-astryx-template-ai-chat-landing-mode='auto']") } }
expect("with focus back on its trigger") { soon.call { js("document.activeElement === document.querySelector(#{mode_trigger.to_json})") } }

click(mode_trigger)
soon.call { visible?("[data-astryx-template-ai-chat-landing-mode='auto']") }
click("[data-astryx-template-ai-chat-landing-mode='auto']")
expect("Auto switches the mode back") { soon.call { text(mode_label) == "Auto" && mode_icon.call == [ "auto" ] } }

# --- a mention -------------------------------------------------------------

expect("the Reference menu's trigger is named") { attr(reference, "aria-label") == "Reference" }
click(reference)
expect("it lists the six people") { soon.call { visible?("[data-astryx-template-ai-chat-landing-mention='cindy']") } }
expect("with their roles") { count("[data-astryx-template-ai-chat-landing-mention] .astryx-component-dropdown-menu-description") == 6 }
click("[data-astryx-template-ai-chat-landing-mention='cindy']")
expect("a person joins the draft as a mention") { soon.call { draft.call.end_with?("/deep-mode @cindy ") } }
expect("with focus in the field") { soon.call { active.include?("Message input") } && stays.call { active.include?("Message input") } }

# --- the files -------------------------------------------------------------

click("#{drawer} [data-slot='astryx-component-token-remove'][aria-label='Remove project_brief.pdf']")
expect("a removed file leaves the drawer") { soon.call { tokens.call == 4 } }
expect("and the count follows") { soon.call { js("document.querySelector(#{count.to_json}).textContent.trim()") == "4" } }
expect("focus moves to the next file's remove button") { soon.call { active.include?("Remove wireframes_v2.fig") } }
4.times { click("#{drawer} [data-slot='astryx-component-token-remove']") }
expect("the drawer goes with the last file") { soon.call { tokens.call.zero? && !visible?(drawer) } }
expect("and the field takes focus") { soon.call { active.include?("Message input") } }

# --- the toasts ------------------------------------------------------------

settings = "#{footer} [data-slot='dropdown-menu-trigger']"
click(settings, nth: 1)
expect("Settings opens on its rows") { soon.call { visible?("[data-astryx-template-ai-chat-landing-toast='preferences']") } }
click("[data-astryx-template-ai-chat-landing-toast='preferences']")
expect("Preferences shows its demo toast") { soon.call { toasts.call.include?("Demo: preferences would open here") } }
click(settings, nth: 1)
soon.call { visible?("[data-astryx-template-ai-chat-landing-toast='preferences']") }
click("[data-astryx-template-ai-chat-landing-toast='preferences']")
expect("a second Preferences replaces the first") { soon.call { toasts.call.count("Demo: preferences would open here") == 1 } }

focus(field)
press("Enter")
expect("a send with no address shows the demo toast in place of posting") do
  soon.call { toasts.call.include?("Demo: the message would be sent here") }
end
expect("and the page stays") { js("location.pathname").end_with?("/items/astryx-template-ai-chat-landing") }

# --- the typed triggers ----------------------------------------------------

focus(field)
press("End")
type(" /su")
expect("typing / opens the commands") { soon.call { visible?("[data-slot='composer-menu-list'][aria-label='Commands']") } }
expect("narrowed to summarize") do
  soon.call { js("Array.from(document.querySelectorAll('[aria-label=\"Commands\"] [role=\"option\"]')).filter((option) => option.checkVisibility()).map((option) => option.innerText.trim().split('\\n')[0])") == [ "summarize" ] }
end
sent = toasts.call.count("Demo: the message would be sent here")
press("Enter")
expect("Enter writes the command into the draft") { soon.call { draft.call.end_with?("/summarize ") } }
expect("and sends nothing") { stays.call { toasts.call.count("Demo: the message would be sent here") <= sent } }
