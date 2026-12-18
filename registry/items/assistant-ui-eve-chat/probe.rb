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
token = lambda do |name|
  js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(#{name})"; document.body.append(probe);
    const colour = getComputedStyle(probe).color; probe.remove(); return colour })()))
end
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
