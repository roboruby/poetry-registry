# frozen_string_literal: true

# The first composer: Send waits for text, typing hides the placeholder and
# emptying the field brings it back, Ctrl+Enter sends (the post held back
# here) and Enter alone breaks the line, focus in the field brightens the
# rim, and with motion on a keystroke quickens the avatar for a moment.
# The second renders the loading state from the server. Both avatars draw.
composer = "#prompt-composer"
sending = "#prompt-composer-sending"
slot = ->(scope, name) { "#{scope} [data-slot='cult-ui-prompt-composer-#{name}']" }
field = slot.call(composer, "field")
send = "#{slot.call(composer, "send-slot")} button"
placeholder = slot.call(composer, "placeholder")
avatar = "#{composer} [data-slot='cult-ui-ai-blob-warp']"
speed = "data-community--cult-ui-ai-blob-warp-speed-value"
style = ->(selector, property) { js(%{getComputedStyle(document.querySelector(#{selector.to_json})).#{property}}) }
glow = ->(scope) { style.call(slot.call(scope, "glow"), "opacity").to_f }
disabled = ->(selector) { js(%{document.querySelector(#{selector.to_json}).disabled}) }
spelled = ->(selector) { js(%{document.querySelector(#{selector.to_json}).textContent}) }
sends = -> { js("window.composerSends") }
submits = -> { js("window.composerSubmits") }
# Control held as a modifier while Enter is typed.
ctrl_enter = lambda do
  @page.keyboard.hold(:ctrl) { @page.keyboard.type(:enter) }
  sleep 0.2
end
draws = lambda do |scope|
  js(<<~JS)
    (() => {
      const canvas = document.querySelector(#{"#{scope} [data-slot='cult-ui-ai-blob-warp'] canvas".to_json});
      const gl = canvas && canvas.getContext("webgl2");
      return !!(gl && gl.getParameter(gl.CURRENT_PROGRAM));
    })()
  JS
end

js(<<~JS)
  (() => {
    window.composerSends = [];
    window.composerSubmits = 0;
    document.addEventListener("community--cult-ui-prompt-composer:send", (event) => window.composerSends.push(event.detail.value));
    document.addEventListener("submit", (event) => { window.composerSubmits++; event.preventDefault(); }, true);
  })()
JS

wait 0.5
expect("the first avatar draws: its canvas holds the shader's program") { draws.call(composer) }
expect("and so does the loading composer's") { draws.call(sending) }

expect("Send is disabled while the field is blank") { disabled.call(send) }
expect("the placeholder shows over the blank field") { visible?(placeholder) }
expect("spelling Write a prompt…") { spelled.call(placeholder) == "Write a prompt…" }
expect("its letters wait for the ones before them, 18 ms apart") do
  js(%{getComputedStyle(document.querySelectorAll("#{placeholder} > span")[3]).animationDelay}) == "0.054s"
end

resting = glow.call(composer)
note("the rim at rest", resting)
expect("the rim rests at half, dimmed to 0.82 of that under reduced motion") { (resting - 0.41).abs < 0.01 }
focus field
wait 0.4
expect("focus in the field brightens the rim") { (glow.call(composer) - 0.6396).abs < 0.01 }

ctrl_enter.call
expect("Ctrl+Enter in the blank field sends nothing") { sends.call.empty? && submits.call.zero? }

type "Summarise"
expect("typing hides the placeholder") { !visible?(placeholder) }
expect("and enables Send") { !disabled.call(send) }
expect("the root says the field holds text") { attr(composer, "data-empty") == "false" }

press "Enter"
expect("Enter alone breaks the line") { value(field) == "Summarise\n" }
expect("and sends nothing") { sends.call.empty? && submits.call.zero? }

type "this"
ctrl_enter.call
expect("Ctrl+Enter dispatches send with the text") { sends.call == [ "Summarise\nthis" ] }
expect("and submits the form (held back here)") { submits.call == 1 }
expect("a post held back leaves the composer as it was") { attr(composer, "data-loading") == "false" && !disabled.call(send) }
click send
expect("Send does the same") { sends.call.size == 2 && submits.call == 2 }

focus field
"Summarise\nthis".length.times { press "Backspace" }
expect("emptied, the placeholder comes back") { visible?(placeholder) }
expect("and Send is disabled again") { disabled.call(send) }

js("document.documentElement.dataset.motion = 'full'")
type "H"
expect("with motion on, a keystroke quickens the avatar's shader") { attr(avatar, speed) == "2.65" }
expect("and its breath") { style.call("#{avatar} [data-slot='cult-ui-ai-blob-warp-pulse']", "animationDuration") == "2.65s" }
wait 0.6
expect("420 ms after the last keystroke it is back at rest") { attr(avatar, speed) == "1.15" && attr(composer, "data-typing").nil? }
js("delete document.documentElement.dataset.motion")

field_two = slot.call(sending, "field")
expect("the loading composer's surface is busy") { attr(slot.call(sending, "surface"), "aria-busy") == "true" }
expect("its field is read-only") { js(%{document.querySelector(#{field_two.to_json}).readOnly}) }
expect("with its text hidden") { style.call(field_two, "color") == "rgba(0, 0, 0, 0)" }
expect("Sending… is spelled over it") { visible?(slot.call(sending, "loading-line")) && spelled.call(slot.call(sending, "loading-line")) == "Sending…" }
expect("at the demo's pace, 44 ms apart") do
  js(%{getComputedStyle(document.querySelectorAll("#{slot.call(sending, "loading-line")} > span")[2]).animationDelay}) == "0.088s"
end
expect("a spinner holds Send's place") do
  style.call(slot.call(sending, "spinner"), "visibility") == "visible" &&
    style.call(slot.call(sending, "send-slot"), "visibility") == "hidden"
end
expect("the paperclip is disabled while loading") { disabled.call("#{sending} button[aria-label='Attach file']") }
expect("its avatar runs at the loading speed") { attr("#{sending} [data-slot='cult-ui-ai-blob-warp']", speed) == "3.45" }
expect("and breathes every 1.65 s (the breath itself is held under reduced motion)") do
  js(%{getComputedStyle(document.querySelector("#{sending} [data-slot='cult-ui-ai-blob-warp-pulse']")).getPropertyValue("--community-cult-ui-ai-blob-warp-pulse")}) == "1.65s"
end
focus field_two
ctrl_enter.call
expect("Ctrl+Enter while loading sends nothing") { sends.call.size == 2 }
