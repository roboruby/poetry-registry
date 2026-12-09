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
    return { shown: content.checkVisibility(), in_body: content.parentElement === document.body, filter: style.filter,
             width: content.getBoundingClientRect().width, trigger: trigger.getBoundingClientRect().width,
             focused: focused?.textContent.trim() ?? null, highlight: focused ? getComputedStyle(focused).backgroundColor === fill : null }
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

trigger.call(1)
wait 0.6
pet = js("(#{look})(1)")
note "Pet open", pet
expect("an opened list wears the look in the body, its chosen row in the primary fill") do
  pet["shown"] && pet["in_body"] && pet["filter"].start_with?("drop-shadow") && pet["focused"] == "Cat" && pet["highlight"]
end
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
