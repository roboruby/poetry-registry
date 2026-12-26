# frozen_string_literal: true

# Every heading reads its text once and the plain heading is at rest;
# with motion on, the replay button sends the first letter of a heading
# below its rest and it arrives within a deadline; pop_in's letters rest
# at scale 1.1; reduced motion moves nothing.
settle = lambda do |limit = 5, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.02
  end
  true
end
heading = ->(type) { %(h2[data-type="#{type}"]) }
letter = ->(type) { %(#{heading.call(type)} [data-slot="cult-ui-text-animate-letter"]) }
read = ->(sel) { js(%(document.querySelector(#{sel.to_json}).textContent)) }
ty = ->(sel) { js(%(getComputedStyle(document.querySelector(#{sel.to_json})).translate)) }

names = { "roll_in" => "Roll In", "whip_in" => "Whip In", "fade_in" => "Fade In", "pop_in" => "Pop In",
          "fade_in_up" => "Fade In Up", "shift_in_up" => "Shift In Up", "whip_in_up" => "Whip In Up",
          "calm_in_up" => "Calm In Up" }
names.each do |type, words|
  expect("#{type} reads #{words} once to a screen reader") do
    js(%(document.querySelector(#{heading.call(type).to_json}).querySelector('[data-slot="cult-ui-text-animate-text"]').textContent)) == words &&
      js(%(document.querySelectorAll(#{"#{heading.call(type)} [aria-hidden]".to_json}).length)) > 0
  end
end
expect("a heading's own class is the original's: roll_in is text-3xl, the rest text-4xl") do
  js(%(document.querySelector(#{heading.call("roll_in").to_json}).classList.contains("text-3xl"))) &&
    js(%(document.querySelector(#{heading.call("calm_in_up").to_json}).classList.contains("text-4xl")))
end
expect("pop_in's letters rest at scale 1.1") do
  settle.call(3) { js(%(getComputedStyle(document.querySelector(#{letter.call("pop_in").to_json})).scale)).to_f.round(2) == 1.1 }
end
expect("reduced motion, a replay moves nothing: the first letter stays at rest") do
  click '[data-cult-ui-text-animate-for]'
  wait 0.1
  ty.call(letter.call("whip_in_up")) == "none"
end

js("document.documentElement.dataset.motion = 'full'")
click '[data-cult-ui-text-animate-for]'
expect("motion on, a replay starts the first letter below its rest") do
  settle.call(2) { ty.call(letter.call("whip_in_up")).split.last.to_f > 0 }
end
pose = lambda do |type|
  js(%((() => { const s = getComputedStyle(document.querySelector(#{letter.call(type).to_json})); return [s.opacity, s.translate, s.scale].join("|") })()))
end
rest = {}
expect("every type's first letter arrives at a rest pose within a deadline") do
  names.keys.all? do |type|
    settle.call(5) do
      first = pose.call(type)
      wait 0.15
      (rest[type] = pose.call(type)) == first
    end
  end
end
click '[data-cult-ui-text-animate-for]'
away = names.keys.to_h { [ _1, pose.call(_1) != rest[_1] ] }
expect("a replay holds every type\x27s first letter away from its rest at the start") { away.values.all? }
expect("and every first letter arrives at its rest") { names.keys.all? { |type| settle.call(5) { pose.call(type) == rest[type] } } }
