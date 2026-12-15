# frozen_string_literal: true

# The library at rest shows every section under All, Layout first, each
# card a 16:9 picture over its name and description, A-Z. Typing narrows
# the cards to those whose name or description holds the text, under their
# sections; a query that matches nothing shows "No results found." alone.
# A category toggle shows that category's section only, and a second
# press on it goes back to All. The sort menu reorders the cards inside a
# section and relabels its button. In a narrow frame the toggles that do
# not fit fold into a "+N" menu, and choosing a category there selects it.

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

target = ->(name) { "#library [data-community--astryx-template-library-target='#{name}']" }
# The categories of the sections that show, in order, each read from its heading.
sections = lambda do
  js(%([...document.querySelectorAll(#{target.("section").to_json})].filter((s) => !s.hidden && s.offsetParent !== null)
    .map((s) => s.querySelector("h2").innerText.trim()).join(",")))
end
# The names of the cards that show in one section, in the grid's order.
cards = lambda do |category|
  js(%((() => { const section = [...document.querySelectorAll(#{target.("section").to_json})].find((s) => s.dataset.astryxTemplateLibraryCategory === #{category.to_json});
    return [...section.querySelectorAll("[data-slot='card']")].filter((c) => !c.hidden && c.offsetParent !== null)
      .map((c) => c.querySelector("h3").innerText.trim()).join(","); })()))
end
# The pressed toggles' categories.
pressed = -> { js(%([...document.querySelectorAll("#library [data-slot='toggle'][aria-pressed='true']")].map((t) => t.dataset.value).join(","))) }
empty_shows = -> { js(%((() => { const e = document.querySelector(#{target.("empty").to_json}); return !e.hidden && e.offsetParent !== null && e.innerText.trim(); })())) }
sort_trigger = "#library [data-slot='dropdown-menu-trigger']:has([data-community--astryx-template-library-target='sortLabel'])"
more_trigger = "#library-filters [data-slot='dropdown-menu-trigger']"
sort_label = -> { js(%(document.querySelector(#{target.("sortLabel").to_json}).innerText.trim())) }
# The rows of a trigger's open menu that show, wherever its panel is.
rows = lambda do |trigger|
  js(%((() => { const t = document.querySelector(#{trigger.to_json}); const panel = document.getElementById(t.getAttribute("aria-controls"));
    return panel ? [...panel.querySelectorAll("[role='menuitem']")].filter((row) => !row.hidden && row.offsetParent !== null).map((row) => row.innerText.trim()).join(",") : ""; })()))
end
# The toggles the filter row shows, and its "+N" while it shows: the words
# drawn on the button, which must be its name too.
shown_toggles = lambda do
  js(%([...document.querySelectorAll("#library-filters > [data-slot='astryx-component-overflow-list-item']")]
    .filter((e) => !e.hidden && e.offsetParent !== null).map((e) => e.innerText.trim()).join(",")))
end
indicator = lambda do
  js(%((() => { const e = document.querySelector("#library-filters > [data-slot='astryx-component-overflow-list-overflow']");
    if (!e || e.hidden || e.offsetParent === null) return "";
    const count = e.querySelector("[data-slot='astryx-component-overflow-list-count']");
    const drawn = getComputedStyle(count, "::before").content.replace(/^"|"$/g, "");
    const name = e.querySelector("[data-slot='dropdown-menu-trigger']").getAttribute("aria-label");
    if (count.textContent !== "") return `the count holds text: ${count.textContent}`;
    return drawn === name ? drawn : `drawn ${drawn}, named ${name}`; })()))
end
# Every word of the block, hidden or shown, as a saved page is held to them.
block_words = -> { js(%(document.getElementById("library").textContent.replace(/\\s+/g, " ").trim())) }
search = "#library-search"

layout_az = "Card,Center,Collapsible,Grid,Section,Stack"
every = "Layout,Forms,Navigation,Feedback,Data"

# --- at rest ---------------------------------------------------------------

expect("at rest All is pressed and every section shows, Layout first") { soon.call { pressed.call == "All" && sections.call == every } }
expect("Layout's cards are A-Z") { cards.("Layout") == layout_az }
expect("each section's cards are A-Z, letter case aside") { cards.("Forms") == "CheckboxInput,RadioList,Selector,Switch,TextArea,TextInput" }
expect("all six toggles and the sort button show, with no +N") { soon.call { shown_toggles.call == "All,Layout,Forms,Navigation,Feedback,Data" && indicator.call == "" } }
expect("the toggles are the toggle button group's members, in a group named Filter by category round the overflow list") do
  js(%((() => { const group = document.querySelector("#library [data-slot='astryx-component-toggle-button-group']");
    const members = [...group.querySelectorAll("[data-community--astryx-component-toggle-button-group-target~='member']")];
    return group.getAttribute("role") === "group" && group.getAttribute("aria-label") === "Filter by category" &&
      group.querySelector("#library-filters") !== null && members.length === 6 &&
      members.every((m) => m.closest("[data-slot='astryx-component-overflow-list-item']") !== null && m.dataset.value); })()))
end
expect("the sort button reads A-Z") { sort_label.call == "A-Z" }
expect("no message shows") { empty_shows.call == false }
expect("a card is a 16:9 picture at its edges, then the name and description 16px in") do
  js(%((() => { const card = document.querySelector("#library [data-slot='card']"); const box = card.getBoundingClientRect();
    const picture = card.querySelector("[data-slot='aspect-ratio']").getBoundingClientRect();
    const name = card.querySelector("h3").getBoundingClientRect();
    return Math.abs(picture.width / picture.height - 16 / 9) < 0.02 && Math.abs(picture.left - box.left) <= 1.5 &&
      Math.abs(picture.top - box.top) <= 1.5 && Math.abs(name.left - box.left - 17) <= 1.5 && getComputedStyle(card.querySelector("img")).objectFit === "cover"; })()))
end
expect("the cards of a row share one height and are at least 320px wide") do
  js(%((() => { const cards = [...document.querySelectorAll("#library [data-slot='card']")].slice(0, 6).map((c) => c.getBoundingClientRect());
    const row = cards.filter((c) => Math.round(c.top) === Math.round(cards[0].top));
    return row.length > 1 && row.every((c) => Math.round(c.height) === Math.round(row[0].height) && c.width >= 320); })()))
end

# --- the search --------------------------------------------------------------

focus search
type "nav"
expect("typing nav leaves the Navigation and Data sections") { soon.call { sections.call == "Navigation,Data" } }
expect("Navigation keeps its six cards, A-Z") { cards.("Navigation") == "Breadcrumbs,MobileNav,Pagination,SideNav,TabList,TopNav" }
expect("Data keeps PowerSearch alone, whose description says keyboard nav") { cards.("Data") == "PowerSearch" }
expect("every card that shows holds nav in its name or description, and none that hides does") do
  js(%([...document.querySelectorAll("#library [data-slot='card']")].every((c) => {
    const text = (c.dataset.astryxTemplateLibraryName + " " + c.dataset.astryxTemplateLibraryDescription).toLowerCase();
    return (c.offsetParent !== null) === text.includes("nav"); })))
end
shot("search-nav")

type "zzz"
expect("a query that matches nothing shows No results found. alone") { soon.call { empty_shows.call == "No results found." && sections.call == "" } }
expect("the message is centred") do
  js(%((() => { const e = document.querySelector(#{target.("empty").to_json}); const text = e.firstElementChild.getBoundingClientRect(); const box = e.getBoundingClientRect();
    return Math.abs((text.left - box.left) - (box.right - text.right)) <= 1; })()))
end
6.times { press "Backspace" }
expect("an empty field brings every section back") { soon.call { sections.call == every && empty_shows.call == false } }

# --- the category toggles ----------------------------------------------------

click "#library [data-slot='toggle'][data-value='Forms']"
expect("Forms shows one section, Forms") { soon.call { sections.call == "Forms" && pressed.call == "Forms" } }
expect("its six cards stay A-Z") { cards.("Forms") == "CheckboxInput,RadioList,Selector,Switch,TextArea,TextInput" }

# --- the sort ----------------------------------------------------------------

js(%(void document.querySelector(#{sort_trigger.to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
click sort_trigger
expect("the sort menu lists A-Z, Z-A and Newest") { soon.call { rows.(sort_trigger) == "A-Z,Z-A,Newest" } }
expect("its rows are the large rows, 36px") do
  js(%((() => { const t = document.querySelector(#{sort_trigger.to_json}); const row = document.getElementById(t.getAttribute("aria-controls")).querySelector("[role='menuitem']");
    return Math.round(row.getBoundingClientRect().height) === 36; })()))
end
shot("sort-menu")
click "[role='menuitem'][data-astryx-template-library-sort='Z-A']"
expect("Z-A relabels the sort button") { soon.call { sort_label.call == "Z-A" } }
expect("and reverses the order inside Forms") { soon.call { cards.("Forms") == "TextInput,TextArea,Switch,Selector,RadioList,CheckboxInput" } }

click "#library [data-slot='toggle'][data-value='Forms']"
expect("a second press on Forms goes back to All") { soon.call { pressed.call == "All" && sections.call == every } }
expect("Layout follows Z-A too") { cards.("Layout") == layout_az.split(",").reverse.join(",") }
click "#library [data-slot='toggle'][data-value='All']"
expect("a second press on All keeps All") { stays.call { pressed.call == "All" && sections.call == every } }

click sort_trigger
expect("the sort menu opens again") { soon.call { rows.(sort_trigger) == "A-Z,Z-A,Newest" } }
click "[role='menuitem'][data-astryx-template-library-sort='Newest']"
expect("Newest orders Layout by id, highest first") { soon.call { sort_label.call == "Newest" && cards.("Layout") == "Collapsible,Section,Center,Card,Grid,Stack" } }
expect("and Data") { cards.("Data") == "Typeahead,PowerSearch,HoverCard,Skeleton,Avatar,Table" }

# --- a narrow frame ------------------------------------------------------------

wide_words = block_words.call
js(%(void (document.getElementById("library").parentElement.style.width = "360px")))
expect("a 360px frame folds the last toggles into +N, its number the hidden count") do
  soon.call do
    shown = shown_toggles.call.split(",")
    shown.first == "All" && shown.size < 6 && indicator.call == "+#{6 - shown.size}"
  end
end
expect("the block's text is the same as in the wide frame: +N is drawn, not written") { block_words.call == wide_words }
expect("the cards fall into one column") do
  soon.call do
    js(%((() => { const cards = [...document.querySelectorAll("#library [data-slot='card']")].filter((c) => c.offsetParent !== null).slice(0, 3).map((c) => c.getBoundingClientRect());
      return cards.every((c) => Math.round(c.left) === Math.round(cards[0].left)); })()))
  end
end
hidden = %w[All Layout Forms Navigation Feedback Data] - shown_toggles.call.split(",")
js(%(void document.querySelector(#{more_trigger.to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
click more_trigger
expect("the +N menu lists exactly the hidden categories") { soon.call { rows.(more_trigger) == hidden.join(",") } }
shot("more-menu")
click "[role='menuitem'][data-astryx-template-library-category='Data']:not([hidden])"
expect("choosing Data there selects it: one section, Data") { soon.call { sections.call == "Data" && pressed.call == "Data" } }
expect("the menu closes") { soon.call { attr(more_trigger, "aria-expanded") == "false" } }
expect("Data's cards keep the Newest order") { cards.("Data") == "Typeahead,PowerSearch,HoverCard,Skeleton,Avatar,Table" }

# The same menu by keyboard: Enter opens it on its first shown row, an
# arrow moves down, Enter chooses and focus goes back to "+N".
js(%(void document.querySelector(#{more_trigger.to_json}).scrollIntoView({ block: "center" })))
wait(0.3)
# The pointer leaves the panel's place first: a resting pointer would take the menu's focus.
hover "#library h1"
focus more_trigger
press "Enter"
expect("Enter opens the +N menu on its first shown row") do
  soon.call { attr(more_trigger, "aria-expanded") == "true" && js("document.activeElement.innerText.trim()") == hidden.first }
end
press "ArrowDown"
expect("ArrowDown moves to the next hidden category") { soon.call { js("document.activeElement.innerText.trim()") == hidden[1] } }
press "Enter"
expect("Enter chooses it: one section, that category") { soon.call { sections.call == hidden[1] && pressed.call == hidden[1] } }
expect("and focus goes back to +N") { soon.call { js("document.activeElement === document.querySelector(#{more_trigger.to_json})") } }
js(%(void (document.getElementById("library").parentElement.style.width = "")))
expect("widened again, all six toggles come back with that category pressed") do
  soon.call { shown_toggles.call == "All,Layout,Forms,Navigation,Feedback,Data" && indicator.call == "" && pressed.call == hidden[1] }
end

# --- the toggles by keyboard ---------------------------------------------------

focus "#library [data-slot='toggle'][data-value='Feedback']"
press " "
expect("Space on Feedback chooses it") { soon.call { sections.call == "Feedback" && pressed.call == "Feedback" } }
press "Tab"
expect("each toggle is its own Tab stop: Tab moves to Data") { soon.call { js("document.activeElement.dataset.value") == "Data" } }
focus "#library [data-slot='toggle'][data-value='Feedback']"
press "Enter"
expect("Enter on the pressed Feedback goes back to All") { soon.call { pressed.call == "All" && sections.call == every } }
