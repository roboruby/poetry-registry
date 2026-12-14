# frozen_string_literal: true

# The cascader opens on a click or Enter with focus in its search field;
# the arrows move the active row, Right (or a press) opens a branch's
# level, Left and Backspace go back up, a query that matches nothing says
# so, a leaf chosen closes the panel with the path in the trigger and focus
# back on it, and Escape closes too. A disabled row takes no press; many
# values are chosen with multiple, max refusing one more and --clear
# emptying them. In the tree a branch expands and collapses, a country
# makes its region and continent partly chosen and a region carries its
# countries. The inline panel answers a press with change and searches
# deep. The async cascader loads each level before it opens it, a page at
# a time, and offers a retry when a load fails. Every state that follows
# an event is polled until it holds.

# Polls until the block holds or about four seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 4
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Holds only if the block stays true for most of a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 0.8
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

row = ->(id, value) { %(##{id}-list [data-value="#{value}"]) }
trigger = ->(id) { "##{id} [data-reui-cascader-trigger]" }
# The values of the rows that show, in order.
shown = lambda do |id|
  js(%(Array.from(document.querySelectorAll('##{id}-list [data-slot="reui-cascader-item"]')).filter((row) => !row.hidden && !row.hasAttribute("data-more")).map((row) => row.dataset.value).join(",")))
end
open = lambda do |id|
  js(%((() => { const content = document.getElementById("#{id}-panel").closest('[data-slot="popover-content"]'); return !!content && !content.hidden && content.hasAttribute("data-open"); })()))
end
in_field = ->(id) { js(%(document.activeElement === document.querySelector('##{id}-panel [data-slot="reui-cascader-input"]'))) }
on_trigger = ->(id) { js(%(document.activeElement === document.querySelector('#{trigger.(id)}'))) }
active_row = lambda do |id|
  js(%((() => { const field = document.querySelector('##{id}-panel [data-slot="reui-cascader-input"]'); const row = document.getElementById(field.getAttribute("aria-activedescendant") || ""); return row && row.hasAttribute("data-highlighted") ? row.dataset.value : ""; })()))
end
trail = ->(id) { js(%((() => { const trail = document.querySelector('##{id}-panel [data-slot="reui-cascader-breadcrumb"]'); return trail.hidden ? "" : trail.textContent.trim(); })())) }
shows = ->(selector) { js(%((() => { const element = document.querySelector('#{selector}'); return !!element && !element.hidden && element.checkVisibility(); })())) }
display = lambda do |id|
  js(%(Array.from(document.querySelectorAll('##{id} [data-slot="reui-cascader-value"] span')).filter((span) => !span.querySelector("span")).map((span) => span.textContent.trim()).filter(Boolean).join(" / ")))
end
current = ->(id) { js(%(JSON.parse(document.getElementById("#{id}").getAttribute("data-community--reui-cascader-value-value")).join(","))) }
state = ->(id, value) { attr(row.(id, value), "data-state") }
field = ->(id) { %(##{id}-panel [data-slot="reui-cascader-input"]) }
clear_field = lambda do |id|
  js(%(void (() => { const field = document.querySelector('#{field.(id)}'); field.value = ""; field.dispatchEvent(new Event("input", { bubbles: true })); })()))
end

js(%(void (() => { window.reuiCascaderEvents = [];
  for (const name of [ "change", "navigate", "expand" ]) document.addEventListener("community--reui-cascader:" + name,
    (event) => window.reuiCascaderEvents.push(event.target.id + " " + name + " " + JSON.stringify(event.detail))); })()))
events = ->(id) { js(%(window.reuiCascaderEvents.filter((line) => line.startsWith("#{id} ")).join("\\n"))) }

# --- Default: drill, search, choose ---------------------------------------
id = "reui-cascader-default"
js(%(void document.querySelector('#{trigger.(id)}').scrollIntoView({ block: "center" })))
wait 0.2
click trigger.(id)
expect("a click opens the panel with focus in the search field") { soon.call { open.(id) && in_field.(id) } }
expect("the top level's eight rows show") do
  soon.call { shown.(id) == "record-id,person,email,user-id,workspaces,next-task,created-at,created-by" }
end
expect("the field is the listbox's combobox, the panel a dialog named Options") do
  attr(field.(id), "role") == "combobox" && attr(field.(id), "aria-controls") == "#{id}-list" &&
    attr("##{id}-list", "role") == "listbox" && attr("##{id}-list", "aria-label") == "Top level" &&
    js(%(document.getElementById("#{id}-panel").closest('[data-slot="popover-content"]').getAttribute("aria-label"))) == "Options"
end
press "ArrowDown"
press "ArrowDown"
expect("two ArrowDowns make Person the active row") { soon.call { active_row.(id) == "person" } }
press "ArrowRight"
expect("ArrowRight opens Person's level") { soon.call { shown.(id) == "person.name,person.email,person.title,person.company" } }
expect("the trail reads Person, the back button shows and the field searches Person") do
  soon.call do
    trail.(id) == "Person" && shows.(%(##{id}-panel [data-slot="reui-cascader-back"])) &&
      attr(field.(id), "placeholder") == "Search Person..." && attr("##{id}-list", "aria-label") == "Person"
  end
end
expect("navigate fired with the path and drill") { soon.call { events.(id).include?(%(navigate {"path":["person"],"reason":"drill"})) } }
press "ArrowLeft"
expect("ArrowLeft at the field's start goes back up") { soon.call { shown.(id).start_with?("record-id,person") && trail.(id) == "" } }
click row.(id, "person")
click row.(id, "person.company")
expect("presses open Person, then Company, the trail showing both") do
  soon.call { shown.(id) == "person.company.name,person.company.domain,person.company.employees" && trail.(id).include?("Company") }
end
press "Backspace"
expect("Backspace on the empty field goes back to Person") { soon.call { shown.(id).start_with?("person.name") } }
click row.(id, "person.company")
type "zzz"
expect("a query that matches nothing says No results found.") do
  soon.call { shown.(id) == "" && shows.(%(##{id}-panel [data-slot="reui-cascader-empty"])) && text(%(##{id}-panel [data-slot="reui-cascader-empty"])) == "No results found." }
end
clear_field.(id)
expect("an empty field shows the level again") { soon.call { shown.(id) == "person.company.name,person.company.domain,person.company.employees" } }
click row.(id, "person.company.name")
expect("choosing a leaf closes the panel and returns focus to the trigger") { soon.call { !open.(id) && on_trigger.(id) } }
expect("the trigger reads the path to the leaf") { soon.call { display.(id) == "Person / Company / Company name" } }
expect("change fired once with the value, the path and select") do
  soon.call do
    events.(id).scan(" change ").size == 1 &&
      events.(id).include?(%(change {"value":"person.company.name","path":["person","person.company","person.company.name"],"reason":"select"))
  end
end
focus trigger.(id)
press "Enter"
expect("Enter on the trigger opens it on the level holding the choice, focus in the field") do
  soon.call { open.(id) && in_field.(id) && shown.(id).start_with?("person.company.name") && state.(id, "person.company.name") == "selected" }
end
press "Escape"
expect("Escape closes the panel and returns focus to the trigger") { soon.call { !open.(id) && on_trigger.(id) } }

# --- Multi-select: disabled, many, max, clear ------------------------------
id = "reui-cascader-multiple"
js(%(void document.querySelector('#{trigger.(id)}').scrollIntoView({ block: "center" })))
wait 0.2
click trigger.(id)
expect("the permissions open") { soon.call { open.(id) && shown.(id).start_with?("billing,members") } }
click row.(id, "projects")
expect("Projects opens, Delete projects disabled") do
  soon.call { shown.(id).include?("projects.delete") && attr(row.(id, "projects.delete"), "aria-disabled") == "true" }
end
click row.(id, "projects.delete")
expect("a press on the disabled row chooses nothing and leaves focus in the field") { stays.call { current.(id) == "" && !events.(id).include?(" change ") && in_field.(id) } }
press "ArrowUp"
expect("ArrowUp from nothing passes over the disabled last row") { soon.call { active_row.(id) == "projects.transfer" } }
press "Backspace"
click row.(id, "billing")
click row.(id, "billing.read")
click row.(id, "billing.refund")
expect("two leaves chosen, the panel stays open, their boxes checked") do
  soon.call do
    current.(id) == "billing.read,billing.refund" && open.(id) && state.(id, "billing.read") == "selected" &&
      js(%(getComputedStyle(document.querySelector('#{row.(id, "billing.read")} [data-slot="reui-cascader-item-checkbox"]')).backgroundColor !== "rgba(0, 0, 0, 0)"))
  end
end
fields = ->(id) { js(%(Array.from(document.querySelectorAll('##{id} input[name="permissions[]"]')).map((input) => input.value).join(","))) }
expect("the trigger reads 2 selected and the form carries both") do
  soon.call { text("##{id} [data-slot='reui-cascader-value']") == "2 selected" && fields.(id) == "billing.read,billing.refund" }
end
press "Backspace"
expect("back at the top, Billing counts its 2 chosen") do
  soon.call { attr(%(#{row.(id, "billing")} [data-slot="reui-cascader-item-count"]), "data-selected-count") == "" && text(%(#{row.(id, "billing")} [data-slot="reui-cascader-item-count"])) == "2" }
end
click row.(id, "members")
click row.(id, "members.read")
click row.(id, "members.invite")
click row.(id, "members.remove")
click row.(id, "members.roles")
expect("max: 5 refuses a sixth and says so") do
  soon.call { current.(id).split(",").size == 5 && !current.(id).include?("members.roles") && text(%(##{id}-panel [data-slot="reui-cascader-status"])).include?("limit of 5") }
end
press "Escape"
expect("Escape closes the multi-select") { soon.call { !open.(id) } }
click %(##{id} [command="--clear"])
expect("the clear button empties the choice with a clear change") do
  soon.call { current.(id) == "" && display.(id) == "Select permissions" && events.(id).include?(%(change {"value":[],"path":[],"reason":"clear","node":null})) }
end

# --- Tree: expand, collapse, partial, cascade -----------------------------
id = "reui-cascader-tree"
js(%(void document.querySelector('#{trigger.(id)}').scrollIntoView({ block: "center" })))
wait 0.2
click trigger.(id)
expect("the tree opens with Europe and Western Europe expanded") do
  soon.call { open.(id) && shown.(id).start_with?("europe,europe.western,europe.western.de") && shown.(id).split(",").size == 16 }
end
expect("the list is a tree of treeitems with levels") do
  attr("##{id}-list", "role") == "tree" && attr(row.(id, "europe.western.de"), "role") == "treeitem" &&
    attr(row.(id, "europe.western.de"), "aria-level") == "3" && attr(row.(id, "europe"), "aria-expanded") == "true"
end
click row.(id, "europe.western.de")
expect("Germany chosen makes Western Europe and Europe partly chosen") do
  soon.call do
    state.(id, "europe.western.de") == "selected" && state.(id, "europe.western") == "partial" && state.(id, "europe") == "partial" &&
      attr(row.(id, "europe.western"), "aria-checked") == "mixed"
  end
end
expect("the trigger names Germany and counts 1 country") { soon.call { display.(id) == "Germany / · 1 country" } }
click %(#{row.(id, "europe.northern")} [data-slot="reui-cascader-item-expander"])
expect("the expander opens Northern Europe") do
  soon.call { shown.(id).include?("europe.northern.se") && attr(row.(id, "europe.northern"), "aria-expanded") == "true" }
end
expect("and expand fired") { soon.call { events.(id).include?(%("value":"europe.northern","open":true)) } }
click %(#{row.(id, "europe.northern")} [data-slot="reui-cascader-item-expander"])
expect("a second press collapses it") { soon.call { !shown.(id).include?("europe.northern.se") } }
click row.(id, "europe.western")
expect("pressing Western Europe chooses it with its six countries") do
  soon.call { current.(id).split(",").size == 7 && state.(id, "europe.western") == "selected" && display.(id) == "Western Europe / · 6 countries" }
end
expect("Europe stays partly chosen") { state.(id, "europe") == "partial" }
clear_field.(id)
js(%(void document.querySelector('#{field.(id)}').focus()))
press "ArrowDown"
expect("ArrowDown makes Europe active") { soon.call { active_row.(id) == "europe" } }
press "ArrowLeft"
expect("ArrowLeft collapses Europe") { soon.call { shown.(id) == "europe,americas,apac,mideast,africa,oceania" } }
press "ArrowRight"
expect("ArrowRight expands it again") { soon.call { shown.(id).start_with?("europe,europe.western") } }
press "Escape"
expect("Escape closes the tree") { soon.call { !open.(id) } }

# --- Inline: change with value and path, deep search -----------------------
id = "reui-cascader-inline"
expect("the inline panel shows Person's level with no trigger of its own") do
  shown.(id) == "person.name,person.email,person.title,person.company" && js(%(document.querySelector("##{id} [data-reui-cascader-trigger]") === null))
end
click row.(id, "person.name")
expect("a press fires change with its value and path") do
  soon.call { events.(id).include?(%(change {"value":"person.name","path":["person","person.name"],"reason":"select","node":{"value":"person.name","label":"Name"}})) && state.(id, "person.name") == "selected" }
end
expect("indicator: false draws no check and keeps no gutter") do
  js(%(document.querySelector('#{row.(id, "person.name")} [data-slot="reui-cascader-item-indicator"]') === null)) &&
    js(%(getComputedStyle(document.querySelector('#{row.(id, "person.name")}')).paddingInlineEnd)) == "8px"
end
js(%(void document.querySelector('#{field.(id)}').focus()))
type "domain"
expect("a deep search finds Company's Domain with its path") do
  soon.call { shown.(id) == "person.company.domain" && attr("##{id}-list", "data-search") == "deep" && shows.(%(#{row.(id, "person.company.domain")} [data-slot="reui-cascader-item-path"])) }
end
clear_field.(id)

# --- Async: load before moving, pages, retry ------------------------------
# Polls longer: each level is a fetch the pilot host answers by rendering
# the whole demo page.
slow = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 15
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
id = "reui-cascader-async"
js(%(void (() => { if (window.reuiCascaderFetch) return; window.reuiCascaderFetch = window.fetch; window.reuiCascaderFail = false;
  window.fetch = async (...args) => { await new Promise((done) => setTimeout(done, 600));
    if (window.reuiCascaderFail) { window.reuiCascaderFail = false; throw new TypeError("offline"); }
    return window.reuiCascaderFetch(...args); }; })()))
js(%(void document.querySelector('#{trigger.(id)}').scrollIntoView({ block: "center" })))
wait 0.2
click trigger.(id)
expect("opening loads the top level, saying Loading... first") do
  slow.call { attr(%(##{id}-panel [data-slot="reui-cascader-empty"]), "data-state") == "loading" } &&
    slow.call { shown.(id) == "reui,keenicons,metronic" }
end
click row.(id, "reui")
expect("a press on an unloaded branch spins its chevron and keeps the level") do
  slow.call { attr(%(#{row.(id, "reui")} [data-slot="reui-cascader-item-chevron"]), "data-state") == "loading" } &&
    shown.(id).start_with?("reui,keenicons")
end
expect("once loaded, its releases show") { slow.call { shown.(id) == "reui/v3,reui/v2,reui/v1" && trail.(id) == "reui" } }
click row.(id, "reui/v3")
expect("a release opens on its first eight assets and a Load more row") do
  slow.call { shown.(id).split(",").size == 8 && shows.(%(##{id}-list [data-more][data-parent="reui/v3"])) }
end
click %(##{id}-list [data-more][data-parent="reui/v3"])
expect("Load more brings the other four") { slow.call { shown.(id).split(",").size == 12 && !shows.(%(##{id}-list [data-more])) } }
press "Backspace"
js("window.reuiCascaderFail = true")
click row.(id, "reui/v2")
expect("a failed load leaves the level and turns the chevron into a retry") do
  slow.call { attr(%(#{row.(id, "reui/v2")} [data-slot="reui-cascader-item-chevron"]), "data-state") == "error" } &&
    shown.(id) == "reui/v3,reui/v2,reui/v1"
end
click row.(id, "reui/v2")
expect("a second press loads it") { slow.call { shown.(id).split(",").size == 8 && shown.(id).start_with?("reui/v2/asset-1") } }
click row.(id, "reui/v2/asset-3")
expect("an asset chosen closes the panel with its path") do
  slow.call { !open.(id) && display.(id) == "reui / v2.0 / asset-03.tar.gz" }
end
