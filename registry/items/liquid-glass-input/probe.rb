# frozen_string_literal: true

# Both glass fields are Poetry's input group around Poetry's input, and draw
# their glass: marked ready, the canvas first in the field and holding
# pixels, the CSS look gone. Every native attribute reaches the input, and
# the Poetry field's label names it. The website field renders with its
# value, so its clear button is out as a droplet and in the tab order; a
# press on its https:// addon puts the caret in the input. With motion on,
# the droplet's button empties the field and hands the focus back to it,
# the droplet melts in (the core's droplet value follows, the button leaves
# the tab order, its cross fades), and typing brings it out again.
# Submitting the email form empty shakes the whole Poetry field (the
# original's five steps of 2 px in 200 ms), marks and describes the input,
# gives it the focus and brings the valueMissing pill in under the field;
# a wrong address brings the typeMismatch pill as the other goes, and the
# pill goes up and out about two seconds after it came. A right address
# takes the marks away. With motion reduced the field does not shake and
# the pill only fades.
email = "#glass-input-email"
website = "#glass-input-website"
button = "#glass-input-subscribe-button"
clear = '[aria-label="Clear website"]'
host = ->(input) { %{document.querySelector("#{input}").closest('[data-slot="liquid-glass-input"]')} }
field = %{document.querySelector("#{email}").closest('[data-slot="field"]')}
error = ->(flag) { %{#{host.call(email)}.querySelector('[data-slot="liquid-glass-input-error"][data-match="#{flag}"]')} }
pills = ->(flag) { js(%{Array.from(#{error.call(flag)}.querySelectorAll('[data-slot="liquid-glass-input-pill"]')).map((pill) => pill.textContent.trim())}) }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
# How many of a field's canvas pixels are not transparent.
shown = lambda do |input|
  js(<<~JS)
    (() => {
      const canvas = #{host.call(input)}.querySelector('[data-slot="liquid-glass-liquid-glass-canvas"]');
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end
ready = ->(input) { js(%{#{host.call(input)}.hasAttribute("data-liquid-glass-ready")}) }
droplet = ->(input) { js(%{[#{host.call(input)}.dataset.droplet, #{host.call(input)}.getAttribute("data-community--liquid-glass-liquid-glass-droplet-value")]}) }
cross = -> { js(%{(() => { const style = getComputedStyle(document.querySelector('#{clear} [data-slot="liquid-glass-input-cross"]')); return [style.opacity, style.filter]; })()}) }
focused = ->(input) { js(%{document.activeElement === document.querySelector("#{input}")}) }

# The demo has no server to answer its form.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))

expect("both fields are Poetry's input group, the glass's host, around Poetry's input") do
  [ email, website ].all? do |input|
    js(%{(() => { const root = #{host.call(input)}; const control = document.querySelector("#{input}"); return root.classList.contains("cn-input-group") && root.hasAttribute("data-liquid-glass-host") && control.classList.contains("cn-input") && control.dataset.slot === "input-group-control" && control.parentElement === root; })()})
  end
end
expect("both controllers sit on the field: the core's glass and the item's own") do
  js(%{#{host.call(email)}.dataset.controller.split(" ")}) == %w[community--liquid-glass-liquid-glass community--liquid-glass-input]
end
expect("the native attributes reach the input, and the Poetry field's label names it") do
  attr(email, "type") == "email" && attr(email, "name") == "email" && !attr(email, "required").nil? &&
    attr(email, "autocomplete") == "email" && js(%{document.querySelector('label[for="glass-input-email"]').textContent.trim()}) == "Email"
end
[ [ email, "the email field" ], [ website, "the website field" ] ].each do |input, what|
  expect("#{what} draws its glass: marked ready, its canvas first in the field and holding pixels") do
    within.call(8) { ready.call(input) } && js(%(#{host.call(input)}.firstElementChild.dataset.slot === "liquid-glass-liquid-glass-canvas")) &&
      within.call(3) { shown.call(input) > 1000 }
  end
end
note("email canvas pixels", shown.call(email))
expect("once ready, the clear look gives way: the field's background is transparent") do
  js(%{getComputedStyle(#{host.call(email)}).backgroundColor}).match?(/\Argba\(0, 0, 0, 0\)\z|\Atransparent\z/)
end
expect("clear glass on the light stage is light-toned, its text in the foreground colour") do
  js(%(#{host.call(email)}.dataset.liquidGlassTone)) == "light" &&
    js(%{getComputedStyle(#{host.call(email)}).color === getComputedStyle(document.body).color})
end
expect("the field is the original's lg size: 48 px tall, 18 px of padding, text at 16 px") do
  js(%{(() => { const style = getComputedStyle(#{host.call(email)}); return [#{host.call(email)}.offsetHeight, style.paddingLeft, style.fontSize]; })()}) == [ 48, "18px", "16px" ]
end

expect("the website field renders with its droplet out: apart, the core told, the button named and in the tab order") do
  droplet.call(website) == %w[apart apart] && attr(clear, "aria-hidden").nil? && attr(clear, "tabindex").nil? &&
    attr(clear, "data-liquid-glass-drop") == "" && js(%{document.querySelector('#{clear}').parentElement === #{host.call(website)}})
end
expect("the email field has no clear button (clearable: false), and no droplet") do
  js(%{#{host.call(email)}.querySelector('[data-liquid-glass-drop]') === null}) && droplet.call(email) == [ nil, nil ]
end
focus website
press "Tab"
expect("Tab from the website input reaches the clear button") { active.start_with?("button liquid-glass-input-clear") }
js(%{document.activeElement.blur()})
click %([data-slot="input-group-addon"][data-align="inline-start"]), nth: 1
expect("a press on the https:// addon puts the caret in the input") { focused.call(website) }

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
note("the page's data-motion", js("document.documentElement.dataset.motion"))
click clear
expect("the droplet's button empties the field and hands the focus back to it") { value(website) == "" && focused.call(website) }
expect("the droplet melts back in: merged, the core told, the button hidden and out of the tab order") do
  droplet.call(website) == %w[merged merged] && attr(clear, "aria-hidden") == "true" && attr(clear, "tabindex") == "-1"
end
expect("with motion on, its cross fades out into a blur") { within.call(2) { cross.call == [ "0", "blur(6px)" ] } }
type "example.org"
expect("typing brings the droplet out again, and its cross comes in out of the blur") do
  droplet.call(website) == %w[apart apart] && within.call(2) { cross.call == [ "0.7", "blur(0px)" ] || cross.call == [ "0.7", "none" ] }
end
note("the cross once out", cross.call)

# What each message's pill does, kept in the order it happens: on a busy
# machine a frame and a timer come late, so nothing is read at a set time. A
# pill's going is held between two timers set as it comes, which run late with
# the controller's own and still in their order. Its way in is read at both
# ends of its spring, held still for the reading and then let go.
js(<<~JS)
  (() => {
    const host = #{host.call(email)};
    window.liquidGlassPills = {};
    for (const error of host.querySelectorAll('[data-slot="liquid-glass-input-error"]')) {
      const seen = (window.liquidGlassPills[error.dataset.match] = { story: [], gaps: null });
      new MutationObserver(() => {
        if (!error.hasAttribute("data-shown")) return void seen.story.push("goes");
        seen.story.push("comes");
        setTimeout(() => seen.story.push("1.9 s"), 1900);
        setTimeout(() => seen.story.push("2.1 s"), 2100);
        const pill = error.querySelector('[data-slot="liquid-glass-input-pill"]');
        const [coming] = pill.getAnimations();
        if (!coming) return;
        const from = coming.currentTime ?? 0;
        coming.pause();
        seen.gaps = [0, coming.effect.getComputedTiming().endTime - 1].map((time) => {
          coming.currentTime = time;
          return Math.round(pill.getBoundingClientRect().top - host.getBoundingClientRect().bottom);
        });
        coming.currentTime = from;
        coming.play();
      }).observe(error, { attributes: true, attributeFilter: ["data-shown"] });
    }
    return true;
  })()
JS
pill = ->(flag) { js(%(window.liquidGlassPills["#{flag}"])) }
# Whether a message's pill came, stayed its two seconds and went; what it did is then forgotten, for the next one.
goes_in_time = lambda do |flag|
  within.call(15) { pill.call(flag)["story"].size >= 4 && pills.call(flag).empty? }
  story = pill.call(flag)["story"]
  js(%(void window.liquidGlassPills["#{flag}"].story.splice(0)))
  note("what the pill did", story) unless story == [ "comes", "1.9 s", "goes", "2.1 s" ]
  story == [ "comes", "1.9 s", "goes", "2.1 s" ]
end
# A failed submit, clicked from a script so the shake is read while it runs.
shake = lambda do
  js(<<~JS)
    (() => {
      document.querySelector("#{button}").click();
      return #{field}.getAnimations().map((animation) => [animation.playState, animation.effect.getTiming().duration,
        animation.effect.getKeyframes().map((frame) => frame.transform)]);
    })()
  JS
end
running = shake.call
note("the field's animations on the empty submit", running)
expect("submitting empty shakes the whole Poetry field: five steps of 2 px in 200 ms, running") do
  running.any? { |state, duration, frames| state == "running" && duration == 200 && frames == %w[translateX(0px) translateX(-2px) translateX(2px) translateX(-2px) translateX(2px) translateX(0px)] }
end
expect("and the valueMissing pill rises in under the field") { within.call(1) { pills.call("valueMissing") == [ "Enter your email address." ] } }
expect("the input is marked and described by the message, which screen readers get, and it has the focus") do
  attr(email, "aria-invalid") == "true" && attr(email, "aria-describedby").to_s.split.first == js(%{#{error.call("valueMissing")}.querySelector("p").id}) &&
    js(%{#{error.call("valueMissing")}.querySelector("p").hidden}) == false && focused.call(email)
end
expect("the Poetry field is marked invalid, and the message carries data-shown while its pill is in") do
  js(%(#{field}.dataset.invalid)) == "true" && js(%{#{error.call("valueMissing")}.hasAttribute("data-shown")})
end
sleep 0.6
gaps = pill.call("valueMissing")["gaps"]
note("pill's gap under the field, at both ends of its way in", gaps)
expect("the pill comes from below to rest 12 px under the field, as the original's does") { gaps && gaps.first > 24 && gaps.last == 12 }
shot "empty-submit"
expect("the pill goes up and out about two seconds after it came") do
  goes_in_time.call("valueMissing")
end
expect("and data-shown goes with it, while the message stays for screen readers") do
  !js(%{#{error.call("valueMissing")}.hasAttribute("data-shown")}) && js(%{#{error.call("valueMissing")}.querySelector("p").hidden}) == false
end

focus email
type "hollis"
expect("after the failed submit a change is checked again: the typeMismatch message describes the input now") do
  js(%{#{error.call("typeMismatch")}.querySelector("p").hidden}) == false && js(%{#{error.call("valueMissing")}.querySelector("p").hidden}) == true
end
expect("its pill came in with the change, and goes in its time too") { goes_in_time.call("typeMismatch") }
running = shake.call
expect("submitting a wrong address shakes the field again and brings the typeMismatch pill") do
  running.any? { |state, duration, _| state == "running" && duration == 200 } &&
    within.call(1) { pills.call("typeMismatch") == [ "Enter a valid email address." ] } && pills.call("valueMissing").empty?
end
sleep 0.5
shot "wrong-address"
expect("that pill goes again about two seconds later") do
  goes_in_time.call("typeMismatch")
end
type "@example.com"
expect("a right address takes the marks away: the input, its description and the field") do
  attr(email, "aria-invalid").nil? && !attr(email, "aria-describedby").to_s.include?("error") && js(%(#{field}.dataset.invalid)) == "false"
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
js(%{document.querySelector("#{email}").value = ""})
running = shake.call
expect("with motion reduced the field does not shake, and the pill only fades in") do
  running.empty? && within.call(1) { pills.call("valueMissing").size == 1 } &&
    js(%{#{error.call("valueMissing")}.querySelector('[data-slot="liquid-glass-input-pill"]').getAnimations().every((animation) => animation.effect.getKeyframes().every((frame) => !frame.transform))})
end
