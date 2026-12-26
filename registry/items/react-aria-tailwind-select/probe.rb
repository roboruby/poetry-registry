# frozen_string_literal: true

# Each select names its form as the place its popup goes while open, so the
# popup stays inside the restyle's class and its rules reach no other
# select's popup. The open select's options sit in sections whose headers
# stick to the top of the list as it scrolls. The last select takes several
# values: its list stays open while a person picks, and its trigger reads
# what was picked.
open_form = "#react-aria-tailwind-select-open"
several_form = "#react-aria-tailwind-select-several"
popup_in = ->(form) { %(document.querySelector('#{form} > [data-slot="select-content"]')) }
radius = ->(element) { js(%(getComputedStyle(#{element}).borderTopLeftRadius)) }
expanded = ->(form) { js(%(document.querySelector('#{form} [data-slot="select-trigger"]').getAttribute("aria-expanded") === "true")) }
# The theme's --radius-xl, as a length, read off a probe element inside the scope.
corner = js(<<~JS)
  (() => {
    const probe = document.createElement("div")
    probe.style.borderTopLeftRadius = "var(--radius-xl)"
    document.querySelector("#{open_form}").append(probe)
    const length = getComputedStyle(probe).borderTopLeftRadius
    probe.remove()
    return length
  })()
JS
note "the theme's rounded-xl", corner

expect("the open select's popup has moved into its form") { js(%(!!#{popup_in.call(open_form)} && !#{popup_in.call(open_form)}.hidden)) }
expect("and wears the restyle's rounded-xl corner") { radius.call(popup_in.call(open_form)) == corner }
expect("a select popup outside the class keeps Poetry's own corner") do
  js(<<~JS)
    (() => {
      const copy = #{popup_in.call(open_form)}.cloneNode(true)
      copy.removeAttribute("id")
      copy.querySelectorAll("[id]").forEach((element) => element.removeAttribute("id"))
      document.body.append(copy)
      const corner = getComputedStyle(copy).borderTopLeftRadius
      copy.remove()
      return corner !== "#{corner}"
    })()
  JS
end

header = ->(index) { %(#{popup_in.call(open_form)}.querySelectorAll('[data-slot="select-label"]')[#{index}]) }
expect("each section has a sticky header 5px above the top") do
  js(%([0, 1].every((index) => { const style = getComputedStyle(#{header.call("index")}); return style.position === "sticky" && style.top === "-5px" })))
end
expect("the header blurs the rows that pass under it") { js(%(getComputedStyle(#{header.call(0)}).backdropFilter)).include?("blur") }
note "header background", js(%(getComputedStyle(#{header.call(0)}).backgroundColor))
js(%((() => { const list = #{popup_in.call(open_form)}; list.style.maxHeight = "100px"; list.scrollTop = list.scrollHeight })()))
wait 0.3
expect("held to 100px and scrolled to the end, the Reptiles header sticks 5px above the list's top") do
  js(<<~JS)
    (() => {
      const list = #{popup_in.call(open_form)}
      const top = list.getBoundingClientRect().top + list.clientTop
      const box = #{header.call(1)}.getBoundingClientRect()
      return list.scrollTop > 0 && Math.abs(box.top - (top - 5)) <= 1.5
    })()
  JS
end
note "the open list's scroll range", js(%(#{popup_in.call(open_form)}.scrollHeight - #{popup_in.call(open_form)}.clientHeight))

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
      const form = trigger.closest("form")
      const items = Array.from(content.querySelectorAll('[data-slot="select-item"]'))
      const chosen = items.filter((item) => item.getAttribute("aria-selected") === "true")
      const check = (item) => item.querySelector('[data-slot="select-item-indicator"] svg')
      const label = (item) => item.querySelector('[data-slot="select-item-text"]')
      const muted = document.createElement("span")
      muted.style.color = "var(--muted-foreground)"
      form.append(muted)
      const grey = getComputedStyle(muted).color
      muted.remove()
      return {
        text: value.textContent, open: trigger.getAttribute("aria-expanded") === "true" && content.checkVisibility(),
        in_form: content.parentElement === form, placeholder: trigger.hasAttribute("data-placeholder"),
        grey: getComputedStyle(value).color === grey,
        cut: value.scrollWidth > value.clientWidth && getComputedStyle(value).textOverflow === "ellipsis",
        one_line: value.getBoundingClientRect().height < 2 * parseFloat(getComputedStyle(value).fontSize),
        fits: trigger.getBoundingClientRect().right <= form.getBoundingClientRect().right + 0.5 && trigger.offsetHeight === 36,
        several: content.querySelector('[data-slot="select-viewport"]').getAttribute("aria-multiselectable"),
        chosen: chosen.map((item) => item.dataset.value),
        marked: chosen.every((item) => item.hasAttribute("data-selected")),
        checks: items.filter((item) => check(item).checkVisibility({ visibilityProperty: true })).map((item) => item.dataset.value),
        bold: items.filter((item) => getComputedStyle(label(item)).fontWeight === "600").map((item) => item.dataset.value),
        check_colors: chosen.every((item) => getComputedStyle(check(item)).color === getComputedStyle(item).color),
        check_right: chosen.every((item) => check(item).getBoundingClientRect().left >= label(item).getBoundingClientRect().right),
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
expect("the select that takes several is rendered open inside its own form, its list marked as taking several") do
  first["open"] && first["in_form"] && first["several"] == "true" && radius.call(popup_in.call(several_form)) == corner
end
expect("its trigger reads the two chosen labels, not in the placeholder's grey") { first["text"] == "Cat, Dog" && !first["placeholder"] && !first["grey"] }
expect("each chosen row is bold with the check after its label, in the row's own colour") do
  first["chosen"] == %w[cat dog] && first["marked"] && first["checks"] == %w[cat dog] && first["bold"] == %w[cat dog] &&
    first["check_colors"] && first["check_right"]
end

press "Escape"
wait 0.4
expect("Escape closes one of the two lists rendered open") { [ expanded.call(open_form), expanded.call(several_form) ].count(true) == 1 }
press "Escape"
wait 0.4
expect("Escape closes the open select") { !expanded.call(open_form) && !expanded.call(several_form) }

click several
wait 0.5
opened = state.call
note "several, opened by a press", opened
expect("a press on the trigger opens the list inside its form, focus on the first chosen row, its check in the fill's text colour") do
  opened["open"] && opened["in_form"] && opened["focused"] == "cat" && opened["check_colors"]
end
click row.call("cat")
click row.call("dog")
emptied = state.call
expect("unpicking both leaves the list open and the placeholder in the trigger, in the placeholder's grey") do
  emptied["open"] && emptied["text"] == "Select animals" && emptied["placeholder"] && emptied["grey"] &&
    emptied["chosen"].empty? && emptied["checks"].empty? && emptied["bold"].empty? && emptied["native"].empty?
end

click row.call("snake")
click row.call("aardvark")
picked = state.call
note "two picked", picked
expect("a press on two rows picks both and the list stays open") { picked["open"] && picked["chosen"].sort == %w[aardvark snake] }
expect("the trigger reads them in the order picked, joined by a comma") { picked["text"] == "Snake, Aardvark" && !picked["grey"] }
expect("both rows are bold with the check in the row's colour, and no other row is") do
  picked["marked"] && picked["checks"].sort == %w[aardvark snake] && picked["bold"].sort == %w[aardvark snake] &&
    picked["check_colors"] && picked["check_right"]
end

press "ArrowDown"
press " "
press "ArrowDown"
press "Enter"
keyed = state.call
expect("Space and Enter on the row under focus pick it and the list stays open") do
  keyed["open"] && keyed["text"] == "Snake, Aardvark, Cat, Dog" && keyed["focused"] == "dog"
end
click row.call("kangaroo")
click row.call("panda")
long = state.call
note "six picked", long
expect("labels longer than the trigger are cut on one line with an ellipsis, the trigger still 36px and inside its form") do
  long["text"] == "Snake, Aardvark, Cat, Dog, Kangaroo, Panda" && long["cut"] && long["one_line"] && long["fits"]
end

click row.call("snake")
fewer = state.call
expect("a press on a chosen row unpicks it alone, the list still open") do
  fewer["open"] && fewer["text"] == "Aardvark, Cat, Dog, Kangaroo, Panda" && fewer["checks"].sort == %w[aardvark cat dog kangaroo panda]
end
press "Escape"
wait 0.5
closed = state.call
note "closed", closed
expect("Escape closes the list, it returns home inside the select and focus returns to the trigger") do
  !closed["open"] && !closed["in_form"] && closed["on_trigger"]
end
expect("the native control holds exactly the chosen values, and the form posts them after its blank") do
  closed["native"].sort == %w[aardvark cat dog kangaroo panda] && closed["posted"].sort == [ "", "aardvark", "cat", "dog", "kangaroo", "panda" ]
end
# The pointer still rests where the unpicked row was: a row that appears under it would take
# focus, as any row under the pointer does. It moves to the trigger before the keyboard opens.
hover several
press "Enter"
wait 0.5
reopened = state.call
expect("Enter on the trigger opens the list again, focus on the first chosen row") { reopened["open"] && reopened["focused"] == "aardvark" }
click text: "Pick the one you would adopt."
wait 0.5
outside = state.call
expect("a press outside closes it and keeps what was chosen") { !outside["open"] && outside["text"] == "Aardvark, Cat, Dog, Kangaroo, Panda" }

click %(#react-aria-tailwind-select-prefs [data-slot="select-trigger"])
wait 0.4
expect("a click opens Favorite animal's popup inside its own form") do
  js(%(!!#{popup_in.call("#react-aria-tailwind-select-prefs")} && !#{popup_in.call("#react-aria-tailwind-select-prefs")}.hidden))
end
expect("and it wears the restyle's corner too") { radius.call(popup_in.call("#react-aria-tailwind-select-prefs")) == corner }
expect("the row fill reaches it from the form") do
  js(%(getComputedStyle(#{popup_in.call("#react-aria-tailwind-select-prefs")}).getPropertyValue("--community-react-aria-tailwind-select-fill"))).to_s.strip != ""
end
press "Escape"
wait 0.4
expect("closed, the popup returns home inside the select") do
  js(%(!document.querySelector('#react-aria-tailwind-select-prefs > [data-slot="select-content"]')))
end
