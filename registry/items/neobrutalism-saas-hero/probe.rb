# frozen_string_literal: true

# The hero is held by what the browser computes as well as by the pointer
# and the keyboard. At rest: the card's surface under the 56px grid with a
# 4px ink rule at its foot, the headline with "more." on a tilted yellow
# box, the two buttons, the two stars behind, and the board in the page
# tint with its six cards in three columns, each count, the struck Done
# titles, the arrows and the live line. Then the board is driven: a card's
# button moves it to the end of the next column (Done goes back to Todo),
# New issue adds PLN-143 and PLN-144 from the templates, a new card moves
# like the others, a drag (its events dispatched, since a headless mouse
# does not drag) frames the column under it and drops the card there, and
# Enter on a focused button moves its card and keeps the focus. Below sm the
# board scrolls sideways with each column 78% wide; from sm it is three
# equal columns. Every state that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        styles: [style.borderTopStyle, style.borderRightStyle, style.borderBottomStyle, style.borderLeftStyle],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        position: style.position, z: style.zIndex, rotate: style.rotate, cursor: style.cursor,
        decoration: style.textDecorationLine, display: style.display,
        image: style.backgroundImage, size: style.backgroundSize,
        flow: style.gridAutoFlow, overflow: style.overflowX
      };
    })()
  JS
end
# What a value resolves to in the block's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-saas-hero").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

