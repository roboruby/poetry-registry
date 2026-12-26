# The editor loads its engine in the browser, so every check of what it
# does polls with a deadline.
soon = lambda do |seconds = 8, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# The engine's shortcuts take Command on a Mac and Control elsewhere; a
# chord holds that modifier over the key, as a person presses it.
mod = js("/Mac|iPhone|iPad/.test(navigator.platform)") ? :meta : :control
chord = lambda do |key|
  @page.keyboard.type([ mod, key ])
  sleep 0.2
end

notes = "#astryx-rte-release-notes"
root = %([data-slot="astryx-component-richtext-rich-text-editor"]:has(#{notes}))
action = ->(name, scope = root) { %(#{scope} [data-astryx-component-richtext-rich-text-editor-action="#{name}"]) }
panel = "[data-slot=\"popover-content\"]:has(#{notes}-link-url)"
focused = -> { js("document.activeElement && document.activeElement.id") }

expect("every editor on the page mounts") do
  soon.call(40) { js(%(document.querySelectorAll('[data-slot="astryx-component-richtext-rich-text-editor"]:not([data-ready])').length)) == 0 }
end
expect("the release notes editor turns editable") { attr(notes, "contenteditable") == "true" }
expect("undo starts unavailable") { js("document.querySelector(#{action.("undo").to_json}).disabled") }
js("void (window.probeChanges = [], document.addEventListener('community--astryx-component-richtext-rich-text-editor:change', " \
   "(event) => window.probeChanges.push(event.detail.value)))")

click notes
type "Hello team"
expect("typing writes into the document") { soon.call { text(notes) == "Hello team" } }
expect("the placeholder hides once there is text") { soon.call { !visible?(%(#{root} [data-slot="astryx-component-richtext-rich-text-editor-placeholder"])) } }
expect("the hidden field holds the document's JSON") { soon.call { value("#{notes}-value").to_s.include?("Hello team") } }
expect("each change is announced with the JSON") { soon.call { js("window.probeChanges.some((value) => value.includes('Hello team'))") } }
expect("undo turns available") { soon.call { !js("document.querySelector(#{action.("undo").to_json}).disabled") } }

chord.call("b")
expect("the shortcut presses Bold") { soon.call { attr(action.("bold"), "aria-pressed") == "true" } }
type " now"
expect("text typed then is bold") { soon.call { text("#{notes} strong") == "now" } }
click action.("bold")
expect("the toolbar's Bold turns it off") { soon.call { attr(action.("bold"), "aria-pressed") == "false" } }
focus notes
type " plain"
expect("text typed after is not bold") { soon.call { text(notes) == "Hello team now plain" && text("#{notes} strong") == "now" } }

click "#{notes}-block"
expect("the block selector opens") { soon.call { attr("#{notes}-block", "aria-expanded") == "true" } }
click "#{notes}-block-option-1"
expect("choosing Heading 1 makes the line a heading") { soon.call { count("#{notes} h1") == 1 && text("#{notes} h1") == "Hello team now plain" } }
expect("the selector reads Heading 1") { soon.call { text("#{notes}-block-value") == "Heading 1" } }
click action.("undo")
expect("Undo turns the heading back into a paragraph") { soon.call { count("#{notes} h1").zero? && count("#{notes} p") == 1 } }
expect("the selector reads Paragraph again") { soon.call { text("#{notes}-block-value") == "Paragraph" } }

focus notes
press "End"
press "Enter"
type "- first point"
expect("\"- \" starts a bulleted list") { soon.call { text("#{notes} ul li") == "first point" } }
shot("typed")

js("void document.querySelector(#{action.("link").to_json}).scrollIntoView({ block: 'center' })")
wait 0.3
focus notes
chord.call("k")
expect("Cmd/Ctrl+K opens the link popover") { soon.call { visible?(panel) } }
expect("the address field takes focus") { soon.call { focused.call == "astryx-rte-release-notes-link-url" } }
expect("Link shows pressed while it is open") { attr(action.("link"), "aria-pressed") == "true" }
press "Escape"
expect("Escape closes the popover") { soon.call { !visible?(panel) } }
expect("Escape returns focus to the editor") { soon.call { focused.call == "astryx-rte-release-notes" } }

chord.call("k")
expect("the popover opens again") { soon.call { visible?(panel) && focused.call == "astryx-rte-release-notes-link-url" } }
type "javascript:alert(1)"
press "Enter"
expect("a refused address shows its error") { soon.call { visible?("#{notes}-link-error") } }
expect("focus stays in the address field") { focused.call == "astryx-rte-release-notes-link-url" }
js("void document.activeElement.select()")
type "example.com"
press "Enter"
expect("Enter writes the link") { soon.call { count("#{notes} a") == 1 && attr("#{notes} a", "href") == "https://example.com/" } }
expect("the Enter that wrote it does not break the line") { soon.call { count("#{notes} ul li") == 1 && text("#{notes} ul li") == "first pointexample.com" } }
expect("the link opens in a new tab") { attr("#{notes} a", "target") == "_blank" && attr("#{notes} a", "rel") == "noopener noreferrer" }
expect("the popover closes and focus is back in the editor") { soon.call { !visible?(panel) && focused.call == "astryx-rte-release-notes" } }
shot("linked")

press "Home"
press "Tab"
expect("Tab at the start of a line indents and keeps focus in the editor") { soon.call { focused.call == "astryx-rte-release-notes" && count("#{notes} ul ul").positive? } }
press "Escape"
press "Tab"
expect("Escape then Tab moves focus out of the editor") { soon.call { ![ "astryx-rte-release-notes", nil, "" ].include?(focused.call) && active != "body" } }

plan = "#astryx-rte-plan"
click "#{plan} p"
press "End"
type " Docs at https://example.com/docs "
expect("a typed address becomes a link") { soon.call { count(%(#{plan} a[href="https://example.com/docs"])) == 1 } }

task = "[data-astryx-component-richtext-rich-text-editor-task]"
editors = '[data-slot="astryx-component-richtext-rich-text-editor"]'
boxes = ->(id) { %(#{editors}:has(##{id}) .astryx-component-richtext-rich-text-editor-task-box input) }
expect("no list item takes the checkbox role or state") do
  js("document.querySelectorAll(#{"#{editors} li:is([role], [aria-checked], [tabindex])".to_json}).length") == 0
end
expect("each task item owns a real checkbox with no tab stop, named by its text") do
  js("(() => { const items = Array.from(document.querySelectorAll(#{"#{plan} li#{task}".to_json})); return items.length === 2 && " \
     "items.every((item) => { const box = document.getElementById(item.getAttribute('aria-owns')); " \
     "const input = box && box.querySelector('input[type=checkbox]'); " \
     "return Boolean(input) && input.tabIndex === -1 && input.getAttribute('aria-label') === item.textContent.trim(); }); })()")
end
expect("read-only boxes are read-only and disabled ones disabled") do
  js("(() => { const readOnly = Array.from(document.querySelectorAll(#{boxes.("astryx-rte-read-only").to_json})); " \
     "const disabled = Array.from(document.querySelectorAll(#{boxes.("astryx-rte-disabled").to_json})); " \
     "return readOnly.length === 2 && disabled.length === 2 && readOnly.every((input) => input.getAttribute('aria-readonly') === 'true') && " \
     "disabled.every((input) => input.disabled); })()")
end
posted = lambda do |words|
  js("(() => { const find = (node) => node.type === 'listitem' && (node.children || []).some((child) => child.text === #{words.to_json}) ? node : " \
     "(node.children || []).map(find).find(Boolean); const item = find(JSON.parse(document.getElementById('astryx-rte-plan-value').value).root); " \
     "return item ? item.checked : null; })()")
end
expect("the stored check list posts one checked item and one not") { posted.call("Draft the release notes") == true && posted.call("Record the demo") == false }
owned = js("document.querySelector(#{"#{plan} li#{task}:not(.astryx-component-richtext-rich-text-editor-li-checked)".to_json}).getAttribute('aria-owns')")
click "##{owned} input"
expect("toggling the checkbox checks the item in the posted value") { soon.call { posted.call("Record the demo") == true } }
expect("the item and its box show it checked") do
  soon.call { js("document.getElementById(#{owned.to_json}).querySelector('input').checked") && count("#{plan} li#{task}.astryx-component-richtext-rich-text-editor-li-checked") == 2 }
end
click text: "Record the demo"
chord.call(:enter)
expect("Mod+Enter in the item unchecks it") do
  soon.call { posted.call("Record the demo") == false && !js("document.getElementById(#{owned.to_json}).querySelector('input').checked") }
end

expect("read-only keeps the document in the tab order and announces it") do
  attr("#astryx-rte-read-only", "contenteditable") == "false" && attr("#astryx-rte-read-only", "tabindex") == "0" &&
    attr("#astryx-rte-read-only", "aria-readonly") == "true"
end
expect("disabled takes the document out of the tab order") do
  attr("#astryx-rte-disabled", "contenteditable") == "false" && attr("#astryx-rte-disabled", "tabindex") == "-1" &&
    attr("#astryx-rte-disabled", "aria-disabled") == "true"
end
expect("disabled posts nothing") { js("document.querySelectorAll('[name=\"archived_plan\"], #astryx-rte-disabled-value[name]').length") == 0 }

bio = "#astryx-rte-bio"
counter = %([data-slot="astryx-component-richtext-rich-text-editor"]:has(#{bio}) [data-slot="astryx-component-richtext-rich-text-editor-counter"])
used = %(#{counter} [data-slot="astryx-component-richtext-rich-text-editor-count"])
expect("the counter reads the stored bio's length") { text(used) == "112/140" }
click "#{bio} p"
press "End"
type " Previously at a studio in Lisbon."
expect("typing past the limit turns the counter to the error colour") { soon.call { text(used) == "146/140" && !attr(counter, "data-over").nil? } }
expect("it says how far over the limit it is") do
  soon.call { js("document.querySelector(#{%(#{counter} [data-slot="astryx-component-richtext-rich-text-editor-counter-live"]).to_json}).textContent") == "6 characters over the limit" }
end
