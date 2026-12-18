# frozen_string_literal: true

# Dictation: with dictation: true the composer has the original's
# microphone, Poetry's dictation controller over the browser's speech
# recognition. Headless Chrome's recognizer cannot hear, so the page is
# given a scripted one: the steps say when it starts listening, what it
# hears and when it ends.
scripted = <<~JS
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
composer = "#thread-complete [data-slot='assistant-ui-thread-composer']"
mic = "#{composer} [data-slot='assistant-ui-thread-dictate'] button"
field = "#{composer} textarea"
status_line = "#{composer} [data-slot='assistant-ui-thread-dictation-status']"
button = "document.querySelector(#{mic.to_json})"
calls = -> { js("window.__recognizer.calls") }
tooltip = -> { js(%(document.getElementById(#{button}.id.replace(/-trigger$/, "-content")).textContent.trim())) }
ink = -> { js("getComputedStyle(#{button}).color") }
token = lambda do |name|
  js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(#{name})"; document.body.append(probe);
    const colour = getComputedStyle(probe).color; probe.remove(); return colour })()))
end
glyph = ->(position) { visible?("#{mic} svg:#{position}-of-type") }

expect("the composer offers a microphone where the browser can recognize speech") { visible?(mic) }
hover field
expect("at rest it is the microphone: not pressed, named Voice input") do
  attr(mic, "aria-pressed") == "false" && attr(mic, "aria-label") == "Voice input" && glyph.call("first") && !glyph.call("last")
end
wait 0.3
expect("in the muted colour") { ink.call == token.call("--muted-foreground") }
hover mic
expect("its tooltip says Voice input") { tooltip.call == "Voice input" && visible?("[role='tooltip'][data-open]") }

js(scripted)
focus field
type "Thanks."
click mic
expect("a press leaves focus in the field") { js("document.activeElement === document.querySelector(#{field.to_json})") }
expect("and starts the recognizer, not yet pressed: the browser asks for the microphone first") do
  calls.call == [ "start" ] && attr(mic, "aria-pressed") == "false"
end
js("window.__recognizer.onstart()")
hover field
expect("listening, it is pressed, and its name stays Voice input") { attr(mic, "aria-pressed") == "true" && attr(mic, "aria-label") == "Voice input" }
expect("the stop look: a filled square in place of the microphone") { !glyph.call("first") && glyph.call("last") }
wait 0.3
expect("in the destructive colour") { ink.call == token.call("--destructive") }
expect("its tooltip says Stop dictation") { tooltip.call == "Stop dictation" }
hover mic
wait 0.3
expect("hovered, it takes the ghost hover as the original's stop button does") do
  ink.call == token.call("--accent-foreground") &&
    js("getComputedStyle(#{button}).backgroundColor") == js(%((() => { const probe = document.createElement("span");
      probe.style.backgroundColor = "var(--accent)"; document.body.append(probe); const colour = getComputedStyle(probe).backgroundColor;
      probe.remove(); return colour })()))
end
hover field
js(%(window.__recognizer.hears(["now plot", false])))
js(%(window.__recognizer.hears(["Now plot it by month", true])))
expect("what it hears is written after the caret's text") { value(field) == "Thanks. Now plot it by month" }
js(%(void document.querySelector(#{composer.to_json}).scrollIntoView({ block: "center" })))
shot "dictating"

click mic
expect("a second press stops the recognizer") { calls.call == %w[start stop] }
js("window.__recognizer.onend()")
hover field
expect("stopped, it is the microphone again") do
  attr(mic, "aria-pressed") == "false" && attr(mic, "aria-label") == "Voice input" && glyph.call("first") && !glyph.call("last")
end
expect("with its Voice input tooltip") { tooltip.call == "Voice input" }
expect("and the words stay in the field") { value(field) == "Thanks. Now plot it by month" }

click mic
js("window.__recognizer.onstart()")
focus field
type " please"
expect("typing while it listens ends it at once") { calls.call == %w[start abort] && attr(mic, "aria-pressed") == "false" }
expect("and keeps the field as typed") { value(field) == "Thanks. Now plot it by month please" }

js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
click mic
js("window.__recognizer.onstart()")
focus field
press "Enter"
expect("a message that goes ends it") { calls.call == %w[start abort] && attr(mic, "aria-pressed") == "false" }

click mic
js(%(window.__recognizer.onerror({ error: "not-allowed" })))
js("window.__recognizer.onend()")
expect("a refused microphone says why under the composer") do
  visible?(status_line) && attr(status_line, "role") == "alert" && text(status_line).start_with?("The microphone was not allowed")
end
expect("and leaves the button unpressed") { attr(mic, "aria-pressed") == "false" }
click mic
expect("the next press clears it") { !visible?(status_line) }
js("window.__recognizer.onend()")

# Typed or dictated, the starter suggestions give way to the draft.
empty = "#thread-empty [data-slot='assistant-ui-thread-composer']"
click "#{empty} [data-slot='assistant-ui-thread-dictate'] button"
js("window.__recognizer.onstart()")
js(%(window.__recognizer.hears(["What changed this week", true])))
expect("dictating into an empty thread hides the starter suggestions") do
  value("#{empty} textarea") == "What changed this week" && !visible?("#thread-empty [data-slot='assistant-ui-thread-suggestions']")
end
click "#{empty} [data-slot='assistant-ui-thread-dictate'] button"
js("window.__recognizer.onend()")

# Where the browser has no recognizer the microphone stays hidden (a
# morph has the controller write its state again).
js(<<~JS)
  (() => {
    window.__engines = [window.SpeechRecognition, window.webkitSpeechRecognition]
    delete window.SpeechRecognition
    delete window.webkitSpeechRecognition
    document.querySelector(#{composer.to_json}).dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))
  })()
JS
expect("a browser with no speech recognition shows no microphone") { !visible?(mic) && attr(mic, "hidden") }
js(<<~JS)
  (() => {
    [window.SpeechRecognition, window.webkitSpeechRecognition] = window.__engines
    document.querySelector(#{composer.to_json}).dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }))
  })()
JS
expect("and one that has it shows it again") { visible?(mic) }

expect("without dictation: the composer has no microphone and no dictation") do
  js(%(document.querySelectorAll("#thread-interrupted [data-slot='assistant-ui-thread-dictate']").length)).zero? &&
    js(%(document.querySelector("#thread-interrupted [data-slot='assistant-ui-thread-composer']").hasAttribute("data-controller"))) == false
end
