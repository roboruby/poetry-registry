# frozen_string_literal: true

# Every field of the demo driven by keyboard and pointer: a query that
# matches nothing first, then filtering, the arrows and Enter, Escape,
# auto-highlight, the clear and trigger buttons, the disabled field, the
# groups, the status line, and rows loaded from a host (the page's fetch
# answered in place, after a delay). Each field is scrolled to the middle
# of the window before it is used, and every state that follows an event
# is polled until it holds.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
center = lambda do |id|
  js(%((() => { document.getElementById("#{id}").scrollIntoView({ block: "center" }); return true })()))
  wait(0.2)
end
popup = ->(id) { %(##{id}-root [data-slot="reui-autocomplete-content"]) }
open = ->(id) { js(%(document.querySelector('#{popup.(id)}').hasAttribute("data-open"))) }
rows = ->(id) { %(##{id}-list [data-slot="autocomplete-item"]) }
shown = ->(id) { js(%([...document.querySelectorAll('#{rows.(id)}')].filter((row) => !row.hidden).map((row) => row.dataset.value))) }
highlighted = ->(id) { js(%(document.querySelector('##{id}-list [data-highlighted]')?.dataset.value ?? null)) }
typed = ->(id) { js(%(document.getElementById("#{id}").value)) }
focused = -> { js("document.activeElement?.id ?? null") }
groups = lambda do |id|
  js(%([...document.querySelectorAll('##{id}-list [data-slot="reui-autocomplete-group"]')].filter((group) => !group.hidden)
    .map((group) => group.querySelector('[data-slot="reui-autocomplete-group-label"]').textContent)))
end

# The default field: closed on focus, then filtered, picked and closed.
default = "reui-autocomplete-default"
center.(default)
focus "##{default}"
wait(0.3)
expect("focus alone leaves the list closed, as the original's does") { !open.(default) }
type "zzz"
expect("a query that matches nothing opens the list on its empty message") do
  soon.call { open.(default) && shown.(default).empty? && visible?(%(##{default}-root [data-slot="reui-autocomplete-empty"])) }
end
expect("the empty message is the original's") { text(%(##{default}-root [data-slot="reui-autocomplete-empty"])) == "No items found." }
3.times { press "Backspace" }
type "comp"
expect("comp leaves the 35 component rows") { soon.call { shown.(default).size == 35 && !visible?(%(##{default}-root [data-slot="reui-autocomplete-empty"])) } }
expect("the list opens 4px under the input, as wide as it") do
  js(%((() => { const input = document.getElementById("#{default}").getBoundingClientRect()
    const list = document.querySelector('#{popup.(default)}').getBoundingClientRect()
    return Math.abs(list.top - input.bottom - 4) < 1 && Math.abs(list.width - input.width) < 1 })()))
end
expect("nothing is highlighted without auto_highlight") { highlighted.(default).nil? }
press "ArrowDown"
expect("ArrowDown highlights the first row") { soon.call { highlighted.(default) == "component: Accordion" } }
press "ArrowDown"
expect("a second ArrowDown moves to the next") { soon.call { highlighted.(default) == "component: Alert Dialog" } }
expect("the input points at the highlighted row") { attr("##{default}", "aria-activedescendant") == "#{default}-item-7" }
press "Enter"
expect("Enter writes the row into the input and closes the list") do
  soon.call { typed.(default) == "component: Alert Dialog" && !open.(default) }
end
expect("focus stays in the input") { focused.() == default }
press "Backspace"
expect("a key opens the list again") { soon.call { open.(default) } }
press "Escape"
expect("Escape closes it and keeps focus in the input") { soon.call { !open.(default) } && focused.() == default }

# Auto-highlight: the first match is highlighted while filtering.
auto = "reui-autocomplete-auto-highlight"
center.(auto)
focus "##{auto}"
type "c"
expect("auto_highlight marks the first match as c is typed") do
  soon.call { highlighted.(auto) == "docs" && attr("##{auto}", "aria-activedescendant") == "#{auto}-item-3" }
end
type "omponent: d"
expect("it follows the query to the first match") { soon.call { highlighted.(auto) == "component: dialog" } }
press "Enter"
expect("Enter picks the highlighted match") { soon.call { typed.(auto) == "component: dialog" && !open.(auto) } }

# The clear button: shown with text, empties the input and keeps focus there.
clearing = "reui-autocomplete-clear"
clear_button = %(##{clearing}-root [data-slot="reui-autocomplete-clear"])
center.(clearing)
expect("the clear button is hidden while the input is empty") { !visible?(clear_button) }
focus "##{clearing}"
type "fi"
expect("fi leaves the original's five rows and shows the clear button") do
  soon.call do
    shown.(clearing) == [ "fix", "component: field", "component: fieldset", "component: filterable menu", "component: number field" ] &&
      visible?(clear_button)
  end
end
expect("the clear button is named") { attr(clear_button, "aria-label") == "Clear" }
click clear_button
expect("a press empties the input, keeps focus there and shows every row") do
  soon.call { typed.(clearing) == "" && focused.() == clearing && open.(clearing) && shown.(clearing).size == 41 }
end
expect("the clear button hides again") { soon.call { !visible?(clear_button) } }
press "Escape"

# The trigger button opens and closes the list.
trigger = "reui-autocomplete-trigger"
trigger_button = %(##{trigger}-root [data-slot="reui-autocomplete-trigger"])
center.(trigger)
click trigger_button
expect("the trigger opens the list with every row, focus in the input") do
  soon.call { open.(trigger) && shown.(trigger).size == 41 && focused.() == trigger }
end
expect("and says it is expanded") { soon.call { attr(trigger_button, "aria-expanded") == "true" } }
click trigger_button
expect("a second press closes it, focus still in the input") do
  soon.call { !open.(trigger) && attr(trigger_button, "aria-expanded") == "false" } && focused.() == trigger
end

# Both buttons: the clear button takes the trigger's place while there is text.
both = "reui-autocomplete-trigger-clear"
both_trigger = %(##{both}-root [data-slot="reui-autocomplete-trigger"])
both_clear = %(##{both}-root [data-slot="reui-autocomplete-clear"])
center.(both)
expect("at rest the trigger shows and the clear button does not") { visible?(both_trigger) && !visible?(both_clear) }
focus "##{both}"
type "bug"
expect("with text the clear button shows in the trigger's place") { soon.call { visible?(both_clear) && !visible?(both_trigger) } }
press "Escape"

# The disabled field can be neither typed into nor opened.
off = "reui-autocomplete-disabled"
js("(() => { document.activeElement?.blur(); return true })()")
center.(off)
expect("the disabled input is disabled and wires no controller") do
  js(%(document.getElementById("#{off}").disabled)) && attr("##{off}-root", "data-controller").nil?
end
click "##{off}-root"
type "fix"
expect("a press and keys leave it empty and closed") { soon.call { typed.(off) == "" && !open.(off) } && focused.() != off }

# Groups: a group none of whose people match hides.
people = "reui-autocomplete-groups"
center.(people)
focus "##{people}"
type "design"
expect("design leaves the Design Team's four people under their label alone") do
  soon.call { groups.(people) == [ "Design Team" ] && shown.(people).size == 4 }
end
6.times { press "Backspace" }
type "ceo"
expect("ceo finds Lucas Lee by his role, under Management Team") do
  soon.call { groups.(people) == [ "Management Team" ] && shown.(people) == [ "Lucas Lee" ] }
end
type "zz"
expect("no match hides every group and shows the example's message") do
  soon.call { groups.(people).empty? && text(%(##{people}-root [data-slot="reui-autocomplete-empty"])) == "No matching users found." }
end
press "Escape"

# The status line counts the matches, or says none matched.
async = "reui-autocomplete-async"
status = %(##{async}-root [data-slot="reui-autocomplete-status"])
center.(async)
focus "##{async}"
type "react"
expect("react finds four developers by their skills, and the status line counts them") do
  soon.call { shown.(async).size == 4 && text(status) == "4 developers found" }
end
expect("the status line is a polite live region") { attr(status, "role") == "status" && attr(status, "aria-live") == "polite" }
type "zzq"
expect("no match says so in the status line") { soon.call { shown.(async).empty? && text(status) == "No developers found for \"reactzzq\"" } }
press "Escape"

# Rows from a host: the page's fetch answers with two of the rows after 400ms, or fails for "boom".
js(<<~JS)
  (() => {
    const root = document.getElementById("#{async}-root")
    const rows = [...root.querySelectorAll('[data-slot="autocomplete-item"]')].slice(0, 2).map((row) => {
      const copy = row.cloneNode(true)
      copy.removeAttribute("hidden")
      copy.removeAttribute("data-highlighted")
      return copy.outerHTML
    }).join("")
    window.reuiAutocompleteAsked = []
    window.fetch = async (address) => {
      const query = new URL(address, location.href).searchParams.get("q")
      window.reuiAutocompleteAsked.push(query)
      await new Promise((done) => setTimeout(done, 400))
      if (query === "boom") return new Response("", { status: 500 })
      return new Response(`<div data-slot="reui-autocomplete-list">${rows}</div>`, { headers: { "Content-Type": "text/html" } })
    }
    root.setAttribute("data-community--reui-autocomplete-url-value", "/developers")
    return true
  })()
JS
click %(##{async}-root [data-slot="reui-autocomplete-clear"])
expect("with url: an empty input empties the list and closes it") do
  soon.call { typed.(async) == "" && js(%(document.querySelectorAll('#{rows.(async)}').length)).zero? && !open.(async) }
end
type "ad"
expect("while the host answers, the status line says it is searching") { soon.call { text(status) == "Searching developers..." } }
expect("the host's two rows land, numbered from the input's id, and the status counts them") do
  soon.call(4) do
    shown.(async) == [ "Alex Chen", "Sarah Johnson" ] && text(status) == "2 developers found" &&
      js(%([...document.querySelectorAll('#{rows.(async)}')].map((row) => row.id))) == [ "#{async}-item-0", "#{async}-item-1" ]
  end
end
expect("the host was asked for the whole word, once the keys paused") { js("window.reuiAutocompleteAsked").last == "ad" }
press "ArrowDown"
press "Enter"
expect("a host's row picks like a server's") { soon.call { typed.(async) == "Alex Chen" && !open.(async) } }
9.times { press "Backspace" }
type "boom"
expect("a failed answer says so in the status line") do
  soon.call(4) { text(status) == "Failed to fetch developers. Please try again." && shown.(async).empty? }
end
press "Escape"
