# frozen_string_literal: true

# Under reduced motion (how a probe runs) the copy, the chart and both
# cards show at once. The pointer over the chart picks the nearest hour:
# the line stands at it, its dot grows inside a halo, the fill shows to its
# left and the tooltip reads its visitors and its hour 12 px right of and
# below it, or 210 px to its left at the right side. Leaving the chart
# hides them all. The chart takes focus, which shows the first hour; the
# arrow keys, Home and End step through the hours, each one announced, and
# Tab moves on and hides it.
hero = '[data-slot="cult-ui-marketing-hero-analytics"]'
slot = ->(name) { %([data-slot="cult-ui-marketing-hero-analytics-#{name}"]) }
eventually = lambda do |seconds = 2, &check|
  deadline = Time.now + seconds
  loop do
    return true if check.call
    return false if Time.now > deadline

    sleep 0.05
  end
end
state = lambda do
  js(<<~JS)
    (() => {
      const hero = document.querySelector('#{hero}')
      const box = hero.getBoundingClientRect()
      const line = hero.querySelector('#{slot.("hover-line")}')
      const tooltip = hero.querySelector('#{slot.("tooltip")}')
      const points = Array.from(hero.querySelectorAll('#{slot.("point")}[data-active]'))
      const dot = points[0]?.querySelector('#{slot.("dot")}')
      const tip = tooltip.getBoundingClientRect()
      return {
        active: points.map((point) => Number(point.dataset.index)),
        line: line.hidden ? null : line.getBoundingClientRect().left - box.left,
        clip: Number(hero.querySelector('#{slot.("clip")}').getAttribute("width")),
        radius: dot ? getComputedStyle(dot).r : null,
        halos: Array.from(hero.querySelectorAll('#{slot.("halo")}')).filter((halo) => getComputedStyle(halo).display !== "none").length,
        tooltip: tooltip.hidden ? null : { left: tip.left - box.left, top: tip.top - box.top, flip: tooltip.hasAttribute("data-flip"),
                                           words: tooltip.innerText.replace(/\\s+/g, " ").trim() },
        width: box.width,
        height: hero.clientHeight
      }
    })()
  JS
end
said = -> { js(%(document.querySelector('#{slot.("status")}').textContent)) }
near = ->(a, b) { a && (a - b).abs <= 1.5 }

expect("the headline, the description, the actions, the chart and both cards show at once") do
  js(<<~JS)
    ["title", "description", "actions", "chart", "app-logs", "top-sources"].every((name) => {
      const element = document.querySelector(`[data-slot="cult-ui-marketing-hero-analytics-${name}"]`)
      return element && getComputedStyle(element).opacity === "1" && element.getAnimations().length === 0
    })
  JS
end
expect("nothing is pointed at yet") { s = state.(); s["active"].empty? && s["line"].nil? && s["tooltip"].nil? && s["clip"].zero? }
expect("Top Sources shows its seven sources, google.com's bar the longest") do
  count(slot.("source")) == 7 && text(slot.("source")).start_with?("google.com 259,010")
end

left, top = js(<<~JS)
  (() => {
    const hero = document.querySelector('#{hero}')
    hero.scrollIntoView({ block: "center" })
    const box = hero.getBoundingClientRect()
    return [box.left, box.top]
  })()
JS
wait 0.2
size = state.()
width = size["width"]
height = size["height"]
# Where an hour's point stands down the chart, as the original computes it.
down = ->(value) { (560 - (value / 1_038_860.0 * 480) - 20) / 560 * height }
# Near the top of the section the pointer is over the chart alone.
row = top + 20
point_at = lambda do |x|
  @page.mouse.move(x: left + x, y: row)
  sleep 0.2
end

point_at.(2)
expect("at the left edge the first hour is picked") { eventually.() { state.()["active"] == [ 0 ] } }
first = state.()
expect("the line stands at it") { near.(first["line"], 0) }
expect("its dot grows to 6 inside a halo, and only its") { first["radius"] == "6px" && first["halos"] == 1 }
expect("the fill shows nothing left of the first point") { first["clip"].zero? }
expect("the tooltip reads Visitors 142,310 and the hour") { first["tooltip"]&.dig("words") == "Visitors 142,310 Fri May 10 6am - 7am" }
expect("12 px right of and below the point") do
  near.(first["tooltip"]["left"], 12) && near.(first["tooltip"]["top"], down.(142_310) + 12) && !first["tooltip"]["flip"]
end

point_at.(width / 2)
expect("at the middle the seventh hour is picked") { eventually.() { state.()["active"] == [ 6 ] } }
middle = state.()
expect("the line stands at the middle") { near.(middle["line"], width / 2) }
expect("the fill shows to its left, 480 of the 960") { middle["clip"] == 480 }
expect("the tooltip reads Visitors 752,640 and 12pm - 1pm") { middle["tooltip"]&.dig("words") == "Visitors 752,640 Fri May 10 12pm - 1pm" }
expect("still to the point's right") { near.(middle["tooltip"]["left"], (width / 2) + 12) && !middle["tooltip"]["flip"] }

point_at.(width - 2)
expect("at the right edge the last hour is picked") { eventually.() { state.()["active"] == [ 12 ] } }
last = state.()
expect("the line stands at the right edge, outside the section as in the original") { near.(last["line"], width) }
expect("the fill shows the whole chart") { last["clip"] == 960 }
expect("the tooltip reads Visitors 1,038,860 and 6pm - 7pm") { last["tooltip"]&.dig("words") == "Visitors 1,038,860 Fri May 10 6pm - 7pm" }
expect("and flips 210 px to the point's left") do
  last["tooltip"]["flip"] && near.(last["tooltip"]["left"], width - 210) && near.(last["tooltip"]["top"], down.(1_038_860) + 12)
end

@page.mouse.move(x: left - 10, y: top - 10)
sleep 0.2
expect("leaving the chart hides the line, the tooltip, the halo and the fill") do
  eventually.() { s = state.(); s["active"].empty? && s["line"].nil? && s["tooltip"].nil? && s["halos"].zero? && s["clip"].zero? }
end

js(%(void document.querySelector('#{slot.("chart")}').scrollIntoView({ block: "center" })))
wait 0.2
focus slot.("chart")
expect("focus on the chart shows the first hour") { eventually.() { state.()["active"] == [ 0 ] && !state.()["tooltip"].nil? } }
expect("and says it") { eventually.() { said.() == "Visitors 142,310, Fri May 10 6am - 7am" } }
press "ArrowRight"
press "ArrowRight"
expect("ArrowRight twice steps to the third hour") { eventually.() { state.()["active"] == [ 2 ] } }
expect("and says it") { eventually.() { said.() == "Visitors 285,420, Fri May 10 8am - 9am" } }
press "End"
expect("End goes to the last hour, the tooltip at its left") { eventually.() { s = state.(); s["active"] == [ 12 ] && s["tooltip"]&.dig("flip") } }
press "ArrowRight"
press "ArrowLeft"
expect("ArrowRight stays on the last, ArrowLeft steps back one") { eventually.() { state.()["active"] == [ 11 ] } }
expect("and says it") { eventually.() { said.() == "Visitors 895,750, Fri May 10 5pm - 6pm" } }
press "Home"
expect("Home goes back to the first") { eventually.() { state.()["active"] == [ 0 ] } }
press "Tab"
expect("Tab moves on to Deploy Now and hides the tooltip") do
  eventually.() { state.()["tooltip"].nil? && active.include?("Deploy Now") }
end