section = '[data-slot="neobrutalism-saas-hero"]'
scroller = ".neobrutalism-saas-hero-scroller"
frame = "#{scroller} > [data-slot=\"neobrutalism-saas-hero-column\"]"
column = ->(status) { %([data-slot="neobrutalism-saas-hero-column"][data-status="#{status}"]) }
card = ->(id) { %([data-slot="neobrutalism-saas-hero-card"][data-id="#{id}"]) }
move = ->(id) { %(#{card.(id)} [data-slot="neobrutalism-saas-hero-move"]) }
title = ->(id) { %(#{card.(id)} [data-slot="neobrutalism-saas-hero-card-title"]) }
tag = ->(id) { %(#{card.(id)} [data-slot="neobrutalism-saas-hero-card-tag"]) }
new_issue = '[data-slot="neobrutalism-saas-hero-new"]'
activity = '[data-slot="neobrutalism-saas-hero-activity"]'
ids = lambda do |status|
  js("Array.from(document.querySelectorAll(#{"#{column.(status)} > [data-slot=\"neobrutalism-saas-hero-card\"]".to_json}))" \
     ".map((card) => card.dataset.id)")
end
counts = -> { %w[todo progress done].map { text(%(#{column.(_1)} [data-slot="neobrutalism-saas-hero-count"])) } }
line = -> { text(activity) }
arrows = lambda do |id|
  [ visible?("#{card.(id)} .neobrutalism-saas-hero-icon-forward"), visible?("#{card.(id)} .neobrutalism-saas-hero-icon-back") ]
end
# Dispatches a drag event with the one DataTransfer this drag carries.
drag = lambda do |type, selector, related: nil|
  js(<<~JS)
    (() => {
      if (#{type.to_json} === "dragstart") window.neobrutalismSaasHeroDrag = new DataTransfer();
      const target = document.querySelector(#{selector.to_json});
      const init = { bubbles: true, cancelable: true, dataTransfer: window.neobrutalismSaasHeroDrag };
      #{related ? "init.relatedTarget = document.querySelector(#{related.to_json});" : ""}
      target.dispatchEvent(new DragEvent(#{type.to_json}, init));
      return true;
    })()
  JS
end

ink = token.call("color", "var(--foreground)")
card_fill = token.call("background-color", "var(--card)")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
chart = %w[#5294ff #ff4d50 #facc00 #05e17a #7a83ff].map { token.call("background-color", _1) }
wide = js("window.innerWidth >= 640")
large = js("window.innerWidth >= 1024")
boxed = lambda do |now, fill, shadow|
  now["background"] == fill && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"].include?(shadow)
end

# At rest. The grid's size is one value for both layers: Chrome 159 gives it
# once, where Chrome 158 gave it once per layer.
expect("the section is the card's surface in the page's text, under a 56px grid, over a 4px ink rule") do
  now = look.call(section)
  now["background"] == card_fill && now["color"] == ink && now["widths"] == [ "0px", "0px", "4px", "0px" ] &&
    now["colors"][2] == ink && now["image"].scan("linear-gradient").size == 2 && now["size"].split(", ").uniq == [ "56px 56px" ]
end
expect("the headline reads Plan less. Ship more., bold, #{large ? 60 : wide ? 48 : 36}px") do
  now = look.call("#{section} h1")
  text("#{section} h1") == "Plan less. Ship more." && now["font"][0] == "#{large ? 60 : wide ? 48 : 36}px" && now["font"][2] == "700"
end
expect("more. sits on a yellow box with black words, a 2px ink border, a 5px corner and a hard 4px shadow, tilted 2 degrees back") do
  now = look.call("#{section} h1 > span")
  boxed.call(now, chart[2], "4px 4px 0px 0px") && now["color"] == black && now["rotate"] == "-2deg"
end
expect("Start free trial is the main fill and Book a demo the card, #{wide ? 44 : 40}px high") do
  default = %(#{section} [data-slot="button"][data-variant="default"])
  outline = %(#{section} [data-slot="button"][data-variant="outline"])
  trial = look.call(default)
  demo = look.call(outline)
  text(default) == "Start free trial" && text(outline) == "Book a demo" &&
    boxed.call(trial, main, "4px 4px 0px 0px") && boxed.call(demo, card_fill, "4px 4px 0px 0px") &&
    trial["height"].round == (wide ? 44 : 40) && demo["height"].round == (wide ? 44 : 40)
end
expect("the two stars sit behind the content, yellow and green, with a 2px ink outline that does not scale") do
  stars = js(<<~JS)
    Array.from(document.querySelectorAll('#{section} > svg')).map((svg) => {
      const path = getComputedStyle(svg.querySelector("path"));
      return [svg.dataset.slot, getComputedStyle(svg).zIndex, path.fill, path.stroke, path.strokeWidth, path.vectorEffect];
    })
  JS
  stars == [ [ "neobrutalism-s14", "-10", chart[2], ink, "2px", "non-scaling-stroke" ],
            [ "neobrutalism-s26", "-10", chart[3], ink, "2px", "non-scaling-stroke" ] ]
end
expect("the board's frame is the page tint with a 2px ink border, a 5px corner and a hard 4px shadow") do
  boxed.call(look.call('[data-slot="neobrutalism-saas-hero-board"] > div:nth-child(2)'), tint, "4px 4px 0px 0px")
end
expect("the cycle-time chip reads Cycle time −32% on yellow, tilted 3 degrees") do
  chip = '[data-slot="neobrutalism-saas-hero-board"] > div:first-child'
  now = look.call(chip)
  text(chip) == "Cycle time −32%" && boxed.call(now, chart[2], "4px 4px 0px 0px") && now["rotate"] == "3deg" && now["color"] == black
end
medium = js("window.innerWidth >= 768")
expect("the bar reads Sprint 24 · Planly, #{medium ? 'with' : 'without'} the drag hint (it shows from md)") do
  hint = '.neobrutalism-saas-hero-rule > div > span:last-child'
  shown = js("(() => { const box = document.querySelector(#{hint.to_json}).getBoundingClientRect(); return box.width > 0 && box.height > 0; })()")
  visible?(text: "Sprint 24 · Planly") && text(hint) == "Drag cards to move them" && shown == medium
end
expect("three columns, Todo, In progress and Done, each counting 2") do
  js("Array.from(document.querySelectorAll(#{frame.to_json})).map((column) => column.dataset.title)") == [ "Todo", "In progress", "Done" ] &&
    counts.call == %w[2 2 2]
end
expect("the six cards sit in their columns as the original has them") do
  ids.call("todo") == %w[PLN-142 PLN-139] && ids.call("progress") == %w[PLN-131 PLN-128] && ids.call("done") == %w[PLN-120 PLN-117]
end
expect("a card is the card's surface with a 2px ink border, a 5px corner and a 2px hard shadow, draggable, the grab cursor on it") do
  now = look.call(card.("PLN-142"))
  boxed.call(now, card_fill, "2px 2px 0px 0px") && now["cursor"] == "grab" && attr(card.("PLN-142"), "draggable") == "true"
end
expect("a count is a small card-surface chip with a 2px ink border") do
  now = look.call(%(#{column.("todo")} [data-slot="neobrutalism-saas-hero-count"]))
  boxed.call(now, card_fill, "none") && now["font"][2] == "700"
end
expect("each card's tag takes its chart fill with black words (Design chart-5, Integrations chart-1)") do
  design = look.call(tag.("PLN-142"))
  slack = look.call(tag.("PLN-117"))
  design["background"] == chart[4] && slack["background"] == chart[0] && design["color"] == black && text(tag.("PLN-142")) == "Design"
end
expect("Done titles are struck through, the others are not") do
  look.call(title.("PLN-120"))["decoration"] == "line-through" && look.call(title.("PLN-117"))["decoration"] == "line-through" &&
    look.call(title.("PLN-142"))["decoration"] == "none" && look.call(title.("PLN-131"))["decoration"] == "none"
end
expect("a move button is a 24px main-fill square named for its move: to the next column, and Done back to Todo") do
  now = look.call(move.("PLN-142"))
  now["width"].round == 24 && now["height"].round == 24 && now["background"] == main && now["color"] == black &&
    attr(move.("PLN-142"), "aria-label") == "Move PLN-142 to In progress" &&
    attr(move.("PLN-128"), "aria-label") == "Move PLN-128 to Done" && attr(move.("PLN-117"), "aria-label") == "Move PLN-117 to Todo"
end
expect("an open card's button draws the forward arrow, a Done card's the back arrow") do
  arrows.call("PLN-142") == [ true, false ] && arrows.call("PLN-120") == [ false, true ]
end
expect("PLN-131 carries the bot icon, named Agent") do
  icon = %(#{card.("PLN-131")} svg[role="img"])
  attr(icon, "aria-label") == "Agent" && attr(icon, "aria-hidden").nil?
end
expect("at rest the polite live line reads Agent moved PLN-131 to In progress, the actor bold, tilted 3 degrees") do
  now = look.call(activity)
  line.call == "Agent moved PLN-131 to In progress" && attr(activity, "aria-live") == "polite" &&
    boxed.call(now, card_fill, "4px 4px 0px 0px") && now["rotate"] == "-3deg" &&
    look.call("#{activity} [data-community--neobrutalism-saas-hero-target=\"actor\"]")["font"][2] == "700"
end
expect("the board is a focusable region named Sprint 24 board") do
  attr(scroller, "role") == "region" && attr(scroller, "tabindex") == "0" && attr(scroller, "aria-label") == "Sprint 24 board"
end
if wide
  expect("from sm the board is three equal columns in one row") do
    boxes = js("Array.from(document.querySelectorAll(#{frame.to_json})).map((column) => { const box = column.getBoundingClientRect(); " \
               "return [box.top, box.width]; })")
    look.call(scroller)["flow"] == "row" && boxes.map(&:first).uniq.size == 1 && (boxes.map(&:last).max - boxes.map(&:last).min) < 1
  end
else
  expect("below sm the board scrolls sideways, each column 78% of its width") do
    now = look.call(scroller)
    content = js("(() => { const element = document.querySelector(#{scroller.to_json}); return element.clientWidth - 32; })()")
    widths = js("Array.from(document.querySelectorAll(#{frame.to_json})).map((column) => column.getBoundingClientRect().width - 16)")
    now["flow"] == "column" && now["overflow"] == "auto" && widths.all? { (_1 - (content * 0.78)).abs < 1 } &&
      js("(() => { const element = document.querySelector(#{scroller.to_json}); return element.scrollWidth > element.clientWidth; })()")
  end
end

# A move button moves its card to the end of the next column.
click move.("PLN-142")
expect("Move PLN-142 to In progress: Todo counts 1, In progress 3, and the line says You moved PLN-142 to In progress") do
  poll.call { counts.call == %w[1 3 2] && line.call == "You moved PLN-142 to In progress" }
end
expect("PLN-142 is last in In progress, its button now named Move PLN-142 to Done") do
  ids.call("progress") == %w[PLN-131 PLN-128 PLN-142] && ids.call("todo") == %w[PLN-139] &&
    attr(move.("PLN-142"), "aria-label") == "Move PLN-142 to Done"
end
expect("the line's actor is You, in bold") do
  text("#{activity} [data-community--neobrutalism-saas-hero-target=\"actor\"]") == "You"
end
expect("the clicked button keeps the focus as its card moves") { poll.call { focused.call(move.("PLN-142")) } }

click move.("PLN-120")
expect("a Done card's button sends it back to the end of Todo") do
  poll.call { ids.call("todo") == %w[PLN-139 PLN-120] && counts.call == %w[2 3 1] }
end
expect("back in Todo it is not struck, draws the forward arrow and is named Move PLN-120 to In progress") do
  look.call(title.("PLN-120"))["decoration"] == "none" && arrows.call("PLN-120") == [ true, false ] &&
    attr(move.("PLN-120"), "aria-label") == "Move PLN-120 to In progress" && line.call == "You moved PLN-120 to Todo"
end

# New issue adds the next numbered card from the templates.
click new_issue
expect("New issue adds PLN-143 Add SSO to admin panel to the end of Todo, and the line says You created PLN-143") do
  poll.call { ids.call("todo") == %w[PLN-139 PLN-120 PLN-143] && line.call == "You created PLN-143" && counts.call == %w[3 3 1] }
end
expect("PLN-143 is a card like the others: its title, the Security tag in chart-5, its id, the forward arrow and its button's name") do
  now = look.call(card.("PLN-143"))
  text(title.("PLN-143")) == "Add SSO to admin panel" && text(tag.("PLN-143")) == "Security" &&
    look.call(tag.("PLN-143"))["background"] == chart[4] && text(%(#{card.("PLN-143")} [data-slot="neobrutalism-saas-hero-card-id"])) == "PLN-143" &&
    boxed.call(now, card_fill, "2px 2px 0px 0px") && arrows.call("PLN-143") == [ true, false ] &&
    attr(move.("PLN-143"), "aria-label") == "Move PLN-143 to In progress" && attr(card.("PLN-143"), "draggable") == "true"
end
click new_issue
expect("a second click adds PLN-144 Write release notes, Docs in chart-3") do
  poll.call do
    ids.call("todo") == %w[PLN-139 PLN-120 PLN-143 PLN-144] && line.call == "You created PLN-144" &&
      text(title.("PLN-144")) == "Write release notes" && text(tag.("PLN-144")) == "Docs"
  end && look.call(tag.("PLN-144"))["background"] == chart[2]
end
click move.("PLN-143")
expect("a new card's button moves it like the others") do
  poll.call { ids.call("progress") == %w[PLN-131 PLN-128 PLN-142 PLN-143] && counts.call == %w[3 4 1] }
end

# A drag: the dragged card goes dashed and flat, the column under it draws
# a dashed ink frame on the card's surface, and the drop moves the card.
drag.call("dragstart", card.("PLN-139"))
expect("the dragged card goes dashed and flat") do
  poll.call do
    now = look.call(card.("PLN-139"))
    now["styles"].uniq == [ "dashed" ] && now["shadow"] == "none"
  end
end
drag.call("dragover", column.("done"))
expect("dragging over Done draws a dashed ink frame on the card's surface round it") do
  poll.call do
    now = look.call(column.("done"))
    now["styles"].uniq == [ "dashed" ] && now["colors"].uniq == [ ink ] && now["widths"].uniq == [ "2px" ] && now["background"] == card_fill
  end
end
expect("the other columns stay unframed") do
  %w[todo progress].all? { look.call(column.(_1))["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] }
end
drag.call("dragover", column.("todo"))
expect("the frame follows the pointer to Todo") do
  poll.call { !attr(column.("todo"), "data-over").nil? && attr(column.("done"), "data-over").nil? }
end
drag.call("dragleave", column.("todo"), related: "body")
expect("leaving the column takes its frame away") do
  poll.call { attr(column.("todo"), "data-over").nil? && look.call(column.("todo"))["styles"].uniq == [ "solid" ] }
end
drag.call("dragover", column.("done"))
drag.call("drop", column.("done"))
drag.call("dragend", card.("PLN-139"))
expect("the drop moves PLN-139 to the end of Done, and the line says You moved PLN-139 to Done") do
  poll.call { ids.call("done") == %w[PLN-117 PLN-139] && counts.call == %w[2 4 2] && line.call == "You moved PLN-139 to Done" }
end
expect("after the drop the card is struck, solid and shadowed again, named Move PLN-139 to Todo, and no column is framed") do
  poll.call do
    now = look.call(card.("PLN-139"))
    now["styles"].uniq == [ "solid" ] && now["shadow"].include?("2px 2px 0px 0px") &&
      look.call(title.("PLN-139"))["decoration"] == "line-through" && arrows.call("PLN-139") == [ false, true ] &&
      attr(move.("PLN-139"), "aria-label") == "Move PLN-139 to Todo" &&
      js("document.querySelectorAll('[data-slot=\"neobrutalism-saas-hero-column\"][data-over]').length") == 0
  end
end

# The keyboard: Enter on a focused move button moves its card and keeps the
# focus on that button.
js(%(void document.querySelector(#{move.("PLN-131").to_json}).scrollIntoView({block: "center"})))
wait(0.2)
focus move.("PLN-131")
press "Enter"
expect("Enter on Move PLN-131 to Done moves it there") do
  poll.call { ids.call("done") == %w[PLN-117 PLN-139 PLN-131] && counts.call == %w[2 3 3] }
end
expect("the focus stays on its button, now named Move PLN-131 to Todo") do
  poll.call { focused.call(move.("PLN-131")) && attr(move.("PLN-131"), "aria-label") == "Move PLN-131 to Todo" }
end

# Hover, where the pointer can hover.
hover move.("PLN-128")
expect("a hovered move button nudges 1px right and down") { poll.call { look.call(move.("PLN-128"))["translate"] == "1px 1px" } }
hover new_issue
expect("New issue takes the main fill under the pointer, with black words") do
  poll.call do
    now = look.call(new_issue)
    now["background"] == main && now["color"] == black && now["styles"].uniq == [ "dashed" ]
  end
end
