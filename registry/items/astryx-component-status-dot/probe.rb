# frozen_string_literal: true

# The dots: each variant's fill is its token's, the dot is an 8px round image
# named by its label, a pulsing one runs the keyframe, and a tooltip opens on
# hover.
def soon(what, seconds = 3)
  deadline = Time.now + seconds
  ok = false
  until ok || Time.now > deadline
    ok = yield
    wait 0.15 unless ok
  end
  expect(what) { ok }
end

dot = ->(name) { %(.astryx-component-status-dot[aria-label="#{name}"]) }
# A token's resolved colour, read off a probe element.
token = lambda do |value|
  js(%(((e) => { document.body.append(e); const c = getComputedStyle(e).backgroundColor; e.remove(); return c })(Object.assign(document.createElement("span"), { style: "background:#{value}" }))))
end
fill = ->(name) { js(%(getComputedStyle(document.querySelector(#{dot.call(name).to_json})).backgroundColor)) }

{ "Positive" => "var(--success-strong, var(--success))", "Warning" => "var(--warning-strong, var(--warning))",
  "Negative" => "var(--destructive)", "Info" => "var(--primary)", "Neutral" => "var(--muted-foreground)" }.each do |name, value|
  expect("#{name} is filled with #{value}") { fill.call(name) == token.call(value) }
end

geometry = js(<<~JS)
  ((d) => { const r = d.getBoundingClientRect(), s = getComputedStyle(d)
    return { w: r.width, h: r.height, radius: s.borderTopLeftRadius, role: d.getAttribute("role"), tab: d.getAttribute("tabindex"), tag: d.tagName } })(document.querySelector(#{dot.call("Positive").to_json}))
JS
note("the dot", geometry)
expect("8px by 8px and round") { geometry["w"] == 8 && geometry["h"] == 8 && geometry["radius"].to_s.match?(/50%|4px/) }
expect("a span with role img, named by its label, not a tab stop") do
  geometry["tag"] == "SPAN" && geometry["role"] == "img" && geometry["tab"].nil?
end
expect("the dots sit 8px apart in the first row") do
  js(%(((a, b) => b.getBoundingClientRect().left - a.getBoundingClientRect().right)(...document.querySelectorAll("#astryx-component-status-dot-variants .astryx-component-status-dot"))) ) == 8
end

animation = ->(name) { js(%(getComputedStyle(document.querySelector(#{dot.call(name).to_json})).animationName)) }
media = ->(motion) { @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: motion } ]) }
expect("under reduced motion a pulsing dot runs no animation") { animation.call("Live") == "none" }
media.call("no-preference")
expect("with motion on a pulsing dot runs the item's keyframe") { animation.call("Live") == "community-astryx-component-status-dot-pulse" }
expect("a still dot runs none") { animation.call("Positive") == "none" }
cycle = js(%(((s) => [s.animationDuration, s.animationTimingFunction, s.animationIterationCount])(getComputedStyle(document.querySelector(#{dot.call("Live").to_json})))))
media.call("reduce")
expect("every 2s, eased, for ever") { cycle == [ "2s", "ease-in-out", "infinite" ] }

icon = js(%(((i) => i && [i.getAttribute("aria-hidden"), i.getBoundingClientRect().width, i.getBoundingClientRect().height])(document.querySelector(#{(dot.call("Verified") + %( [data-slot="astryx-component-status-dot-icon"])).to_json}))))
expect("an icon is hidden from assistive tech and fills the 8px field") { icon == [ "true", 8, 8 ] }

tip = %(.astryx-component-status-dot[aria-label="Online"][data-slot="tooltip-trigger"])
shown = lambda do
  js(%(Array.from(document.querySelectorAll('[data-slot="tooltip-content"][data-open]')).map((b) => b.textContent.trim()).join("|")))
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.4
hover tip
soon("hovering the dot shows its tooltip") { shown.call == "Online since 9:00" }
