# frozen_string_literal: true

# Poetry moves an open popup to body, out of the form that wears the
# restyle's class. The popup takes the restyle's look from its own class
# (content_class:), so a select given it keeps the look while open, and a
# popup without it keeps Poetry's, whatever form its select sits in.
look = <<~JS
  ((index) => {
    const trigger = document.querySelectorAll('[data-slot="select-trigger"]')[index]
    const content = document.getElementById(trigger.getAttribute("aria-controls"))
    const style = getComputedStyle(content)
    const primary = document.createElement("div")
    primary.style.backgroundColor = "var(--primary)"
    document.body.append(primary)
    const fill = getComputedStyle(primary).backgroundColor
    primary.remove()
    const focused = content.querySelector('[data-slot="select-item"]:focus')
    const check = focused?.querySelector('[data-slot="select-item-indicator"] svg')
    return { shown: content.checkVisibility(), in_body: content.parentElement === document.body, filter: style.filter,
             width: content.getBoundingClientRect().width, trigger: trigger.getBoundingClientRect().width,
             focused: focused?.textContent.trim() ?? null, highlight: focused ? getComputedStyle(focused).backgroundColor === fill : null,
             check: check ? getComputedStyle(check).color === getComputedStyle(focused).color : null }
  })
JS
trigger = ->(index) { js(%(void document.querySelectorAll('[data-slot="select-trigger"]')[#{index}].click())) }

rendered = js("(#{look})(3)")
note "rendered open", rendered
expect("the list rendered open sits in the body") { rendered["shown"] && rendered["in_body"] }
expect("with the restyle's soft shadow and the trigger's width, from its own class") do
  rendered["filter"].start_with?("drop-shadow") && (rendered["width"] - rendered["trigger"]).abs <= 1
end
trigger.call(3)
wait 0.5

# The select that takes several values (multiple: true), rendered open with
# Cat and Dog chosen. What it shows and holds, read in one go: the trigger,
# the list, each chosen row and its check, the native control and the form.
several = "#prefs_animals"
list = "#prefs_animals-content"
row = ->(value) { %(#{list} [data-slot="select-item"][data-value="#{value}"]) }
state = lambda do
  js(<<~JS)
    (() => {
      const trigger = document.querySelector("#{several}")
      const value = trigger.querySelector('[data-slot="select-value"]')
      const content = document.querySelector("#{list}")
      const chosen = Array.from(content.querySelectorAll('[data-slot="select-item"][aria-selected="true"]'))
      const check = (item) => item.querySelector('[data-slot="select-item-indicator"] svg')
      const placeholder = document.querySelector('[data-slot="select-trigger"][data-placeholder] [data-slot="select-value"]')
      const form = trigger.closest("form")
      return {
        text: value.textContent, open: trigger.getAttribute("aria-expanded") === "true" && content.checkVisibility(),
        placeholder: trigger.hasAttribute("data-placeholder"),
        reads_as_value: getComputedStyle(value).color === getComputedStyle(trigger).color && getComputedStyle(value).fontWeight === "500",
        reads_as_placeholder: getComputedStyle(value).color === getComputedStyle(placeholder).color && getComputedStyle(value).fontWeight === "400",
        cut: value.scrollWidth > value.clientWidth && getComputedStyle(value).textOverflow === "ellipsis",
        one_line: value.getBoundingClientRect().height < 2 * parseFloat(getComputedStyle(value).fontSize),
        width: trigger.offsetWidth,
        several: content.querySelector('[data-slot="select-viewport"]').getAttribute("aria-multiselectable"),
        chosen: chosen.map((item) => item.dataset.value),
        marked: chosen.every((item) => item.hasAttribute("data-selected")),
        checks: Array.from(content.querySelectorAll('[data-slot="select-item"]')).filter((item) => check(item).checkVisibility()).map((item) => item.dataset.value),
        check_colors: chosen.every((item) => getComputedStyle(check(item)).color === getComputedStyle(item).color),
        check_left: chosen.every((item) => check(item).getBoundingClientRect().right <= item.querySelector('[data-slot="select-item-text"]').getBoundingClientRect().left),
        focused: content.querySelector('[data-slot="select-item"]:focus')?.dataset.value ?? null,
        native: Array.from(document.querySelector("#{several}-native").selectedOptions).map((option) => option.value),
        posted: new FormData(form).getAll("several[animals][]"),
        on_trigger: document.activeElement === trigger
      }
    })()
  JS
end

first = state.call
note "several, rendered open", first
expect("the select that takes several is rendered open, its list marked as taking several") { first["open"] && first["several"] == "true" }
expect("its trigger reads the two chosen labels as a value, not in the placeholder's grey") do
  first["text"] == "Cat, Dog" && !first["placeholder"] && first["reads_as_value"]
end
expect("each chosen row wears the check, before its label and in the row's own colour") do
  first["chosen"] == %w[cat dog] && first["marked"] && first["checks"] == %w[cat dog] && first["check_colors"] && first["check_left"]
end

click row.call("cat")
click row.call("dog")
emptied = state.call
expect("unpicking both leaves the list open and the placeholder in the trigger, in the placeholder's look") do
  emptied["open"] && emptied["text"] == "Select animals" && emptied["placeholder"] && emptied["reads_as_placeholder"] &&
    emptied["chosen"].empty? && emptied["checks"].empty? && emptied["native"].empty?
end
press "Escape"
wait 0.5
expect("Escape closes the list") { !state.call["open"] }

click several
wait 0.5
click row.call("snake")
click row.call("aardvark")
picked = state.call
note "two picked", picked
expect("a press on two rows picks both and the list stays open") { picked["open"] && picked["chosen"].sort == %w[aardvark snake] }
expect("the trigger reads them in the order picked, joined by a comma") { picked["text"] == "Snake, Aardvark" && picked["reads_as_value"] }
expect("both rows wear the check in the row's colour, and no other row does") do
  picked["marked"] && picked["checks"].sort == %w[aardvark snake] && picked["check_colors"] && picked["check_left"]
end

press "ArrowDown"
press " "
press "ArrowDown"
press "Enter"
keyed = state.call
note "two more by the keyboard", keyed
expect("Space and Enter on the row under focus pick it and the list stays open") do
  keyed["open"] && keyed["text"] == "Snake, Aardvark, Cat, Dog" && keyed["focused"] == "dog"
end
expect("a value longer than the 200px trigger is cut on one line with an ellipsis") do
  keyed["cut"] && keyed["one_line"] && keyed["width"] == 200
end

click row.call("snake")
fewer = state.call
expect("a press on a chosen row unpicks it alone, the list still open") do
  fewer["open"] && fewer["text"] == "Aardvark, Cat, Dog" && fewer["checks"].sort == %w[aardvark cat dog]
end
press "Escape"
wait 0.5
closed = state.call
note "closed", closed
expect("Escape closes the list and focus returns to the trigger") { !closed["open"] && closed["on_trigger"] }
expect("the native control holds exactly the chosen values, and the form posts them after its blank") do
  closed["native"].sort == %w[aardvark cat dog] && closed["posted"].sort == [ "", "aardvark", "cat", "dog" ]
end
# The pointer still rests where the unpicked row was: a row that appears under it would take
# focus, as any row under the pointer does. It moves to the trigger before the keyboard opens.
hover several
press "Enter"
wait 0.5
reopened = state.call
note "opened by Enter", reopened.slice("open", "focused", "on_trigger")
expect("Enter on the trigger opens the list again, focus on the first chosen row") { reopened["open"] && reopened["focused"] == "aardvark" }
click text: "Pick the one you would adopt."
wait 0.5
outside = state.call
expect("a press outside closes it and keeps what was chosen") { !outside["open"] && outside["text"] == "Aardvark, Cat, Dog" }

trigger.call(1)
wait 0.6
pet = js("(#{look})(1)")
note "Pet open", pet
expect("an opened list wears the look in the body, its chosen row in the primary fill") do
  pet["shown"] && pet["in_body"] && pet["filter"].start_with?("drop-shadow") && pet["focused"] == "Cat" && pet["highlight"]
end
expect("the check on the highlighted row takes the row's colour too") { pet["check"] }
press "Escape"
wait 0.5

# The first select's popup without the class, its select still in the form
# that wears it.
js(%(void document.getElementById(document.querySelector('[data-slot="select-trigger"]').getAttribute("aria-controls")).classList.remove("react-aria-css-select")))
trigger.call(0)
wait 0.6
plain = js("(#{look})(0)")
note "without the class", plain
expect("a popup without the class keeps Poetry's look") { plain["shown"] && plain["in_body"] && plain["filter"] == "none" && !plain["highlight"] }
press "Escape"
wait 0.5
