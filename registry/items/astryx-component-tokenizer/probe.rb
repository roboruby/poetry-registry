# frozen_string_literal: true

# The tokenizer's behaviour: a query that matches nothing opens the list on
# its empty text; a query that matches filters the rows, leaving out the
# chosen items, and highlights the first; ArrowDown and Enter, or a click,
# add a token while the input keeps focus; Backspace in an empty input
# removes the last token; a token's X removes it and gives the input focus;
# max_entries: refuses one more; create: adds a token for the text;
# Clear all empties the field; the posted name[] fields and the change
# event follow each change; the inline overflow folds an unfocused field
# to one line; a disabled field refuses everything.
field = ->(name) { "astryx-tokenizer-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-tokenizer"]:has(##{field.call(name)})) }
box = ->(name) { "#{root.call(name)} .astryx-component-tokenizer-box" }
menu = ->(name) { "##{field.call(name)}-menu" }
tokens = lambda do |name|
  js(%(Array.from(document.querySelectorAll(#{"#{box.call(name)} > [data-slot='astryx-component-token']".to_json})) ) +
     %(.filter((token) => !token.hidden).map((token) => token.querySelector("[data-slot='astryx-component-token-label']").textContent)))
end
posted = lambda do |name, param|
  js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} input[type='hidden'][name='#{param}[]']".to_json})).map((field) => field.value)))
end
shown = lambda do |name|
  js(%(Array.from(document.querySelectorAll("#{menu.call(name)} [data-slot='astryx-component-tokenizer-option']")) ) +
     %(.filter((row) => !row.hidden).map((row) => row.querySelector("[data-slot='astryx-component-tokenizer-item-label']").textContent)))
end
highlighted = ->(name) { js(%(document.querySelector("#{menu.call(name)} [data-highlighted] [data-slot='astryx-component-tokenizer-item-label']")?.textContent)) }
open = ->(name) { js(%(!!document.querySelector(#{menu.call(name).to_json})?.matches(":popover-open"))) }
said = -> { js(%(document.querySelector('[data-poetry-announce-region="polite"]')?.textContent ?? "")) }
height = ->(selector) { js(%(document.querySelector(#{selector.to_json}).getBoundingClientRect().height)).round }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
changes = -> { js("window.tokenizerChanges") }

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call
    sleep 0.1
  end
  check.call
end

js(<<~JS)
  (() => {
    window.tokenizerChanges = []
    document.addEventListener("community--astryx-component-tokenizer:change", (event) => { window.tokenizerChanges.push(event.detail) })
  })()
JS

# The wiring: a group named by the label, holding the tokens and a combobox over a listbox.
tags = input.call("tags")
expect("the input is a combobox for a list, shut") do
  attr(tags, "role") == "combobox" && attr(tags, "aria-autocomplete") == "list" && attr(tags, "aria-expanded") == "false" &&
    attr(tags, "aria-controls") == "#{field.call("tags")}-listbox"
end
expect("the label names the input and the box is a group named Tags") do
  js(%(document.getElementById(#{field.call("tags").to_json}).labels[0]?.textContent.trim())) == "Tags" &&
    attr(box.call("tags"), "role") == "group" && attr(box.call("tags"), "aria-label") == "Tags"
end
expect("the field shows Design and Engineering, posted as tags[] after a blank") do
  tokens.call("tags") == %w[Design Engineering] && posted.call("tags", "tags") == ["", "design", "engineering"]
end
expect("the field is 32px tall with 24px tokens") do
  height.call(box.call("tags")) == 32 && height.call("#{box.call("tags")} > [data-slot='astryx-component-token']") == 24
end
expect("the listbox is named Search results") { attr("##{field.call("tags")}-listbox", "aria-label") == "Search results" }

# A query that matches nothing: the list opens on its empty text, said politely.
reach.call("tags")
focus(tags)
expect("focus alone opens nothing") { stays.call { !open.call("tags") } }
type("zzz")
expect("a query that matches nothing opens the list on No results found") do
  soon.call { open.call("tags") && visible?("#{menu.call("tags")} [data-slot='astryx-component-tokenizer-empty']") && shown.call("tags").empty? }
end
expect("and says it") { soon.call { said.call == "No results found" } }
shot("empty")
3.times { press("Backspace") }
expect("an emptied query shuts the list") { soon.call { !open.call("tags") } }

# A query that matches: the chosen items stay out, the first row is highlighted.
type("e")
expect("the query e shows the free tags holding an e") { soon.call { open.call("tags") && shown.call("tags") == %w[Marketing Research Sales] } }
expect("the first row is highlighted and named by the input") do
  soon.call do
    highlighted.call("tags") == "Marketing" &&
      attr(tags, "aria-activedescendant") == js(%(document.querySelector("#{menu.call("tags")} [data-highlighted]")?.id))
  end
end
expect("the count is said") { soon.call { said.call == "3 results" } }
expect("the list sits 4px under the field, at its start, at least as wide") do
  js(<<~JS)
    (() => {
      const field = document.querySelector(#{box.call("tags").to_json}).getBoundingClientRect()
      const list = document.querySelector(#{menu.call("tags").to_json}).getBoundingClientRect()
      return Math.abs(list.top - field.bottom - 4) < 1.5 && Math.abs(list.left - field.left) < 1.5 && list.width >= field.width - 0.5
    })()
  JS
end
shot("open")

# ArrowDown and Enter add Research; the input keeps focus.
press("ArrowDown")
expect("ArrowDown moves the highlight to Research") { soon.call { highlighted.call("tags") == "Research" } }
press("Enter")
expect("Enter adds Research as a token and shuts the list") do
  soon.call { tokens.call("tags") == %w[Design Engineering Research] && !open.call("tags") && attr(tags, "aria-expanded") == "false" }
end
expect("the query empties and the input keeps focus") { value(tags) == "" && active.start_with?("input astryx-component-tokenizer-input") }
expect("tags[] posts the three ids") { posted.call("tags", "tags") == ["", "design", "engineering", "research"] }
expect("Added Research is said") { soon.call { said.call == "Added Research" } }
expect("the change event carries the ids and the addition") do
  changes.call.last == { "value" => %w[design engineering research], "change" => { "type" => "add", "item" => { "id" => "research", "label" => "Research" } } }
end
shot("added")

# A click adds a row; focus stays in the input.
type("sa")
expect("sa shows Sales") { soon.call { open.call("tags") && shown.call("tags") == ["Sales"] } }
click("#{menu.call("tags")} [data-value='sales']")
expect("a click adds Sales and the input keeps focus") do
  soon.call { tokens.call("tags") == %w[Design Engineering Research Sales] && !open.call("tags") && active.start_with?("input") }
end

# Escape shuts the list and keeps the query.
type("m")
expect("m opens the list") { soon.call { open.call("tags") } }
press("Escape")
expect("Escape shuts it and keeps the query") { soon.call { !open.call("tags") } && stays.call { value(tags) == "m" } }
press("Backspace")

# Backspace in the empty input removes the last token.
press("Backspace")
expect("Backspace in the empty input removes Sales") { soon.call { tokens.call("tags") == %w[Design Engineering Research] } }
expect("Removed Sales is said and the change says remove") do
  soon.call { said.call == "Removed Sales" } && changes.call.last["change"] == { "type" => "remove", "item" => { "id" => "sales", "label" => "Sales" } }
end

# A token's X removes it and gives the input focus.
remove_design = "#{box.call("tags")} > [data-slot='astryx-component-token'][data-value='design'] [data-slot='astryx-component-token-remove']"
expect("each token's X is named after it") { attr(remove_design, "aria-label") == "Remove Design" }
click(remove_design)
expect("the X removes Design") { soon.call { tokens.call("tags") == %w[Engineering Research] && posted.call("tags", "tags") == ["", "engineering", "research"] } }
expect("and the input takes focus") { soon.call { active.start_with?("input astryx-component-tokenizer-input") } }
expect("Removed Design is said") { soon.call { said.call == "Removed Design" } }
expect("the tokens' X buttons stay tab stops before the input") do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{box.call("tags")} [data-slot='astryx-component-token-remove']".to_json})).every((button) =>
      button.tabIndex === 0 && !!(button.compareDocumentPosition(document.querySelector(#{tags.to_json})) & Node.DOCUMENT_POSITION_FOLLOWING))
  JS
end
press("Tab")
expect("Tab from Tags passes over Team Members' X buttons to its input") { soon.call { active.start_with?("input") && js("document.activeElement.id") == field.call("team") } }
focus(tags)

# Max entries: a third skill fills the field, and a fourth is refused.
skills = input.call("skills")
reach.call("skills")
focus(skills)
type("go")
expect("go shows Go") { soon.call { open.call("skills") && shown.call("skills") == ["Go"] } }
press("Enter")
expect("Enter adds Go, the third skill") { soon.call { tokens.call("skills") == %w[React TypeScript Go] } }
expect("at the limit the input hides and the list shuts") do
  soon.call { js(%(document.querySelector(#{root.call("skills").to_json}).hasAttribute("data-at-max"))) && !open.call("skills") } &&
    js(%(document.querySelector(#{skills.to_json}).getBoundingClientRect().width)).zero?
end
type("py")
expect("a fourth skill is refused: nothing opens") { stays.call { !open.call("skills") && tokens.call("skills") == %w[React TypeScript Go] } }
expect("and three post") { posted.call("skills", "skills") == ["", "react", "typescript", "go"] }
2.times { press("Backspace") }
press("Backspace")
expect("Backspace in the emptied input removes Go and the input comes back") do
  soon.call { tokens.call("skills") == %w[React TypeScript] && js(%(document.querySelector(#{skills.to_json}).getBoundingClientRect().width)) > 0 }
end
press("Escape")

# Create: a tag no row holds becomes a token.
labels = input.call("labels")
reach.call("labels")
focus(labels)
type("urgent")
expect("the text offers Create \"urgent\", highlighted") { soon.call { open.call("labels") && shown.call("labels") == ["Create \"urgent\""] && highlighted.call("labels") == "Create \"urgent\"" } }
press("Enter")
expect("Enter adds an urgent token") { soon.call { tokens.call("labels") == ["urgent"] && posted.call("labels", "labels") == ["", "urgent"] } }
expect("the change says it was created from the query") do
  changes.call.last == { "value" => ["urgent"], "change" => { "type" => "create", "item" => { "id" => "urgent", "label" => "urgent" }, "query" => "urgent" } }
end
expect("the new token's X is named after it") do
  attr("#{box.call("labels")} > [data-slot='astryx-component-token'] [data-slot='astryx-component-token-remove']", "aria-label") == "Remove urgent"
end
type("URGENT")
expect("text a token already holds offers no Create row") { soon.call { open.call("labels") && shown.call("labels").empty? } }
6.times { press("Backspace") }
press("Backspace")
expect("the created token's X works like any other: Backspace removes it") { soon.call { tokens.call("labels").empty? } }
expect("with no token the placeholder is back") { attr(labels, "placeholder") == "Type a tag and press Enter..." }

# Entries on focus: the list opens on focus and stays open after a pick.
invite = input.call("invite")
reach.call("invite")
click(invite)
expect("entries on focus open the list with every person") do
  soon.call { open.call("invite") && shown.call("invite") == ["Alice Johnson", "Bob Smith", "Charlie Brown", "Diana Prince", "Eve Williams"] }
end
press("Enter")
expect("Enter adds Alice and the list stays open on the rest, Bob highlighted") do
  soon.call { tokens.call("invite") == ["Alice Johnson"] && open.call("invite") && shown.call("invite").first == "Bob Smith" && highlighted.call("invite") == "Bob Smith" }
end
shot("entries")
press("Escape")

# Clear all empties the field and gives the input focus.
reach.call("team")
clear = "#{root.call("team")} button[data-slot='astryx-component-tokenizer-clear']"
expect("Clear all shows while tokens do") { visible?(clear) && attr(clear, "aria-label") == "Clear all" }
click(clear)
expect("Clear all removes every token") { soon.call { tokens.call("team").empty? && posted.call("team", "team") == [""] } }
expect("hides itself, focuses the input and says so") do
  soon.call { !visible?(clear) && active.start_with?("input") && said.call == "All items removed" }
end

# End content sits in the end lane, and the tokens keep clear of it.
reach.call("share")
expect("the Apply button sits inside the field's end, clear of the tokens") do
  js(<<~JS)
    (() => {
      const field = document.querySelector(#{box.call("share").to_json}).getBoundingClientRect()
      const apply = document.querySelector('#{root.call("share")} [data-slot="astryx-component-tokenizer-end-content"]').getBoundingClientRect()
      const last = Array.from(document.querySelectorAll('#{box.call("share")} > [data-slot="astryx-component-token"]')).pop().getBoundingClientRect()
      return apply.right <= field.right - 8.5 && apply.left >= last.right && apply.top >= field.top && apply.bottom <= field.bottom
    })()
  JS
end

# The inline overflow: one line and "+N more" while unfocused, every token on focus.
overflow = root.call("overflow")
reach.call("overflow")
expect("unfocused, the field keeps to one 32px line with +N more for the hidden tokens") do
  soon.call do
    hidden = 6 - tokens.call("overflow").size
    hidden.positive? && text("#{overflow} [data-slot='astryx-component-tokenizer-more']") == "+#{hidden} more" &&
      height.call(box.call("overflow")) == 32
  end
end
note("unfocused shows", tokens.call("overflow"))
shot("folded")
click("#{overflow} [data-slot='astryx-component-tokenizer-more']")
expect("focus shows every token and hides +N more") do
  soon.call { tokens.call("overflow").size == 6 && !visible?("#{overflow} [data-slot='astryx-component-tokenizer-more']") && active.start_with?("input") }
end
expect("the tokens wrap onto more rows") { height.call(box.call("overflow")) > 32 }
shot("unfolded")
js("document.activeElement?.blur()")
expect("leaving folds it again") { soon.call { tokens.call("overflow").size < 6 && height.call(box.call("overflow")) == 32 } }

# A disabled field: no X, no list, nothing posted.
reach.call("disabled")
locked = input.call("disabled")
expect("a disabled field keeps its tokens without an X and posts nothing") do
  tokens.call("disabled") == ["Alice Johnson", "Charlie Brown"] && count("#{root.call("disabled")} [data-slot='astryx-component-token-remove']").zero? &&
    count("#{root.call("disabled")} input[type='hidden']").zero? && js(%(document.querySelectorAll('#{root.call("disabled")} input[type="hidden"]').length)).zero?
end
expect("its input keeps a tab stop, read only and aria-disabled") { attr(locked, "aria-disabled") == "true" && !attr(locked, "readonly").nil? }
before = changes.call.size
click(box.call("disabled"))
focus(locked)
type("al")
press("Backspace")
press("Backspace")
expect("clicks and keys change nothing and open no list") do
  stays.call { tokens.call("disabled") == ["Alice Johnson", "Charlie Brown"] && value(locked) == "" && changes.call.size == before } &&
    count("#{root.call("disabled")} [data-slot='astryx-component-tokenizer-menu']").zero?
end
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "You need the Editor role to change this") } }
js("document.activeElement?.blur()")

# The status: an error marks the input invalid; each status draws its glyph.
error = input.call("error")
expect("an error marks the input invalid, required and described by the message") do
  attr(error, "aria-invalid") == "true" && attr(error, "aria-required") == "true" &&
    attr(error, "aria-describedby").to_s.include?("#{field.call("error")}-status")
end
expect("error, warning and success each draw their glyph") do
  %w[error warning success].all? { |name| visible?("#{root.call(name)} [data-slot='astryx-component-tokenizer-status'][data-status='#{name}'] svg") }
end
shot("states")
