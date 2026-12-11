# frozen_string_literal: true

# An item is held by what the browser computes: a fill item takes the
# leftover width and a static one keeps its own, an item's cross alignment
# moves only that item, and a scrollable item is a group named Content, and
# a keyboard stop, only while its content overflows.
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
rect = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return [box.left, box.top, box.right, box.bottom]; })()")
end
near = ->(a, b) { (a - b).abs < 0.75 }
attributes = lambda do |selector|
  js("(() => { const region = document.querySelector(#{selector.to_json}); " \
     "return [region.getAttribute('role'), region.getAttribute('aria-label'), region.getAttribute('tabindex')]; })()")
end

row = "#astryx-component-stack-item-default"
first = rect.call("#{row}-first")
fill = rect.call("#{row}-fill")
last = rect.call("#{row}-last")
bounds = rect.call(row)
expect("the fill item takes the width the static ones leave") do
  near.call(fill[0] - first[2], 12) && near.call(last[0] - fill[2], 12) && near.call(last[2], bounds[2]) &&
    ((bounds[2] - bounds[0]) < 400 || (fill[2] - fill[0]) > (first[2] - first[0]))
end
expect("the static items keep their own width: the same text, the same box") do
  near.call(first[2] - first[0], last[2] - last[0]) && (first[2] - first[0]) < 130
end
js(%(document.querySelector("#{row}").style.width = "260px"))
expect("a static item does not shrink when the row narrows") do
  now = rect.call("#{row}-first")
  near.call(now[2] - now[0], first[2] - first[0])
end
js(%(document.querySelector("#{row}").style.removeProperty("width")))

align = "#astryx-component-stack-item-align"
frame = rect.call(align)
start = rect.call("#{align}-start")
center = rect.call("#{align}-center")
tail = rect.call("#{align}-end")
expect("the row's start alignment holds the first item at the top") { near.call(start[1], frame[1]) }
expect("cross_align_self: center centres its item") { near.call((center[1] + center[3]) / 2, (frame[1] + frame[3]) / 2) }
expect("cross_align_self: end puts its item at the bottom") { near.call(tail[3], frame[3]) }
expect("an item with none keeps the stack's alignment") { near.call(rect.call("#{align}-start")[1], frame[1]) }

scroll = "#astryx-component-stack-item-scroll"
expect("the scrolling item fills the row beside the static one") do
  box = rect.call(scroll)
  statics = rect.call("#astryx-component-stack-item-scroll-static")
  row_box = rect.call("#astryx-component-stack-item-scroll-row")
  near.call(box[0] - statics[2], 12) && near.call(box[2], row_box[2])
end
expect("a region that overflows is a group named Content and a keyboard stop") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }
js("void document.querySelector(#{scroll.to_json}).scrollIntoView({ block: 'center' })")
focus scroll
expect("the keyboard reaches it") { soon.call { js("document.activeElement === document.querySelector(#{scroll.to_json})") } }
press "ArrowDown"
expect("and an arrow key scrolls it") { soon.call { js("document.querySelector(#{scroll.to_json}).scrollTop") > 0 } }
js(%(void document.querySelector(#{scroll.to_json}).firstElementChild.insertAdjacentHTML("beforeend", '<a href="#" id="astryx-component-stack-item-probe-link">Read more</a>')))
expect("holding a link it stays a group but is no stop of its own") { soon.call { attributes.call(scroll) == [ "group", "Content", nil ] } }
js(%(void document.getElementById("astryx-component-stack-item-probe-link").remove()))
expect("without it, it is a stop again") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }
js(<<~JS)
  (() => {
    const region = document.querySelector(#{scroll.to_json});
    for (const name of ["role", "aria-label", "tabindex"]) region.removeAttribute(name);
    region.dispatchEvent(new Event("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph that put the server's attributes back is answered again") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }
shot "at-rest"
js("(() => { const item = document.querySelector(#{scroll.to_json}); item.style.height = \x27auto\x27; item.parentElement.style.height = \x27auto\x27; })()")
expect("once its content fits, it carries no role and no name") { soon.call { attributes.call(scroll) == [ nil, nil, nil ] } }
expect("and stays that way") { stays.call { attributes.call(scroll) == [ nil, nil, nil ] } }
