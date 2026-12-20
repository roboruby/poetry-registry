# frozen_string_literal: true

# An overflow list shows as many of its items as fit its width and hides
# the rest behind its indicator: after the items when they collapse from
# the end, before them from the start. The indicator's count reads the
# hidden number, a cap holds however wide the row grows, two rows wrap
# before collapsing, and a menu indicator lists exactly the hidden items.
# A frame that narrows hides more; one that widens brings items back. Each
# change of the hidden set dispatches overflow-change with its indexes.
# The count's words are drawn from an attribute, never written as text, so
# the row's text is the same at every width; the button round them is
# named with them unless the host named it, and a morph is answered.

# Polls until the block holds or about five seconds pass.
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
list = ->(name) { "#astryx-component-overflow-list-#{name}" }
# The words of the items that show, in order.
shown = lambda do |name|
  js(%([...document.querySelectorAll(#{"#{list.(name)} > [data-slot='astryx-component-overflow-list-item']".to_json})]
    .filter((e) => !e.hidden && e.offsetParent !== null).map((e) => e.innerText.trim()).join(",")))
end
# The indicator's words while it shows, else "": the text of its button (or
# of the whole box when it has none, a badge), each count standing for the
# words its ::before draws (a count holds no text). A menu's closed panel
# sits beside its button and is left out.
indicator = lambda do |name|
  js(%((() => { const box = document.querySelector(#{"#{list.(name)} > [data-slot='astryx-component-overflow-list-overflow']".to_json});
    if (!box || box.hidden || box.offsetParent === null) return "";
    const e = box.querySelector("button, [role='button']") ?? box;
    const count = "[data-slot='astryx-component-overflow-list-count']";
    const drawn = [...e.querySelectorAll(count)].map((c) => { const content = getComputedStyle(c, "::before").content;
      return content.startsWith('"') ? JSON.parse(content) : ""; });
    const copy = e.cloneNode(true);
    copy.querySelectorAll("svg, [aria-hidden='true']").forEach((q) => q.remove());
    copy.querySelectorAll(count).forEach((c, i) => { c.textContent = drawn[i]; });
    return copy.textContent.replace(/\\s+/g, " ").trim(); })()))
end
# The aria-label of the control round a list's count, or nil.
named = lambda do |name|
  js(%((() => { const c = document.querySelector(#{"#{list.(name)} [data-slot='astryx-component-overflow-list-count']".to_json});
    const control = c && c.closest("button, a[href], [role='button']"); return control ? control.getAttribute("aria-label") : null; })()))
end
# Every word of a list, hidden or shown, as a saved page is held to them.
words = ->(name) { js(%(document.querySelector(#{list.(name).to_json}).textContent.replace(/\\s+/g, " ").trim())) }
resize = ->(selector, px) { js(%(void (document.querySelector(#{selector.to_json}).style.width = "#{px}px"))) }
# The rows of a list's menu that show, wherever the menu's panel is.
rows = lambda do |name|
  js(%((() => { const trigger = document.querySelector(#{"#{list.(name)} [data-slot='dropdown-menu-trigger']".to_json});
    const panel = document.getElementById(trigger.getAttribute("aria-controls"));
    return [...panel.querySelectorAll("[role='menuitem']")].filter((row) => !row.hidden).map((row) => row.innerText.trim()).join(","); })()))
end
trigger = ->(name) { "#{list.(name)} [data-slot='dropdown-menu-trigger']" }

js(%(void (() => { window.overflowChanges = []; document.addEventListener("community--astryx-component-overflow-list:overflow-change",
  (event) => window.overflowChanges.push(`${event.target.id}:${event.detail.indexes.join(",")}`)); })()))
changes = -> { js("window.overflowChanges.join('|')") }

# The showcase: five actions fit the 400px frame, so the indicator hides.
showcase = "#astryx-component-overflow-list-showcase-frame"
expect("five actions fit the 400px frame with no indicator") do
  soon.call { shown.("showcase") == "Edit,Duplicate,Share,Archive,Delete" && indicator.("showcase") == "" }
end
expect("an item and the indicator are boxes that keep their width, 8px apart") do
  js(%((() => { const items = [...document.querySelectorAll(#{"#{list.("showcase")} > [data-slot]".to_json})];
    const a = items[0].getBoundingClientRect(); const b = items[1].getBoundingClientRect();
    return Math.round(b.left - a.right) === 8 && getComputedStyle(items[0]).flexShrink === "0" && a.height === 28; })()))
end
resize.(showcase, 390)
expect("a resize that hides nothing dispatches nothing") { stays.call { changes.call == "" && indicator.("showcase") == "" } }
showcase_words = words.("showcase")
expect("every count holds no text of its own: its words are drawn") do
  js(%([...document.querySelectorAll("[data-slot='astryx-component-overflow-list-count']")].every((c) => c.textContent === "")))
end

resize.(showcase, 260)
expect("a 260px frame keeps Edit and Duplicate and reads +3 more after them") do
  soon.call { shown.("showcase") == "Edit,Duplicate" && indicator.("showcase") == "+3 more" }
end
expect("the +3 more button's name is its drawn words") { named.("showcase") == "+3 more" }
expect("the count's attribute holds the words it draws") do
  attr("#{list.("showcase")} [data-slot='astryx-component-overflow-list-count']", "data-astryx-component-overflow-list-text") == "+3 more"
end
expect("the row's text is the same whatever it hides") { words.("showcase") == showcase_words }
expect("the indicator sits after the last shown item") do
  js(%((() => { const list = document.querySelector(#{list.("showcase").to_json});
    const shown = [...list.querySelectorAll("[data-slot='astryx-component-overflow-list-item']")].filter((e) => !e.hidden);
    const ind = list.querySelector("[data-slot='astryx-component-overflow-list-overflow']");
    return ind.getBoundingClientRect().left > shown.at(-1).getBoundingClientRect().right && list.lastElementChild === ind; })()))
end
expect("the hidden items take no room") do
  js(%([...document.querySelectorAll(#{"#{list.("showcase")} > [hidden]".to_json})].every((e) => e.getBoundingClientRect().width === 0)))
end
expect("overflow-change carries the hidden items' places") { soon.call { changes.call == "astryx-component-overflow-list-showcase:2,3,4" } }
shot("showcase-260")

resize.(showcase, 120)
expect("a 120px frame shows the indicator alone, +5 more") { soon.call { shown.("showcase") == "" && indicator.("showcase") == "+5 more" } }
expect("named +5 more, the row's text still the same") { named.("showcase") == "+5 more" && words.("showcase") == showcase_words }
resize.(showcase, 400)
expect("widened again, every action comes back and the indicator hides") do
  soon.call { shown.("showcase") == "Edit,Duplicate,Share,Archive,Delete" && indicator.("showcase") == "" }
end
expect("and overflow-change reports an empty set") do
  soon.call { changes.call.split("|").last(2) == %w[astryx-component-overflow-list-showcase:0,1,2,3,4 astryx-component-overflow-list-showcase:] }
end

# Badges: three tags and a +2 badge in the 300px card; narrower, one tag.
expect("the badge card keeps three tags and a +2 badge") do
  soon.call { shown.("badges") == "React,TypeScript,StyleX" && indicator.("badges") == "+2" }
end
expect("a badge is no control, so nothing names it") do
  js(%(document.querySelector(#{"#{list.("badges")} [data-slot='astryx-component-overflow-list-overflow']".to_json}).querySelector("[aria-label]") === null))
end
resize.("#astryx-component-overflow-list-badges-card", 160)
expect("a 160px card keeps React and +4") { soon.call { shown.("badges") == "React" && indicator.("badges") == "+4" } }
resize.("#astryx-component-overflow-list-badges-card", 300)
expect("back at 300px it shows three again") { soon.call { shown.("badges") == "React,TypeScript,StyleX" && indicator.("badges") == "+2" } }

# The cap: three actions however wide, the other three in the menu.
expect("the capped toolbar shows three actions and +3") do
  soon.call { shown.("capped") == "Save,Edit,Duplicate" && indicator.("capped") == "+3" }
end
expect("its menu's trigger is named +3, and the menu takes the trigger's name") do
  named.("capped") == "+3" &&
    js(%((() => { const t = document.querySelector(#{trigger.("capped").to_json});
      return document.getElementById(t.getAttribute("aria-controls")).getAttribute("aria-labelledby") === t.id; })()))
end
resize.("#astryx-component-overflow-list-capped-frame", 900)
expect("a 900px frame still caps it at three") { stays.call { shown.("capped") == "Save,Edit,Duplicate" && indicator.("capped") == "+3" } }
expect("its menu holds exactly the hidden actions") { rows.("capped") == "Share,Archive,Delete" }
js(%(void document.querySelector(#{trigger.("capped").to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
focus trigger.("capped")
press "Enter"
expect("Enter opens the menu on its first shown row, Share") do
  soon.call { attr(trigger.("capped"), "aria-expanded") == "true" && js("document.activeElement.innerText.trim()") == "Share" }
end
press "ArrowDown"
press "ArrowDown"
expect("two arrows down reach Delete over the shown rows") { soon.call { js("document.activeElement.innerText.trim()") == "Delete" } }
press "ArrowDown"
expect("a third never lands on a row that stands for a shown item") do
  stays.call { %w[Share Delete].include?(js("document.activeElement.innerText.trim()")) }
end
shot("capped-menu")
press "Escape"
expect("Escape closes it and returns focus to the trigger") do
  soon.call { attr(trigger.("capped"), "aria-expanded") == "false" && js("document.activeElement === document.querySelector(#{trigger.("capped").to_json})") }
end
resize.("#astryx-component-overflow-list-capped-frame", 420)

# From the start: the first steps hide and the indicator comes first.
expect("collapsing from the start keeps Step 4 and Step 5 behind +3 more") do
  soon.call { shown.("start") == "Step 4,Step 5" && indicator.("start") == "+3 more" }
end
expect("the indicator comes before the shown steps") do
  js(%((() => { const list = document.querySelector(#{list.("start").to_json});
    const ind = list.querySelector("[data-slot='astryx-component-overflow-list-overflow']");
    const first = [...list.querySelectorAll("[data-slot='astryx-component-overflow-list-item']")].find((e) => !e.hidden);
    return list.firstElementChild === ind && ind.getBoundingClientRect().right < first.getBoundingClientRect().left; })()))
end
resize.("#astryx-component-overflow-list-start-frame", 600)
expect("a 600px frame shows all five steps") { soon.call { shown.("start") == "Step 1,Step 2,Step 3,Step 4,Step 5" && indicator.("start") == "" } }
resize.("#astryx-component-overflow-list-start-frame", 300)
expect("back at 300px the first three hide again") { soon.call { shown.("start") == "Step 4,Step 5" && indicator.("start") == "+3 more" } }
expect("overflow-change reports the first places") { soon.call { changes.call.split("|").last == "astryx-component-overflow-list-start:0,1,2" } }

# A menu of the rest, in a card that resizes.
expect("the menu card shows Save, Edit and Duplicate and +3") do
  soon.call { shown.("menu") == "Save,Edit,Duplicate" && indicator.("menu") == "+3" }
end
resize.("#astryx-component-overflow-list-menu-card", 220)
expect("a 220px card keeps Save and Edit and +4") { soon.call { shown.("menu") == "Save,Edit" && indicator.("menu") == "+4" } }
js(%(void document.querySelector(#{trigger.("menu").to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
click trigger.("menu")
expect("its menu opens listing Duplicate, Share, Archive and Delete") do
  soon.call { attr(trigger.("menu"), "aria-expanded") == "true" && rows.("menu") == "Duplicate,Share,Archive,Delete" }
end
resize.("#astryx-component-overflow-list-menu-card", 350)
expect("widened while open, the open menu drops Duplicate") { soon.call { rows.("menu") == "Share,Archive,Delete" && indicator.("menu") == "+3" } }
press "Escape"
expect("Escape closes the menu") { soon.call { attr(trigger.("menu"), "aria-expanded") == "false" } }

# A name the host gives its trigger stays; the drawn count still follows.
js(%(void (() => { const t = document.querySelector(#{trigger.("menu").to_json});
  t.removeAttribute("data-astryx-component-overflow-list-named"); t.setAttribute("aria-label", "More actions"); })()))
resize.("#astryx-component-overflow-list-menu-card", 220)
expect("a trigger the host named keeps its name while the drawn count follows the row") do
  soon.call { indicator.("menu") == "+4" && named.("menu") == "More actions" }
end
js(%(void document.querySelector(#{trigger.("menu").to_json}).removeAttribute("aria-label")))
resize.("#astryx-component-overflow-list-menu-card", 350)
expect("with that name gone, the next measure names it with its words again") { soon.call { indicator.("menu") == "+3" && named.("menu") == "+3" } }

# A morph puts the server's markup back (the server's words, no name); the
# list measures again, draws the count and names its trigger.
js(%(void (() => { const list = document.querySelector(#{list.("menu").to_json});
  const count = list.querySelector("[data-slot='astryx-component-overflow-list-count']"); const t = count.closest("button");
  count.setAttribute("data-astryx-component-overflow-list-text", "+0"); t.removeAttribute("aria-label");
  t.removeAttribute("data-astryx-component-overflow-list-named");
  list.dispatchEvent(new Event("turbo:morph-element", { bubbles: true })); })()))
expect("after a morph the count draws +3 again and names its trigger") { soon.call { indicator.("menu") == "+3" && named.("menu") == "+3" } }

# Two rows, then the indicator. How many tags two rows hold is the font's
# to say (five in one, six in another), so no number of them is named.
# What holds in any font is held: the tags that show are the first of the
# ten, in order; the badge counts the rest to the tag; they make two rows;
# and they are as many as fit.
tags = js(%([...document.querySelectorAll(#{"#{list.("rows")} > [data-slot='astryx-component-overflow-list-item']".to_json})]
  .map((e) => e.textContent.trim()).join(","))).split(",")
kept = -> { shown.("rows").split(",") }
folded = lambda do
  showing = kept.call
  showing.size.between?(1, tags.size - 1) && showing == tags.first(showing.size) && indicator.("rows") == "+#{tags.size - showing.size}"
end
# How many rows the boxes that show make, and how tall the list is.
lines = lambda do
  js(%((() => { const list = document.querySelector(#{list.("rows").to_json});
    const tops = new Set([...list.children].filter((e) => !e.hidden).map((e) => Math.round(e.getBoundingClientRect().top)));
    return [tops.size, Math.round(list.getBoundingClientRect().height)]; })()))
end
# Whether one tag more would spill: the first hidden tag is shown and the
# badge given the count it is measured with, every tag's, and the boxes
# are read for a third row; then both are put back. All within one task,
# so nothing of it is painted and the list is told of no change.
one_more_spills = lambda do
  js(%((() => { const list = document.querySelector(#{list.("rows").to_json});
    const items = [...list.querySelectorAll(":scope > [data-slot='astryx-component-overflow-list-item']")];
    const next = items.find((e) => e.hidden);
    const count = list.querySelector("[data-slot='astryx-component-overflow-list-count']");
    const text = "data-astryx-component-overflow-list-text";
    const drawn = count.getAttribute(text);
    next.hidden = false;
    count.setAttribute(text, drawn.replace(/\\d+/, String(items.length)));
    const tops = new Set([...list.children].filter((e) => !e.hidden).map((e) => Math.round(e.getBoundingClientRect().top)));
    next.hidden = true;
    count.setAttribute(text, drawn);
    return tops.size > 2; })()))
end
expect("ten tags wrap onto two rows: the first of them show, in order, and the badge counts the rest") do
  tags.size == 10 && soon.call { folded.call && lines.call.first == 2 }
end
wide = kept.call
note "tags two rows of the 260px card hold", wide
expect("the rows are two badge heights and a 4px gap tall, the indicator on the second") { lines.call == [ 2, 44 ] }
expect("they are as many as fit: one tag more would push the badge onto a third row") { one_more_spills.call }
resize.("#astryx-component-overflow-list-rows-card", 140)
expect("a 140px card keeps fewer of them, still the first in order and counted, within two rows") do
  soon.call { folded.call && lines.call.first == 2 && kept.call.size < wide.size }
end
note "tags two rows of the 140px card hold", kept.call
expect("and again as many as fit") { one_more_spills.call }
resize.("#astryx-component-overflow-list-rows-card", 260)
expect("back at 260px it shows the tags it showed, and the same count") do
  soon.call { kept.call == wide && indicator.("rows") == "+#{tags.size - wide.size}" }
end
