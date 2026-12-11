# frozen_string_literal: true

# An outline is a <nav> of href="#id" links with the active one marked
# (aria-current="location") and a bar on the track beside it. Built from
# an article's headings with from:, it lists those with an id (a heading
# without one is left out) and lists a heading added later; it follows the article's
# scroll, and a click or Space scrolls a heading to the offset line, pushes
# its hash, focuses it and makes it active, with the navigate events around
# it. A controlled outline never follows the scroll; its Previous and Next
# commands move it.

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

# The id of an outline's active link, and whether its bar lies beside it.
active = ->(outline) { js(%((() => { const link = document.querySelector(#{"#{outline} [aria-current='location']".to_json}); return link && link.getAttribute("data-astryx-component-outline-id"); })())) }
bar_on_active = lambda do |outline|
  js(%((() => { const nav = document.querySelector(#{outline.to_json}); const link = nav.querySelector("[data-active]");
    const bar = nav.querySelector("[data-slot='astryx-component-outline-indicator']"); if (!link || !bar) return false;
    const a = link.getBoundingClientRect(), b = bar.getBoundingClientRect();
    return Math.abs(a.top - b.top) < 1 && Math.abs(a.height - b.height) < 1 && b.width === 2 && a.left - b.left === 4; })()))
end

showcase = "#astryx-component-outline-showcase"
expect("the outline is a nav named Table of contents, its links a list") do
  attr(showcase, "aria-label") == "Table of contents" && js("document.querySelector(#{"#{showcase} ul".to_json}).getAttribute('role')") == "list" &&
    count("#{showcase} a[href^='#']") == 5
end
expect("the server draws Theming active, and the bar beside it") { soon.call { active.(showcase) == "showcase-theming" && bar_on_active.(showcase) } }
expect("levels indent: level 2 at 12px, level 3 at 28px") do
  js(%((() => { const [two, three] = ["showcase-overview", "showcase-tokens"].map((id) => getComputedStyle(document.querySelector(`#{showcase} [data-astryx-component-outline-id="${id}"]`)).paddingInlineStart);
    return two === "12px" && three === "28px"; })()))
end

# Every event the outlines dispatch, in order.
js(%(void (() => { window.outlineEvents = [];
  for (const name of ["active-change", "navigate-start", "navigate-end"]) document.addEventListener(`community--astryx-component-outline:${name}`, (event) => window.outlineEvents.push([event.target.id, name, event.detail.id])); })()))
events = -> { js("window.outlineEvents") }

outline = "#astryx-component-outline-article-outline"
article = "#astryx-component-outline-article"
expect("from: lists the article's headings, at their levels") do
  soon.call do
    js(%([...document.querySelectorAll(#{"#{outline} a".to_json})].map((a) => [a.getAttribute("data-astryx-component-outline-id"), a.textContent, a.dataset.level].join("|")).join(","))) ==
      "before-you-start|Before you start|2,back-up-your-data|Back up your data|3,run-the-upgrade|Run the upgrade|2,check-the-result|Check the result|2,roll-back|Roll back|2"
  end
end
expect("each link names its heading's id") { attr("#{outline} [data-astryx-component-outline-id='roll-back']", "href") == "#roll-back" }
expect("at the top the first heading is active, the bar beside it") { soon.call { active.(outline) == "before-you-start" && bar_on_active.(outline) } }

js(%(void (() => { const box = document.querySelector(#{article.to_json}); const heading = document.getElementById("run-the-upgrade");
  box.scrollTop += heading.getBoundingClientRect().top - box.getBoundingClientRect().top - 4; })()))
expect("scrolling the article past a heading makes it active and moves the bar") { soon.call { active.(outline) == "run-the-upgrade" && bar_on_active.(outline) } }
expect("and says so with active-change") { soon.call { events.().include?([ outline.delete_prefix("#"), "active-change", "run-the-upgrade" ]) } }
js(%(void (() => { const box = document.querySelector(#{article.to_json}); box.scrollTop = box.scrollHeight; })()))
expect("at the end of the scroll the last heading is active") { soon.call { active.(outline) == "roll-back" && bar_on_active.(outline) } }

js(%(void (() => { document.querySelector(#{article.to_json}).scrollTop = 0; history.replaceState(null, "", location.pathname + location.search); })()))
soon.call { active.(outline) == "before-you-start" }
wait 0.3
js("void (window.outlineEvents = [])")
click "#{outline} [data-astryx-component-outline-id='run-the-upgrade']"
expect("a click scrolls its heading to the offset line, 8px under the article's top") do
  soon.call do
    js(%((() => { const box = document.querySelector(#{article.to_json}).getBoundingClientRect(); const heading = document.getElementById("run-the-upgrade").getBoundingClientRect();
      return Math.abs(heading.top - box.top - 8) <= 1; })()))
  end
end
expect("and makes its link active, the bar beside it") { soon.call { active.(outline) == "run-the-upgrade" && bar_on_active.(outline) } }
expect("the address takes the heading's hash") { soon.call { js("location.hash") == "#run-the-upgrade" } }
expect("focus moves to the heading, given tabindex=-1") { soon.call { js("document.activeElement && document.activeElement.id") == "run-the-upgrade" && attr("#run-the-upgrade", "tabindex") == "-1" } }
expect("navigate-start, then active-change as the scroll lands, then navigate-end, each with the id") do
  soon.call { events.() == %w[navigate-start active-change navigate-end].map { [ outline.delete_prefix("#"), _1, "run-the-upgrade" ] } }
end
note("events", events.())

js(%(void (() => { document.querySelector(#{article.to_json}).scrollTop = 0; })()))
soon.call { active.(outline) == "before-you-start" }
focus article
press "Tab"
expect("Tab goes from the article to the outline's first link") { soon.call { js("document.activeElement.getAttribute('data-astryx-component-outline-id')") == "before-you-start" } }
press "Tab"
expect("Tab reaches the second link") { soon.call { js("document.activeElement.getAttribute('data-astryx-component-outline-id')") == "back-up-your-data" } }
press " "
expect("Space on a link scrolls to its heading and makes it active, as a click does") do
  soon.call { active.(outline) == "back-up-your-data" && js("location.hash") == "#back-up-your-data" && js("document.activeElement.id") == "back-up-your-data" }
end
focus "#{outline} [data-astryx-component-outline-id='before-you-start']"
press "Enter"
expect("Enter on a link does the same") do
  soon.call { active.(outline) == "before-you-start" && js("location.hash") == "#before-you-start" &&
    js(%((() => Math.abs(document.getElementById("before-you-start").getBoundingClientRect().top - document.querySelector(#{article.to_json}).getBoundingClientRect().top - 8) <= 1)())) }
end

js(%(void (() => { const heading = document.createElement("h2"); heading.id = "probe-added"; heading.textContent = "Added later";
  document.querySelector(#{"#{article} > div".to_json}).append(heading); })()))
expect("a heading added to the article is listed") { soon.call { count("#{outline} [data-astryx-component-outline-id='probe-added']") == 1 } }
js(%(void document.getElementById("probe-added").remove()))
expect("and a heading removed is dropped") { soon.call { count("#{outline} [data-astryx-component-outline-id='probe-added']").zero? && count("#{outline} a") == 5 } }
js(%(void (() => { const heading = document.createElement("h2"); heading.textContent = "No id"; heading.dataset.probe = "no-id";
  document.querySelector(#{"#{article} > div".to_json}).append(heading); })()))
expect("a heading without an id is left out and given none") { stays.call { count("#{outline} a") == 5 && js(%(document.querySelector("[data-probe='no-id']").id)) == "" } }
js(%(void document.querySelector("[data-probe='no-id']").remove()))

controlled = "#astryx-component-outline-controlled"
expect("a controlled outline shows its active_id: (Details)") { soon.call { active.(controlled) == "ctrl-details" && bar_on_active.(controlled) } }
js("void window.scrollTo(0, document.documentElement.scrollHeight)")
expect("and does not follow the page's scroll") { stays.call { active.(controlled) == "ctrl-details" } }
click text: "Next"
expect("Next moves it to Results, the bar with it") { soon.call { active.(controlled) == "ctrl-results" && bar_on_active.(controlled) } }
click text: "Previous"
click text: "Previous"
click text: "Previous"
expect("Previous stops at Summary") { soon.call { active.(controlled) == "ctrl-summary" && bar_on_active.(controlled) } }

expect("compact links are 28px tall, default 36px") do
  js(%((() => [#{"#astryx-component-outline-default-density".to_json}, #{"#astryx-component-outline-compact-density".to_json}]
    .map((id) => document.querySelector(`${id} a`).getBoundingClientRect().height).join(","))())) == "36,28"
end
