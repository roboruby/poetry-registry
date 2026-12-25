# frozen_string_literal: true

# The composer is a dropzone: files dragged over it dash its border in the
# ring colour on an accent wash, leaving takes that off, and files dropped
# there join its file input, which sends them with the message.
shell = '#eve-complete [data-slot="assistant-ui-eve-chat-composer-shell"]'
drag = lambda do |type, names|
  js(<<~JS)
    (() => {
      const transfer = new DataTransfer()
      const names = #{names.to_json}
      names.forEach((name) => transfer.items.add(new File(["sample"], name, { type: "text/plain" })))
      const event = new DragEvent(#{type.to_json}, { bubbles: true, cancelable: true, dataTransfer: transfer })
      document.querySelector(#{shell.to_json}).dispatchEvent(event)
      return event.defaultPrevented
    })()
  JS
end
dragging = -> { attr(shell, "data-dragging") }
look = ->(property) { js(%(getComputedStyle(document.querySelector(#{shell.to_json}))[#{property.to_json}])) }
files = -> { js(%(Array.from(document.querySelector(#{shell.to_json}).querySelector('input[type="file"]').files).map((file) => file.name))) }

expect("the composer is not a dropzone at rest") { dragging.call.nil? && look.call("borderTopStyle") == "solid" }
expect("a file dragged in is accepted") { drag.call("dragenter", [ "notes.txt" ]) }
expect("and marks the composer as dragging") { dragging.call == "true" }
wait 0.3 # the border colour eases over 150 ms
expect("its border turns dashed") { look.call("borderTopStyle") == "dashed" }
expect("in the ring colour") do
  look.call("borderTopColor") == js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(--ring)";
    document.body.append(probe); const colour = getComputedStyle(probe).color; probe.remove(); return colour })()))
end
js(%(void document.querySelector(#{shell.to_json}).scrollIntoView({ block: "center" })))
shot "dragging"
drag.call("dragleave", [ "notes.txt" ])
expect("leaving takes the dragging look off") { dragging.call.nil? }

drag.call("dragover", [ "notes.txt" ])
expect("a file dropped there is taken") { drag.call("drop", [ "notes.txt" ]) }
expect("drops the dragging look") { dragging.call.nil? }
expect("and goes into the composer's file input") { files.call == [ "notes.txt" ] }
drag.call("drop", [ "plan.txt", "list.txt" ])
expect("a second drop joins the files already there") { files.call == %w[notes.txt plan.txt list.txt] }

expect("a drag with no files is left to the browser") do
  js(<<~JS) == false
    (() => {
      const transfer = new DataTransfer()
      transfer.setData("text/plain", "words")
      const event = new DragEvent("dragover", { bubbles: true, cancelable: true, dataTransfer: transfer })
      document.querySelector(#{shell.to_json}).dispatchEvent(event)
      return event.defaultPrevented
    })()
  JS
end

# A turn's action bar, unless the turn is the last, is out of sight until
# the turn is hovered and goes at once when the pointer leaves, as the
# original's autohide "not-last"; focus in it, or its menu open, keeps it.
bar = ->(chat, id) { %(##{chat} [data-message-id="#{chat}-#{id}"] [data-slot="assistant-ui-eve-chat-action-bar"]) }
shown_bar = ->(selector) { js(%(getComputedStyle(document.querySelector('#{selector}')).opacity)) == "1" }
composer = '#eve-complete [data-slot="assistant-ui-eve-chat-composer-shell"] textarea'
hover composer
expect("a turn that is not the last keeps its action bar out of sight") { !shown_bar.call(bar.call("eve-complete", "m1")) }
expect("the last turn's shows") { shown_bar.call(bar.call("eve-complete", "m2")) }
hover %(#eve-complete [data-message-id="eve-complete-m1"] [data-slot="assistant-ui-eve-chat-text"])
expect("hovering the turn shows it") { shown_bar.call(bar.call("eve-complete", "m1")) }
hover composer
expect("and it goes at once when the pointer leaves") do
  !shown_bar.call(bar.call("eve-complete", "m1")) &&
    js(%(document.querySelector('#{bar.call("eve-complete", "m1")}').getAnimations().length)).zero?
end
focus %(#{bar.call("eve-complete", "m1")} button)
expect("focus in it shows it") { shown_bar.call(bar.call("eve-complete", "m1")) }
click %(#{bar.call("eve-complete", "m1")} [aria-haspopup])
hover composer
expect("and so does its menu open") { shown_bar.call(bar.call("eve-complete", "m1")) }
press "Escape"
expect("a turn another tab is writing has no action bar") { js(%(document.querySelector('#{bar.call("eve-elsewhere", "m2")}'))).nil? }

# More is one button: it opens the menu and wears the tooltip its
# neighbours wear. The bubble shows on hover and on keyboard focus, goes
# with the press that opens the menu, and is back when the closing menu
# hands focus to the button, as the original's. An open panel is moved to
# the body, so each is found from its button by id, never by its place.
more = %(#{bar.call("eve-complete", "m2")} button[aria-haspopup="menu"])
refresh = %(#{bar.call("eve-complete", "m2")} button[aria-label="Refresh"])
more_button = "document.querySelector(#{more.to_json})"
tip_box = %(#{more_button}.closest('[data-slot="tooltip-trigger"]'))
bubble = ->(button) { %(document.getElementById(document.querySelector(#{button.to_json}).closest('[data-slot="tooltip-trigger"]').id.replace(/-trigger$/, "-content"))) }
more_tip = bubble.call(more)
more_menu = %(document.getElementById(#{more_button}.getAttribute("aria-controls")))
shown = ->(panel) { js("(() => { const panel = #{panel}; return panel.hasAttribute('data-open') && !panel.hidden && panel.getBoundingClientRect().height > 0 })()") }
tip_shown = -> { shown.call(more_tip) }
menu_shown = -> { shown.call(more_menu) }
on_more = -> { js("document.activeElement === #{more_button}") }
# A bubble's gap under its button and its offset from the button's centre.
under = lambda do |button|
  js(<<~JS)
    (() => {
      const button = document.querySelector(#{button.to_json}).getBoundingClientRect(), bubble = #{bubble.call(button)}.getBoundingClientRect()
      return [bubble.top - button.bottom, (bubble.left + bubble.right) / 2 - (button.left + button.right) / 2]
    })()
  JS
end
token = lambda do |name|
  js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(#{name})"; document.body.append(probe);
    const colour = getComputedStyle(probe).color; probe.remove(); return colour })()))
end

# The pointer on an element with the page left where it is. hover and
# click bring their target to the middle of the window first, and a
# tooltip closes when what holds its trigger scrolls: on a busy machine
# that scroll can land after the bubble opened.
middle = ->(selector) { js("((box) => [box.x + box.width / 2, box.y + box.height / 2])(document.querySelector(#{selector.to_json}).getBoundingClientRect())") }
rest_on = lambda do |selector, nudge = 0|
  x, y = middle.call(selector)
  @page.mouse.move(x: x + nudge, y: y + nudge)
  sleep 0.3
end
press_on = lambda do |selector|
  x, y = middle.call(selector)
  @page.mouse.move(x: x, y: y)
  sleep 0.3
  @page.mouse.click(x: x, y: y)
  sleep 0.3
end
# What a panel leaves behind as it closes arrives once its exit has run
# (focus goes back to the button then), and a busy machine runs it late:
# asked for up to two seconds.
soon = lambda do |&state|
  20.times.any? do
    held = state.call
    sleep 0.1 unless held
    held
  end
end

hover more
wait 1
rest_on.call(composer)
wait 0.5
expect("at rest More has one name, no description and no bubble") do
  attr(more, "aria-label") == "More" && text(more) == "" && attr(more, "aria-describedby").nil? && attr(more, "title").nil? &&
    !tip_shown.call && !menu_shown.call
end
expect("the tooltip's trigger is a box the size of the button") do
  js("((box, button) => [box.x, box.y, box.width, box.height].join() === [button.x, button.y, button.width, button.height].join())" \
     "(#{tip_box}.getBoundingClientRect(), #{more_button}.getBoundingClientRect())")
end
rest_on.call(refresh)
beside = nil
soon.call { (beside = under.call(refresh))[0].positive? }
rest_on.call(more)
expect("the pointer on More shows its bubble, which says More") do
  soon.call { tip_shown.call } && js("#{more_tip}.getAttribute('role')") == "tooltip" && js("#{more_tip}.innerText.trim()") == "More"
end
place = nil
expect("under the button and centred on it, as far below as its neighbour's") do
  soon.call { (place = under.call(more))[0].positive? && (place[0] - beside[0]).abs <= 0.5 && place[1].abs <= 1 }
end
note "the bubble's gap under More and its offset from the button's centre, and Refresh's", [ place, beside ]
expect("the bubble is not the button's description, which would say its name twice") { attr(more, "aria-describedby").nil? }
press_on.call(more)
expect("a press opens the menu and takes the bubble away") do
  soon.call { menu_shown.call && !tip_shown.call } && attr(more, "aria-expanded") == "true" && js("#{more_menu}.innerText.trim()") == "Export as Markdown"
end
expect("the menu opens 6px under the button, from its left edge") do
  soon.call do
    js("((menu, button) => Math.abs(menu.top - button.bottom - 6) <= 1 && Math.abs(menu.left - button.left) <= 1)" \
       "(#{more_menu}.getBoundingClientRect(), #{more_button}.getBoundingClientRect())")
  end
end
expect("the button is tinted while its menu is open") { soon.call { js("getComputedStyle(#{more_button}).backgroundColor") == token.call("--accent") } }
rest_on.call(more, 3)
wait 0.3
expect("the bubble stays away while the menu is open, though the pointer moves on the button") { menu_shown.call && !tip_shown.call }
press "Escape"
expect("Escape closes the menu and gives focus back to More, and the bubble is back") do
  soon.call { !menu_shown.call && on_more.call && tip_shown.call } && attr(more, "aria-expanded") == "false"
end
press "Escape"
expect("a second Escape takes the bubble away and leaves focus on More") { soon.call { !tip_shown.call } && on_more.call }

# The same from the keyboard, the pointer elsewhere.
rest_on.call(composer)
wait 0.5
focus refresh
press "Tab"
expect("Tab from Refresh lands on More and shows its bubble at once") do
  soon.call { on_more.call && tip_shown.call } && js("#{more_tip}.getAttribute('data-instant')") == "focus"
end
[ [ "Enter", "Enter" ], [ " ", "Space" ], [ "ArrowDown", "the Down arrow" ] ].each do |key, name|
  press key
  expect("#{name} opens the menu on its first row and takes the bubble away") do
    soon.call { menu_shown.call && !tip_shown.call && js("document.activeElement === #{more_menu}.querySelector('[role=\"menuitem\"]')") }
  end
  press "Escape"
  expect("Escape after #{name} closes the menu, focus is on More again and the bubble is back") do
    soon.call { !menu_shown.call && on_more.call && tip_shown.call }
  end
end
press "Escape"
expect("and Escape once more takes the bubble away") { soon.call { !tip_shown.call } && on_more.call }
js("void #{more_button}.blur()")

# The jump-to-latest button sits where the original's does: centred, 14px
# above the first follow-up (or the composer).
js(%(void (document.querySelector('#eve-complete [data-slot="message-scroller-viewport"]').scrollTop = 0)))
wait 0.8
expect("scrolled up, the jump-to-latest button shows") { attr('#eve-complete [data-slot="message-scroller-button"]', "data-active") == "true" }
place = js(<<~JS)
  (() => {
    const button = document.querySelector('#eve-complete [data-slot="message-scroller-button"]').getBoundingClientRect()
    const footer = document.querySelector('#eve-complete [data-slot="assistant-ui-eve-chat-footer"]')
    const first = footer.querySelector("button").getBoundingClientRect()
    const column = footer.getBoundingClientRect()
    return [first.top - button.bottom, (button.left + button.right) / 2 - (column.left + column.right) / 2]
  })()
JS
note "the button's gap above the first follow-up and its offset from the column's centre", place
expect("14px above the follow-ups, centred on the column") { (place[0] - 14).abs <= 1 && place[1].abs <= 1 }

# A session still fetching its history shows the skeleton, not the welcome.
expect("a loading session shows the history skeleton") do
  visible?('#eve-loading [data-slot="assistant-ui-eve-chat-history-skeleton"]') &&
    attr('#eve-loading [data-slot="assistant-ui-eve-chat-history-skeleton"]', "role") == "status" &&
    text('#eve-loading [data-slot="assistant-ui-eve-chat-history-skeleton"] .sr-only') == "Loading conversation"
end
expect("and no welcome") { !text("#eve-loading").include?("How can I help you today?") }

# Resume stands in for Send while the composer is empty and the last
# turn's run stopped before it finished.
resume = '#eve-interrupted [data-slot="assistant-ui-eve-chat-resume"] button'
send_button = '#eve-interrupted [data-slot="assistant-ui-eve-chat-send"] button'
expect("an interrupted run offers Resume in the empty composer") { visible?(resume) && !visible?(send_button) }
expect("which posts the turn to resume") do
  attr(resume, "formaction") == "/eve/run/resume" && attr(resume, "name") == "message_id" && attr(resume, "value") == "eve-interrupted-m2"
end
focus '#eve-interrupted [data-slot="assistant-ui-eve-chat-composer-shell"] textarea'
type "And dinner?"
expect("typing brings Send back") { visible?(send_button) && !visible?(resume) }

# The overrides: by default a data part draws nothing and a call with a
# nested conversation is one more tool call; given, they draw.
expect("by default a data part draws nothing") { count('#eve-complete [data-slot="assistant-ui-eve-chat-data"]').zero? }
expect("and the sub-agent's call is one more tool call") { text('#eve-complete [data-message-id="eve-complete-m1"] [data-slot="assistant-ui-eve-chat-tool-group"] button').start_with?("4 tool calls") }
expect("with a renderer the data part draws") { text('#eve-elsewhere [data-slot="eve-demo-forecast"]').start_with?("Saturday: Sunny, 24°C") }
expect("with task_group the call draws as a task") do
  text('#eve-elsewhere [data-slot="eve-demo-task-group"]').start_with?("Check which viewpoints are quiet at sunrise") &&
    text('#eve-elsewhere [data-message-id="eve-elsewhere-m1"] [data-slot="assistant-ui-eve-chat-tool-group"] button').start_with?("3 tool calls")
end
expect("composer_extra sits beside the attach button") { count('#eve-elsewhere [data-slot="assistant-ui-eve-chat-composer-start"] button').positive? }

# Load earlier: its label while the request runs, its status, and focus on
# when the last page takes it away.
earlier = "#eve-complete-load-earlier"
expect("the transcript opens on Load earlier messages") { text(earlier) == "Load earlier messages" }
js(%(void document.querySelector('#{earlier}').setAttribute("aria-busy", "true")))
js(%(void document.querySelector('#{earlier}').dispatchEvent(new CustomEvent("turbo:submit-start", { bubbles: true }))))
expect("while it loads it says so") do
  text(earlier) == "Loading earlier messages" && text('#eve-complete-earlier [role="status"]') == "Loading earlier messages"
end
js(%(void document.querySelector('#{earlier}').removeAttribute("aria-busy")))
js(%(void document.querySelector('#{earlier}').dispatchEvent(new CustomEvent("turbo:submit-end", { bubbles: true }))))
focus "#{earlier} button"
js(%(void document.querySelector('#{earlier}').remove()))
wait 0.2
expect("on the last page focus goes on to the next control") { js(%(document.activeElement.closest("[data-message-id]")?.dataset.messageId)) == "eve-complete-u1" }

# Dictation: with dictation: true the composer has the original's
# microphone, Poetry's dictation controller over the browser's speech
# recognition. Headless Chrome's recognizer cannot hear, so the page is
# given a scripted one: the steps say when it starts listening, what it
# hears and when it ends.
js(<<~JS)
  (() => {
    window.SpeechRecognition = class {
      constructor() { window.__recognizer = this; this.calls = [] }
      start() { this.calls.push("start") }
      stop() { this.calls.push("stop") }
      abort() { this.calls.push("abort") }
      hears(...phrases) {
        this.onresult({ results: phrases.map(([transcript, isFinal]) => Object.assign([{ transcript }], { isFinal })) })
      }
    }
  })()
JS
dictating = "#eve-complete [data-slot='assistant-ui-eve-chat-composer']"
mic = "#{dictating} [data-slot='assistant-ui-eve-chat-dictate'] button"
mic_field = "#{dictating} textarea"
mic_button = "document.querySelector(#{mic.to_json})"
calls = -> { js("window.__recognizer.calls") }
tooltip = -> { js(%(document.getElementById(#{mic_button}.id.replace(/-trigger$/, "-content")).textContent.trim())) }
ink = -> { js("getComputedStyle(#{mic_button}).color") }
glyph = ->(position) { visible?("#{mic} svg:#{position}-of-type") }

expect("a running session's composer offers the microphone beside Stop") do
  visible?("#eve-running [data-slot='assistant-ui-eve-chat-dictate'] button") && visible?("#eve-running [data-slot='assistant-ui-eve-chat-composer'] button[aria-label='Stop generating']")
end
hover mic_field
wait 0.3
expect("at rest it is the microphone, named Voice input, in the muted colour") do
  attr(mic, "aria-pressed") == "false" && attr(mic, "aria-label") == "Voice input" && glyph.call("first") && !glyph.call("last") &&
    ink.call == token.call("--muted-foreground")
end
expect("with its Voice input tooltip") { tooltip.call == "Voice input" }
js(%(void (document.querySelector(#{mic_field.to_json}).value = "")))
focus mic_field
click mic
expect("a press leaves focus in the field and starts the recognizer") do
  js("document.activeElement === document.querySelector(#{mic_field.to_json})") && calls.call == [ "start" ]
end
js("window.__recognizer.onstart()")
hover mic_field
wait 0.3
expect("listening, it is the stop button: pressed, its name kept, a filled square in the destructive colour") do
  attr(mic, "aria-pressed") == "true" && attr(mic, "aria-label") == "Voice input" && !glyph.call("first") && glyph.call("last") &&
    ink.call == token.call("--destructive")
end
expect("with its Stop dictation tooltip") { tooltip.call == "Stop dictation" }
hover mic
wait 0.3
expect("hovered, it takes the ghost hover as the original's stop button does") { ink.call == token.call("--accent-foreground") }
hover mic_field
js(%(window.__recognizer.hears(["Which beach is quietest", true])))
expect("what it hears is written in the field") { value(mic_field) == "Which beach is quietest" }
click mic
js("window.__recognizer.onend()")
expect("a second press stops it, and it is the microphone again") do
  calls.call == %w[start stop] && attr(mic, "aria-pressed") == "false" && attr(mic, "aria-label") == "Voice input" && glyph.call("first")
end
click mic
js("window.__recognizer.onstart()")
focus mic_field
type "?"
expect("typing while it listens ends it and keeps what was typed") do
  calls.call == %w[start abort] && attr(mic, "aria-pressed") == "false" && value(mic_field) == "Which beach is quietest?"
end
dictation_status = "#{dictating} [data-slot='assistant-ui-eve-chat-dictation-status']"
click mic
js(%(window.__recognizer.onerror({ error: "not-allowed" })))
js("window.__recognizer.onend()")
expect("a refused microphone says why under the composer, inside its form, and the button is released") do
  visible?(dictation_status) && attr(dictation_status, "role") == "alert" &&
    text(dictation_status).start_with?("The microphone was not allowed") && attr(mic, "aria-pressed") == "false"
end

# The composer's attachment tiles sit inside the message form. A tile's
# remove submits that form as a DELETE of its attachment: _method is the
# button's own name and value and the id is in the URL, so Send carries
# neither. Each submission is held back and read.
js(<<~JS)
  (() => {
    window.__submits = []
    document.addEventListener("submit", (event) => {
      event.preventDefault()
      const form = event.target, by = event.submitter
      const action = new URL(by?.hasAttribute("formaction") ? by.formAction : form.action)
      window.__submits.push({ slot: form.dataset.slot || null, method: (by?.getAttribute("formmethod") || form.method).toLowerCase(),
                              path: action.pathname, query: action.search,
                              fields: Array.from(new FormData(form, by)).map(([name, value]) => [name, typeof value === "string" ? value : "(file)"]) })
    }, true)
  })()
JS
submitted = -> { js("window.__submits") }
field_names = ->(entry) { entry["fields"].map(&:first) }
tile_remove = "#{dictating} [data-slot='assistant-ui-attachment-remove'] button"
expect("the tile's remove is a submit button of the message form, with no form of its own") do
  js(%(document.querySelector(#{tile_remove.to_json}).form === document.querySelector(#{dictating.to_json}))) &&
    attr(tile_remove, "type") == "submit" && js(%(document.querySelectorAll("#eve-complete [data-slot='assistant-ui-attachment'] form").length)).zero?
end
focus mic_field
type " Thanks"
click "#{dictating} [data-slot='assistant-ui-eve-chat-send'] button"
expect("Send submits the message alone, a POST with no _method or attachment_id") do
  entry = submitted.call.last
  submitted.call.size == 1 && entry["slot"] == "assistant-ui-eve-chat-composer" && entry["method"] == "post" &&
    entry["path"] == "/eve/messages" && entry["query"] == "" && field_names.call(entry).include?("message[text]") &&
    (field_names.call(entry) & %w[_method attachment_id]).empty?
end
click tile_remove
expect("the tile's remove sends one POST with _method=delete to the remove URL with its attachment's id") do
  entry = submitted.call.last
  submitted.call.size == 2 && entry["method"] == "post" && entry["path"] == "/eve/attachments" &&
    entry["query"] == "?attachment_id=d1" && entry["fields"].include?(%w[_method delete])
end
focus tile_remove
press "Enter"
expect("Enter on the tile's remove sends the same, once") do
  entry = submitted.call.last
  submitted.call.size == 3 && entry["query"] == "?attachment_id=d1" && entry["fields"].include?(%w[_method delete])
end
expect("without dictation: the composer has no microphone and no dictation") do
  js(%(document.querySelectorAll("#eve-empty [data-slot='assistant-ui-eve-chat-dictate']").length)).zero? &&
    js(%(document.querySelector("#eve-empty [data-slot='assistant-ui-eve-chat-composer']").hasAttribute("data-controller"))) == false
end
